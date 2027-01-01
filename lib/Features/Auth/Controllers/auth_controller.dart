import 'package:flutter/foundation.dart';
import 'package:luxury_golf_app/Features/Auth/Data/auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Data/mock_auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Models/auth_session_model.dart';

class AuthController extends ChangeNotifier {
  AuthController({AuthRepository? repository})
    : _repository = repository ?? MockAuthRepository.instance;

  final AuthRepository _repository;

  AuthSession? session;
  bool isLoading = false;
  String? errorMessage;

  bool get isAuthenticated => session != null;
  bool get isEmployee => session?.isEmployee ?? false;
  bool get isUser => session?.isUser ?? false;

  Future<AuthSession?> restoreSession() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      session = await _repository.restoreSession();
      return session;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthSession> loginEmployee({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      session = await _repository.loginEmployee(
        email: email,
        password: password,
      );
      return session!;
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthSession> loginWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      session = await _repository.loginWithGoogle();
      return session!;
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();
    try {
      await _repository.logout();
      session = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
