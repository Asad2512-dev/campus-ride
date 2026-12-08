import 'package:get/get.dart';
import 'package:campusride/data/models/parent_student.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/repositories/mock_auth_repository.dart';
import 'package:campusride/data/repositories/mock_driver_repository.dart';

/// Process-lifetime demo state. Survives route disposal and role switching.
/// This is NOT a backend authorization boundary or production persistence.
class DemoTransportStore {
  static final instance = DemoTransportStore();
  final driver = MockDriverRepository();
  final revision = 0.obs;
  final List<JourneyEvent> _events = [];
  final Map<String, List<NotificationModel>> _alerts = {};
  final Map<String, Set<String>> _readByUser = {};
  final Map<String, List<ComplaintModel>> _complaints = {};
  final Map<String, bool> preferences = {};
  final links = const [
    ParentStudent(
      parentId: 'usr_parent_01',
      student: MockAuthRepository.studentDemo,
      relationship: 'Guardian',
      busId: 'bus_04',
      pickup: 'North Residential Quad',
      dropoff: 'South Campus Loop Terminal',
    ),
    ParentStudent(
      parentId: 'usr_parent_01',
      student: UserModel(
        id: 'usr_student_02',
        name: 'Maya Rivera',
        email: 'maya.student@campusride.edu',
        role: UserRole.student,
        identifier: 'STU-2026-892',
        department: 'Biological Sciences',
      ),
      relationship: 'Guardian',
      busId: 'bus_04',
      pickup: 'Engineering & Tech Hall',
      dropoff: 'Science & Medical Complex',
    ),
  ];

  void requireRole(UserModel? actor, UserRole role) {
    if (actor == null || !actor.isActive || actor.role != role) {
      throw StateError('Access denied');
    }
  }

  List<ParentStudent> children(UserModel? actor) {
    requireRole(actor, UserRole.parent);
    return List.unmodifiable(links.where((l) => l.parentId == actor!.id));
  }

  ParentStudent child(UserModel? actor, String id) =>
      children(actor).firstWhere(
        (l) => l.studentId == id,
        orElse: () => throw StateError('Child is not linked to this parent'),
      );

  List<JourneyEvent> events(UserModel? actor, String id) {
    child(actor, id);
    return List.unmodifiable(_events.where((e) => e.studentId == id));
  }

  JourneyStatus status(UserModel? actor, String id, DriverTripModel? trip) {
    final history = events(
      actor,
      id,
    ).where((e) => e.tripId == trip?.id).toList();
    if (history.isNotEmpty &&
        [
          JourneyStatus.absent,
          JourneyStatus.droppedOff,
        ].contains(history.last.status)) {
      return history.last.status;
    }
    if (trip == null || trip.isCompleted) return JourneyStatus.noTrip;
    if (trip.isDelayed) return JourneyStatus.delayed;
    if (history.isNotEmpty) {
      return history.last.status == JourneyStatus.pickedUp &&
              trip.currentStopIndex > 2
          ? JourneyStatus.onTheWay
          : history.last.status;
    }
    return JourneyStatus.waiting;
  }

  List<ParentStudent> roster(UserModel? actor) {
    requireRole(actor, UserRole.driver);
    if (actor!.id != MockAuthRepository.driverDemo.id) return [];
    return List.unmodifiable(links.where((l) => l.busId == 'bus_04'));
  }

  Future<void> record(
    UserModel? actor,
    String studentId,
    JourneyStatus status,
  ) async {
    if (!roster(actor).any((l) => l.studentId == studentId)) {
      throw StateError('Student is not assigned to this driver');
    }
    final trip = await driver.getActiveTrip();
    if (!trip.isActive) throw StateError('Start the assigned trip first');
    final previous = _events
        .where((e) => e.studentId == studentId && e.tripId == trip.id)
        .toList();
    final last = previous.isEmpty ? null : previous.last.status;
    final allowed =
        status == JourneyStatus.pickedUp || status == JourneyStatus.absent
        ? last == null
        : status == JourneyStatus.droppedOff && last == JourneyStatus.pickedUp;
    if (!allowed) throw StateError('Invalid attendance transition');
    final at = DateTime.now();
    _events.add(JourneyEvent(studentId, trip.id, status, at));
    emit(
      studentId,
      status.label,
      'Driver recorded ${status.label.toLowerCase()}.',
      NotificationCategory.arrival,
    );
    revision.value++;
  }

