import 'package:campusride/core/constants/app_durations.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_duty_status.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/repositories/driver_repository.dart';

/// In-memory mock repository managing driver telemetry, trips, and issue tickets.
class MockDriverRepository implements DriverRepository {
  MockDriverRepository() {
    _initData();
  }

  late BusModel _vehicle;
  late RouteModel _route;
  late DriverTripModel _currentTrip;
  final List<DriverTripModel> _history = [];
  final List<DriverIssueReportModel> _issues = [];

  String _clockNow() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _initData() {
    _vehicle = const BusModel(
      id: 'bus_04',
      busNumber: 'Bus #04',
      plateNumber: 'CP-SH-404',
      capacityTotal: 36,
      capacityOccupied: 18,
      assignedRouteId: 'rt_blue_01',
      assignedRouteName: 'Blue Line Shuttle',
      driverName: 'Marcus Vance',
      status: BusStatus.onRoute,
      lastUpdatedTime: 'Just now (4s ago)',
      currentLocationDescription: 'Library Plaza Central Bay',
      speedKmH: 26.5,
      fuelLevelPercent: 84,
      modelYear: '2024 Lion Electric Transit',
      isAirConditioned: true,
      isWheelchairAccessible: true,
    );

    _route = const RouteModel(
      id: 'rt_blue_01',
      name: 'Blue Line Shuttle',
      identifier: 'LINE-BL-01',
      schedule: 'Mon–Fri: 07:30 AM – 10:30 PM • Every 10 min',
      operatingHours: '07:30 AM – 10:30 PM',
      description:
          'Primary trunk route connecting North Residential Quad, Library Plaza, and Main Campus Transit Hub.',
      activeBusNumber: 'Bus #04',
      totalDistanceKm: 8.6,
      estimatedLoopDurationMins: 32,
      stops: [
        StopModel(
          id: 'stp_01',
          name: 'North Residential Quad',
          scheduledTime: '08:00 AM',
          estimatedTime: 'Departed 08:00 AM',
          status: StopStatus.completed,
          order: 1,
          landmark: 'Dorm Tower A Entrance',
          passengerCount: 14,
        ),
        StopModel(
          id: 'stp_02',
          name: 'Engineering & Tech Hall',
          scheduledTime: '08:06 AM',
          estimatedTime: 'Departed 08:07 AM',
          status: StopStatus.completed,
          order: 2,
          landmark: 'Robotics Wing Bay',
          passengerCount: 8,
        ),
        StopModel(
          id: 'stp_03',
          name: 'University Library Plaza',
          scheduledTime: '08:14 AM',
          estimatedTime: 'Next Stop (Approaching)',
          status: StopStatus.current,
          order: 3,
          landmark: 'Central Clocktower Steps',
          passengerCount: 12,
        ),
        StopModel(
          id: 'stp_04',
          name: 'Student Union Hub',
          scheduledTime: '08:21 AM',
          estimatedTime: '08:21 AM Scheduled',
          status: StopStatus.upcoming,
          order: 4,
          landmark: 'Bay 2 Main Shelter',
          passengerCount: 16,
        ),
        StopModel(
          id: 'stp_05',
          name: 'Science & Medical Complex',
          scheduledTime: '08:29 AM',
          estimatedTime: '08:29 AM Scheduled',
          status: StopStatus.upcoming,
          order: 5,
          landmark: 'Research Pavilion East',
          passengerCount: 5,
        ),
        StopModel(
          id: 'stp_06',
          name: 'Athletics & Recreation Center',
          scheduledTime: '08:37 AM',
          estimatedTime: '08:37 AM Scheduled',
          status: StopStatus.upcoming,
          order: 6,
          landmark: 'Fieldhouse North Gate',
          passengerCount: 7,
        ),
        StopModel(
          id: 'stp_07',
          name: 'South Campus Loop Terminal',
          scheduledTime: '08:45 AM',
          estimatedTime: '08:45 AM Scheduled',
          status: StopStatus.upcoming,
          order: 7,
          landmark: 'South Commuter Bay',
          passengerCount: 0,
        ),
      ],
    );

    _currentTrip = DriverTripModel(
      id: 'trp_drv_01',
      tripNumber: 'Trip #04-AM (Run 2)',
      routeId: 'rt_blue_01',
      routeName: 'Blue Line Shuttle',
      busNumber: 'Bus #04',
      plateNumber: 'CP-SH-404',
      startTimeScheduled: '08:00 AM',
      endTimeScheduled: '08:45 AM',
      status: DriverTripState.notStarted,
      date: DateTime.now().toString().split(' ').first,
      currentStopIndex: 2,
      totalStops: 7,
      passengersBoarded: 18,
      durationMinutes: 0,
    );

    _history.addAll([
      const DriverTripModel(
        id: 'trp_drv_hist_01',
        tripNumber: 'Trip #04-AM (Run 1)',
        routeId: 'rt_blue_01',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        plateNumber: 'CP-SH-404',
        startTimeScheduled: '07:15 AM',
        startTimeActual: '07:16 AM',
        endTimeScheduled: '07:50 AM',
        endTimeActual: '07:49 AM',
        status: DriverTripState.completed,
        date: 'Today, Oct 24',
        currentStopIndex: 7,
        totalStops: 7,
        passengersBoarded: 26,
        durationMinutes: 33,
      ),
      const DriverTripModel(
        id: 'trp_drv_hist_02',
        tripNumber: 'Trip #04-PM (Run 4)',
        routeId: 'rt_blue_01',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        plateNumber: 'CP-SH-404',
        startTimeScheduled: '04:30 PM',
        startTimeActual: '04:31 PM',
        endTimeScheduled: '05:10 PM',
        endTimeActual: '05:08 PM',
        status: DriverTripState.completed,
        date: 'Yesterday, Oct 23',
        currentStopIndex: 7,
        totalStops: 7,
        passengersBoarded: 34,
        durationMinutes: 37,
      ),
      const DriverTripModel(
        id: 'trp_drv_hist_03',
        tripNumber: 'Trip #04-AM (Run 2)',
        routeId: 'rt_blue_01',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        plateNumber: 'CP-SH-404',
        startTimeScheduled: '08:00 AM',
        startTimeActual: '08:02 AM',
        endTimeScheduled: '08:45 AM',
        endTimeActual: '08:36 AM',
        status: DriverTripState.completed,
        date: 'Yesterday, Oct 23',
        currentStopIndex: 7,
        totalStops: 7,
        passengersBoarded: 31,
        durationMinutes: 34,
      ),
    ]);

    _issues.addAll([
      const DriverIssueReportModel(
        id: 'ISS-2026-401',
        category: 'Route Obstruction',
        severity: DriverIssueSeverity.medium,
        title: 'Utility trenching on University Blvd',
        description:
            'Right transit lane blocked between Science Pavilion and Hall B. Speed reduced to 15 km/h.',
        vehicleNumber: 'Bus #04',
        location: 'University Blvd & Science Way',
        reportedAt: '12 mins ago',
        status: DriverIssueStatus.investigating,
        resolutionNote: 'Dispatch routed traffic advisory to all fleet units.',
      ),
      const DriverIssueReportModel(
        id: 'ISS-2026-398',
        category: 'Breakdown / Mechanical',
        severity: DriverIssueSeverity.low,
        title: 'Front windshield washer nozzle low pressure',
        description:
            'Driver side washer fluid spray is weak. Reservoir refilled, nozzle needs cleaning.',
        vehicleNumber: 'Bus #04',
        location: 'Depot Bay 4',
        reportedAt: 'Yesterday',
        status: DriverIssueStatus.resolved,
        resolutionNote:
            'Maintenance flushed nozzle assembly during overnight depot cycle.',
      ),
    ]);
  }

