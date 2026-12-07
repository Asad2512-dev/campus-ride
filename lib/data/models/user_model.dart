import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/user_role.dart';

/// User profile representation across the CampusRide app.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.status = AccountStatus.active,
    this.identifier = '',
    this.department = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final AccountStatus status;
  final String identifier;
  final String department;
  final String phone;

  bool get isActive => status == AccountStatus.active;
  bool get isPending => status == AccountStatus.pendingApproval;
  bool get isDisabled => status == AccountStatus.disabled;
  bool get isUnauthorized => status == AccountStatus.unauthorized;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'CR';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    AccountStatus? status,
    String? identifier,
    String? department,
    String? phone,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      identifier: identifier ?? this.identifier,
      department: department ?? this.department,
      phone: phone ?? this.phone,
    );
  }
}
