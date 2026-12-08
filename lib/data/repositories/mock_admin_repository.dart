import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/admin_repository.dart';

/// In-memory administrative mock repository supporting deterministic CRUD operations
/// on users, fleet assets, route topologies, stop sequences, and dispatcher assignments.
class MockAdminRepository implements AdminRepository {
  static final shared = MockAdminRepository();
  MockAdminRepository() {
    _initData();
  }

  final List<UserModel> _users = [];
  final List<BusModel> _buses = [];
  final List<RouteModel> _routes = [];
  final List<DriverTripModel> _trips = [];
  final List<DriverIssueReportModel> _issues = [];
  final List<String> _activityLogs = [];

  void _initData() {
    // 1. Initial Mock Users
    _users.addAll([
      MockAuthRepository.parentDemo,
      DemoTransportStore.instance.links[1].student,
      const UserModel(
        id: 'usr_admin_01',
        name: 'Dr. Clara Chen',
        email: 'clara.admin@campusride.edu',
        role: UserRole.admin,
        status: AccountStatus.active,
        identifier: 'ADM-001',
        department: 'Campus Transportation Services',
        phone: '(555) 019-2831',
      ),
      const UserModel(
        id: 'usr_admin_02',
        name: 'David Ortiz',
        email: 'david.ortiz@campusride.edu',
        role: UserRole.admin,
        status: AccountStatus.active,
        identifier: 'ADM-002',
        department: 'Transit Dispatch & Logistics',
        phone: '(555) 019-2832',
      ),
      const UserModel(
        id: 'usr_driver_01',
        name: 'Marcus Vance',
        email: 'marcus.driver@campusride.edu',
        role: UserRole.driver,
        status: AccountStatus.active,
        identifier: 'DRV-401-B',
        department: 'Fleet Operations (Blue Line)',
        phone: '(555) 014-9982',
      ),
      const UserModel(
        id: 'usr_drv_02',
        name: 'Sarah Jenkins',
        email: 'sarah.jenkins@campusride.edu',
        role: UserRole.driver,
        status: AccountStatus.active,
        identifier: 'DRV-402-A',
        department: 'Fleet Operations (Gold Line)',
        phone: '(555) 014-9983',
      ),
      const UserModel(
        id: 'usr_drv_03',
        name: 'Sam Morgan',
        email: 'sam.driver@campusride.edu',
        role: UserRole.driver,
        status: AccountStatus.disabled,
        identifier: 'DRV-409-X',
        department: 'Fleet Reserve (Under Review)',
        phone: '(555) 014-9989',
      ),
      const UserModel(
        id: 'usr_student_01',
        name: 'Alex Rivera',
        email: 'alex.student@campusride.edu',
        role: UserRole.student,
        status: AccountStatus.active,
        identifier: 'STU-2026-891',
        department: 'School of Computer Science',
        phone: '(555) 012-4411',
      ),
      const UserModel(
        id: 'usr_stu_02',
        name: 'Emily Watson',
        email: 'emily.watson@campusride.edu',
        role: UserRole.student,
        status: AccountStatus.active,
        identifier: 'STU-2026-724',
        department: 'Mechanical Engineering',
        phone: '(555) 012-4412',
      ),
      const UserModel(
        id: 'usr_stu_03',
        name: 'Jordan Taylor',
        email: 'jordan.student@campusride.edu',
        role: UserRole.student,
        status: AccountStatus.pendingApproval,
        identifier: 'STU-2026-904',
        department: 'Biological Sciences',
        phone: '(555) 012-4413',
      ),
    ]);

    // 2. Initial Mock Buses
    _buses.addAll([
      const BusModel(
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
      ),
      const BusModel(
        id: 'bus_08',
        busNumber: 'Bus #08',
        plateNumber: 'CP-SH-408',
        capacityTotal: 40,
        capacityOccupied: 28,
        assignedRouteId: 'rt_gold_02',
        assignedRouteName: 'Gold Express Loop',
        driverName: 'Sarah Jenkins',
        status: BusStatus.onRoute,
        lastUpdatedTime: '1m ago',
        currentLocationDescription: 'North Athletics Complex',
        speedKmH: 34.0,
        fuelLevelPercent: 72,
        modelYear: '2023 Proterra Catalyst E2',
        isAirConditioned: true,
        isWheelchairAccessible: true,
      ),
      const BusModel(
        id: 'bus_12',
        busNumber: 'Bus #12',
        plateNumber: 'CP-SH-512',
        capacityTotal: 32,
        capacityOccupied: 0,
        assignedRouteId: 'rt_green_03',
        assignedRouteName: 'Green Campus Connector',
        driverName: 'Unassigned',
        status: BusStatus.atTerminal,
        lastUpdatedTime: '6m ago',
        currentLocationDescription: 'Main Transit Hub Depot Bay 4',
        speedKmH: 0.0,
        fuelLevelPercent: 95,
        modelYear: '2025 BYD K7M Electric',
        isAirConditioned: true,
        isWheelchairAccessible: true,
      ),
      const BusModel(
        id: 'bus_16',
        busNumber: 'Bus #16',
        plateNumber: 'CP-SH-516',
        capacityTotal: 36,
        capacityOccupied: 0,
        assignedRouteId: '',
        assignedRouteName: 'Unassigned',
        driverName: 'Unassigned',
        status: BusStatus.maintenance,
        lastUpdatedTime: '45m ago',
        currentLocationDescription: 'Central Maintenance Facility',
        speedKmH: 0.0,
        fuelLevelPercent: 40,
        modelYear: '2022 New Flyer Excelsior',
        isAirConditioned: false,
        isWheelchairAccessible: true,
      ),
    ]);

    // 3. Initial Mock Routes with Stops
    _routes.addAll([
      RouteModel(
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
          const StopModel(
            id: 'stp_01',
            name: 'North Residential Quad',
            scheduledTime: '08:00 AM',
            estimatedTime: 'Departed 08:00 AM',
            status: StopStatus.completed,
            order: 1,
            landmark: 'Dorm Tower A Entrance',
            passengerCount: 14,
          ),
          const StopModel(
            id: 'stp_02',
            name: 'Engineering & Tech Hall',
            scheduledTime: '08:06 AM',
            estimatedTime: 'Departed 08:07 AM',
            status: StopStatus.completed,
            order: 2,
            landmark: 'Robotics Wing Bay',
            passengerCount: 8,
          ),
          const StopModel(
            id: 'stp_03',
            name: 'University Library Plaza',
            scheduledTime: '08:14 AM',
            estimatedTime: 'Next Stop (Approaching)',
            status: StopStatus.current,
            order: 3,
            landmark: 'Central Clocktower Steps',
            passengerCount: 12,
          ),
          const StopModel(
            id: 'stp_04',
            name: 'Student Union Hub',
            scheduledTime: '08:21 AM',
            estimatedTime: '08:21 AM Scheduled',
            status: StopStatus.upcoming,
            order: 4,
            landmark: 'Bay 2 Main Shelter',
            passengerCount: 16,
          ),
          const StopModel(
            id: 'stp_05',
            name: 'Science & Medical Complex',
            scheduledTime: '08:29 AM',
            estimatedTime: '08:29 AM Scheduled',
            status: StopStatus.upcoming,
            order: 5,
            landmark: 'Research Pavilion East',
            passengerCount: 5,
          ),
          const StopModel(
            id: 'stp_06',
            name: 'Athletics & Recreation Center',
            scheduledTime: '08:37 AM',
            estimatedTime: '08:37 AM Scheduled',
            status: StopStatus.upcoming,
            order: 6,
            landmark: 'Fieldhouse North Gate',
            passengerCount: 7,
          ),
          const StopModel(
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
      ),
      RouteModel(
        id: 'rt_gold_02',
        name: 'Gold Express Loop',
        identifier: 'LINE-GL-02',
        schedule: 'Mon–Sat: 08:00 AM – 09:00 PM • Every 15 min',
        operatingHours: '08:00 AM – 09:00 PM',
        description:
            'Express transit loop between South Commuter Lot, Student Union, and North Science Quad.',
        activeBusNumber: 'Bus #08',
        totalDistanceKm: 11.2,
        estimatedLoopDurationMins: 28,
        stops: [
          const StopModel(
            id: 'stp_g01',
            name: 'South Commuter Parking Deck',
            scheduledTime: '08:00 AM',
            estimatedTime: 'Departed',
            status: StopStatus.completed,
            order: 1,
            landmark: 'Park & Ride Shelter',
            passengerCount: 22,
          ),
          const StopModel(
            id: 'stp_g02',
            name: 'Business & Law Building',
            scheduledTime: '08:12 AM',
            estimatedTime: 'Approaching',
            status: StopStatus.current,
            order: 2,
            landmark: 'Courtyard Transit Arch',
            passengerCount: 18,
          ),
          const StopModel(
            id: 'stp_g03',
            name: 'North Health Sciences Pavilion',
            scheduledTime: '08:26 AM',
            estimatedTime: 'Scheduled',
            status: StopStatus.upcoming,
            order: 3,
            landmark: 'Hospital Shuttle Turnaround',
            passengerCount: 10,
          ),
        ],
      ),
      const RouteModel(
        id: 'rt_green_03',
        name: 'Green Campus Connector',
        identifier: 'LINE-GR-03',
        schedule: 'Mon–Fri: 09:00 AM – 06:00 PM • Every 20 min',
        operatingHours: '09:00 AM – 06:00 PM',
        description:
            'Eco shuttle serving administrative buildings, sustainability gardens, and west faculty parking.',
        activeBusNumber: 'Bus #12',
        totalDistanceKm: 6.5,
        estimatedLoopDurationMins: 22,
        stops: [
          StopModel(
            id: 'stp_gr01',
            name: 'Administration Hall Gate',
            scheduledTime: '09:00 AM',
            estimatedTime: 'Standby',
            status: StopStatus.upcoming,
            order: 1,
            landmark: 'Flagpole Plaza',
            passengerCount: 6,
          ),
          StopModel(
            id: 'stp_gr02',
            name: 'West Faculty Parking Lot C',
            scheduledTime: '09:12 AM',
            estimatedTime: 'Scheduled',
            status: StopStatus.upcoming,
            order: 2,
            landmark: 'EV Charging Shelter',
            passengerCount: 4,
          ),
        ],
      ),
    ]);

    // 4. Initial Trips
    _trips.addAll([
      const DriverTripModel(
        id: 'trp_drv_01',
        tripNumber: 'Trip #04-AM (Run 2)',
        routeId: 'rt_blue_01',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        plateNumber: 'CP-SH-404',
        startTimeScheduled: '08:00 AM',
        endTimeScheduled: '08:45 AM',
        status: DriverTripState.active,
        date: 'Today, Oct 24, 2026',
        currentStopIndex: 2,
        totalStops: 7,
        passengersBoarded: 18,
        durationMinutes: 14,
      ),
      const DriverTripModel(
        id: 'trp_drv_02',
        tripNumber: 'Trip #08-AM (Run 1)',
        routeId: 'rt_gold_02',
        routeName: 'Gold Express Loop',
        busNumber: 'Bus #08',
        plateNumber: 'CP-SH-408',
        startTimeScheduled: '08:00 AM',
        endTimeScheduled: '08:35 AM',
        status: DriverTripState.active,
        date: 'Today, Oct 24, 2026',
        currentStopIndex: 1,
        totalStops: 3,
        passengersBoarded: 28,
        durationMinutes: 12,
      ),
      const DriverTripModel(
        id: 'trp_drv_03',
        tripNumber: 'Trip #12-AM (Standby)',
        routeId: 'rt_green_03',
        routeName: 'Green Campus Connector',
        busNumber: 'Bus #12',
        plateNumber: 'CP-SH-512',
        startTimeScheduled: '09:00 AM',
        endTimeScheduled: '09:30 AM',
        status: DriverTripState.notStarted,
        date: 'Today, Oct 24, 2026',
        currentStopIndex: 0,
        totalStops: 2,
        passengersBoarded: 0,
        durationMinutes: 0,
      ),
    ]);

    // 5. Initial Issues
    _issues.addAll([
      const DriverIssueReportModel(
        id: 'ISS-2026-104',
        category: 'Route Obstruction',
        severity: DriverIssueSeverity.medium,
        title: 'Utility Trenching on University Blvd',
        description:
            'Right transit lane blocked between Science Quad and Engineering Hall. Maintain 15 km/h.',
        vehicleNumber: 'Bus #04',
        location: 'Engineering Hall East Bay',
        reportedAt: 'Today, 08:05 AM',
        status: DriverIssueStatus.investigating,
      ),
      const DriverIssueReportModel(
        id: 'ISS-2026-101',
        category: 'Mechanical / Breakdown',
        severity: DriverIssueSeverity.urgent,
        title: 'Brake Sensor Warning on Bus #16',
        description:
            'Diagnostic warning triggered during pre-trip inspection. Bus moved to maintenance bay.',
        vehicleNumber: 'Bus #16',
        location: 'Central Depot Maintenance Bay 2',
        reportedAt: 'Today, 07:15 AM',
        status: DriverIssueStatus.dispatched,
      ),
      const DriverIssueReportModel(
        id: 'ISS-2026-098',
        category: 'Traffic Delay',
        severity: DriverIssueSeverity.low,
        title: 'Heavy Peak Gate Congestion',
        description:
            'East gate security checkpoint queue causing 4m schedule variance.',
        vehicleNumber: 'Bus #08',
        location: 'East Gate Perimeter',
        reportedAt: 'Today, 07:50 AM',
        status: DriverIssueStatus.resolved,
      ),
    ]);

    // 6. Operational Activity Logs
    _activityLogs.addAll([
      'Bus #04 dispatched onto Blue Line Shuttle by Clara Chen',
      'Driver Marcus Vance marked active on shift DRV-401-B',
      'Student Jordan Taylor account marked pending verification',
      'Bus #16 flagged for preventive brake inspection',
      'Stop sequence updated for Blue Line Shuttle South Loop',
    ]);
  }

  // ── Users CRUD ─────────────────────────────────────────────────────────────
  @override
  Future<List<UserModel>> getUsers() async {
    return List<UserModel>.from(_users);
  }

  @override
  Future<UserModel> addUser(UserModel user) async {
    final newUser = user.id.isEmpty
        ? user.copyWith(id: 'usr_${DateTime.now().millisecondsSinceEpoch}')
        : user;
    _users.insert(0, newUser);
    logActivity(
      'Added new user "${newUser.name}" (${newUser.role.displayName})',
    );
    return newUser;
  }

  @override
  Future<UserModel> updateUser(UserModel user) async {
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) {
      _users[idx] = user;
      logActivity('Updated user profile for "${user.name}"');
      return user;
    }
    return user;
  }