  void updateSharedVehicle(BusModel vehicle) {
    if (vehicle.id == _vehicle.id) _vehicle = vehicle;
  }

  void updateSharedRoute(RouteModel route) {
    if (route.id == _route.id) _route = route;
  }

  Future<void> setDelayed(bool delayed) async {
    _currentTrip = _currentTrip.copyWith(isDelayed: delayed);
  }

  @override
  Future<BusModel> getAssignedVehicle() async {
    await Future.delayed(AppDurations.fast);
    return _vehicle;
  }

  @override
  Future<RouteModel> getAssignedRoute() async {
    await Future.delayed(AppDurations.fast);
    return _route;
  }

  @override
  Future<DriverTripModel> getActiveTrip() async {
    await Future.delayed(AppDurations.fast);
    return _currentTrip;
  }

  @override
  Future<List<DriverTripModel>> getTripHistory() async {
    await Future.delayed(AppDurations.fast);
    return List.unmodifiable(_history);
  }

  @override
  Future<List<DriverIssueReportModel>> getIssueReports() async {
    await Future.delayed(AppDurations.fast);
    return List.unmodifiable(_issues);
  }

  @override
  Future<DriverTripModel> startTrip(String tripId) async {
    await Future.delayed(AppDurations.fast);

    _currentTrip = _currentTrip.copyWith(
      status: DriverTripState.active,
      startTimeActual: _clockNow(),
      durationMinutes: 1,
    );
    return _currentTrip;
  }

