import 'package:campusride/data/models/user_model.dart';

class ParentStudent {
  const ParentStudent({
    required this.parentId,
    required this.student,
    required this.relationship,
    required this.busId,
    required this.pickup,
    required this.dropoff,
  });
  final String parentId;
  final UserModel student;
  String get studentId => student.id;
  final String relationship;
  final String busId;
  final String pickup;
  final String dropoff;
}

enum JourneyStatus {
  waiting('Waiting for Pickup'),
  pickedUp('Picked Up'),
  onTheWay('On the Way'),
  droppedOff('Dropped Off'),
  absent('Absent'),
  delayed('Trip Delayed'),
  noTrip('No Active Trip');

  const JourneyStatus(this.label);
  final String label;
}

class JourneyEvent {
  const JourneyEvent(
    this.studentId,
    this.tripId,
    this.status,
    this.at, {
    this.direction = 'Morning',
  });
  final String studentId;
  final String tripId;
  final JourneyStatus status;
  final DateTime at;
  final String direction;
}
