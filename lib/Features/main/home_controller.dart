import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';
import 'package:luxury_golf_app/core/Models/customer_model.dart';

class HomeController extends ChangeNotifier {
  HomeController() {
    loadUserData();
  }

  CustomerModel customer = CustomerModel(
    name: '',
    email: '',
    photoURL: null,
    passWord: '',
    phoneNumber: '',
    serviceHistory: [],
  );

  Future<void> loadUserData() async {
    final prefs = PreferencesManager();
    final userDataString = prefs.getString(key: AppKeysConfig.userDataKey);
    if (userDataString == null || userDataString.trim().isEmpty) {
      final fallbackName = prefs.getString(key: AppKeysConfig.userNameKey);
      if (fallbackName != null && fallbackName.isNotEmpty) {
        customer = CustomerModel(
          name: fallbackName,
          email: prefs.getString(key: AppKeysConfig.userEmailKey) ?? '',
          photoURL: null,
          passWord: '',
          phoneNumber: prefs.getString(key: AppKeysConfig.userPhoneNumKey),
          serviceHistory: [],
        );
        notifyListeners();
      }
      return;
    }

    try {
      final decoded = jsonDecode(userDataString);
      if (decoded is Map<String, dynamic>) {
        customer = CustomerModel.fromJson(decoded);
        await prefs.setString(
          key: AppKeysConfig.userNameKey,
          value: customer.name,
        );
        notifyListeners();
      }
    } catch (_) {
      // Malformed cached JSON — keep safe default state instead of crashing.
    }
  }
}
