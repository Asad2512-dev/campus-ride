import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/complaint_model.dart';
import 'package:campusride/data/models/notification_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/trip_model.dart';
import 'package:campusride/data/models/user_model.dart';

/// Abstract contract for student transit queries and mock operations.
abstract class StudentRepository {
  Future<BusModel> getAssignedBus();
  Future<RouteModel> getAssignedRoute();
  Future<List<NotificationModel>> getNotifications();
  Future<void> markNotificationAsRead(String id);
  Future<void> markAllNotificationsAsRead();
  Future<List<TripModel>> getTrips();
  Future<List<ComplaintModel>> getComplaints();
  Future<ComplaintModel> submitComplaint({
    required String category,
    required String subject,
    required String description,
    String? busNumber,
  });
  Future<UserModel> updateStudentProfile(UserModel updated);
}
