import 'package:campusride/core/constants/app_durations.dart';
import 'package:campusride/data/models/account_status.dart';
import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';
import 'package:campusride/data/repositories/auth_repository.dart';

/// In-memory mock authentication repository.
/// Provides deterministic, offline-friendly authentication states for prototyping.
class MockAuthRepository implements AuthRepository {
  UserModel? _currentUser;

  // Preset demo accounts covering all roles and status variations
  static const UserModel studentDemo = UserModel(
    id: 'usr_student_01',
    name: 'Alex Rivera',
    email: 'alex.student@campusride.edu',
    role: UserRole.student,
    status: AccountStatus.active,
    identifier: 'STU-2026-891',
    department: 'Undergraduate • Computer Science',
    phone: '+1 (555) 234-5678',
  );

  static const UserModel parentDemo = UserModel(
    id: 'usr_parent_01',
    name: 'Jamie Rivera',
    email: 'jamie.parent@campusride.edu',
    role: UserRole.parent,
    identifier: 'PAR-2026-001',
    phone: '+1 (555) 234-5600',
  );

  static const UserModel driverDemo = UserModel(
    id: 'usr_driver_01',
    name: 'Marcus Vance',
    email: 'marcus.driver@campusride.edu',
    role: UserRole.driver,
    status: AccountStatus.active,
    identifier: 'DRV-401-B',
    department: 'Fleet Operations • Route Blue #4',
    phone: '+1 (555) 345-6789',
  );

  static const UserModel adminDemo = UserModel(
    id: 'usr_admin_01',
    name: 'Dr. Clara Chen',
    email: 'clara.admin@campusride.edu',
    role: UserRole.admin,
    status: AccountStatus.active,
    identifier: 'ADM-DIR-01',
    department: 'Transportation & Logistics Office',
    phone: '+1 (555) 456-7890',
  );

  static const UserModel pendingDemo = UserModel(
    id: 'usr_pending_01',
    name: 'Jordan Lee',
    email: 'jordan.pending@campusride.edu',
    role: UserRole.student,
    status: AccountStatus.pendingApproval,
    identifier: 'STU-APP-903',
    department: 'Incoming Graduate • Mechanical Eng.',
    phone: '+1 (555) 567-8901',
  );

  static const UserModel disabledDemo = UserModel(
    id: 'usr_disabled_01',
    name: 'Sam Taylor',
    email: 'sam.disabled@campusride.edu',
    role: UserRole.driver,
    status: AccountStatus.disabled,
    identifier: 'DRV-SUSP-12',
    department: 'Fleet Services (Deactivated)',
    phone: '+1 (555) 678-9012',
  );

  static const UserModel unauthorizedDemo = UserModel(
    id: 'usr_unauth_01',
    name: 'Guest Visitor',
    email: 'visitor.guest@campusride.edu',
    role: UserRole.student,
    status: AccountStatus.unauthorized,
    identifier: 'VIS-EXT-88',
    department: 'Unregistered Campus Domain',
    phone: '+1 (555) 789-0123',
  );

  @override
  List<UserModel> get demoUsers => const [
    studentDemo,
    parentDemo,
    driverDemo,
    adminDemo,
    pendingDemo,
    disabledDemo,
    unauthorizedDemo,
  ];

  @override
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    await Future.delayed(AppDurations.normal);

    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    if (cleanEmail.isEmpty) {
      throw const AuthException('Please enter your university email.');
    }

    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw const AuthException('Please enter a valid email address.');
    }

    if (cleanPassword.isEmpty) {
      throw const AuthException('Please enter your password.');
    }

    if (cleanPassword.length < 6) {
      throw const AuthException(
        'Password is too short (must be at least 6 characters).',
      );
    }

    // Check against preset demo accounts
    for (final demo in demoUsers) {
      if (demo.email.toLowerCase() == cleanEmail) {
        _currentUser = demo;
        return demo;
      }
    }

    // Fallback: If custom email, infer role from prefix or default to student
    final UserRole role;
    if (cleanEmail.contains('driver')) {
      role = UserRole.driver;
    } else if (cleanEmail.contains('admin')) {
      role = UserRole.admin;
    } else {
      role = UserRole.student;
    }

    final user = UserModel(
      id: 'usr_custom_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanEmail.split('@').first.replaceAll('.', ' ').capitalizeWords(),
      email: cleanEmail,
      role: role,
      status: AccountStatus.active,
      identifier: 'STU-${DateTime.now().year}-GEN',
      department: 'University Campus Community',
    );

    _currentUser = user;
    return user;
  }

  @override
  Future<UserModel> signInWithDemoRole(UserRole role) async {
    await Future.delayed(AppDurations.fast);
    final user = switch (role) {
      UserRole.student => studentDemo,
      UserRole.parent => parentDemo,
      UserRole.driver => driverDemo,
      UserRole.admin => adminDemo,
    };
    _currentUser = user;
    return user;
  }

  @override
  Future<UserModel> signInWithDemoUser(UserModel user) async {
    await Future.delayed(AppDurations.fast);
    _currentUser = user;
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(AppDurations.normal);

    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      throw const AuthException('Please enter your registered email address.');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw const AuthException('Please enter a valid email address format.');
    }
    // Simulation succeeds deterministically
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(AppDurations.fast);
    _currentUser = null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    return _currentUser;
  }
}

extension _StringCapitalize on String {
  String capitalizeWords() {
    if (trim().isEmpty) return this;
    return split(' ')
        .map(
          (w) => w.isEmpty
              ? ''
              : '${w[0].toUpperCase()}${w.length > 1 ? w.substring(1) : ''}',
        )
        .join(' ');
  }
}
