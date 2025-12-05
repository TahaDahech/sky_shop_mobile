import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Service for managing local storage using SharedPreferences.
/// Handles user authentication persistence.
class StorageService {
  static const String _userIdKey = 'current_user_id';
  static const String _userDataKey = 'current_user_data';

  /// Gets the SharedPreferences instance.
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // ==================== User Operations ====================

  /// Saves the current user to local storage.
  Future<bool> saveUser(AppUser user) async {
    try {
      final prefs = await _prefs;
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userDataKey, userJson);
      return await prefs.setString(_userIdKey, user.id);
    } catch (e) {
      return false;
    }
  }

  /// Loads the current user from local storage.
  /// Returns null if no user is saved.
  Future<AppUser?> loadUser() async {
    try {
      final prefs = await _prefs;
      final userJson = prefs.getString(_userDataKey);
      if (userJson == null) return null;

      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return AppUser.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  /// Clears the current user from local storage.
  Future<bool> clearUser() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(_userDataKey);
      return await prefs.remove(_userIdKey);
    } catch (e) {
      return false;
    }
  }
}

