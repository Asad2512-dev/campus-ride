/// Status of a shuttle stop along a route.
enum StopStatus {
  completed,
  current,
  upcoming;

  String get label => switch (this) {
    StopStatus.completed => 'Departed',
    StopStatus.current => 'Next Stop',
    StopStatus.upcoming => 'Upcoming',
  };
}

/// Represents a designated shuttle pickup/dropoff stop.
class StopModel {
  const StopModel({
    required this.id,
    required this.name,
    required this.scheduledTime,
    required this.estimatedTime,
    required this.status,
    required this.order,
    this.landmark = '',
    this.passengerCount = 0,
  });

  final String id;
  final String name;
  final String scheduledTime;
  final String estimatedTime;
  final StopStatus status;
  final int order;
  final String landmark;
  final int passengerCount;

  bool get isCompleted => status == StopStatus.completed;
  bool get isCurrent => status == StopStatus.current;
  bool get isUpcoming => status == StopStatus.upcoming;

  StopModel copyWith({
    String? id,
    String? name,
    String? scheduledTime,
    String? estimatedTime,
    StopStatus? status,
    int? order,
    String? landmark,
    int? passengerCount,
  }) {
    return StopModel(
      id: id ?? this.id,
      name: name ?? this.name,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      status: status ?? this.status,
      order: order ?? this.order,
      landmark: landmark ?? this.landmark,
      passengerCount: passengerCount ?? this.passengerCount,
    );
  }
}
