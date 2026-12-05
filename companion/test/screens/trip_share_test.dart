import 'package:bladewatch_companion/screens/share/trip_share.dart';
import 'package:bladewatch_companion/tv.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/trips.pb.dart';
import 'package:bladewatch_rpc/testing/fake_rpc_client.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

/// BladeWatch-1ux8.9: sharing the open manual trip from the companion, and pairing the car.
void main() {
  hudTestEnvironment();
  const url = 'https://share.example.com/s/AAAAAAAAAAAAAAAAAAAAAA';
  late List<String> shared;
  final systemSharer = tripSharer; // before setUp replaces it

  setUp(() {
    shared = [];
    tripSharer = (text) async => shared.add(text);
  });

  ActiveTripStatus status({bool sharing = false}) => ActiveTripStatus(
        active: true,
        manual: true,
        startTimeMs: Int64(1000),
        shareActive: sharing,
        shareUrl: sharing ? url : '',
      );

  Future<int> pumpShare(WidgetTester tester, TestSession s, ActiveTripStatus st, {bool tv = false}) async {
    var refreshed = 0;
    Widget w = ManualTripShare(status: st, onChanged: () async => refreshed++);
    if (tv) w = DpadFieldExit(child: w);
    await pumpScreen(tester, s, w);
    return refreshed;
  }

  testWidgets('Share starts the share and hands the link to the share sheet', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'StartShare', {'success': true, 'url': url});
    await pumpShare(tester, s, status());
    await tester.tap(find.byKey(const ValueKey('dash.share')));
    await tester.pumpAndSettle();
    expect(shared, [url]);
    expect(s.rpc.calls.where((c) => c.method == 'StartShare'), hasLength(1));
    await unmount(tester);
  });

  testWidgets('a TV has no share sheet: it shows a QR instead', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'StartShare', {'success': true, 'url': url});
    await pumpShare(tester, s, status(), tv: true);
    await tester.tap(find.byKey(const ValueKey('dash.share')));
    await tester.pumpAndSettle();
    expect(shared, isEmpty);
    expect(find.byKey(const ValueKey('share.qrDialog')), findsOneWidget);
    expect(find.text(url), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a car that is not paired says where to pair it', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'StartShare', {'success': false, 'error': 'not_paired'});
    await pumpShare(tester, s, status());
    await tester.tap(find.byKey(const ValueKey('dash.share')));
    await tester.pumpAndSettle();
    expect(shared, isEmpty);
    expect(find.text(t('share.err_not_paired')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('while sharing: the link again without a new share, copy, and stop', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'StopShare', {'status': {}});
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      return null;
    });
    await pumpShare(tester, s, status(sharing: true));
    expect(find.text(t('share.privacy')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dash.share')));
    await tester.pumpAndSettle();
    expect(shared, [url]);
    expect(s.rpc.calls.where((c) => c.method == 'StartShare'), isEmpty);
    await tester.tap(find.byKey(const ValueKey('dash.share.copy')));
    await tester.pumpAndSettle();
    expect(clip, url);
    await tester.tap(find.byKey(const ValueKey('dash.share.stop')));
    await tester.pumpAndSettle();
    expect(s.rpc.calls.where((c) => c.method == 'StopShare'), hasLength(1));
    await unmount(tester);
  });

  // BladeWatch-1ux8.17: Sync now.
  testWidgets('Sync now makes the car upload at once, re-reads the trip, and says so', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'SyncShare', {'success': true});
    await pumpShare(tester, s, status(sharing: true));
    await tester.tap(find.byKey(const ValueKey('dash.share.sync')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(s.rpc.calls.where((c) => c.method == 'SyncShare'), hasLength(1));
    expect(find.text(t('share.synced')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Sync now says why it failed, and never throws when the car cannot be reached', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'SyncShare', {'success': false, 'error': 'unreachable'});
    await pumpShare(tester, s, status(sharing: true));
    await tester.tap(find.byKey(const ValueKey('dash.share.sync')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    await unmount(tester);

    final down = TestSession();
    down.rpc.stubError('ShareService', 'SyncShare', const ConnectError('unavailable', 'down'));
    await pumpShare(tester, down, status(sharing: true));
    await tester.tap(find.byKey(const ValueKey('dash.share.sync')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('pairing sends the address and code; unpair asks first', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'GetShareStatus', {'status': {'paired': false}});
    s.rpc.stubJson('ShareService', 'PairShareServer',
        {'success': true, 'status': {'paired': true, 'serverUrl': 'https://share.example.com'}});
    s.rpc.stubJson('ShareService', 'UnpairShareServer', {'status': {'paired': false}});
    await pumpScreen(tester, s, const TripSharingForm());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('share.error')), findsNothing, reason: 'the status load must work');
    expect(s.rpc.calls.where((c) => c.method == 'GetShareStatus'), hasLength(1));
    await tester.enterText(find.byKey(const ValueKey('share.url')), 'https://share.example.com');
    await tester.enterText(find.byKey(const ValueKey('share.code')), 'ABCD-2345');
    await tester.tap(find.byKey(const ValueKey('share.pair')));
    await tester.pumpAndSettle();
    final req = s.rpc.calls.lastWhere((c) => c.method == 'PairShareServer').request as PairShareServerRequest;
    expect(req.code, 'ABCD-2345');
    expect(find.byKey(const ValueKey('share.paired')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('share.unpair')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share.unpair.confirm')));
    await tester.pumpAndSettle();
    expect(s.rpc.calls.where((c) => c.method == 'UnpairShareServer'), hasLength(1));
    expect(find.byKey(const ValueKey('share.url')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a refused code is explained', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'GetShareStatus', {'status': {'paired': false}});
    s.rpc.stubJson('ShareService', 'PairShareServer', {'success': false, 'error': 'invalid_code', 'status': {}});
    await pumpScreen(tester, s, const TripSharingForm());
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('share.url')), 'https://share.example.com');
    await tester.enterText(find.byKey(const ValueKey('share.code')), 'ZZZZ-ZZZZ');
    await tester.tap(find.byKey(const ValueKey('share.pair')));
    await tester.pumpAndSettle();
    expect(find.text(t('share.err_invalid_code')), findsOneWidget);
    await unmount(tester);
  });

  test('the default sharer goes to the system share sheet', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/share'), (call) async {
      calls.add(call);
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    await systemSharer(url);
    expect(calls.single.method, 'share');
    expect((calls.single.arguments as Map)['text'], url);
  });

  test('an unknown error code reads as the server refusing', () {
    expect(shareErrorText(testTr, 'something_new'), t('share.err_server'));
  });

  testWidgets('a daemon that cannot be reached is reported everywhere, never thrown', (tester) async {
    final s = TestSession();
    const down = ConnectError('unavailable', 'down');
    for (final m in ['GetShareStatus', 'PairShareServer', 'UnpairShareServer', 'StartShare', 'StopShare']) {
      s.rpc.stubError('ShareService', m, down);
    }
    await pumpScreen(tester, s, const TripSharingForm());
    await tester.pumpAndSettle();
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('share.url')), 'https://share.example.com');
    await tester.enterText(find.byKey(const ValueKey('share.code')), 'ABCD-2345');
    await tester.tap(find.byKey(const ValueKey('share.pair')));
    await tester.pumpAndSettle();
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    await unmount(tester);

    await pumpShare(tester, s, status());
    await tester.tap(find.byKey(const ValueKey('dash.share')));
    await tester.pumpAndSettle();
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    expect(shared, isEmpty);
    await unmount(tester);

    await pumpShare(tester, s, status(sharing: true));
    await tester.tap(find.byKey(const ValueKey('dash.share.stop')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('unpair that cannot reach the car keeps the pairing and says so; cancel does nothing', (tester) async {
    final s = TestSession();
    s.rpc.stubJson('ShareService', 'GetShareStatus', {'status': {'paired': true, 'serverUrl': 'https://share.example.com'}});
    s.rpc.stubError('ShareService', 'UnpairShareServer', const ConnectError('unavailable', 'down'));
    await pumpScreen(tester, s, const TripSharingForm());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share.unpair')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t('common.cancel')));
    await tester.pumpAndSettle();
    expect(s.rpc.calls.where((c) => c.method == 'UnpairShareServer'), isEmpty);
    await tester.tap(find.byKey(const ValueKey('share.unpair')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share.unpair.confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('share.paired')), findsOneWidget);
    expect(find.text(t('share.err_unreachable')), findsOneWidget);
    await unmount(tester);
  });
}
