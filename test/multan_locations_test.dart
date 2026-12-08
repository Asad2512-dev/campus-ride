import 'package:flutter_test/flutter_test.dart';
import 'package:campusride/data/demo/multan_locations.dart';
import 'package:campusride/data/repositories/mock_admin_repository.dart';
import 'package:campusride/data/repositories/mock_driver_repository.dart';

void main() {
  test('Every seeded route stop has coordinates within Multan', () async {
    final routes = await MockAdminRepository().getRoutes();
    expect(routes, isNotEmpty);
    for (final route in routes) {
      for (final stop in route.stops) {
        final point = MultanLocations.stops[stop.name];
        expect(point, isNotNull, reason: '${route.name}: ${stop.name}');
        expect(point!.latitude, inInclusiveRange(30.1, 30.35));
        expect(point.longitude, inInclusiveRange(71.35, 71.6));
      }
    }
    final driverRoute = await MockDriverRepository().getAssignedRoute();
    expect(driverRoute.stops.map((s) => s.name), MultanLocations.blueStops);
  });
}
