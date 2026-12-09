import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart' show StartShareRequest, StopShareRequest, SyncShareRequest;
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:flutter/foundation.dart';

import 'package:bladewatch_rpc/gen/bladewatch/v1/recordings.pb.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/system.pb.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/trips.pb.dart'
    show ActiveTripStatus, GetActiveTripRequest, GetConfigRequest, StartManualTripRequest, StopManualTripRequest;
import '../../platform/daemon_channel.dart';
import 'package:bladewatch_rpc/rpc/services/recordings_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/system_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/trips_service_client.dart';
import 'package:bladewatch_rpc/trips/trip_costs.dart';
import '../../util/recording_state.dart';
import 'dashboard_models.dart';
import '../../shell/disposed_safe_notifier.dart';

/// Pure-Dart port of `DashboardFragment`'s behaviour (no Flutter imports).
/// Ground truth: `app/src/main/java/com/loabletech/bladewatch/ui/fragment/DashboardFragment.kt`.
/// `DashboardInsight.kt`, which the task description for this screen names as
/// a logic source, is **dead code** — grepped the whole native source tree;
/// it is referenced nowhere outside its own file. The live Dashboard (the
/// "SOTA Dashboard" in `DashboardFragment`'s own header comment) has its own,
/// different, inline logic, which is what this class actually ports.
///
/// Two data sources this port deliberately does **not** match 1:1 with the
/// native fragment, both because the native mechanism is ADB/local-storage
/// only and unreachable from the Flutter APK (Epic 1's IPC-only rule):
/// - **Today's recording count** comes from `RecordingsService.ListRecordings`
///   (`date: <today>`)'s `total` field over RPC, not a local directory walk
///   (`RecordingScanner`) — the daemon already exposes exactly this count.
/// - **Recording-in-progress** comes from `SystemService.GetStatus()`'s
///   `recording` field — the native fragment got it from `RecordingViewModel`
///   instead (ADB-based), which has no IPC equivalent.
///
/// The native connect card (the tunnel's QR code, device id and the web app's access code) is
/// gone with tor (BladeWatch-rdtj.12): a companion pairs through the pairing dialog instead.
class DashboardController extends ChangeNotifier with DisposedSafeNotifier {
  DashboardController({
    required TripsServiceClient tripsService,
    required RecordingsServiceClient recordingsService,
    required SystemServiceClient systemService,
    required DaemonChannel daemonChannel,
    ShareServiceClient? shareService,
  })  : _shareService = shareService, // ignore: prefer_initializing_formals
        _tripsService = tripsService, // ignore: prefer_initializing_formals
        _recordingsService = recordingsService, // ignore: prefer_initializing_formals
        _systemService = systemService, // ignore: prefer_initializing_formals
        _daemonChannel = daemonChannel; // ignore: prefer_initializing_formals

  final TripsServiceClient _tripsService;

  /// BladeWatch-1ux8.8: live location sharing of the open manual trip. Null hides the button.
  final ShareServiceClient? _shareService;

  bool get canShare => _shareService != null;

  bool _shareBusy = false;
  bool get shareBusy => _shareBusy;
  final RecordingsServiceClient _recordingsService;
  final SystemServiceClient _systemService;
  final DaemonChannel _daemonChannel;

  TripStatsState _tripStats = const TripStatsState.loading();
  TripStatsState get tripStats => _tripStats;

  DriveInfo _drive = const DriveInfo();
  DriveInfo get drive => _drive;

  /// Charge and fuel now, for THIS WEEK (BladeWatch-4zr7).
  EnergyState _energy = const EnergyState.unavailable();
  EnergyState get energy => _energy;

  RecordingsMetricState _recordingsMetric = const RecordingsMetricState.loading();
  RecordingsMetricState get recordingsMetric => _recordingsMetric;

  DaemonsSummaryState _daemonsSummary = const DaemonsSummaryState.loading();
  DaemonsSummaryState get daemonsSummary => _daemonsSummary;

  VehicleTileState _vehicleTile = const VehicleTileState.loading();
  VehicleTileState get vehicleTile => _vehicleTile;

  /// The trip in progress, if any (BladeWatch-gklt.5). Refreshed on the 2 s drive cycle, so the
  /// Start Trip button follows a trip that was started or stopped somewhere else.
  ActiveTripStatus _activeTrip = ActiveTripStatus();
  ActiveTripStatus get activeTrip => _activeTrip;

  /// A start or stop is in flight: the button is disabled so a second tap cannot race the first.
  bool _tripBusy = false;
  bool get tripBusy => _tripBusy;

  /// The last start or stop failed. Cleared by the next attempt.
  bool _tripError = false;
  bool get tripError => _tripError;

