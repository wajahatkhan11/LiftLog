import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// SDK-friendly local cache + offline mutation queue backed by SharedPreferences.
/// Keeps LiftLog usable when the backend server is turned off, and automatically
/// syncs queued writes to MongoDB once the backend server comes back online.
class OfflineSyncStore {
  static const String _cachePrefix = "liftlog_cache_";
  static const String _queueKey = "liftlog_pending_sync_queue_v1";
  static const String _cachedUserKey = "liftlog_cached_user_v1";
  static const String _pendingRegKey = "liftlog_pending_registration_v1";

  /// Save any JSON-serializable response under a cache key.
  static Future<void> writeCache(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("$_cachePrefix$key", jsonEncode(data));
    } catch (_) {}
  }

  /// Read cached JSON data (returns null if not cached yet).
  static Future<dynamic> readCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString("$_cachePrefix$key");
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// Save non-sensitive user metadata (never stores password) so offline startup stays signed in.
  static Future<void> saveCachedUser(Map<String, dynamic> user) async {
    try {
      final safe = Map<String, dynamic>.from(user)
        ..remove("password")
        ..remove("passwordHash");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedUserKey, jsonEncode(safe));
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> readCachedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedUserKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearCachedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedUserKey);
    } catch (_) {}
  }

  /// Enqueue an offline write operation (POST / PUT / DELETE) to replay when backend is online.
  static Future<void> enqueue({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? label,
  }) async {
    final queue = await getQueue();
    queue.add({
      "id": "op_${DateTime.now().millisecondsSinceEpoch}_${queue.length}",
      "method": method.toUpperCase(),
      "path": path,
      "body": body,
      "label": label ?? "$method $path",
      "queuedAt": DateTime.now().toIso8601String(),
    });
    await saveQueue(queue);
  }

  static Future<List<Map<String, dynamic>>> getQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_queueKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveQueue(List<Map<String, dynamic>> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_queueKey, jsonEncode(items));
    } catch (_) {}
  }

  /// Temporarily hold an offline sign-up payload ONLY until synced to MongoDB (immediately cleared after sync).
  static Future<void> savePendingRegistration(Map<String, dynamic> regData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pendingRegKey, jsonEncode(regData));
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> readPendingRegistration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pendingRegKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearPendingRegistration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingRegKey);
    } catch (_) {}
  }

  static Future<int> pendingCount() async {
    final q = await getQueue();
    final hasReg = (await readPendingRegistration()) != null ? 1 : 0;
    return q.length + hasReg;
  }

  static Future<void> clearAllForLogout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedUserKey);
      await prefs.remove(_queueKey);
      await prefs.remove(_pendingRegKey);
      for (final key in prefs.getKeys().toList()) {
        if (key.startsWith(_cachePrefix)) {
          await prefs.remove(key);
        }
      }
    } catch (_) {}
  }
}
