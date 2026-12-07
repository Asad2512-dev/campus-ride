import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/stop_model.dart';
import 'package:campusride/data/models/user_model.dart';

/// Abstract contract for administrative fleet operations, asset management,
/// user access, route topology, and dispatch assignments.
abstract interface class AdminRepository {
  // Users
  Future<List<UserModel>> getUsers();
  Future<UserModel> addUser(UserModel user);
  Future<UserModel> updateUser(UserModel user);
  Future<bool> deleteUser(String userId);

  // Buses
  Future<List<BusModel>> getBuses();
  Future<BusModel> addBus(BusModel bus);
  Future<BusModel> updateBus(BusModel bus);
  Future<BusModel> toggleBusStatus(String busId, BusStatus status);
  Future<bool> deleteBus(String busId);

  // Routes & Stops
  Future<List<RouteModel>> getRoutes();
  Future<RouteModel> addRoute(RouteModel route);
  Future<RouteModel> updateRoute(RouteModel route);
  Future<bool> deleteRoute(String routeId);
  Future<RouteModel> addStop(String routeId, StopModel stop);
  Future<RouteModel> updateStop(String routeId, StopModel stop);
  Future<RouteModel> deleteStop(String routeId, String stopId);
  Future<RouteModel> reorderStops(String routeId, int oldIndex, int newIndex);

  // Assignments
  Future<void> assignDriverToBus({
    required String driverName,
    required String busId,
  });
  Future<void> assignBusToRoute({
    required String busId,
    required String routeId,
  });
  Future<void> assignStudentToRoute({
    required String studentIdentifier,
    required String routeId,
  });

  // Fleet & Activity
  Future<List<DriverTripModel>> getActiveTrips();
  Future<List<DriverIssueReportModel>> getServiceIssues();
  Future<DriverIssueReportModel> updateIssueStatus(
    String issueId,
    DriverIssueStatus status,
  );
  Future<List<String>> getActivityLogs();
  Future<void> logActivity(String action);
}