  /// BladeWatch-rdtj.17: the Pear peer, which the Remote access tile reports while it is on.
  PearStatus _pear = PearStatus.unknown;
  PearStatus get pear => _pear;

  /// Refreshes every tile. Each data source is independently try/caught so
  /// one RPC/channel failure never blocks the others from updating — mirrors
  /// the native fragment's per-tile `catch (_: Throwable) {}` pattern.
  /// Notifies listeners exactly once after everything settles.
  ///
  /// [includeTrips] false leaves the week's trips out: the screen reloads those once a minute
  /// through [refreshTrips], not on every 15 s tick.
  Future<void> refresh({bool includeTrips = true}) async {
    // First: the GetStatus below turns these into THIS WEEK's "77% / 14.1 kWh".
    await _refreshCapacities();
    await Future.wait([
      if (includeTrips) _refreshTripStats(),
      _refreshRecordingsAndDaemonState(),
      _refreshDaemonsSummary(),
      _refreshVehicleTile(),
      _refreshPear(),
      _refreshActiveTrip(),
    ]);
    notifyListeners();
  }

  /// The week's trips and costs alone (the screen calls this once a minute).
  Future<void> refreshTrips() async {
    await _refreshTripStats();
    notifyListeners();
  }

  /// Gear, drive mode, Auto Hold and EV/HEV change under the driver's hand, so the screen reads
  /// them on their own short cycle: through [refresh] a change waited for the slowest tile of the
  /// 15 s reload, and the owner saw EV/HEV and Auto Hold never move (BladeWatch-7zp9). The same
  /// status carries THIS WEEK's charge and fuel, so they move on this cycle too, for free.
  Future<void> refreshDrive() async {
    var changed = await _refreshActiveTrip();
    try {
      final status = await _systemService.getStatus(GetStatusRequest());
      final drive = _driveOf(status);
      final energy = EnergyState.of(status, packKwh: _packKwh, tankL: _tankL);
      if (drive != _drive || energy != _energy) {
        _drive = drive;
        _energy = energy;
        changed = true;
      }
    } catch (_) {
      // Keep what is shown; the next tick or the full refresh tries again.
    }
    if (changed) notifyListeners();
  }

