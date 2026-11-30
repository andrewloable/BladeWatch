import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:package_info_plus/package_info_plus.dart';

import 'adb/adb_client.dart';
import 'gen/l10n/app_localizations.dart';
import 'platform/adb_key_channel.dart';
import 'platform/auth_channel.dart';
import 'platform/config_channel.dart';
import 'platform/daemon_channel.dart';
import 'platform/pairing_channel.dart';
import 'platform/live_view_texture_channel.dart';
import 'platform/location_channel.dart';
import 'platform/method_channel_bridge.dart';
import 'platform/network_channel.dart';
import 'platform/prefs_channel.dart';
import 'platform/public_config_channel.dart';
import 'platform/setup_channel.dart';
import 'package:bladewatch_rpc/rpc/connect_client.dart';
import 'package:bladewatch_rpc/rpc/raw_http_sender.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/recordings_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/safe_locations_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/settings_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/storage_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/stream_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/surveillance_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/system_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/trips_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/vehicle_service_client.dart';
import 'screens/dashboard/dashboard_controller.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/diagnostics/adb_console_controller.dart';
import 'screens/diagnostics/diagnostics_controller.dart';
import 'screens/diagnostics/diagnostics_models.dart';
import 'screens/diagnostics/diagnostics_screen.dart';
import 'screens/diagnostics/performance_controller.dart';
import 'screens/dialogs/language_picker_sheet.dart';
import 'screens/dialogs/setup_guide_controller.dart';
import 'screens/dialogs/setup_guide_dialog.dart';
import 'screens/live_view/live_view_controller.dart';
import 'screens/live_view/live_view_screen.dart';
import 'screens/location/location_controller.dart';
import 'screens/location/location_screen.dart';
import 'screens/recordings/recordings_controller.dart';
import 'screens/recordings/recordings_screen.dart';
import 'screens/settings/settings_appearance_controller.dart';
import 'screens/settings/settings_appearance_models.dart';
import 'screens/settings/settings_about_controller.dart';
import 'screens/settings/settings_about_screen.dart';
import 'screens/settings/settings_daemons_controller.dart';
import 'screens/settings/settings_lock_controller.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/startup/startup_controller.dart';
import 'screens/startup/startup_health_check.dart';
import 'screens/startup/startup_screen.dart';
import 'screens/surveillance/surveillance_controller.dart';
import 'screens/surveillance/surveillance_screen.dart';
import 'screens/trips/trip_detail_controller.dart';
import 'screens/trips/trips_controller.dart';
import 'screens/trips/trips_screen.dart';
import 'screens/vehicle/vehicle_controller.dart';
import 'screens/vehicle/vehicle_screen.dart';
import 'shell/app_shell.dart';
import 'shell/locale_controller.dart';
import 'shell/route_stubs.dart';
import 'shell/shell_controller.dart';
import 'shell/trip_reminder_controller.dart';
import 'shell/trip_reminder_host.dart';
import 'package:bladewatch_theme/blade_intro.dart';
import 'theme/hud_theme.dart';
import 'app_delegates.dart';

void main() {
  runApp(const BladeWatchApp());
}

/// App root: the HUD light/dark theme (`BwHud.themeData`) + the navigation shell
/// (`AppShell`), behind the Startup screen — ground truth:
/// `nav_graph.xml`'s `app:startDestination="@id/startupFragment"` with
/// `app:popUpToInclusive="true"` on its only action (once past it, there is
/// no going back). `_startupComplete` is that same one-way gate: it starts
/// false, showing `StartupScreen`, and flips true exactly once when
/// `StartupController` says it's time — nothing ever flips it back. Screen
/// content behind each rail destination is a stub until Epic 2
/// (`BladeWatch-yz1e`) fills it in.
///
/// [shellController]/[startupController] default to the real, device-backed
/// implementations; tests inject fakes so the full app — including the
/// Startup-to-shell transition — is drivable without a real platform channel
/// or daemon.
/// [AppThemeMode] as Flutter's own [ThemeMode], for `MaterialApp.themeMode`.
///
/// Lives here rather than beside [AppThemeMode] because
/// `settings_appearance_models.dart` is deliberately Flutter-free.
///
/// BladeWatch-imh6.7: MaterialApp used to set `theme` and `darkTheme` but no
/// `themeMode`, which defaults to [ThemeMode.system] — so the app always
/// followed the head unit's own theme and the user's explicit Light/Dark
/// choice was written to prefs and then ignored.
ThemeMode materialThemeMode(AppThemeMode mode) => switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };

