import 'package:campusride/data/models/stop_model.dart';

/// Represents a designated shuttle route with its sequence of stops.
class RouteModel {
  const RouteModel({
    required this.id,
    required this.name,
    required this.identifier,
    required this.schedule,
    required this.stops,
    required this.activeBusNumber,
    required this.operatingHours,
    required this.description,
    this.totalDistanceKm = 8.4,
    this.estimatedLoopDurationMins = 35,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String identifier;
  final String schedule;
  final List<StopModel> stops;
  final String activeBusNumber;
  final String operatingHours;
  final String description;
  final double totalDistanceKm;
  final int estimatedLoopDurationMins;
  final bool isActive;

  int get totalStops => stops.length;

  StopModel? get currentStop {
    try {
      return stops.firstWhere((s) => s.isCurrent);
    } catch (_) {
      return stops.isNotEmpty ? stops.first : null;
    }
  }

  StopModel? get nextStopAfterCurrent {
    final idx = stops.indexWhere((s) => s.isCurrent);
    if (idx != -1 && idx + 1 < stops.length) {
      return stops[idx + 1];
    }
    return null;
  }

  RouteModel copyWith({
    String? id,
    String? name,
    String? identifier,
    String? schedule,
    List<StopModel>? stops,
    String? activeBusNumber,
    String? operatingHours,
    String? description,
    double? totalDistanceKm,
    int? estimatedLoopDurationMins,
    bool? isActive,
  }) {
    return RouteModel(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      schedule: schedule ?? this.schedule,
      stops: stops ?? this.stops,
      activeBusNumber: activeBusNumber ?? this.activeBusNumber,
      operatingHours: operatingHours ?? this.operatingHours,
      description: description ?? this.description,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      estimatedLoopDurationMins:
          estimatedLoopDurationMins ?? this.estimatedLoopDurationMins,
      isActive: isActive ?? this.isActive,
    );
  }
}