  void emit(
    String id,
    String title,
    String message,
    NotificationCategory category,
  ) {
    final at = DateTime.now();
    (_alerts[id] ??= []).insert(
      0,
      NotificationModel(
        id: 'evt_${at.microsecondsSinceEpoch}_$id',
        title: title,
        message: message,
        timestamp: at.toLocal().toString().split('.').first,
        category: category,
        routeId: 'rt_blue_01',
      ),
    );
    revision.value++;
  }

  void tripNotice(String title, String message, NotificationCategory category) {
    for (final link in links) {
      emit(link.studentId, title, message, category);
    }
  }

  List<NotificationModel> _feed(UserModel actor, String studentId) =>
      List.unmodifiable(
        (_alerts[studentId] ?? []).map(
          (n) => n.copyWith(
            isRead: _readByUser[actor.id]?.contains(n.id) ?? false,
          ),
        ),
      );

  List<NotificationModel> alerts(UserModel? actor, String id) {
    child(actor, id);
    return _feed(actor!, id);
  }

  List<NotificationModel> studentAlerts(UserModel actor) {
    requireRole(actor, UserRole.student);
    return _feed(actor, actor.id);
  }

  void _markFeed(UserModel actor, String studentId, String? notificationId) {
    final read = _readByUser.putIfAbsent(actor.id, () => <String>{});
    for (final n in _alerts[studentId] ?? <NotificationModel>[]) {
      if (notificationId == null || n.id == notificationId) read.add(n.id);
    }
    revision.value++;
  }

  void markRead(UserModel? actor, String id, {String? notificationId}) {
    child(actor, id);
    _markFeed(actor!, id, notificationId);
  }

  void markStudentRead(UserModel actor, {String? notificationId}) {
    requireRole(actor, UserRole.student);
    _markFeed(actor, actor.id, notificationId);
  }

  List<ComplaintModel> complaints(UserModel? actor) {
    requireRole(actor, UserRole.parent);
    return List.unmodifiable(_complaints[actor!.id] ?? []);
  }

  void submit(
    UserModel? actor,
    String id,
    String category,
    String description,
  ) {
    final linked = child(actor, id);
    if (description.trim().length < 10) {
      throw ArgumentError('Please enter at least 10 characters');
    }
    (_complaints[actor!.id] ??= []).insert(
      0,
      ComplaintModel(
        id: 'PAR-${DateTime.now().microsecondsSinceEpoch}',
        category: category,
        subject: '${linked.student.name} • $category',
        description: description.trim(),
        submittedAt: DateTime.now().toString().split('.').first,
        status: ComplaintStatus.submitted,
        busNumber: 'Bus #04',
      ),
    );
    revision.value++;
  }

  List<ComplaintModel> adminComplaints(UserModel? actor) {
    requireRole(actor, UserRole.admin);
    return List.unmodifiable(_complaints.values.expand((v) => v));
  }

  void respond(
    UserModel? actor,
    String id,
    ComplaintStatus status,
    String response,
  ) {
    requireRole(actor, UserRole.admin);
    if (response.trim().isEmpty) throw ArgumentError('Enter a response');
    for (final list in _complaints.values) {
      final i = list.indexWhere((c) => c.id == id);
      if (i >= 0) {
        list[i] = list[i].copyWith(
          status: status,
          responseNote: response.trim(),
        );
      }
    }
    revision.value++;
  }
}
