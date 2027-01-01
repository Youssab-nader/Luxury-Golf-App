import 'dart:convert';

import 'package:luxury_golf_app/Features/Auth/Data/auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Models/auth_session_model.dart';
import 'package:luxury_golf_app/Features/Auth/Sign_in/google_sign_in.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';
import 'package:luxury_golf_app/core/Network/api_client.dart';
import 'package:luxury_golf_app/core/Network/api_endpoints.dart';

/// Real HTTP authentication repository mapped to Apidog OpenAPI 3.1.0:
/// - `POST /employee/login` -> captures JWT (`Set-Cookie` or JSON body)
/// - `GET /employee` -> loads employee profile + permissions
/// - `GET /user/auth/google` -> customer Google OAuth (with native fallback)
/// - `GET /user` -> loads customer profile
/// - `GET /logout` -> removes server session & clears local token
/// - `POST /employee/signup` -> creates employee account
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    ApiClient? client,
    String? Function()? readToken,
    String? Function()? readRole,
    Future<void> Function(AuthSession session)? persistSession,
    Future<void> Function()? clearStorage,
    Future<bool> Function()? googleNativeFallback,
  }) : _client = client ?? ApiClient(),
       _readToken = readToken ?? _defaultReadToken,
       _readRole = readRole ?? _defaultReadRole,
       _persistSession = persistSession ?? _defaultPersistSession,
       _clearStorage = clearStorage ?? _defaultClearStorage,
       _googleNativeFallback = googleNativeFallback ?? _defaultGoogleFallback;

  final ApiClient _client;
  final String? Function() _readToken;
  final String? Function() _readRole;
  final Future<void> Function(AuthSession session) _persistSession;
  final Future<void> Function() _clearStorage;
  final Future<bool> Function() _googleNativeFallback;

  static String? _defaultReadToken() {
    try {
      return PreferencesManager().getString(key: AppKeysConfig.authTokenKey);
    } catch (_) {
      return null;
    }
  }

  static String? _defaultReadRole() {
    try {
      return PreferencesManager().getString(key: AppKeysConfig.userRoleKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _defaultPersistSession(AuthSession session) async {
    final prefs = PreferencesManager();
    if (session.token != null && session.token!.trim().isNotEmpty) {
      await prefs.setString(
        key: AppKeysConfig.authTokenKey,
        value: session.token!.trim(),
      );
    }
    await prefs.setString(
      key: AppKeysConfig.userRoleKey,
      value: session.role.value,
    );
    await prefs.setString(key: AppKeysConfig.userIdKey, value: session.id);
    await prefs.setString(key: AppKeysConfig.userNameKey, value: session.name);
    await prefs.setString(
      key: AppKeysConfig.userEmailKey,
      value: session.email,
    );
    if (session.phone != null) {
      await prefs.setString(
        key: AppKeysConfig.userPhoneNumKey,
        value: session.phone!,
      );
    }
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
  }

  static Future<void> _defaultClearStorage() async {
    final prefs = PreferencesManager();
    await prefs.remove(key: AppKeysConfig.authTokenKey);
    await prefs.remove(key: AppKeysConfig.userRoleKey);
    await prefs.remove(key: AppKeysConfig.userIdKey);
    await prefs.remove(key: AppKeysConfig.userNameKey);
    await prefs.remove(key: AppKeysConfig.userEmailKey);
    await prefs.remove(key: AppKeysConfig.userPhoneNumKey);
    await prefs.remove(key: AppKeysConfig.userDataKey);
  }

  static Future<bool> _defaultGoogleFallback() => SigninWithGoogle().signIn();

  String? _extractTokenFromBody(dynamic body) {
    if (body is Map<String, dynamic>) {
      for (final key in ['token', 'accessToken', 'jwt']) {
        final v = body[key];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
    }
    return null;
  }

  @override
  Future<AuthSession> loginEmployee({
    required String email,
    required String password,
  }) async {
    final loginRes = await _client.post(
      ApiEndpoints.employeeLogin,
      body: {'email': email.trim(), 'password': password},
    );

    // JWT may come via Set-Cookie header (already saved by ApiClient) or JSON body.
    final bodyToken = _extractTokenFromBody(loginRes);
    if (bodyToken != null) {
      try {
        await PreferencesManager().setString(
          key: AppKeysConfig.authTokenKey,
          value: bodyToken,
        );
      } catch (_) {}
    }

    final savedToken = bodyToken ?? _readToken();

    // Fetch employee profile & permissions after login (per OpenAPI docs).
    final profileRes = await _client.get(ApiEndpoints.employee);
    AuthSession session;
    if (profileRes is Map<String, dynamic>) {
      session = AuthSession.fromEmployeeJson(profileRes, token: savedToken);
    } else {
      session = AuthSession(
        token: savedToken,
        role: AuthRole.employee,
        id: '',
        name: email.split('@').first,
        email: email.trim(),
      );
    }

    await _persistSession(session);
    return session;
  }

  @override
  Future<AuthSession> loginWithGoogle() async {
    // Try backend /user/auth/google first; if it returns an HTML OAuth redirect
    // or is unreachable, fall back to native Google Sign-In so mobile users
    // aren't blocked.
    try {
      final res = await _client.get(ApiEndpoints.googleSignup);
      if (res is Map<String, dynamic> &&
          (res.containsKey('_id') || res.containsKey('email'))) {
        final token = _extractTokenFromBody(res) ?? _readToken();
        final session = AuthSession.fromUserJson(res, token: token);
        await _persistSession(session);
        return session;
      }
    } catch (_) {
      // Fall through to native Google Sign-In
    }

    final ok = await _googleNativeFallback();
    if (!ok) {
      throw const ApiException(
        statusCode: 401,
        message: 'Google Sign-In cancelled or failed',
      );
    }

    final prefs = PreferencesManager();
    final raw = prefs.getString(key: AppKeysConfig.userDataKey);
    String name = 'Customer';
    String email = '';
    String? photo;
    if (raw != null && raw.trim().isNotEmpty) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      name = map[AppKeysConfig.userNameKey]?.toString() ?? 'Customer';
      email = map[AppKeysConfig.userEmailKey]?.toString() ?? '';
      photo = map[AppKeysConfig.userPhotoUrlKey]?.toString();
    }

    final session = AuthSession(
      role: AuthRole.user,
      id: 'local-google-user',
      name: name,
      email: email,
      photoUrl: photo,
      token: _readToken(),
    );
    await _persistSession(session);
    return session;
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final role = AuthRole.fromString(_readRole());
    final token = _readToken();
    if (role == null) return null;

    if (token != null && token.trim().isNotEmpty) {
      try {
        final res = await _client.get(
          role == AuthRole.employee
              ? ApiEndpoints.employee
              : ApiEndpoints.user,
        );
        if (res is Map<String, dynamic>) {
          final session =
              role == AuthRole.employee
                  ? AuthSession.fromEmployeeJson(res, token: token)
                  : AuthSession.fromUserJson(res, token: token);
          await _persistSession(session);
          return session;
        }
      } on ApiException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 403) {
          await _clearStorage();
          return null;
        }
      } catch (_) {
        // Offline / Docker stopped: keep local cached profile so UX stays intact.
      }
    }

    try {
      final prefs = PreferencesManager();
      final name = prefs.getString(key: AppKeysConfig.userNameKey) ?? '';
      final email = prefs.getString(key: AppKeysConfig.userEmailKey) ?? '';
      final id = prefs.getString(key: AppKeysConfig.userIdKey) ?? '';
      final phone = prefs.getString(key: AppKeysConfig.userPhoneNumKey);
      if (name.isEmpty && email.isEmpty && token == null) return null;
      return AuthSession(
        token: token,
        role: role,
        id: id,
        name: name.isEmpty ? 'User' : name,
        email: email,
        phone: phone,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.get(ApiEndpoints.logout);
    } catch (_) {
      // Always clear local session even if backend is offline or token expired.
    } finally {
      await _clearStorage();
    }
  }

  @override
  Future<void> signupEmployee({
    required String empId,
    required String name,
    required String phone,
    required String email,
    required String password,
    required List<String> permissionIds,
  }) async {
    await _client.post(
      ApiEndpoints.employeeSignup,
      body: {
        'empId': empId.trim(),
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'password': password,
        'permissions': permissionIds,
      },
    );
  }
}
