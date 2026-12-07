import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:campusride/app/routes/app_routes.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/trip_model.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/repositories/mock_student_repository.dart';
import 'package:campusride/data/repositories/student_repository.dart';
import 'package:campusride/features/auth/auth_controller.dart';

/// Simulation modes for the live tracking canvas
enum TrackingState {
  live,
  simulated,
  staleLocation,
  locationUnavailable,
  loading;

  String get label => switch (this) {
    TrackingState.live => 'Live Telemetry',
    TrackingState.simulated => 'Simulation',
    TrackingState.staleLocation => 'Stale GPS',
    TrackingState.locationUnavailable => 'No Signal',
    TrackingState.loading => 'Connecting',
  };
}

/// Central state management for the entire Student experience.
class StudentController extends GetxController {
  StudentController({StudentRepository? repository})
    : _repository = repository ?? MockStudentRepository();

  final StudentRepository _repository;
  final AuthController authController = Get.find<AuthController>();

  // Bottom navigation tab (0: Home, 1: Track, 2: Notifications, 3: Profile)
  final RxInt currentTabIndex = 0.obs;

  // Domain data
  final Rxn<BusModel> assignedBus = Rxn<BusModel>();
  final Rxn<RouteModel> assignedRoute = Rxn<RouteModel>();
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxList<TripModel> trips = <TripModel>[].obs;
  final RxList<ComplaintModel> complaints = <ComplaintModel>[].obs;

  // Loading flags
  final RxBool isLoading = false.obs;

  // Live bus tracking simulation states
  final Rx<TrackingState> trackingState = TrackingState.live.obs;
  final RxString lastUpdatedText = 'Just now (12s ago)'.obs;
  final RxInt etaMinutes = 3.obs;
  final RxInt recenterTrigger = 0.obs;

  // Notification category filter
  final Rx<NotificationCategory> selectedNotificationFilter =
      NotificationCategory.all.obs;

  // Complaint submission form state
  final RxBool isSubmittingComplaint = false.obs;
  final RxBool complaintSuccess = false.obs;
  final RxnString complaintError = RxnString();
  final RxString lastSubmittedTicketId = ''.obs;

  // Profile editable toggle & fields
  final RxBool isEditingProfile = false.obs;
  final RxString studentPhone = '+1 (555) 234-5678'.obs;
  final RxBool notifyDelays = true.obs;
  final RxBool notifyArrivals = true.obs;
  final RxBool smsAlerts = false.obs;

  UserModel? get currentUser => authController.currentUser.value;

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  List<NotificationModel> get filteredNotifications {
    final filter = selectedNotificationFilter.value;
    if (filter == NotificationCategory.all) return notifications;
    return notifications.where((n) => n.category == filter).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadStudentData();
  }

  Future<void> loadStudentData() async {
    try {
      isLoading.value = true;
      final results = await Future.wait([
        _repository.getAssignedBus(),
        _repository.getAssignedRoute(),
        _repository.getNotifications(),
        _repository.getTrips(),
        _repository.getComplaints(),
      ]);

      assignedBus.value = results[0] as BusModel;
      assignedRoute.value = results[1] as RouteModel;
      notifications.assignAll(results[2] as List<NotificationModel>);
      trips.assignAll(results[3] as List<TripModel>);
      complaints.assignAll(results[4] as List<ComplaintModel>);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void goToTrackTab() {
    currentTabIndex.value = 1;
  }

  void goToNotificationsTab() {
    currentTabIndex.value = 2;
  }

  void goToProfileTab() {
    currentTabIndex.value = 3;
  }

  void goToRouteStops() {
    Get.toNamed(AppRoutes.routesList);
  }

  void goToBusDetails() {
    Get.toNamed(AppRoutes.busDetails);
  }

  void goToTripStatus() {
    Get.toNamed(AppRoutes.tripStatus);
  }

  void goToComplaints() {
    Get.toNamed(AppRoutes.complaints);
  }

  // ── Tracking Controls ──────────────────────────────────────────────────────
  void setTrackingState(TrackingState state) {
    trackingState.value = state;
    if (state == TrackingState.staleLocation) {
      lastUpdatedText.value = '8 mins ago (Stale)';
    } else if (state == TrackingState.locationUnavailable) {
      lastUpdatedText.value = 'Signal Lost';
    } else {
      lastUpdatedText.value = 'Just now (12s ago)';
    }
  }

  void recenterMap() {
    recenterTrigger.value++;
    Get.snackbar(
      'Map Centered',
      'View aligned to Shuttle #04 live position.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  // ── Notification Operations ────────────────────────────────────────────────
  void setNotificationFilter(NotificationCategory category) {
    selectedNotificationFilter.value = category;
  }

  Future<void> markNotificationAsRead(String id) async {
    await _repository.markNotificationAsRead(id);
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    await _repository.markAllNotificationsAsRead();
    for (int i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(isRead: true);
    }
  }

  // ── Complaint Operations ───────────────────────────────────────────────────
  Future<bool> submitComplaintTicket({
    required String category,
    required String subject,
    required String description,
    String? busNumber,
  }) async {
    try {
      isSubmittingComplaint.value = true;
      complaintError.value = null;

      final ticket = await _repository.submitComplaint(
        category: category,
        subject: subject,
        description: description,
        busNumber: busNumber,
      );

      complaints.insert(0, ticket);
      lastSubmittedTicketId.value = ticket.id;
      complaintSuccess.value = true;
      return true;
    } catch (e) {
      complaintError.value = 'Failed to submit complaint. Please retry.';
      return false;
    } finally {
      isSubmittingComplaint.value = false;
    }
  }

  void resetComplaintForm() {
    complaintSuccess.value = false;
    complaintError.value = null;
    lastSubmittedTicketId.value = '';
  }

  // ── Profile Operations ─────────────────────────────────────────────────────
  void toggleEditProfile() {
    isEditingProfile.value = !isEditingProfile.value;
  }

  void updatePhone(String newPhone) {
    studentPhone.value = newPhone;
    isEditingProfile.value = false;
  }

  Future<void> signOut() async {
    await authController.signOut();
  }
}
