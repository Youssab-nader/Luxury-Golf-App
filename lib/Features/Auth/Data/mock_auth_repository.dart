import 'dart:convert';

import 'package:luxury_golf_app/Features/Auth/Data/auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Models/auth_session_model.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';

/// Offline mock auth repository for `--dart-define=USE_MOCK_API=true` & tests.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository._internal();
  static final MockAuthRepository instance = MockAuthRepository._internal();

  AuthSession? _session;

  @override
  Future<AuthSession> loginEmployee({
    required String email,
    required String password,
  }) async {
    final session = AuthSession(
      token: 'mock-employee-jwt',
      role: AuthRole.employee,
      id: 'EMP-001',
      empId: 'EMP-001',
      name: 'Admin User',
      email: email.trim(),
      phone: '01012345678',
      permissionCodes: const ['manageCars', 'manageRents', 'manageEmployees'],
    );
    _session = session;
    await _saveLocal(session);
    return session;
  }

  @override
  Future<AuthSession> loginWithGoogle() async {
    final session = const AuthSession(
      token: 'mock-user-jwt',
      role: AuthRole.user,
      id: 'CUST-001',
      name: 'Ahmed Hassan',
      email: 'ahmed@example.com',
      phone: '01012345678',
    );
    _session = session;
    await _saveLocal(session);
    return session;
  }

  @override
  Future<AuthSession?> restoreSession() async => _session;

  @override
  Future<void> logout() async {
    _session = null;
    try {
      final prefs = PreferencesManager();
      await prefs.remove(key: AppKeysConfig.authTokenKey);
      await prefs.remove(key: AppKeysConfig.userRoleKey);
      await prefs.remove(key: AppKeysConfig.userDataKey);
      await prefs.remove(key: AppKeysConfig.userNameKey);
    } catch (_) {}
  }

  @override
  Future<void> signupEmployee({
    required String empId,
    required String name,
    required String phone,
    required String email,
    required String password,
    required List<String> permissionIds,
  }) async {}

  Future<void> _saveLocal(AuthSession session) async {
    try {
      final prefs = PreferencesManager();
      await prefs.setString(
        key: AppKeysConfig.authTokenKey,
        value: session.token ?? '',
      );
      await prefs.setString(
        key: AppKeysConfig.userRoleKey,
        value: session.role.value,
      );
      await prefs.setString(
        key: AppKeysConfig.userNameKey,
        value: session.name,
      );
      await prefs.setString(
        key: AppKeysConfig.userEmailKey,
        value: session.email,
      );
      await prefs.setString(
        key: AppKeysConfig.userDataKey,
        value: jsonEncode({
          AppKeysConfig.userNameKey: session.name,
          AppKeysConfig.userEmailKey: session.email,
          AppKeysConfig.userPhoneNumKey: session.phone,
          AppKeysConfig.userIsLoginedKey: true,
          AppKeysConfig.userPhotoUrlKey: session.photoUrl,
          AppKeysConfig.userPasswordKey: '',
        }),
      );
    } catch (_) {}
  }
}
