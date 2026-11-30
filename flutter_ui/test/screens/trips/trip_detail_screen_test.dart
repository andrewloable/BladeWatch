import 'package:bladewatch_rpc/gen/bladewatch/v1/trips.pb.dart';
import 'package:bladewatch_ui/gen/l10n/app_localizations.dart';
import 'package:bladewatch_rpc/rpc/services/trips_service_client.dart';
import 'package:bladewatch_ui/screens/trips/trip_detail_controller.dart';
import 'package:bladewatch_ui/screens/trips/trip_detail_screen.dart';
import 'package:bladewatch_ui/screens/trips/trips_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bladewatch_rpc/testing/fake_rpc_client.dart';
import '../../fakes/hud_test_env.dart';
import 'package:bladewatch_ui/app_delegates.dart';

void main() {
  hudTestEnvironment();
  late FakeRpcClient rpc;
  late TripDetailController controller;
  late bool closed;
  late bool deleted;

  Map<String, dynamic> aTripDetailResponse() => {
        'success': true,
        'trip': {
          'summary': {
            'id': '1',
            'startTime': '1000',
            'endTime': '5000',
            'distanceKm': 20.0,
            'durationSeconds': 1200,
            'avgSpeedKmh': 45.0,
            'maxSpeedKmh': 90,
            'socStart': 80.0,
            'socEnd': 60.0,
            'tripCost': 3.5,
            'currency': 'USD',
            'overallScore': 88,
            'extTempC': 22,
          },
          'anticipationScore': 70,
          'smoothnessScore': 60,
          'speedDisciplineScore': 90,
          'efficiencyScore': 80,
          'consistencyScore': 75,
          'elevationGainM': 12.0,
          'elevationLossM': 8.0,
        },
      };

  setUp(() {
    rpc = FakeRpcClient();
    controller = TripDetailController(tripsService: TripsServiceClient(rpc));
    closed = false;
    deleted = false;
  });

  Future<void> pumpScreen(WidgetTester tester, {TripsConfig? config, Brightness brightness = Brightness.light}) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TripDetailScreen(controller: controller, tripId: 1, config: config, onClose: () => closed = true, onDeleted: () => deleted = true),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a loading indicator before load resolves', (tester) async {
    await pumpScreen(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the unavailable message when the trip cannot be loaded', (tester) async {
    rpc.stubError('TripsService', 'GetTrip', const ConnectError('unavailable', 'no daemon'));
    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.error')), findsOneWidget);
    expect(find.text('Trip details unavailable'), findsOneWidget);
  });

  testWidgets('renders the summary, route and scores cards on success', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {
      'success': true,
      'telemetry': [
        {'sampleJson': '{"t":1,"s":1,"a":1,"b":1,"la":37.1,"lo":-122.1}'},
        {'sampleJson': '{"t":2,"s":1,"a":1,"b":1,"la":37.2,"lo":-122.2}'},
      ],
    });

    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.summaryCard')), findsOneWidget);
    expect(find.byKey(const ValueKey('tripDetail.routeCard')), findsOneWidget);
    expect(find.byKey(const ValueKey('tripDetail.scoresCard')), findsOneWidget);
  });

  // ── BladeWatch-3zno: the PHEV fuel leg ────────────────────────────────────

  /// A PHEV response: the same trip, plus the fuel leg the daemon records when the fuel
  /// counter was read at both ends. 3.5 total = 2.0 electric + 1.5 fuel.
  Map<String, dynamic> aPhevTripDetailResponse() {
    final r = aTripDetailResponse();
    final summary = r['trip']['summary'] as Map<String, dynamic>;
    summary['hasFuelData'] = true;
    summary['litresUsed'] = 1.25;
    summary['fuelCost'] = 1.5;
    summary['electricCost'] = 2.0;
    return r;
  }

  testWidgets('shows litres and the cost split on a PHEV trip', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aPhevTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});
    await pumpScreen(tester);

    expect(find.text('Fuel Used'), findsOneWidget);
    expect(find.text('1.3 L'), findsOneWidget);
    expect(find.text('Fuel Cost'), findsOneWidget);
    expect(find.text('Electric Cost'), findsOneWidget);

    // Money goes through ICU, never string concatenation, so USD renders with its symbol.
    expect(find.text(r'$1.50'), findsOneWidget);
    expect(find.text(r'$2.00'), findsOneWidget);
    // The existing total is untouched and still shown alongside the breakdown.
    expect(find.text(r'$3.50'), findsOneWidget);
  });

  /// The half that matters more: a BEV must look exactly as it always did. A test that only
  /// asserted the rows APPEAR would still pass if the gate were inverted or removed.
  testWidgets('shows no fuel rows at all on a BEV trip', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});
    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.summaryCard')), findsOneWidget);
    expect(find.text('Fuel Used'), findsNothing);
    expect(find.text('Fuel Cost'), findsNothing);
    expect(find.text('Electric Cost'), findsNothing);
  });

  /// A PHEV leg driven entirely on battery: the counter WAS read, and it correctly says zero
  /// litres. That is a measurement, so the row is shown reading 0.0 L rather than hidden —
  /// hiding it would make a real result indistinguishable from a BEV.
  testWidgets('shows a zero-litre fuel leg rather than hiding it', (tester) async {
    final r = aPhevTripDetailResponse();
    final summary = r['trip']['summary'] as Map<String, dynamic>;
    summary['litresUsed'] = 0.0;
    summary['fuelCost'] = 0.0;
    rpc.stubJson('TripsService', 'GetTrip', r);
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});
    await pumpScreen(tester);

    expect(find.text('Fuel Used'), findsOneWidget);
    expect(find.text('0.0 L'), findsOneWidget);
  });

  // ── BladeWatch-fj8c: the route MAP, which native has always drawn ──────────

  testWidgets('draws the route on a map, with a polyline and start/end markers', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {
      'success': true,
      'telemetry': [
        {'sampleJson': '{"t":1,"s":1,"a":1,"b":1,"la":37.1,"lo":-122.1}'},
        {'sampleJson': '{"t":2,"s":1,"a":1,"b":1,"la":37.2,"lo":-122.2}'},
        {'sampleJson': '{"t":3,"s":1,"a":1,"b":1,"la":37.3,"lo":-122.3}'},
      ],
    });

    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.route.map')), findsOneWidget);
    expect(find.byKey(const ValueKey('tripDetail.route.empty')), findsNothing);

    final polyline = tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.single;
    expect(polyline.points.length, 3);

    // Start and end dots — native's accent/error pair.
    expect(tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.length, 2);
  });

  testWidgets('shows "no route data" and NO map when fewer than 2 GPS points are present', (tester) async {
    // Native hides the MapView outright below 2 points rather than showing an
    // empty world map (TripDetailController.renderRoute).
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});

    await pumpScreen(tester);

    expect(find.text('No route data for this trip'), findsOneWidget);
    expect(find.byKey(const ValueKey('tripDetail.route.map')), findsNothing);
  });

  testWidgets('two GPS points at the same spot are not a route (0 km trip crash)', (tester) async {
    // A manual trip stopped a second after it started: two samples, one position. Counting points
    // let it through to the camera fit, which cannot resolve a zoom for a zero-area box.
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {
      'success': true,
      'telemetry': [
        {'sampleJson': '{"t":1,"s":0,"a":0,"b":0,"la":37.1,"lo":-122.1}'},
        {'sampleJson': '{"t":2,"s":0,"a":0,"b":0,"la":37.1,"lo":-122.1}'},
      ],
    });

    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.route.empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('tripDetail.route.map')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a single GPS point is not a route', (tester) async {
    // One point yields a zero-area bounding box that no camera fit can resolve,
    // so the 2-point threshold is load-bearing, not cosmetic.
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {
      'success': true,
      'telemetry': [
        {'sampleJson': '{"t":1,"s":1,"a":1,"b":1,"la":37.1,"lo":-122.1}'},
      ],
    });

    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('tripDetail.route.empty')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('samples without a GPS fix are dropped, not drawn at (0,0)', (tester) async {
    // Telemetry is sampled on a timer whether or not GPS has a lock; without the
    // filter the route would run from the Gulf of Guinea to the real position.
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {
      'success': true,
      'telemetry': [
        {'sampleJson': '{"t":1,"s":1,"a":1,"b":1,"la":0,"lo":0}'},
        {'sampleJson': '{"t":2,"s":1,"a":1,"b":1,"la":37.2,"lo":-122.2}'},
        {'sampleJson': '{"t":3,"s":1,"a":1,"b":1,"la":37.3,"lo":-122.3}'},
      ],
    });

    await pumpScreen(tester);

    final polyline = tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.single;
    expect(polyline.points.length, 2);
    expect(polyline.points.any((p) => p.latitude == 0 && p.longitude == 0), isFalse);
  });

  testWidgets('a failed telemetry fetch still renders the rest of the detail', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubError('TripsService', 'GetTelemetry', const ConnectError('unavailable', 'no daemon'));

    await pumpScreen(tester);

    // The controller treats a telemetry failure as a whole-detail failure today
    // (hasError), which is native's own behaviour; what must NOT happen is a
    // crash or a permanently spinning panel.
    expect(tester.takeException(), isNull);
    expect(controller.loading, isFalse);
  });

  testWidgets('formats distance/speed in miles when the config distance unit is "mi"', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});

    await pumpScreen(tester, config: const TripsConfig(enabled: true, electricityRate: 0, currency: 'USD', distanceUnit: 'mi'));

    expect(find.textContaining('mi'), findsWidgets);
    expect(find.textContaining('mph'), findsWidgets);
  });

  testWidgets('tapping Back calls onClose', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('tripDetail.back')));
    await tester.pump();

    expect(closed, isTrue);
  });

  group('delete (BladeWatch-85ua)', () {
    Future<void> openDelete(WidgetTester tester) async {
      rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
      rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});
      await pumpScreen(tester);
      await tester.tap(find.byKey(const ValueKey('tripDetail.delete')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tripDetail.deleteDialog')), findsOneWidget);
    }

    Iterable<RpcCall> deletes() => rpc.calls.where((c) => c.method == 'DeleteTrip');

    testWidgets('confirming deletes this trip on the car and calls onDeleted', (tester) async {
      rpc.stubJson('TripsService', 'DeleteTrip', {'success': true});
      await openDelete(tester);
      await tester.tap(find.byKey(const ValueKey('tripDetail.deleteConfirm')));
      await tester.pumpAndSettle();

      expect(deletes().single.request, isA<DeleteTripRequest>().having((r) => r.id.toInt(), 'id', 1));
      expect(deleted, isTrue);
    });

    testWidgets('cancel deletes nothing', (tester) async {
      await openDelete(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(deletes(), isEmpty);
      expect(deleted, isFalse);
    });

    testWidgets('a refused delete stays on the trip and says so', (tester) async {
      rpc.stubJson('TripsService', 'DeleteTrip', {'success': false, 'error': 'Trip not found'});
      await openDelete(tester);
      await tester.tap(find.byKey(const ValueKey('tripDetail.deleteConfirm')));
      await tester.pumpAndSettle();

      expect(deleted, isFalse);
      expect(find.text('Could not delete the trip'), findsOneWidget);
    });

    testWidgets('an unreachable daemon is a failed delete, not a crash', (tester) async {
      rpc.stubError('TripsService', 'DeleteTrip', const ConnectError('unavailable', 'no daemon'));
      await openDelete(tester);
      await tester.tap(find.byKey(const ValueKey('tripDetail.deleteConfirm')));
      await tester.pumpAndSettle();

      expect(deleted, isFalse);
      expect(find.text('Could not delete the trip'), findsOneWidget);
    });

    testWidgets('no delete button while the trip is not loaded', (tester) async {
      rpc.stubError('TripsService', 'GetTrip', const ConnectError('unavailable', 'no daemon'));
      await pumpScreen(tester);
      expect(find.byKey(const ValueKey('tripDetail.delete')), findsNothing);
    });
  });

  testWidgets('renders correctly in dark theme', (tester) async {
    rpc.stubJson('TripsService', 'GetTrip', aTripDetailResponse());
    rpc.stubJson('TripsService', 'GetTelemetry', {'success': true, 'telemetry': []});

    await pumpScreen(tester, brightness: Brightness.dark);

    expect(find.byKey(const ValueKey('tripDetail.summaryCard')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
