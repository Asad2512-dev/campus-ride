import 'package:campusride/core/constants/app_durations.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/models/trip_model.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/repositories/student_repository.dart';

/// In-memory mock implementation of student transit data queries.
class MockStudentRepository implements StudentRepository {
  MockStudentRepository() {
    _initializeData();
  }

  late BusModel _assignedBus;
  late RouteModel _assignedRoute;
  final List<NotificationModel> _notifications = [];
  final List<TripModel> _trips = [];
  final List<ComplaintModel> _complaints = [];

  void _initializeData() {
    _assignedBus = const BusModel(
      id: 'bus_04',
      busNumber: 'Bus #04',
      plateNumber: 'CP-SH-404',
      capacityTotal: 36,
      capacityOccupied: 18,
      assignedRouteId: 'rt_blue_01',
      assignedRouteName: 'Blue Line Shuttle',
      driverName: 'Marcus Vance',
      status: BusStatus.onRoute,
      lastUpdatedTime: 'Just now (12s ago)',
      currentLocationDescription: 'Between North Quad and Student Union',
      speedKmH: 26.5,
      fuelLevelPercent: 84,
      modelYear: '2024 Lion Electric Transit',
      isAirConditioned: true,
      isWheelchairAccessible: true,
    );

    _assignedRoute = const RouteModel(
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
          scheduledTime: '08:24 AM',
          estimatedTime: 'Departed 08:24 AM',
          status: StopStatus.completed,
          order: 1,
          landmark: 'Dorm Tower A Entrance',
          passengerCount: 14,
        ),
        StopModel(
          id: 'stp_02',
          name: 'Engineering & Tech Hall',
          scheduledTime: '08:28 AM',
          estimatedTime: 'Departed 08:29 AM',
          status: StopStatus.completed,
          order: 2,
          landmark: 'Robotics Wing Bay',
          passengerCount: 8,
        ),
        StopModel(
          id: 'stp_03',
          name: 'University Library Plaza',
          scheduledTime: '08:33 AM',
          estimatedTime: 'Arriving in 3 min',
          status: StopStatus.current,
          order: 3,
          landmark: 'Central Clocktower Steps',
          passengerCount: 12,
        ),
        StopModel(
          id: 'stp_04',
          name: 'Student Union Hub',
          scheduledTime: '08:38 AM',
          estimatedTime: '08:38 AM (On Time)',
          status: StopStatus.upcoming,
          order: 4,
          landmark: 'Bay 2 Main Shelter',
          passengerCount: 16,
        ),
        StopModel(
          id: 'stp_05',
          name: 'Science & Medical Complex',
          scheduledTime: '08:44 AM',
          estimatedTime: '08:44 AM (On Time)',
          status: StopStatus.upcoming,
          order: 5,
          landmark: 'Research Pavilion East',
          passengerCount: 5,
        ),
        StopModel(
          id: 'stp_06',
          name: 'Athletics & Recreation Center',
          scheduledTime: '08:50 AM',
          estimatedTime: '08:50 AM (On Time)',
          status: StopStatus.upcoming,
          order: 6,
          landmark: 'Fieldhouse North Gate',
          passengerCount: 7,
        ),
        StopModel(
          id: 'stp_07',
          name: 'South Campus Loop Terminal',
          scheduledTime: '08:56 AM',
          estimatedTime: '08:56 AM (On Time)',
          status: StopStatus.upcoming,
          order: 7,
          landmark: 'South Commuter Bay',
          passengerCount: 0,
        ),
      ],
    );

    _notifications.addAll([
      const NotificationModel(
        id: 'notif_01',
        title: 'Blue Line Construction Detour',
        message:
            'Shuttle detouring via University Blvd due to utility work. Estimated delay +3 minutes.',
        timestamp: '8 mins ago',
        category: NotificationCategory.delay,
        isRead: false,
        routeId: 'rt_blue_01',
      ),
      const NotificationModel(
        id: 'notif_02',
        title: 'Shuttle #04 Approaching Library Plaza',
        message:
            'Your assigned shuttle is 3 minutes away from University Library Plaza stop.',
        timestamp: '15 mins ago',
        category: NotificationCategory.arrival,
        isRead: false,
        routeId: 'rt_blue_01',
      ),
      const NotificationModel(
        id: 'notif_03',
        title: 'Extended Evening Service for Finals',
        message:
            'Shuttle frequencies will operate every 8 minutes until midnight through Friday.',
        timestamp: '1 hour ago',
        category: NotificationCategory.serviceAlert,
        isRead: true,
      ),
      const NotificationModel(
        id: 'notif_04',
        title: 'Weekend Maintenance Advisory',
        message:
            'Fleet inspection scheduled this Saturday 6 AM - 9 AM. Gold Line will handle all cross-campus transfers.',
        timestamp: 'Yesterday',
        category: NotificationCategory.announcement,
        isRead: true,
      ),
    ]);

    _trips.addAll([
      const TripModel(
        id: 'trp_01',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        pickupStop: 'University Library Plaza',
        destinationStop: 'Student Union Hub',
        scheduledDeparture: '08:33 AM',
        estimatedOrActualTime: 'Arriving in 3 min (08:33 AM)',
        state: TripState.active,
        date: 'Today, Oct 24',
        driverName: 'Marcus Vance',
        platformOrBay: 'Clocktower Bay',
        etaMinutes: 3,
      ),
      const TripModel(
        id: 'trp_02',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        pickupStop: 'Student Union Hub',
        destinationStop: 'North Residential Quad',
        scheduledDeparture: '04:45 PM',
        estimatedOrActualTime: 'Scheduled • On Time',
        state: TripState.upcoming,
        date: 'Today, Oct 24',
        driverName: 'Marcus Vance',
        platformOrBay: 'Bay 2',
        etaMinutes: 120,
      ),
      const TripModel(
        id: 'trp_03',
        routeName: 'Blue Line Shuttle',
        busNumber: 'Bus #04',
        pickupStop: 'North Residential Quad',
        destinationStop: 'Engineering & Tech Hall',
        scheduledDeparture: '08:24 AM',
        estimatedOrActualTime: 'Completed at 08:29 AM',
        state: TripState.completed,
        date: 'Today, Oct 24',
        driverName: 'Marcus Vance',
        platformOrBay: 'Dorm Tower Bay',
        etaMinutes: 0,
      ),
    ]);

    _complaints.addAll([
      const ComplaintModel(
        id: 'CMP-2026-104',
        category: 'Punctuality / Delay',
        subject: 'Morning bottleneck at North Quad',
        description:
            'The 8:15 AM bus arrived 9 minutes late causing several students to miss first period lectures.',
        submittedAt: 'Oct 22, 2026',
        status: ComplaintStatus.resolved,
        busNumber: 'Bus #04',
        responseNote:
            'Resolved: Operations dispatched an additional standby vehicle during the 8:00–8:30 AM peak rush.',
      ),
      const ComplaintModel(
        id: 'CMP-2026-109',
        category: 'Vehicle Maintenance',
        subject: 'Rear door sensor slow to open',
        description:
            'Rear exit door on vehicle #04 took repeated button presses to disengage at Engineering Hall.',
        submittedAt: 'Oct 23, 2026',
        status: ComplaintStatus.inReview,
        busNumber: 'Bus #04',
        responseNote:
            'Ticket forwarded to Depot Maintenance. Scheduled for door sensor calibration tonight.',
      ),
    ]);
  }

  @override
  Future<BusModel> getAssignedBus() async {
    await Future.delayed(AppDurations.fast);
    return _assignedBus;
  }

  @override
  Future<RouteModel> getAssignedRoute() async {
    await Future.delayed(AppDurations.fast);
    return _assignedRoute;
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    await Future.delayed(AppDurations.fast);
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markNotificationAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllNotificationsAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  @override
  Future<List<TripModel>> getTrips() async {
    await Future.delayed(AppDurations.fast);
    return List.unmodifiable(_trips);
  }

  @override
  Future<List<ComplaintModel>> getComplaints() async {
    await Future.delayed(AppDurations.fast);
    return List.unmodifiable(_complaints);
  }

  @override
  Future<ComplaintModel> submitComplaint({
    required String category,
    required String subject,
    required String description,
    String? busNumber,
  }) async {
    await Future.delayed(AppDurations.normal);

    final newTicket = ComplaintModel(
      id: 'CMP-2026-${_complaints.length + 110}',
      category: category,
      subject: subject,
      description: description,
      submittedAt: 'Just now',
      status: ComplaintStatus.submitted,
      busNumber: busNumber?.isNotEmpty == true ? busNumber : 'Bus #04',
      responseNote:
          'Submitted to Campus Transit Support. Our team reviews tickets within 24 business hours.',
    );

    _complaints.insert(0, newTicket);
    return newTicket;
  }

  @override
  Future<UserModel> updateStudentProfile(UserModel updated) async {
    await Future.delayed(AppDurations.fast);
    return updated;
  }
}
