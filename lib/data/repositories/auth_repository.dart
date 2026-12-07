import 'package:campusride/data/models/user_model.dart';
import 'package:campusride/data/models/user_role.dart';

/// Structured authentication exception.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Abstract contract for authentication operations.
/// This allows cleanly swapping MockAuthRepository with FirebaseAuth in future phases.
abstract class AuthRepository {
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<UserModel> signInWithDemoRole(UserRole role);

  Future<UserModel> signInWithDemoUser(UserModel user);

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();

  List<UserModel> get demoUsers;
}
