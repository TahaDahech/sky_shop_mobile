import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/notification.dart';

/// Service for managing local storage using SharedPreferences.
/// Handles user authentication persistence and notifications.
class StorageService {
  static const String _userIdKey = 'current_user_id';
  static const String _userDataKey = 'current_user_data';
  
  // User-specific notification keys
  static const String _notificationsKeyPrefix = 'notifications_';
  static const String _notificationReadStatusKeyPrefix = 'notification_read_';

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

  // ==================== User-Specific Notification Operations ====================

  /// Saves notifications for a specific user.
  Future<bool> saveUserNotifications(String userId, List<AppNotification> notifications) async {
    try {
      final prefs = await _prefs;
      final notificationsKey = '$_notificationsKeyPrefix$userId';
      final notificationsJson = jsonEncode(notifications.map((n) => n.toJson()).toList());
      return await prefs.setString(notificationsKey, notificationsJson);
    } catch (e) {
      return false;
    }
  }

  /// Loads notifications for a specific user.
  Future<List<AppNotification>> loadUserNotifications(String userId) async {
    try {
      final prefs = await _prefs;
      final notificationsKey = '$_notificationsKeyPrefix$userId';
      final notificationsJson = prefs.getString(notificationsKey);
      if (notificationsJson == null) return [];

      final notificationsList = jsonDecode(notificationsJson) as List<dynamic>;
      final notifications = notificationsList
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
      
      // Apply persisted read status
      return await _applyPersistedReadStatus(userId, notifications);
    } catch (e) {
      return [];
    }
  }

  /// Deletes a notification for a specific user.
  Future<bool> deleteUserNotification(String userId, String notificationId) async {
    try {
      final notifications = await loadUserNotifications(userId);
      notifications.removeWhere((n) => n.id == notificationId);
      return await saveUserNotifications(userId, notifications);
    } catch (e) {
      return false;
    }
  }

  /// Deletes all notifications for a specific user.
  Future<bool> clearUserNotifications(String userId) async {
    try {
      final prefs = await _prefs;
      final notificationsKey = '$_notificationsKeyPrefix$userId';
      return await prefs.remove(notificationsKey);
    } catch (e) {
      return false;
    }
  }

  /// Marks a notification as read for a specific user (persists read status).
  Future<bool> markNotificationAsRead(String userId, String notificationId) async {
    try {
      final prefs = await _prefs;
      final readStatusKey = '$_notificationReadStatusKeyPrefix$userId';
      
      // Load existing read statuses
      final readStatusJson = prefs.getString(readStatusKey);
      final readStatuses = readStatusJson != null
          ? (jsonDecode(readStatusJson) as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, v as bool))
          : <String, bool>{};
      
      // Mark as read
      readStatuses[notificationId] = true;
      
      // Save back
      final updatedJson = jsonEncode(readStatuses);
      return await prefs.setString(readStatusKey, updatedJson);
    } catch (e) {
      return false;
    }
  }

  /// Marks all notifications as read for a specific user.
  Future<bool> markAllNotificationsAsRead(String userId, List<String> notificationIds) async {
    try {
      final prefs = await _prefs;
      final readStatusKey = '$_notificationReadStatusKeyPrefix$userId';
      
      // Load existing read statuses
      final readStatusJson = prefs.getString(readStatusKey);
      final readStatuses = readStatusJson != null
          ? (jsonDecode(readStatusJson) as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, v as bool))
          : <String, bool>{};
      
      // Mark all as read
      for (final id in notificationIds) {
        readStatuses[id] = true;
      }
      
      // Save back
      final updatedJson = jsonEncode(readStatuses);
      return await prefs.setString(readStatusKey, updatedJson);
    } catch (e) {
      return false;
    }
  }

  /// Applies persisted read status to notifications.
  Future<List<AppNotification>> _applyPersistedReadStatus(
    String userId,
    List<AppNotification> notifications,
  ) async {
    try {
      final prefs = await _prefs;
      final readStatusKey = '$_notificationReadStatusKeyPrefix$userId';
      final readStatusJson = prefs.getString(readStatusKey);
      
      if (readStatusJson == null) return notifications;
      
      final readStatuses = (jsonDecode(readStatusJson) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v as bool));
      
      // Apply read status from storage
      return notifications.map((notification) {
        final isRead = readStatuses[notification.id] ?? notification.read;
        return notification.copyWith(read: isRead);
      }).toList();
    } catch (e) {
      return notifications;
    }
  }
}