  @override
  Future<DriverTripModel> endTrip(String tripId) async {
    await Future.delayed(AppDurations.fast);

    _currentTrip = _currentTrip.copyWith(
      status: DriverTripState.completed,
      endTimeActual: _clockNow(),
      durationMinutes: 35,
    );

    // Archive into history if not already present
    if (!_history.any((t) => t.id == _currentTrip.id)) {
      _history.insert(0, _currentTrip);
    }

    return _currentTrip;
  }

  @override
  Future<DriverTripModel> resetTrip(String tripId) async {
    await Future.delayed(AppDurations.fast);

    _currentTrip = DriverTripModel(
      id: 'trp_drv_${DateTime.now().microsecondsSinceEpoch}',
      tripNumber: _currentTrip.tripNumber,
      routeId: _route.id,
      routeName: _route.name,
      busNumber: _vehicle.busNumber,
      plateNumber: _vehicle.plateNumber,
      startTimeScheduled: '08:00 AM',
      endTimeScheduled: '08:45 AM',
      status: DriverTripState.notStarted,
      date: DateTime.now().toString().split(' ').first,
      totalStops: _route.stops.length,
      passengersBoarded: 0,
    );
    return _currentTrip;
  }

  @override
  Future<DriverTripModel> advanceStop(String tripId) async {
    if (_currentTrip.currentStopIndex < _currentTrip.totalStops - 1) {
      _currentTrip = _currentTrip.copyWith(
        currentStopIndex: _currentTrip.currentStopIndex + 1,
        passengersBoarded: _currentTrip.passengersBoarded + 2,
      );
    }
    return _currentTrip;
  }

  @override
  Future<DriverIssueReportModel> submitIssueReport({
    required String category,
    required DriverIssueSeverity severity,
    required String title,
    required String description,
    required String vehicleNumber,
    required String location,
  }) async {
    await Future.delayed(AppDurations.normal);

    final report = DriverIssueReportModel(
      id: 'ISS-2026-${_issues.length + 402}',
      category: category,
      severity: severity,
      title: title,
      description: description,
      vehicleNumber: vehicleNumber,
      location: location,
      reportedAt: 'Just now',
      status: DriverIssueStatus.dispatched,
      resolutionNote:
          'Ticket received by Campus Dispatcher. Monitoring telemetry.',
    );

    _issues.insert(0, report);
    return report;
  }

  @override
  Future<void> setDutyStatus(DriverDutyStatus status) async {
    await Future.delayed(AppDurations.fast);
  }
}