class BladeWatchApp extends StatefulWidget {
  final ShellController? shellController;
  final StartupController? startupController;
  final DashboardController? dashboardController;
  final SettingsAboutController? settingsAboutController;
  final TripsController? tripsController;
  final SetupGuideController? setupGuideController;

  /// Owned HERE rather than by the Settings screen because `MaterialApp`
  /// needs it: the theme the user picked has to reach `themeMode`, and a
  /// controller created inside a settings pane cannot do that
  /// (BladeWatch-imh6.7 — the choice was persisted and then ignored).
  final SettingsAppearanceController? appearanceController;

  /// The Settings PIN lock (BladeWatch-hr6r) -- root-owned like the other controllers above,
  /// for the same reason: `ShellController`'s route guard and the Dashboard's pairing gate need
  /// it, not only the Settings > Security pane.
  final SettingsLockController? settingsLockController;

  /// Watches for the "trip still recording" reminder (BladeWatch-gklt.6). Root-owned because its
  /// dialog must cover whichever screen is up, not only the Dashboard.
  final TripReminderController? tripReminderController;

  const BladeWatchApp({
    super.key,
    this.shellController,
    this.startupController,
    this.dashboardController,
    this.settingsAboutController,
    this.tripsController,
    this.setupGuideController,
    this.appearanceController,
    this.settingsLockController,
    this.tripReminderController,
  });

  @override
  State<BladeWatchApp> createState() => _BladeWatchAppState();
}

class _BladeWatchAppState extends State<BladeWatchApp> {
  late final ShellController _shellController =
      widget.shellController ??
      ShellController(
        guardedRoutes: _lockGuardedRoutes,
        onLeaveGuardedRoute: () => _settingsLockController.relock(),
      );
  late final StartupController _startupController =
      widget.startupController ??
      StartupController(daemonChannel: DaemonChannel(MethodChannelBridge()), healthCheck: checkDaemonHealth);
  late final LocaleController _localeController = LocaleController(store: const FileLocaleStore());
  late final SettingsAppearanceController _appearanceController = widget.appearanceController ??
      SettingsAppearanceController(prefs: _prefsChannel, shellController: _shellController);

  @override
  void initState() {
    super.initState();
    _localeController.load();
    _appearanceController.load();
    _settingsLockController.refresh();
    _lifecycleListener; // force creation -- a `late final` field nothing else reads never registers
  }

  // Shared by every RPC-owning controller below (Dashboard, its vehicle
  // dialog, and Settings' sub-screens) — one JWT cache, one HTTP sender.
  late final AuthChannel _authChannel = AuthChannel(MethodChannelBridge());
  late final ConnectClient _rpcTransport = ConnectClient(jwtSource: _authChannel);
  late final SystemServiceClient _systemService = SystemServiceClient(_rpcTransport);
  late final RecordingsServiceClient _recordingsService = RecordingsServiceClient(_rpcTransport);
  late final SettingsServiceClient _settingsService = SettingsServiceClient(_rpcTransport);
  late final StorageServiceClient _storageService = StorageServiceClient(_rpcTransport);
  late final SurveillanceServiceClient _surveillanceService = SurveillanceServiceClient(_rpcTransport);
  late final SafeLocationsServiceClient _safeLocationsService = SafeLocationsServiceClient(_rpcTransport);
  late final VehicleServiceClient _vehicleService = VehicleServiceClient(_rpcTransport);
  late final StreamServiceClient _streamService = StreamServiceClient(_rpcTransport);
  late final TripsServiceClient _tripsService = TripsServiceClient(_rpcTransport);
  // BladeWatch-yz1e.5: SyncTrips can take ~120s — a separate ConnectClient
  // with a long read timeout, mirroring ConnectClientProvider.longTripsService().
  late final ConnectClient _longRpcTransport = ConnectClient(
    jwtSource: _authChannel,
    send: createIoHttpSender(readTimeout: const Duration(seconds: 120)),
  );
  late final TripsServiceClient _longTripsService = TripsServiceClient(_longRpcTransport);
  // BladeWatch-yz1e.8: SyncCatalog (surveillance) shares the same long-read
  // transport, mirroring ConnectClientProvider.longSurveillanceService().
  late final SurveillanceServiceClient _longSurveillanceService = SurveillanceServiceClient(_longRpcTransport);
  late final DaemonChannel _daemonChannel = DaemonChannel(MethodChannelBridge());
  late final PairingChannel _pairingChannel = PairingChannel(MethodChannelBridge());
  late final ConfigChannel _configChannel = ConfigChannel(MethodChannelBridge());
  late final PublicConfigChannel _publicConfigChannel = PublicConfigChannel(MethodChannelBridge());
  late final PrefsChannel _prefsChannel = PrefsChannel(MethodChannelBridge());
  late final AdbKeyChannel _adbKeyChannel = AdbKeyChannel(MethodChannelBridge());
  late final NetworkChannel _networkChannel = NetworkChannel(MethodChannelBridge());
  late final LocationChannel _locationChannel = LocationChannel(MethodChannelBridge());
  // A separate MethodChannel/TaskQueue from the shared "privileged" one above
  // — see LiveViewTextureChannel's doc comment for why a MediaCodec call
  // cannot share the same channel as everything else.
  late final LiveViewTextureChannel _liveViewTextureChannel = LiveViewTextureChannel(
    MethodChannelBridge(const MethodChannel('net.bladewatch.incarapp/live_view_texture')),
  );

