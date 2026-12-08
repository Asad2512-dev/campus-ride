import 'package:flutter/material.dart';

/// Supported user roles within the CampusRide system.
enum UserRole {
  student,
  parent,
  driver,
  admin;

  String get displayName => switch (this) {
    UserRole.student => 'Student',
    UserRole.parent => 'Parent',
    UserRole.driver => 'Driver',
    UserRole.admin => 'Campus Admin',
  };

  String get shortLabel => switch (this) {
    UserRole.student => 'Student',
    UserRole.parent => 'Parent',
    UserRole.driver => 'Driver',
    UserRole.admin => 'Admin',
  };

  String get description => switch (this) {
    UserRole.parent =>
      "Track your child's shuttle, monitor travel safety and receive trip updates.",
    UserRole.student =>
      'Track campus shuttles, check stop schedules, and bookmark favorite routes.',
    UserRole.driver =>
      'Broadcast live location, monitor assigned route, and report delay statuses.',
    UserRole.admin =>
      'Manage shuttle fleet, monitor active lines, and oversee campus transit operations.',
  };

  IconData get icon => switch (this) {
    UserRole.student => Icons.school_outlined,
    UserRole.parent => Icons.family_restroom_outlined,
    UserRole.driver => Icons.directions_bus_outlined,
    UserRole.admin => Icons.admin_panel_settings_outlined,
  };

  IconData get activeIcon => switch (this) {
    UserRole.student => Icons.school_rounded,
    UserRole.parent => Icons.family_restroom_rounded,
    UserRole.driver => Icons.directions_bus_rounded,
    UserRole.admin => Icons.admin_panel_settings_rounded,
  };
}