  @override
  Future<bool> deleteUser(String userId) async {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      final removed = _users.removeAt(idx);
      logActivity('Removed user account "${removed.name}"');
      return true;
    }
    return false;
  }

  // ── Buses CRUD ─────────────────────────────────────────────────────────────
  @override
  Future<List<BusModel>> getBuses() async {
    final canonical = await DemoTransportStore.instance.driver
        .getAssignedVehicle();
    return _buses.map((b) => b.id == canonical.id ? canonical : b).toList();
  }

  @override
  Future<BusModel> addBus(BusModel bus) async {
    final newBus = bus.id.isEmpty
        ? bus.copyWith(id: 'bus_${DateTime.now().millisecondsSinceEpoch}')
        : bus;
    _buses.add(newBus);
    logActivity(
      'Enrolled new transit vehicle ${newBus.busNumber} (${newBus.plateNumber})',
    );
    return newBus;
  }

  @override
  Future<BusModel> updateBus(BusModel bus) async {
    final idx = _buses.indexWhere((b) => b.id == bus.id);
    if (idx != -1) {
      _buses[idx] = bus;
      DemoTransportStore.instance.driver.updateSharedVehicle(bus);
      logActivity('Updated specifications for ${bus.busNumber}');
      return bus;
    }
    return bus;
  }

  @override
  Future<BusModel> toggleBusStatus(String busId, BusStatus status) async {
    final idx = _buses.indexWhere((b) => b.id == busId);
    if (idx != -1) {
      final updated = _buses[idx].copyWith(status: status);
      _buses[idx] = updated;
      DemoTransportStore.instance.driver.updateSharedVehicle(updated);
      logActivity('${updated.busNumber} status updated to "${status.label}"');
      return updated;
    }
    throw Exception('Bus not found');
  }

  @override
  Future<bool> deleteBus(String busId) async {
    final idx = _buses.indexWhere((b) => b.id == busId);
    if (idx != -1) {
      final removed = _buses.removeAt(idx);
      logActivity('Decommissioned transit vehicle ${removed.busNumber}');
      return true;
    }
    return false;
  }

  // ── Routes & Stops CRUD ───────────────────────────────────────────────────
  @override
  Future<List<RouteModel>> getRoutes() async {
    final canonical = await DemoTransportStore.instance.driver
        .getAssignedRoute();
    return _routes.map((r) => r.id == canonical.id ? canonical : r).toList();
  }

  @override
  Future<RouteModel> addRoute(RouteModel route) async {
    final newRoute = route.id.isEmpty
        ? route.copyWith(id: 'rt_${DateTime.now().millisecondsSinceEpoch}')
        : route;
    _routes.add(newRoute);
    logActivity(
      'Commissioned new route ${newRoute.name} (${newRoute.identifier})',
    );
    return newRoute;
  }

  @override
  Future<RouteModel> updateRoute(RouteModel route) async {
    final idx = _routes.indexWhere((r) => r.id == route.id);
    if (idx != -1) {
      _routes[idx] = route;
      DemoTransportStore.instance.driver.updateSharedRoute(route);
      logActivity('Updated route topology for ${route.name}');
      return route;
    }
    return route;
  }

  @override
  Future<bool> deleteRoute(String routeId) async {
    final idx = _routes.indexWhere((r) => r.id == routeId);
    if (idx != -1) {
      final removed = _routes.removeAt(idx);
      logActivity('Decommissioned route ${removed.name}');
      return true;
    }
    return false;
  }

  @override
  Future<RouteModel> addStop(String routeId, StopModel stop) async {
    final routeIdx = _routes.indexWhere((r) => r.id == routeId);
    if (routeIdx != -1) {
      final route = _routes[routeIdx];
      final newStops = List<StopModel>.from(route.stops);
      final newStop = stop.id.isEmpty
          ? stop.copyWith(
              id: 'stp_${DateTime.now().millisecondsSinceEpoch}',
              order: newStops.length + 1,
            )
          : stop;
      newStops.add(newStop);
      final updatedRoute = route.copyWith(stops: newStops);
      _routes[routeIdx] = updatedRoute;
      DemoTransportStore.instance.driver.updateSharedRoute(updatedRoute);
      logActivity('Added stop "${stop.name}" to ${route.name}');
      return updatedRoute;
    }
    throw Exception('Route not found');
  }

  @override
  Future<RouteModel> updateStop(String routeId, StopModel stop) async {
    final routeIdx = _routes.indexWhere((r) => r.id == routeId);
    if (routeIdx != -1) {
      final route = _routes[routeIdx];
      final newStops = List<StopModel>.from(route.stops);
      final stopIdx = newStops.indexWhere((s) => s.id == stop.id);
      if (stopIdx != -1) {
        newStops[stopIdx] = stop;
        final updatedRoute = route.copyWith(stops: newStops);
        _routes[routeIdx] = updatedRoute;
        DemoTransportStore.instance.driver.updateSharedRoute(updatedRoute);
        logActivity('Updated stop details for "${stop.name}"');
        return updatedRoute;
      }
    }
    throw Exception('Route or stop not found');
  }

  @override
  Future<RouteModel> deleteStop(String routeId, String stopId) async {
    final routeIdx = _routes.indexWhere((r) => r.id == routeId);
    if (routeIdx != -1) {
      final route = _routes[routeIdx];
      final newStops = route.stops.where((s) => s.id != stopId).toList();
      // Re-index remaining stop orders
      final reindexed = List.generate(newStops.length, (i) {
        return newStops[i].copyWith(order: i + 1);
      });
      final updatedRoute = route.copyWith(stops: reindexed);
      _routes[routeIdx] = updatedRoute;
      DemoTransportStore.instance.driver.updateSharedRoute(updatedRoute);
      logActivity('Removed stop from ${route.name}');
      return updatedRoute;
    }
    throw Exception('Route not found');
  }

  @override
  Future<RouteModel> reorderStops(
    String routeId,
    int oldIndex,
    int newIndex,
  ) async {
    final routeIdx = _routes.indexWhere((r) => r.id == routeId);
    if (routeIdx != -1) {
      final route = _routes[routeIdx];
      final newStops = List<StopModel>.from(route.stops);
      var effectiveNew = newIndex;
      if (effectiveNew > oldIndex) effectiveNew -= 1;
      final moved = newStops.removeAt(oldIndex);
      newStops.insert(effectiveNew, moved);

      final reindexed = List.generate(newStops.length, (i) {
        return newStops[i].copyWith(order: i + 1);
      });
      final updatedRoute = route.copyWith(stops: reindexed);
      _routes[routeIdx] = updatedRoute;
      DemoTransportStore.instance.driver.updateSharedRoute(updatedRoute);
      logActivity('Reordered stops along ${route.name}');
      return updatedRoute;
    }
    throw Exception('Route not found');
  }

  // ── Dispatcher Assignments ────────────────────────────────────────────────
  @override
  Future<void> assignDriverToBus({
    required String driverName,
    required String busId,
  }) async {
    final busIdx = _buses.indexWhere((b) => b.id == busId);
    if (busIdx != -1) {
      final bus = _buses[busIdx];
      _buses[busIdx] = bus.copyWith(driverName: driverName);
      logActivity('Assigned driver "$driverName" to ${bus.busNumber}');
    }
  }

  @override
  Future<void> assignBusToRoute({
    required String busId,
    required String routeId,
  }) async {
    final busIdx = _buses.indexWhere((b) => b.id == busId);
    final routeIdx = _routes.indexWhere((r) => r.id == routeId);

    if (busIdx == -1) {
      throw Exception('Vehicle not found.');
    }
    if (routeIdx == -1) {
      throw Exception('Route not found.');
    }

    final bus = _buses[busIdx];
    final route = _routes[routeIdx];

    // Disallow assigning maintenance bus to active route
    if (bus.status == BusStatus.maintenance) {
      throw Exception('Cannot assign a vehicle currently under maintenance.');
    }

    _buses[busIdx] = bus.copyWith(
      assignedRouteId: route.id,
      assignedRouteName: route.name,
    );
    _routes[routeIdx] = route.copyWith(activeBusNumber: bus.busNumber);
    logActivity('Assigned ${bus.busNumber} to ${route.name}');
  }

  @override
  Future<void> assignStudentToRoute({
    required String studentIdentifier,
    required String routeId,
  }) async {
    final route = _routes.firstWhere(
      (r) => r.id == routeId,
      orElse: () => _routes.first,
    );
    logActivity('Assigned student $studentIdentifier to ${route.name}');
  }

  // ── Fleet & Activity ──────────────────────────────────────────────────────
  @override
  Future<List<DriverTripModel>> getActiveTrips() async {
    final canonical = await DemoTransportStore.instance.driver.getActiveTrip();
    return [
      canonical,
      ..._trips.where((t) => t.id != 'trp_drv_01' && t.id != canonical.id),
    ];
  }

  @override
  Future<List<DriverIssueReportModel>> getServiceIssues() async {
    return List<DriverIssueReportModel>.from(_issues);
  }

  @override
  Future<DriverIssueReportModel> updateIssueStatus(
    String issueId,
    DriverIssueStatus status,
  ) async {
    final idx = _issues.indexWhere((i) => i.id == issueId);
    if (idx != -1) {
      final updated = _issues[idx].copyWith(status: status);
      _issues[idx] = updated;
      logActivity('Issue ${updated.id} status changed to ${status.label}');
      return updated;
    }
    throw Exception('Issue not found');
  }

  @override
  Future<List<String>> getActivityLogs() async {
    return List<String>.from(_activityLogs);
  }

  @override
  Future<void> logActivity(String action) async {
    _activityLogs.insert(0, action);
    if (_activityLogs.length > 50) {
      _activityLogs.removeLast();
    }
  }
}
