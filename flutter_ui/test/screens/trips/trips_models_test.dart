import 'package:bladewatch_ui/screens/trips/trips_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('efficiency (TripConfig.efficiencyUnit)', () {
    test('consumption is per 100 km, and anything unknown is consumption', () {
      expect(efficiency(1.5, 10, 'km', 'consumption'), closeTo(15.0, 1e-9));
      expect(efficiency(1.5, 10, 'km', ''), closeTo(15.0, 1e-9));
      expect(efficiency(1.5, 10, 'km', 'bogus'), closeTo(15.0, 1e-9));
    });
    test('economy is km per unit, or miles per unit', () {
      expect(efficiency(1.5, 10, 'km', 'economy'), closeTo(6.6667, 1e-4));
      expect(efficiency(2.0, 16.09344, 'mi', 'economy'), closeTo(5.0, 1e-4));
    });
    test('economy has no figure when nothing was used or nothing was driven', () {
      expect(efficiency(0, 10, 'km', 'economy'), isNull);
      expect(efficiency(1.5, 0, 'km', 'economy'), isNull);
    });
    test('economyLabel follows the distance unit', () {
      expect(economyLabel('kWh', 'km'), 'km/kWh');
      expect(economyLabel('L', 'mi'), 'mi/L');
    });
  });
}
