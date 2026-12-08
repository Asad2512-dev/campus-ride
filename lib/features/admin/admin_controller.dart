import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/admin_repository.dart';
import 'package:campusride/data/repositories/mock_admin_repository.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Central state management for the entire CampusRide Admin / Dispatcher experience.
class AdminController extends GetxController {
  AdminController({AdminRepository? repository})
    : _repository = repository ?? MockAdminRepository();

  final AdminRepository _repository;
  final AuthController authController = Get.find<AuthController>();

  // Bottom Navigation (0: Overview, 1: Fleet, 2: Management, 3: Profile/Menu)
  final RxInt currentTabIndex = 0.obs;

  // Domain data
  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<BusModel> buses = <BusModel>[].obs;
  final RxList<RouteModel> routes = <RouteModel>[].obs;
  final RxList<DriverTripModel> trips = <DriverTripModel>[].obs;
  final RxList<DriverIssueReportModel> issues = <DriverIssueReportModel>[].obs;
  final RxList<String> activityLogs = <String>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isActionLoading = false.obs;

  // Search & Filters
  final RxString userSearchQuery = ''.obs;
  final Rx<UserRole?> userRoleFilter = Rxn<UserRole>();

  final RxString busSearchQuery = ''.obs;
  final Rx<BusStatus?> busStatusFilter = Rxn<BusStatus>();

  final RxString routeSearchQuery = ''.obs;

  // Currently focused items for editing
  final Rxn<UserModel> editingUser = Rxn<UserModel>();
  final Rxn<BusModel> editingBus = Rxn<BusModel>();
  final Rxn<RouteModel> editingRoute = Rxn<RouteModel>();
  final Rxn<StopModel> editingStop = Rxn<StopModel>();

  // Inline feedback message for last action
  final RxString lastActionFeedback = ''.obs;

  UserModel? get currentUser => authController.currentUser.value;

  @override
  void onInit() {
    super.onInit();
    loadAdminData();
  }

