import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';
import 'package:bladewatch_rpc/testing/fake_rpc_client.dart';
import 'package:bladewatch_ui/app_delegates.dart';
import 'package:bladewatch_ui/gen/l10n/app_localizations.dart';
import 'package:bladewatch_ui/screens/settings/settings_share_controller.dart';
import 'package:bladewatch_ui/screens/settings/settings_share_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// BladeWatch-1ux8.8: Settings > Trip Sharing.
void main() {
  late FakeRpcClient rpc;

  Map<String, dynamic> st({bool paired = false}) =>
      {'paired': paired, 'serverUrl': paired ? 'https://share.example.com' : ''};

  setUp(() => rpc = FakeRpcClient());

  Future<SettingsShareController> pump(WidgetTester tester) async {
    final c = SettingsShareController(service: ShareServiceClient(rpc));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SettingsShareScreen(controller: c)),
    ));
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('pairing sends the address and the code, then shows the pairing', (tester) async {
    rpc.stubJson('ShareService', 'GetShareStatus', {'status': st()});
    rpc.stubJson('ShareService', 'PairShareServer', {'success': true, 'status': st(paired: true)});
    await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('share.url')), ' https://share.example.com ');
    await tester.enterText(find.byKey(const ValueKey('share.code')), 'ABCD-2345');
    await tester.tap(find.byKey(const ValueKey('share.pair')));
    await tester.pumpAndSettle();
    final req = rpc.calls.lastWhere((c) => c.method == 'PairShareServer').request as PairShareServerRequest;
    expect(req.serverUrl, 'https://share.example.com');
    expect(req.code, 'ABCD-2345');
    expect(find.byKey(const ValueKey('share.paired')), findsOneWidget);
  });

  testWidgets('a refused code is explained', (tester) async {
    rpc.stubJson('ShareService', 'GetShareStatus', {'status': st()});
    rpc.stubJson('ShareService', 'PairShareServer', {'success': false, 'error': 'invalid_code', 'status': st()});
    await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('share.url')), 'https://share.example.com');
    await tester.enterText(find.byKey(const ValueKey('share.code')), 'ZZZZ-ZZZZ');
    await tester.tap(find.byKey(const ValueKey('share.pair')));
    await tester.pumpAndSettle();
    expect(find.textContaining('admin page'), findsOneWidget);
  });

  testWidgets('unpair asks first, then unpairs', (tester) async {
    rpc.stubJson('ShareService', 'GetShareStatus', {'status': st(paired: true)});
    rpc.stubJson('ShareService', 'UnpairShareServer', {'status': st()});
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('share.unpair')));
    await tester.pumpAndSettle();
    expect(rpc.calls.where((c) => c.method == 'UnpairShareServer'), isEmpty);
    await tester.tap(find.byKey(const ValueKey('share.unpair.confirm')));
    await tester.pumpAndSettle();
    expect(rpc.calls.where((c) => c.method == 'UnpairShareServer'), hasLength(1));
    expect(find.byKey(const ValueKey('share.url')), findsOneWidget);
  });

  test('an unreachable daemon is reported, not thrown', () async {
    final c = SettingsShareController(service: ShareServiceClient(rpc)); // nothing stubbed: calls fail
    await c.load();
    expect(c.error, 'unreachable');
    expect(await c.pair('https://x.example.com', 'ABCD-2345'), isFalse);
    expect(c.error, 'unreachable');
  });
}
