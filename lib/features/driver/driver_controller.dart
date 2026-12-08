import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_duty_status.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/repositories/driver_repository.dart';
import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Central state management for the entire Driver experience.
class DriverController extends GetxController {
  DriverController({DriverRepository? repository})
    : _repository = repository ?? DemoTransportStore.instance.driver;

  final DriverRepository _repository;
  final AuthController authController = Get.find<AuthController>();

  // Bottom navigation tab (0: Home, 1: Active Trip, 2: History)
  final RxInt currentTabIndex = 0.obs;

  // Domain data
  final Rxn<BusModel> assignedVehicle = Rxn<BusModel>();
  final Rxn<RouteModel> assignedRoute = Rxn<RouteModel>();
  final Rxn<DriverTripModel> activeTrip = Rxn<DriverTripModel>();
  final RxList<DriverTripModel> tripHistory = <DriverTripModel>[].obs;
  final RxList<DriverIssueReportModel> issueReports =
      <DriverIssueReportModel>[].obs;

  // Duty status
  final Rx<DriverDutyStatus> dutyStatus = DriverDutyStatus.onDuty.obs;

  // Loading flags
  final RxBool isLoading = false.obs;
  final RxBool isTripActionLoading = false.obs;
  final RxBool isEndingTripConfirm = false.obs;

  // Telemetry simulation
  final RxString lastGpsPing = 'Just now (4s ago)'.obs;
  final RxInt elapsedMinutes = 14.obs;

  // Issue reporting form state
  final RxBool isSubmittingIssue = false.obs;
  final RxBool issueSuccess = false.obs;
  final RxString lastSubmittedIssueId = ''.obs;

  UserModel? get currentUser => authController.currentUser.value;

  @override
  void onInit() {
    super.onInit();
    loadDriverData();
  }

  Future<void> loadDriverData() async {
    try {
      isLoading.value = true;
      final results = await Future.wait([
        _repository.getAssignedVehicle(),
        _repository.getAssignedRoute(),
        _repository.getActiveTrip(),
        _repository.getTripHistory(),
        _repository.getIssueReports(),
      ]);

      assignedVehicle.value = results[0] as BusModel;
      assignedRoute.value = results[1] as RouteModel;
      activeTrip.value = results[2] as DriverTripModel;
      tripHistory.assignAll(results[3] as List<DriverTripModel>);
      issueReports.assignAll(results[4] as List<DriverIssueReportModel>);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void goToHome() => currentTabIndex.value = 0;
  void goToActiveTrip() => currentTabIndex.value = 1;
  void goToHistory() => currentTabIndex.value = 2;

  void goToAssignedRoute() {
    Get.toNamed(AppRoutes.driverRoute);
  }

  void goToReportIssue() {
    Get.toNamed(AppRoutes.driverReportIssue);
  }

  // ── Duty Status ────────────────────────────────────────────────────────────
  void setDutyStatus(DriverDutyStatus status) {
    dutyStatus.value = status;
    _repository.setDutyStatus(status);
  }

  // ── Trip State Machine ─────────────────────────────────────────────────────
  /// Start trip: changes state from notStarted to active
  Future<void> startTrip() async {
    final trip = activeTrip.value;
    if (trip == null || !trip.isNotStarted) return;

    try {
      isTripActionLoading.value = true;
      final updated = await _repository.startTrip(trip.id);
      activeTrip.value = updated;
      DemoTransportStore.instance.tripNotice(
        'Trip started',
        'Bus #04 has started its assigned trip.',
        NotificationCategory.announcement,
      );
      elapsedMinutes.value = 1;
      isEndingTripConfirm.value = false;

      Get.snackbar(
        'Trip Started',
        'Broadcasting live GPS telemetry for ${updated.routeName}.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isTripActionLoading.value = false;
    }
  }

  /// Initiates inline end trip confirmation
  void showEndTripConfirmation() {
    isEndingTripConfirm.value = true;
  }

  void cancelEndTrip() {
    isEndingTripConfirm.value = false;
  }

  /// Confirms and completes the trip: changes state from active to completed
  Future<void> confirmEndTrip() async {
    final trip = activeTrip.value;
    if (trip == null || !trip.isActive) return;

    try {
      isTripActionLoading.value = true;
      final completed = await _repository.endTrip(trip.id);
      activeTrip.value = completed;
      DemoTransportStore.instance.tripNotice(
        'Trip completed',
        'Assigned shuttle run has ended. Check recorded attendance.',
        NotificationCategory.announcement,
      );
      isEndingTripConfirm.value = false;

      // Refresh history list
      final hist = await _repository.getTripHistory();
      tripHistory.assignAll(hist);

      Get.snackbar(
        'Trip Completed',
        'Trip data and telemetry archived to history.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isTripActionLoading.value = false;
    }
  }

  /// Resets trip back to notStarted for easy testing/looping
  Future<void> resetTripForDemo() async {
    final trip = activeTrip.value;
    if (trip == null) return;

    try {
      isTripActionLoading.value = true;
      final reset = await _repository.resetTrip(trip.id);
      activeTrip.value = reset;
      isEndingTripConfirm.value = false;
      elapsedMinutes.value = 0;
    } finally {
      isTripActionLoading.value = false;
    }
  }

  /// Advances to the next stop along the route
  Future<void> advanceToNextStop() async {
    final trip = activeTrip.value;
    if (trip == null || !trip.isActive) return;

    final updated = await _repository.advanceStop(trip.id);
    activeTrip.value = updated;
    DemoTransportStore.instance.tripNotice(
      'Bus approaching pickup stop',
      'Bus #04 is approaching the next route stop (demo).',
      NotificationCategory.arrival,
    );
  }

  // ── Issue Reporting ────────────────────────────────────────────────────────
  Future<bool> submitIssueReport({
    required String category,
    required DriverIssueSeverity severity,
    required String title,
    required String description,
    required String vehicleNumber,
    required String location,
  }) async {
    try {
      isSubmittingIssue.value = true;

      final report = await _repository.submitIssueReport(
        category: category,
        severity: severity,
        title: title,
        description: description,
        vehicleNumber: vehicleNumber,
        location: location,
      );

      DemoTransportStore.instance.tripNotice(
        category.contains('Route')
            ? 'Route change'
            : 'Emergency or incident update',
        '$title: $description',
        NotificationCategory.serviceAlert,
      );
      issueReports.insert(0, report);
      lastSubmittedIssueId.value = report.id;
      issueSuccess.value = true;
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmittingIssue.value = false;
    }
  }

  void resetIssueForm() {
    issueSuccess.value = false;
    lastSubmittedIssueId.value = '';
  }

  Future<void> signOut() async {
    await authController.signOut();
  }
}
