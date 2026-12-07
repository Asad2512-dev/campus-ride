import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/driver_duty_status.dart';
import 'package:campusride/data/models/driver_issue_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/route_model.dart';

/// Abstract contract for driver console operations and trip telemetry management.
abstract class DriverRepository {
  Future<BusModel> getAssignedVehicle();
  Future<RouteModel> getAssignedRoute();
  Future<DriverTripModel> getActiveTrip();
  Future<List<DriverTripModel>> getTripHistory();
  Future<List<DriverIssueReportModel>> getIssueReports();
  Future<DriverTripModel> startTrip(String tripId);
  Future<DriverTripModel> endTrip(String tripId);
  Future<DriverTripModel> resetTrip(String tripId);
  Future<DriverTripModel> advanceStop(String tripId);
  Future<DriverIssueReportModel> submitIssueReport({
    required String category,
    required DriverIssueSeverity severity,
    required String title,
    required String description,
    required String vehicleNumber,
    required String location,
  });
  Future<void> setDutyStatus(DriverDutyStatus status);
}