  late final DashboardController _dashboardController =
      widget.dashboardController ??
      DashboardController(
        tripsService: TripsServiceClient(_rpcTransport),
        recordingsService: _recordingsService,
        systemService: _systemService,
        daemonChannel: _daemonChannel,
        shareService: ShareServiceClient(_rpcTransport),
      );

  late final TripReminderController _tripReminderController =
      widget.tripReminderController ?? TripReminderController(tripsService: _tripsService);

  late final SettingsAboutController _settingsAboutController =
      widget.settingsAboutController ?? SettingsAboutController(versionSource: _appVersionInfo);

  // BladeWatch-hr6r: the Settings PIN lock. Root-owned like the others above it on this
  // page — ShellController's route guard and the Dashboard's pairing gate need it, not only
  // the Settings > Security pane.
  late final SettingsLockController _settingsLockController =
      widget.settingsLockController ?? SettingsLockController(settingsService: _settingsService, prefs: _prefsChannel);

  /// The routes the Settings PIN lock protects: the Settings hub (whose sub-rail includes
  /// Surveillance) and the standalone Surveillance rail destination.
  static const _lockGuardedRoutes = {BwRoutes.settings, BwRoutes.surveillance};

  static Future<AppVersionInfo> _appVersionInfo() async {
    final info = await PackageInfo.fromPlatform();
    return AppVersionInfo(version: info.version, buildNumber: info.buildNumber, packageName: info.packageName);
  }

  late final SetupChannel _setupChannel = SetupChannel(MethodChannelBridge());
  late final SetupGuideController _setupGuideController =
      widget.setupGuideController ??
      SetupGuideController(prefs: _prefsChannel, setup: _setupChannel, versionSource: _appVersionInfo);
  bool _setupGuideChecked = false;

  Future<void> _maybeShowSetupGuideOnLaunch(BuildContext context) async {
    final shouldShow = await _setupGuideController.checkIfNeeded();
    if (!shouldShow || !context.mounted) return;
    await showSetupGuideDialog(
      context,
      _setupGuideController,
      _localeController,
      updatedToVersion: _setupGuideController.updatedToVersion,
    );
  }

  late final DiagnosticsController _diagnosticsController = DiagnosticsController(
    daemonChannel: _daemonChannel,
    storageService: _storageService,
    systemService: _systemService,
    networkChannel: _networkChannel,
    surveillanceService: _surveillanceService,
    adbConnectionFactory: () => AdbClient(keys: _adbKeyChannel),
    // Remote access is the Pear peer (BladeWatch-rdtj.12); without the real source the Network
    // card would report it offline unconditionally (the BladeWatch-i2wv lesson).
    pearStatusSource: _daemonChannel.pearStatus,
    // BladeWatch-i2wv: the real probed-camera read. `camera` was added to the
    // daemon's READABLE config allowlist only — it stays unwritable over IPC,
    // because this tile needs to read it and nothing more.
    cameraConfigSource: _cameraProbeSource.read,
    // BladeWatch-1ovy: the charge percentage, from the same RPC the Vehicle
    // screen reads, so the two cannot disagree.
    batterySocSource: _batterySocSource.read,
  );