  Future<void> loadAdminData() async {
    try {
      isLoading.value = true;
      final results = await Future.wait([
        _repository.getUsers(),
        _repository.getBuses(),
        _repository.getRoutes(),
        _repository.getActiveTrips(),
        _repository.getServiceIssues(),
        _repository.getActivityLogs(),
      ]);

      users.assignAll(results[0] as List<UserModel>);
      buses.assignAll(results[1] as List<BusModel>);
      routes.assignAll(results[2] as List<RouteModel>);
      trips.assignAll(results[3] as List<DriverTripModel>);
      issues.assignAll(results[4] as List<DriverIssueReportModel>);
      activityLogs.assignAll(results[5] as List<String>);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Computed Statistics ───────────────────────────────────────────────────
  int get activeBusesCount =>
      buses.where((b) => b.status == BusStatus.onRoute).length;
  int get totalBusesCount => buses.length;
  int get activeTripsCount =>
      trips.where((t) => t.status == DriverTripState.active).length;
  int get registeredStudentsCount =>
      users.where((u) => u.role == UserRole.student).length;
  int get registeredDriversCount =>
      users.where((u) => u.role == UserRole.driver).length;
  int get totalRoutesCount => routes.length;

  // ── Filtered Lists ────────────────────────────────────────────────────────
  List<UserModel> get filteredUsers {
    return users.where((u) {
      if (userRoleFilter.value != null && u.role != userRoleFilter.value) {
        return false;
      }
      final q = userSearchQuery.value.trim().toLowerCase();
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.identifier.toLowerCase().contains(q) ||
          u.department.toLowerCase().contains(q);
    }).toList();
  }

  List<BusModel> get filteredBuses {
    return buses.where((b) {
      if (busStatusFilter.value != null && b.status != busStatusFilter.value) {
        return false;
      }
      final q = busSearchQuery.value.trim().toLowerCase();
      if (q.isEmpty) return true;
      return b.busNumber.toLowerCase().contains(q) ||
          b.plateNumber.toLowerCase().contains(q) ||
          b.assignedRouteName.toLowerCase().contains(q) ||
          b.driverName.toLowerCase().contains(q);
    }).toList();
  }

  List<RouteModel> get filteredRoutes {
    return routes.where((r) {
      final q = routeSearchQuery.value.trim().toLowerCase();
      if (q.isEmpty) return true;
      return r.name.toLowerCase().contains(q) ||
          r.identifier.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q);
    }).toList();
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void goToOverview() => currentTabIndex.value = 0;
  void goToFleet() => currentTabIndex.value = 1;
  void goToManagement() => currentTabIndex.value = 2;
  void goToProfile() => currentTabIndex.value = 3;

  void goToUsers() {
    userSearchQuery.value = '';
    userRoleFilter.value = null;
    Get.toNamed(AppRoutes.adminUsers);
  }

  void goToUserForm([UserModel? user]) {
    editingUser.value = user;
    Get.toNamed(AppRoutes.adminUserForm);
  }

  void goToBuses() {
    busSearchQuery.value = '';
    busStatusFilter.value = null;
    Get.toNamed(AppRoutes.adminBuses);
  }

  void goToBusForm([BusModel? bus]) {
    editingBus.value = bus;
    Get.toNamed(AppRoutes.adminBusForm);
  }

  void goToBusDetail(BusModel bus) {
    editingBus.value = bus;
    Get.toNamed(AppRoutes.adminBusDetail);
  }

  void goToRoutes() {
    routeSearchQuery.value = '';
    Get.toNamed(AppRoutes.adminRoutes);
  }

  void goToRouteForm([RouteModel? route]) {
    editingRoute.value = route;
    Get.toNamed(AppRoutes.adminRouteForm);
  }

  void goToRouteStops(RouteModel route) {
    editingRoute.value = route;
    Get.toNamed(AppRoutes.adminRouteStops);
  }

  void goToAssignments() {
    Get.toNamed(AppRoutes.adminAssignments);
  }

  // ── User Management CRUD ──────────────────────────────────────────────────
  Future<bool> saveUser({
    required String? id,
    required String name,
    required String email,
    required UserRole role,
    required String identifier,
    required String department,
    required String phone,
  }) async {
    try {
      isActionLoading.value = true;

      // Protection: prevent admin from accidentally changing their own role
      final isSelf =
          currentUser != null &&
          (currentUser!.id == id || currentUser!.email == email);
      final effectiveRole = isSelf ? UserRole.admin : role;

      if (id == null || id.isEmpty) {
        final newUser = UserModel(
          id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          email: email,
          role: effectiveRole,
          identifier: identifier,
          department: department,
          phone: phone,
        );
        final created = await _repository.addUser(newUser);
        users.insert(0, created);
        _setFeedback('User "${created.name}" created successfully.');
      } else {
        final updated = UserModel(
          id: id,
          name: name,
          email: email,
          role: effectiveRole,
          identifier: identifier,
          department: department,
          phone: phone,
        );
        final saved = await _repository.updateUser(updated);
        final idx = users.indexWhere((u) => u.id == id);
        if (idx != -1) users[idx] = saved;
        _setFeedback('User "${saved.name}" updated successfully.');
      }

      await _refreshLogs();
      return true;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    if (currentUser?.id == userId) {
      Get.snackbar(
        'Action Prohibited',
        'You cannot delete your own administrative session account.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return false;
    }

    try {
      isActionLoading.value = true;
      final ok = await _repository.deleteUser(userId);
      if (ok) {
        users.removeWhere((u) => u.id == userId);
        _setFeedback('User account deleted.');
        await _refreshLogs();
      }
      return ok;
    } finally {
      isActionLoading.value = false;
    }
  }

  // ── Bus Management CRUD ───────────────────────────────────────────────────
  Future<bool> saveBus({
    required String? id,
    required String busNumber,
    required String plateNumber,
    required int capacityTotal,
    required String assignedRouteId,
    required String assignedRouteName,
    required String driverName,
    required BusStatus status,
    required String modelYear,
    required bool isAirConditioned,
    required bool isWheelchairAccessible,
  }) async {
    try {
      isActionLoading.value = true;
      if (id == null || id.isEmpty) {
        final newBus = BusModel(
          id: 'bus_${DateTime.now().millisecondsSinceEpoch}',
          busNumber: busNumber,
          plateNumber: plateNumber,
          capacityTotal: capacityTotal,
          capacityOccupied: 0,
          assignedRouteId: assignedRouteId,
          assignedRouteName: assignedRouteName,
          driverName: driverName,
          status: status,
          lastUpdatedTime: 'Just now',
          currentLocationDescription: 'Multan Transport Depot',
          modelYear: modelYear,
          isAirConditioned: isAirConditioned,
          isWheelchairAccessible: isWheelchairAccessible,
        );
        final created = await _repository.addBus(newBus);
        buses.add(created);
        _setFeedback('Vehicle ${created.busNumber} added to fleet.');
      } else {
        final existing = buses.firstWhere((b) => b.id == id);
        final updated = existing.copyWith(
          busNumber: busNumber,
          plateNumber: plateNumber,
          capacityTotal: capacityTotal,
          assignedRouteId: assignedRouteId,
          assignedRouteName: assignedRouteName,
          driverName: driverName,
          status: status,
          modelYear: modelYear,
          isAirConditioned: isAirConditioned,
          isWheelchairAccessible: isWheelchairAccessible,
        );
        final saved = await _repository.updateBus(updated);
        final idx = buses.indexWhere((b) => b.id == id);
        if (idx != -1) buses[idx] = saved;
        _setFeedback('Vehicle ${saved.busNumber} updated.');
      }
      await _refreshLogs();
      return true;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> toggleBusStatus(String busId, BusStatus status) async {
    try {
      isActionLoading.value = true;
      final updated = await _repository.toggleBusStatus(busId, status);
      final idx = buses.indexWhere((b) => b.id == busId);
      if (idx != -1) buses[idx] = updated;
      _setFeedback('${updated.busNumber} status changed to ${status.label}.');
      await _refreshLogs();
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<bool> deleteBus(String busId) async {
    try {
      isActionLoading.value = true;
      final ok = await _repository.deleteBus(busId);
      if (ok) {
        buses.removeWhere((b) => b.id == busId);
        _setFeedback('Vehicle removed from active registry.');
        await _refreshLogs();
      }
      return ok;
    } finally {
      isActionLoading.value = false;
    }
  }

  // ── Routes & Stops CRUD ───────────────────────────────────────────────────
  Future<bool> saveRoute({
    required String? id,
    required String name,
    required String identifier,
    required String schedule,
    required String operatingHours,
    required String description,
    required double totalDistanceKm,
    required int estimatedLoopDurationMins,
  }) async {
    try {
      isActionLoading.value = true;
      if (id == null || id.isEmpty) {
        final newRoute = RouteModel(
          id: 'rt_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          identifier: identifier,
          schedule: schedule,
          operatingHours: operatingHours,
          description: description,
          activeBusNumber: 'Unassigned',
          totalDistanceKm: totalDistanceKm,
          estimatedLoopDurationMins: estimatedLoopDurationMins,
          stops: const [],
        );
        final created = await _repository.addRoute(newRoute);
        routes.add(created);
        _setFeedback('Route "${created.name}" created.');
      } else {
        final existing = routes.firstWhere((r) => r.id == id);
        final updated = existing.copyWith(
          name: name,
          identifier: identifier,
          schedule: schedule,
          operatingHours: operatingHours,
          description: description,
          totalDistanceKm: totalDistanceKm,
          estimatedLoopDurationMins: estimatedLoopDurationMins,
        );
        final saved = await _repository.updateRoute(updated);
        final idx = routes.indexWhere((r) => r.id == id);
        if (idx != -1) routes[idx] = saved;
        _setFeedback('Route "${saved.name}" updated.');
      }
      await _refreshLogs();
      return true;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<bool> deleteRoute(String routeId) async {
    try {
      isActionLoading.value = true;
      final ok = await _repository.deleteRoute(routeId);
      if (ok) {
        routes.removeWhere((r) => r.id == routeId);
        _setFeedback('Route removed from active topology.');
        await _refreshLogs();
      }
      return ok;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> addStopToRoute({
    required String routeId,
    required String name,
    required String scheduledTime,
    required String landmark,
  }) async {
    try {
      isActionLoading.value = true;
      final stop = StopModel(
        id: 'stp_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        scheduledTime: scheduledTime,
        estimatedTime: scheduledTime,
        status: StopStatus.upcoming,
        order: 0,
        landmark: landmark,
      );
      final updatedRoute = await _repository.addStop(routeId, stop);
      final idx = routes.indexWhere((r) => r.id == routeId);
      if (idx != -1) routes[idx] = updatedRoute;
      editingRoute.value = updatedRoute;
      _setFeedback('Stop "$name" added to route.');
      await _refreshLogs();
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> deleteStopFromRoute(String routeId, String stopId) async {
    try {
      isActionLoading.value = true;
      final updatedRoute = await _repository.deleteStop(routeId, stopId);
      final idx = routes.indexWhere((r) => r.id == routeId);
      if (idx != -1) routes[idx] = updatedRoute;
      editingRoute.value = updatedRoute;
      _setFeedback('Stop removed from route sequence.');
      await _refreshLogs();
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> reorderRouteStops(String routeId, int oldIdx, int newIdx) async {
    final updatedRoute = await _repository.reorderStops(
      routeId,
      oldIdx,
      newIdx,
    );
    final idx = routes.indexWhere((r) => r.id == routeId);
    if (idx != -1) routes[idx] = updatedRoute;
    editingRoute.value = updatedRoute;
    _setFeedback('Stop sequence reordered.');
    await _refreshLogs();
  }

  // ── Dispatcher Assignments ────────────────────────────────────────────────
  Future<bool> assignDriverToBus({
    required String driverName,
    required String busId,
  }) async {
    try {
      isActionLoading.value = true;
      await _repository.assignDriverToBus(driverName: driverName, busId: busId);
      final bList = await _repository.getBuses();
      buses.assignAll(bList);
      _setFeedback('Driver "$driverName" assigned to vehicle.');
      await _refreshLogs();
      return true;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<bool> assignBusToRoute({
    required String busId,
    required String routeId,
  }) async {
    try {
      isActionLoading.value = true;
      await _repository.assignBusToRoute(busId: busId, routeId: routeId);
      final bList = await _repository.getBuses();
      final rList = await _repository.getRoutes();
      buses.assignAll(bList);
      routes.assignAll(rList);
      _setFeedback('Vehicle assigned to route successfully.');
      await _refreshLogs();
      return true;
    } catch (e) {
      Get.snackbar(
        'Assignment Blocked',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<bool> assignStudentToRoute({
    required String studentIdentifier,
    required String routeId,
  }) async {
    try {
      isActionLoading.value = true;
      await _repository.assignStudentToRoute(
        studentIdentifier: studentIdentifier,
        routeId: routeId,
      );
      _setFeedback('Student transit pass assigned to route.');
      await _refreshLogs();
      return true;
    } finally {
      isActionLoading.value = false;
    }
  }

  // ── Fleet Issues ──────────────────────────────────────────────────────────
  Future<void> updateIssueStatus(
    String issueId,
    DriverIssueStatus status,
  ) async {
    try {
      isActionLoading.value = true;
      final updated = await _repository.updateIssueStatus(issueId, status);
      final idx = issues.indexWhere((i) => i.id == issueId);
      if (idx != -1) issues[idx] = updated;
      _setFeedback('Issue ${updated.id} marked as ${status.label}.');
      await _refreshLogs();
    } finally {
      isActionLoading.value = false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  void _setFeedback(String msg) {
    lastActionFeedback.value = msg;
    Get.snackbar(
      'Operational Update',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _refreshLogs() async {
    final logs = await _repository.getActivityLogs();
    activityLogs.assignAll(logs);
  }

  Future<void> signOut() async {
    await authController.signOut();
  }
}
