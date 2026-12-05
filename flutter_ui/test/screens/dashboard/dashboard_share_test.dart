import 'package:bladewatch_rpc/rpc/services/recordings_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/system_service_client.dart';
import 'package:bladewatch_rpc/rpc/services/trips_service_client.dart';
import 'package:bladewatch_rpc/testing/fake_rpc_client.dart';
import 'package:bladewatch_ui/app_delegates.dart';
import 'package:bladewatch_ui/gen/l10n/app_localizations.dart';
import 'package:bladewatch_ui/platform/daemon_channel.dart';
import 'package:bladewatch_ui/screens/dashboard/dashboard_controller.dart';
import 'package:bladewatch_ui/screens/dashboard/dashboard_screen.dart';
import 'package:bladewatch_ui/theme/bladewatch_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../fakes/fake_platform_channel.dart';

/// BladeWatch-1ux8.8: Share location on the dashboard's manual trip card.
void main() {
  late FakeRpcClient rpc;
  late FakePlatformChannel channel;
  const url = 'https://share.example.com/s/AAAAAAAAAAAAAAAAAAAAAA';

  DashboardController build({bool withShare = true}) => DashboardController(
        tripsService: TripsServiceClient(rpc),
        recordingsService: RecordingsServiceClient(rpc),
        systemService: SystemServiceClient(rpc),
        daemonChannel: DaemonChannel(channel),
        shareService: withShare ? ShareServiceClient(rpc) : null,
      );

  Map<String, dynamic> status({bool manual = true, bool sharing = false}) => {
        'status': {
          'active': manual,
          'manual': manual,
          'startTimeMs': '1000',
          'distanceKm': 2.0,
          'shareActive': sharing,
          'shareUrl': sharing ? url : '',
        },
      };

  setUp(() {
    rpc = FakeRpcClient();
    channel = FakePlatformChannel();
    rpc.stubJson('TripsService', 'ListTrips', {'success': true, 'trips': []});
    rpc.stubJson('RecordingsService', 'ListRecordings', {'recordings': [], 'total': 0});
    rpc.stubJson('SystemService', 'GetStatus', {'deviceId': 'byd-test'});
    rpc.stubJson('SystemService', 'GetSelectedModel', {'modelId': 'seal'});
    channel.stub('daemon', 'processStatus', {'status': 'ok', 'daemons': <String, bool>{}});
  });

  Future<void> pump(WidgetTester tester, DashboardController c) async {
    tester.view.physicalSize = const Size(1400, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(MaterialApp(
      theme: BladeWatchTheme.light(),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DashboardScreen(controller: c, systemService: SystemServiceClient(rpc), onNavigate: (_) {}),
    ));
    await tester.pumpAndSettle();
  }

  final share = find.byKey(const ValueKey('dashboard.manualTrip.share'));

  testWidgets('no manual trip, no Share button; nor without the share client', (tester) async {
    rpc.stubJson('TripsService', 'GetActiveTrip', status(manual: false));
    await pump(tester, build());
    expect(share, findsNothing);

    rpc.stubJson('TripsService', 'GetActiveTrip', status());
    await pump(tester, build(withShare: false));
    expect(share, findsNothing);
  });

  testWidgets('Share starts the share and shows the QR and the link', (tester) async {
    rpc.stubJson('TripsService', 'GetActiveTrip', status());
    rpc.stubJson('ShareService', 'StartShare', {'success': true, 'url': url});
    await pump(tester, build());
    expect(share, findsOneWidget);

    rpc.stubJson('TripsService', 'GetActiveTrip', status(sharing: true));
    await tester.tap(share);
    await tester.pumpAndSettle();

    expect(rpc.calls.where((c) => c.method == 'StartShare'), hasLength(1));
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(url), findsOneWidget);
  });

  testWidgets('a car that is not paired says where to pair it', (tester) async {
    rpc.stubJson('TripsService', 'GetActiveTrip', status());
    rpc.stubJson('ShareService', 'StartShare', {'success': false, 'error': 'not_paired'});
    await pump(tester, build());
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dashboard.share.dialog')), findsNothing);
    expect(find.textContaining('Settings > Trip Sharing'), findsOneWidget);
  });

  testWidgets('while sharing the button reopens the link without a new share, and Stop sharing stops it', (tester) async {
    rpc.stubJson('TripsService', 'GetActiveTrip', status(sharing: true));
    rpc.stubJson('ShareService', 'StopShare', {'status': {}});
    await pump(tester, build());
    expect(find.textContaining('show link'), findsOneWidget);

    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(rpc.calls.where((c) => c.method == 'StartShare'), isEmpty);

    rpc.stubJson('TripsService', 'GetActiveTrip', status());
    await tester.tap(find.byKey(const ValueKey('dashboard.share.stop')));
    await tester.pumpAndSettle();
    expect(rpc.calls.where((c) => c.method == 'StopShare'), hasLength(1));
    expect(find.byKey(const ValueKey('dashboard.share.dialog')), findsNothing);
  });

  // BladeWatch-1ux8.17: Sync now, in the running share's dialog.
  Future<void> openRunningShare(WidgetTester tester) async {
    rpc.stubJson('TripsService', 'GetActiveTrip', status(sharing: true));
    await pump(tester, build());
    await tester.tap(share);
    await tester.pumpAndSettle();
  }

  Future<void> tapSync(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('dashboard.share.sync')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Sync now makes the car upload at once and says so', (tester) async {
    rpc.stubJson('ShareService', 'SyncShare', {'success': true});
    await openRunningShare(tester);
    await tapSync(tester);
    expect(rpc.calls.where((c) => c.method == 'SyncShare'), hasLength(1));
    expect(find.text('Location data sent'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard.share.dialog')), findsOneWidget, reason: 'the dialog stays open');
  });

  testWidgets('Sync now says why it failed: the car\'s code, or "refused" when it gives none', (tester) async {
    rpc.stubJson('ShareService', 'SyncShare', {'success': false, 'error': 'unreachable'});
    await openRunningShare(tester);
    await tapSync(tester);
    expect(find.text('The server could not be reached.'), findsOneWidget);
  });

  testWidgets('Sync now: a failure without a code reads as the server refusing', (tester) async {
    rpc.stubJson('ShareService', 'SyncShare', {'success': false});
    await openRunningShare(tester);
    await tapSync(tester);
    expect(find.text('The server refused the request.'), findsOneWidget);
  });

  testWidgets('Sync now: the car itself being unreachable reads as unreachable', (tester) async {
    rpc.stubError('ShareService', 'SyncShare', const ConnectError('unavailable', 'down'));
    await openRunningShare(tester);
    await tapSync(tester);
    expect(find.text('The server could not be reached.'), findsOneWidget);
  });

  testWidgets('Sync now without the share client reports an error instead of crashing', (tester) async {
    final c = build(withShare: false);
    expect(await c.syncShare(), 'server_error');
  });
}