  late final BatterySocSource _batterySocSource = BatterySocSource(_vehicleService);

  late final CameraProbeSource _cameraProbeSource = CameraProbeSource(_publicConfigChannel);

  late final TripsController _tripsController =
      widget.tripsController ?? TripsController(tripsService: _tripsService, longTripsService: _longTripsService);

  late final LocationController _locationController = LocationController(
    channel: _locationChannel,
    prefs: _prefsChannel,
    networkChannel: _networkChannel,
  );

  late final RecordingsController _recordingsController = RecordingsController(recordingsService: _recordingsService);

  // Standalone AppShell slot (BwRoutes.surveillance) — separate instance from
  // the Settings sub-rail's Surveillance row, matching native's two
  // independently-constructed SurveillanceSettingsController Fragments.
  late final SurveillanceSettingsController _surveillanceController = SurveillanceSettingsController(
    surveillanceService: _surveillanceService,
    longSurveillanceService: _longSurveillanceService,
    safeLocationsService: _safeLocationsService,
    storageService: _storageService,
    recordingsService: _recordingsService,
  );

  late final VehicleController _vehicleController = VehicleController(
    vehicleService: _vehicleService,
    systemService: _systemService,
  );

  late final LiveViewController _liveViewController = LiveViewController(
    streamService: _streamService,
    systemService: _systemService,
    recordingsService: _recordingsService,
    jwtSource: _authChannel,
    textureChannel: _liveViewTextureChannel,
  );

  bool _startupComplete = false;

  /// BladeWatch-sjz4: the animated launch intro is showing. It is an overlay: the startup
  /// checks run underneath it, so it never delays the app.
  bool _introDone = false;

  // BladeWatch-hr6r: the head unit's screen sleeps with the app process alive, so Settings must
  // not come back unlocked for the next person in the car just because the screen woke up again.
  // onPause covers the normal "went to the background" transition; onHide is the newer,
  // more fine-grained signal some platforms emit first.
  late final AppLifecycleListener _lifecycleListener = AppLifecycleListener(
    onPause: _onAppBackgrounded,
    onHide: _onAppBackgrounded,
  );

