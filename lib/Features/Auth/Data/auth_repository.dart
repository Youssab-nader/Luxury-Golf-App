import 'package:luxury_golf_app/Features/Auth/Models/auth_session_model.dart';

/// Backend-agnostic authentication contract mapped to Apidog OpenAPI 3.1.0.
abstract class AuthRepository {
  /// Employee / Admin login via `POST /employee/login` then `GET /employee`.
  Future<AuthSession> loginEmployee({
    required String email,
    required String password,
  });

  /// Customer Google login/signup via `GET /user/auth/google` (with optional
  /// local Google profile fallback when OAuth browser flow isn't used).
  Future<AuthSession> loginWithGoogle();

  /// Restores the currently authenticated session from saved JWT token via
  /// `GET /user` or `GET /employee`. Returns `null` if unauthenticated.
  Future<AuthSession?> restoreSession();

  /// Calls `GET /logout` and clears all locally stored session credentials.
  Future<void> logout();

  /// SuperAdmin creates employee via `POST /employee/signup`.
  Future<void> signupEmployee({
    required String empId,
    required String name,
    required String phone,
    required String email,
    required String password,
    required List<String> permissionIds,
  });
}
