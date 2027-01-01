import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luxury_golf_app/Features/Auth/Data/remote_auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Models/auth_session_model.dart';
import 'package:luxury_golf_app/core/Network/api_client.dart';

void main() {
  test('Employee login captures Set-Cookie JWT, loads profile, and logs out', () async {
    String? storedToken;
    AuthSession? persisted;
    bool cleared = false;
    bool logoutCalled = false;

    final mockHttp = MockClient((request) async {
      if (request.method == 'POST' &&
          request.url.path == '/api/v1/employee/login') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], 'admin@luxurygolf.com');
        expect(body['password'], 'secret123');
        return http.Response(
          '{}',
          200,
          headers: {'set-cookie': 'token=jwt-emp-999; HttpOnly; Path=/'},
        );
      }

      if (request.method == 'GET' && request.url.path == '/api/v1/employee') {
        expect(request.headers['Authorization'], 'Bearer jwt-emp-999');
        return http.Response(
          jsonEncode({
            '_id': 7,
            'empId': 'EMP-007',
            'name': 'Youssab Admin',
            'phone': '01012345678',
            'email': 'admin@luxurygolf.com',
            'permissions': [
              {'_id': '1', 'code': '1', 'permissionName': 'manageCars'},
            ],
          }),
          200,
        );
      }

      if (request.method == 'GET' && request.url.path == '/api/v1/logout') {
        logoutCalled = true;
        expect(request.headers['Authorization'], 'Bearer jwt-emp-999');
        return http.Response('{}', 200);
      }

      return http.Response('{}', 404);
    });

    final client = ApiClient(
      client: mockHttp,
      baseUrl: 'http://localhost:3000/api/v1',
      tokenProvider: () => storedToken,
      onTokenReceived: (t) async => storedToken = t,
    );

    final repo = RemoteAuthRepository(
      client: client,
      readToken: () => storedToken,
      readRole: () => persisted?.role.value,
      persistSession: (s) async {
        persisted = s;
        if (s.token != null) storedToken = s.token;
      },
      clearStorage: () async {
        cleared = true;
        storedToken = null;
        persisted = null;
      },
    );

    final session = await repo.loginEmployee(
      email: 'admin@luxurygolf.com',
      password: 'secret123',
    );
    expect(session.isEmployee, true);
    expect(session.token, 'jwt-emp-999');
    expect(session.empId, 'EMP-007');
    expect(session.permissionCodes, ['manageCars']);

    await repo.logout();
    expect(logoutCalled, true);
    expect(cleared, true);
    expect(storedToken, isNull);
  });

  test('User Google OAuth endpoint parses user JSON and JWT cookie', () async {
    String? storedToken;
    AuthSession? persisted;

    final mockHttp = MockClient((request) async {
      if (request.method == 'GET' &&
          request.url.path == '/api/v1/user/auth/google') {
        return http.Response(
          jsonEncode({
            '_id': 'u-42',
            'email': 'player@golf.com',
            'name': 'Ali Golfer',
            'phone': '+201012345678',
            'picture': 'https://example.com/pic.png',
            'provider': 'google',
          }),
          200,
          headers: {'set-cookie': 'token=jwt-user-42; HttpOnly'},
        );
      }
      return http.Response('{}', 404);
    });

    final client = ApiClient(
      client: mockHttp,
      baseUrl: 'http://localhost:3000/api/v1',
      tokenProvider: () => storedToken,
      onTokenReceived: (t) async => storedToken = t,
    );

    final repo = RemoteAuthRepository(
      client: client,
      readToken: () => storedToken,
      persistSession: (s) async => persisted = s,
      clearStorage: () async {},
    );

    final session = await repo.loginWithGoogle();
    expect(session.isUser, true);
    expect(session.id, 'u-42');
    expect(session.name, 'Ali Golfer');
    expect(session.token, 'jwt-user-42');
    expect(persisted?.email, 'player@golf.com');
  });
}