  void _onAppBackgrounded() {
    _settingsLockController.relock();
    if (_settingsLockController.enabled && _lockGuardedRoutes.contains(_shellController.selectedRoute)) {
      _shellController.selectRoute(BwRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _shellController.dispose();
    _startupController.dispose();
    _dashboardController.dispose();
    _tripReminderController.dispose();
    _settingsAboutController.dispose();
    _diagnosticsController.dispose();
    _tripsController.dispose();
    _locationController.dispose();
    _recordingsController.dispose();
    _surveillanceController.dispose();
    _vehicleController.dispose();
    _liveViewController.dispose();
    _localeController.dispose();
    // Same ownership rule as _shellController and _startupController above,
    // which are also `widget.X ?? new` and are disposed here. This one was
    // missed: it is a ChangeNotifier held by the Listenable.merge that drives
    // MaterialApp's themeMode, so leaking it leaks a listener on every rebuild
    // of the app root.
    _appearanceController.dispose();
    _settingsLockController.dispose();
    _setupGuideController.dispose();
    super.dispose();
  }

  void _showLanguagePicker(BuildContext context) => showLanguagePickerSheet(context, _localeController);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // The appearance controller is in here too: without it a theme change
      // would be persisted but never rebuild MaterialApp.
      listenable: Listenable.merge([_localeController, _appearanceController]),
      builder: (context, _) => MaterialApp(
        title: 'BladeWatch',
        theme: BwHud.themeData(Brightness.light),
        darkTheme: BwHud.themeData(Brightness.dark),
        themeMode: materialThemeMode(_appearanceController.themeMode),
        locale: _localeController.locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // The animated intro over everything, dialogs included, until it finishes. Its first frame
        // matches the native launch drawable (the 48 dp icon on black), so the handoff is invisible.
        builder: (context, child) => Stack(
          children: [
            child!,
            if (!_introDone)
              BladeIntro(
                logo: const AssetImage('assets/brand/app_icon.png'),
                logoSize: 48,
                onDone: () => setState(() => _introDone = true),
              ),
          ],
        ),
        // A Builder here, not the outer build()'s own `context`, is required:
        // that outer context sits above this very MaterialApp (it's the
        // context this widget was given by ITS OWN parent), so it has no
        // Localizations/Navigator ancestor — showModalBottomSheet from
        // onLanguageTap/onOpenLanguagePicker needs a context from BELOW
        // MaterialApp, which only a descendant Builder can provide.
        home: Builder(
          builder: (context) {
            if (_startupComplete && !_setupGuideChecked) {
              _setupGuideChecked = true;
              WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowSetupGuideOnLaunch(context));
            }
            // BladeWatch-hr6r: reassigned every build, not captured once at construction -- see
            // ShellController.routeGuard's doc comment for why a context captured here, instead
            // of fresh on each build, would go stale.
            _shellController.routeGuard = (_) => _settingsLockController.admit(context);
            return _startupComplete
                ? TripReminderHost(
                    controller: _tripReminderController,
                    child: AppShell(
                    controller: _shellController,
                    onLanguageTap: () => _showLanguagePicker(context),
                    dashboardScreen: DashboardScreen(
                      controller: _dashboardController,
                      systemService: _systemService,
                      onNavigate: _shellController.selectRoute,
                    ),
                    settingsScreen: SettingsScreen(
                      deps: SettingsHubDependencies(
                        localeController: _localeController,
                        prefs: _prefsChannel,
                        appearanceController: _appearanceController,
                        shellController: _shellController,
                        systemService: _systemService,
                        recordingsService: _recordingsService,
                        settingsService: _settingsService,
                        storageService: _storageService,
                        surveillanceService: _surveillanceService,
                        longSurveillanceService: _longSurveillanceService,
                        safeLocationsService: _safeLocationsService,
                        daemonChannel: _daemonChannel,
                        configChannel: _configChannel,
                        publicConfigChannel: _publicConfigChannel,
                        setDaemonEnabled: SettingsDaemonsController.enabledSetterFor(_daemonChannel),
                        onOpenLanguagePicker: () => _showLanguagePicker(context),
                        tripsController: _tripsController,
                        jwtSource: _authChannel,
                        settingsLockController: _settingsLockController,
                        pairingChannel: _pairingChannel,
                        shareService: ShareServiceClient(_rpcTransport),
                      ),
                    ),
                    settingsAboutScreen: SettingsAboutScreen(
                      controller: _settingsAboutController,
                      onShowSetupGuide: () => showSetupGuideDialog(context, _setupGuideController, _localeController),
                    ),
                    diagnosticsScreen: DiagnosticsScreen(
                      controller: _diagnosticsController,
                      adbConsoleControllerFactory: () =>
                          AdbConsoleController(connection: AdbClient(keys: _adbKeyChannel)),
                      performanceControllerFactory: () => PerformanceController(systemService: _systemService),
                      onOpenSettings: () => _shellController.selectRoute(BwRoutes.settings),
                    ),
                    tripsScreen: TripsScreen(
                      controller: _tripsController,
                      detailControllerFactory: () => TripDetailController(tripsService: _tripsService),
                    ),
                    locationScreen: LocationScreen(controller: _locationController),
                    recordingsScreen: RecordingsScreen(
                      controller: _recordingsController,
                      recordingsService: _recordingsService,
                      jwtSource: _authChannel,
                      onOpenSettings: () => _shellController.selectRoute(BwRoutes.settings),
                    ),
                    surveillanceScreen: SurveillanceSettingsScreen(controller: _surveillanceController, showTitleBar: true),
                    vehicleScreen: VehicleScreen(controller: _vehicleController),
                    liveViewScreen: LiveViewScreen(
                      controller: _liveViewController,
                      locationController: _locationController,
                      onOpenLocation: () => _shellController.selectRoute(BwRoutes.location),
                    ),
                  ),
                  )
                : StartupScreen(
                    controller: _startupController,
                    onReadyToNavigate: () => setState(() => _startupComplete = true),
                  );
          },
        ),
      ),
    );
  }
}