  /// Reads the trip in progress. True when it differs from what was shown. A failed read keeps
  /// the last status: a dropped RPC must not flip the button.
  Future<bool> _refreshActiveTrip() async {
    try {
      final status = (await _tripsService.getActiveTrip(GetActiveTripRequest())).status;
      if (status == _activeTrip) return false;
      _activeTrip = status;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Share the open manual trip: the link, or a ShareService error code
  /// (share_errors.dart) when it could not be shared.
  Future<({String? url, String? error})> startShare() async {
    final service = _shareService;
    if (service == null || _shareBusy) return (url: null, error: 'server_error');
    _shareBusy = true;
    notifyListeners();
    try {
      final r = await service.startShare(StartShareRequest());
      await _refreshActiveTrip();
      return r.success ? (url: r.url, error: null) : (url: null, error: r.error.isEmpty ? 'server_error' : r.error);
    } catch (_) {
      return (url: null, error: 'unreachable');
    } finally {
      _shareBusy = false;
      notifyListeners();
    }
  }

  /// Sync now (BladeWatch-1ux8.17): the car uploads everything pending at once. Null when it
  /// worked (or there was nothing waiting), otherwise a ShareService error code.
  Future<String?> syncShare() async {
    final service = _shareService;
    if (service == null || _shareBusy) return 'server_error';
    _shareBusy = true;
    notifyListeners();
    try {
      final r = await service.syncShare(SyncShareRequest());
      await _refreshActiveTrip();
      return r.success ? null : (r.error.isEmpty ? 'server_error' : r.error);
    } catch (_) {
      return 'unreachable';
    } finally {
      _shareBusy = false;
      notifyListeners();
    }
  }

  /// Stop sharing: the link stops working.
  Future<void> stopShare() async {
    final service = _shareService;
    if (service == null || _shareBusy) return;
    _shareBusy = true;
    notifyListeners();
    try {
      await service.stopShare(StopShareRequest());
      await _refreshActiveTrip();
    } catch (_) {
      // Nothing to show: the card keeps the state it last read.
    } finally {
      _shareBusy = false;
      notifyListeners();
    }
  }

  /// The Start Trip / Stop Trip button. Starts a manual trip, or stops the open one; the week's
  /// trips are reloaded after a stop so the new trip shows up. On failure the previous state is
  /// kept and [tripError] is set.
  Future<void> toggleManualTrip() async {
    if (_tripBusy) return;
    _tripBusy = true;
    _tripError = false;
    notifyListeners();
    try {
      if (_activeTrip.manual) {
        await _tripsService.stopManualTrip(StopManualTripRequest());
        await _refreshActiveTrip();
        await _refreshTripStats();
      } else {
        _activeTrip = (await _tripsService.startManualTrip(StartManualTripRequest())).status;
      }
    } catch (_) {
      _tripError = true;
    } finally {
      _tripBusy = false;
      notifyListeners();
    }
  }

  static DriveInfo _driveOf(GetStatusResponse status) {
    String label(String v) => v.isEmpty ? DriveInfo.unknown : v;
    final d = status.driveStatus;
    return DriveInfo(
      gear: label(d.gear),
      driveMode: label(d.driveMode),
      autoHold: label(d.autoHold),
      energyMode: label(d.energyMode),
    );
  }

  Future<void> _refreshTripStats() async {
    try {
      // Every trip of the week, not the first page: the costs are a sum (BladeWatch-39d2).
      final trips = await listTripsInPeriod(_tripsService.listTrips, 7);
      var distanceKm = 0.0;
      var durationSeconds = 0;
      for (final trip in trips) {
        distanceKm += trip.distanceKm;
        durationSeconds += trip.durationSeconds;
      }
      _tripStats = TripStatsState(
        loading: false,
        available: true,
        tripCount: trips.length,
        totalDistanceKm: distanceKm,
        totalDurationSeconds: durationSeconds,
        costs: TripCosts.of(trips),
      );
    } catch (_) {
      // A failed load (the daemon restarting, say) is not an empty week: keep the last figures,
      // or keep loading until the screen's 15 s tick retries (BladeWatch-xr14.9).
      if (!_tripStats.available) _tripStats = const TripStatsState.loading();
    }
  }

  // GetStatus feeds the recordings tile's isRecording flag, the drive chips and THIS WEEK's charge
  // and fuel, so it's fetched once and shared.
  Future<void> _refreshRecordingsAndDaemonState() async {
    bool isRecording = false;
    try {
      final status = await _systemService.getStatus(GetStatusRequest());
      isRecording = status.isRecordingNow;
      _drive = _driveOf(status);
      _energy = EnergyState.of(status, packKwh: _packKwh, tankL: _tankL);
    } catch (_) {
      // Leave isRecording at its default; the count fetch below is independent.
    }

    try {
      final today = _todayDateString();
      final response = await _recordingsService.listRecordings(ListRecordingsRequest(date: today, pageSize: 1));
      _recordingsMetric = RecordingsMetricState(loading: false, todayCount: response.total, isRecording: isRecording);
    } catch (_) {
      _recordingsMetric = RecordingsMetricState(loading: false, todayCount: 0, isRecording: isRecording);
    }
  }

  // Pack and tank size, which change only when the owner edits a setting: read on the 15 s refresh,
  // not the 2 s drive poll. A failed read keeps the last size; 0 means unknown.
  double _packKwh = 0;
  double _tankL = 0;

  Future<void> _refreshCapacities() async {
    try {
      final r = await _systemService.getSohNominal(GetSohNominalRequest());
      _packKwh = r.hasNominalKwh() ? r.nominalKwh : 0;
    } catch (_) {}
    try {
      _tankL = (await _tripsService.getConfig(GetConfigRequest())).config.fuelTankCapacityL;
    } catch (_) {}
  }

  Future<void> _refreshDaemonsSummary() async {
    try {
      final statuses = await _daemonChannel.processStatus();
      final running = statuses.values.where((v) => v).length;
      _daemonsSummary = DaemonsSummaryState(loading: false, running: running, total: statuses.length);
    } catch (_) {
      _daemonsSummary = const DaemonsSummaryState(loading: false, running: 0, total: 0);
    }
  }

  Future<void> _refreshVehicleTile() async {
    String? modelId;
    // BladeWatch-p7vi: the tile reflects the selected model, not a capacity.
    try {
      final resp = await _systemService.getSelectedModel(GetSelectedModelRequest());
      if (resp.modelId.isNotEmpty) modelId = resp.modelId;
    } catch (_) {}
    _vehicleTile = VehicleTileState(loading: false, modelId: modelId);
  }

  Future<void> _refreshPear() async {
    try {
      _pear = await _daemonChannel.pearStatus();
    } catch (_) {
      _pear = PearStatus.unknown;
    }
  }

  /// `YYYY-MM-DD` — the format the daemon's date filter requires.
  ///
  /// `RecordingsApiHandler.dateRangeMs`
  /// (app/src/main/java/com/loabletech/bladewatch/server/RecordingsApiHandler.java:733)
  /// splits this on '-' and demands exactly 3 parts. A value in any other
  /// shape is not an error: it returns the EMPTY range {0, 0}, so the response
  /// is a perfectly well-formed `total: 0`. Sending `YYYYMMDD` therefore made
  /// the Dashboard report "Today's recordings 0" on a day with 37 of them.
  String _todayDateString() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
