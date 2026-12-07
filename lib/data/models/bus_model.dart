import 'package:campusride/core/widgets/app_status_badge.dart';

/// Operational status of a campus shuttle bus.
enum BusStatus {
  onRoute,
  atTerminal,
  delayed,
  maintenance;

  String get label => switch (this) {
    BusStatus.onRoute => 'On Route',
    BusStatus.atTerminal => 'At Terminal',
    BusStatus.delayed => 'Delayed',
    BusStatus.maintenance => 'Maintenance',
  };

  StatusType get badgeType => switch (this) {
    BusStatus.onRoute => StatusType.success,
    BusStatus.atTerminal => StatusType.neutral,
    BusStatus.delayed => StatusType.warning,
    BusStatus.maintenance => StatusType.error,
  };
}

/// Detailed vehicle information for a shuttle.
class BusModel {
  const BusModel({
    required this.id,
    required this.busNumber,
    required this.plateNumber,
    required this.capacityTotal,
    required this.capacityOccupied,
    required this.assignedRouteId,
    required this.assignedRouteName,
    required this.driverName,
    required this.status,
    required this.lastUpdatedTime,
    required this.currentLocationDescription,
    this.speedKmH = 25.0,
    this.fuelLevelPercent = 82,
    this.modelYear = '2024 Blue Bird Electric',
    this.isAirConditioned = true,
    this.isWheelchairAccessible = true,
  });

  final String id;
  final String busNumber;
  final String plateNumber;
  final int capacityTotal;
  final int capacityOccupied;
  final String assignedRouteId;
  final String assignedRouteName;
  final String driverName;
  final BusStatus status;
  final String lastUpdatedTime;
  final String currentLocationDescription;
  final double speedKmH;
  final int fuelLevelPercent;
  final String modelYear;
  final bool isAirConditioned;
  final bool isWheelchairAccessible;

  int get availableSeats => capacityTotal - capacityOccupied;
  double get occupancyRatio =>
      capacityTotal > 0 ? capacityOccupied / capacityTotal : 0.0;

  String get occupancyDescription {
    if (occupancyRatio >= 0.9) return 'Full ($capacityOccupied/$capacityTotal)';
    if (occupancyRatio >= 0.6) {
      return 'Moderate ($capacityOccupied/$capacityTotal)';
    }
    return 'Low ($capacityOccupied/$capacityTotal seats)';
  }

  BusModel copyWith({
    String? id,
    String? busNumber,
    String? plateNumber,
    int? capacityTotal,
    int? capacityOccupied,
    String? assignedRouteId,
    String? assignedRouteName,
    String? driverName,
    BusStatus? status,
    String? lastUpdatedTime,
    String? currentLocationDescription,
    double? speedKmH,
    int? fuelLevelPercent,
    String? modelYear,
    bool? isAirConditioned,
    bool? isWheelchairAccessible,
  }) {
    return BusModel(
      id: id ?? this.id,
      busNumber: busNumber ?? this.busNumber,
      plateNumber: plateNumber ?? this.plateNumber,
      capacityTotal: capacityTotal ?? this.capacityTotal,
      capacityOccupied: capacityOccupied ?? this.capacityOccupied,
      assignedRouteId: assignedRouteId ?? this.assignedRouteId,
      assignedRouteName: assignedRouteName ?? this.assignedRouteName,
      driverName: driverName ?? this.driverName,
      status: status ?? this.status,
      lastUpdatedTime: lastUpdatedTime ?? this.lastUpdatedTime,
      currentLocationDescription:
          currentLocationDescription ?? this.currentLocationDescription,
      speedKmH: speedKmH ?? this.speedKmH,
      fuelLevelPercent: fuelLevelPercent ?? this.fuelLevelPercent,
      modelYear: modelYear ?? this.modelYear,
      isAirConditioned: isAirConditioned ?? this.isAirConditioned,
      isWheelchairAccessible:
          isWheelchairAccessible ?? this.isWheelchairAccessible,
    );
  }
}
