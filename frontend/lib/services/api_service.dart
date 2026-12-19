import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'offline_sync_store.dart';

/// SDK-friendly LiftLog API Client using versioned /api/v1/* endpoints, JWT Bearer auth,
/// local offline caching, and automatic background sync when the server comes back online.
/// Never stores plain-text passwords in local storage or logs.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _tokenKey = "liftlog_jwt_token";
  static const String _baseUrlKey = "liftlog_base_url";
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String _resolveDefaultBaseUrl() {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return "http://192.168.18.157:5000";
    }
    return "http://localhost:5000";
  }

  String baseUrl = _resolveDefaultBaseUrl();
  String? _authToken;
  String userId = "";
  String userName = "";
  String userEmail = "";
  bool isLoggedIn = false;
  bool needsProfileSetup = false;
  bool isOffline = false;

  /// Reactive counter of offline mutations waiting to sync to MongoDB.
  final ValueNotifier<int> pendingSyncCount = ValueNotifier<int>(0);
  bool _isSyncing = false;

  void _syncProfileFlag(Map<String, dynamic> user) {
    final hasAge = user["age"] != null;
    final hasWeight = user["weightKg"] != null;
    final hasHeight = user["heightCm"] != null;
    needsProfileSetup = !(hasAge && hasWeight && hasHeight);
  }

  String get _v1 => "$baseUrl/api/v1";

  Map<String, String> get _headers {
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers["Authorization"] = "Bearer $_authToken";
    }
    return headers;
  }

  Future<void> _refreshPendingCount() async {
    pendingSyncCount.value = await OfflineSyncStore.pendingCount();
  }

  Future<void> setBaseUrl(String url) async {
    baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, baseUrl);
  }

  /// Restore persisted JWT session. If the backend server is currently OFF,
  /// falls back to the cached user profile so the app still opens and works offline.
  Future<bool> restoreSession() async {
    await _refreshPendingCount();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_baseUrlKey);
      if (savedUrl != null && savedUrl.isNotEmpty) {
        baseUrl = savedUrl;
      }

      final token = prefs.getString(_tokenKey);
      if (token == null || token.isEmpty) {
        isLoggedIn = false;
        return false;
      }

      _authToken = token;
      try {
        final res = await http
            .get(Uri.parse("$_v1/auth/me"), headers: _headers)
            .timeout(const Duration(seconds: 4));

        if (res.statusCode == 200) {
          final json = jsonDecode(res.body);
          final user = json["data"];
          if (user is Map<String, dynamic>) {
            userId = user["userId"] ?? "";
            userName = user["name"] ?? "";
            userEmail = user["email"] ?? "";
            isLoggedIn = true;
            isOffline = false;
            _syncProfileFlag(user);
            await OfflineSyncStore.saveCachedUser(user);
            // Replay any offline changes queued while the server was off
            syncPendingChanges();
            return true;
          }
        } else if (res.statusCode == 401) {
          await _clearSession();
          return false;
        }
      } catch (_) {
        // Backend server is OFF — allow seamless offline access using cached user
        final cached = await OfflineSyncStore.readCachedUser();
        if (cached != null) {
          userId = cached["userId"] ?? "";
          userName = cached["name"] ?? "";
          userEmail = cached["email"] ?? "";
          isLoggedIn = true;
          isOffline = true;
          _syncProfileFlag(cached);
          return true;
        }
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveSession(String token, Map<String, dynamic> user) async {
    _authToken = token;
    userId = user["userId"] ?? "";
    userName = user["name"] ?? "";
    userEmail = user["email"] ?? "";
    isLoggedIn = true;
    isOffline = false;
    _syncProfileFlag(user);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await OfflineSyncStore.saveCachedUser(user);
  }

  Future<void> _clearSession() async {
    _authToken = null;
    userId = "";
    userName = "";
    userEmail = "";
    isLoggedIn = false;
    needsProfileSetup = false;
    isOffline = false;
    pendingSyncCount.value = 0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await OfflineSyncStore.clearAllForLogout();
  }

  // ==================== HEALTH & AUTO-SYNC ENGINE ====================

  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/health"))
          .timeout(const Duration(seconds: 3));
      final healthy = res.statusCode == 200;
      isOffline = !healthy;
      return healthy;
    } catch (_) {
      isOffline = true;
      return false;
    }
  }

  /// Replay all queued offline mutations to the backend API -> MongoDB.
  /// Returns the number of operations synced.
  Future<int> syncPendingChanges() async {
    if (_isSyncing || _authToken == null || _authToken!.isEmpty) return 0;
    final queue = await OfflineSyncStore.getQueue();
    if (queue.isEmpty) {
      pendingSyncCount.value = 0;
      return 0;
    }

    final online = await checkHealth();
    if (!online) return 0;

    _isSyncing = true;
    int syncedCount = 0;
    final remaining = <Map<String, dynamic>>[];

    try {
      for (int i = 0; i < queue.length; i++) {
        final item = queue[i];
        final method = (item["method"] ?? "POST").toString().toUpperCase();
        final path = (item["path"] ?? "").toString();
        final body = item["body"];
        final uri = Uri.parse("$_v1$path");

        try {
          http.Response res;
          if (method == "POST") {
            res = await http
                .post(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
                .timeout(const Duration(seconds: 6));
          } else if (method == "PUT") {
            res = await http
                .put(uri, headers: _headers, body: body != null ? jsonEncode(body) : null)
                .timeout(const Duration(seconds: 6));
          } else if (method == "DELETE") {
            res = await http
                .delete(uri, headers: _headers)
                .timeout(const Duration(seconds: 6));
          } else {
            continue;
          }

          if (res.statusCode >= 200 && res.statusCode < 300) {
            syncedCount++;
          } else if (res.statusCode == 401 || res.statusCode >= 500) {
            // Keep item for retry later
            remaining.add(item);
          }
          // 400/404/409 conflicts are dropped so queue doesn't deadlock
        } catch (_) {
          // Lost connection mid-sync: keep current and all subsequent items
          remaining.addAll(queue.sublist(i));
          isOffline = true;
          break;
        }
      }

      await OfflineSyncStore.saveQueue(remaining);
      pendingSyncCount.value = remaining.length;
    } finally {
      _isSyncing = false;
    }

    return syncedCount;
  }

  // ==================== AUTHENTICATION ====================

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse("$_v1/auth/login"),
            headers: {"Content-Type": "application/json", "Accept": "application/json"},
            body: jsonEncode({"email": email.trim(), "password": password}),
          )
          .timeout(const Duration(seconds: 8));

      final json = jsonDecode(res.body);
      if (res.statusCode == 200 && json["success"] == true) {
        final data = json["data"];
        await _saveSession(data["token"], data["user"]);
        return {"success": true, "message": json["message"] ?? "Welcome back!"};
      }
      return {"success": false, "message": json["message"] ?? "Invalid email or password."};
    } catch (_) {
      return {"success": false, "message": "Cannot connect to server. Please check backend connection."};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final res = await http
          .post(
            Uri.parse("$_v1/auth/register"),
            headers: {"Content-Type": "application/json", "Accept": "application/json"},
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 8));

      final json = jsonDecode(res.body);
      if (res.statusCode == 201 && json["success"] == true) {
        final data = json["data"];
        await _saveSession(data["token"], data["user"]);
        return {"success": true, "message": json["message"] ?? "Account created!"};
      }
      return {"success": false, "message": json["message"] ?? "Registration failed."};
    } catch (_) {
      return {"success": false, "message": "Cannot connect to server. Please check backend connection."};
    }
  }

  Future<void> logout() async {
    try {
      if (_authToken != null) {
        await http
            .post(Uri.parse("$_v1/auth/logout"), headers: _headers)
            .timeout(const Duration(seconds: 3));
      }
    } catch (_) {}
    await _clearSession();
  }

  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    try {
      final res = await http
          .put(
            Uri.parse("$_v1/auth/change-password"),
            headers: _headers,
            body: jsonEncode({
              "currentPassword": currentPassword,
              "newPassword": newPassword,
            }),
          )
          .timeout(const Duration(seconds: 6));
      final json = jsonDecode(res.body);
      return {
        "success": res.statusCode == 200 && json["success"] == true,
        "message": json["message"] ?? "Could not change password.",
      };
    } catch (_) {
      return {"success": false, "message": "Server is offline. Connect to server to change password."};
    }
  }

  // ==================== USER PROFILE ====================

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/users/profile"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final data = json["data"];
        if (data is Map<String, dynamic>) {
          isOffline = false;
          if (data["name"] != null) userName = data["name"];
          _syncProfileFlag(data);
          await OfflineSyncStore.writeCache("user_profile", data);
          await OfflineSyncStore.saveCachedUser(data);
          return data;
        }
      }
    } catch (_) {
      isOffline = true;
    }
    final cached = await OfflineSyncStore.readCache("user_profile");
    if (cached is Map<String, dynamic>) return cached;
    return OfflineSyncStore.readCachedUser();
  }

  Future<bool> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final res = await http
          .put(
            Uri.parse("$_v1/users/profile"),
            headers: _headers,
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        if (json["data"] is Map<String, dynamic>) {
          final updated = json["data"] as Map<String, dynamic>;
          _syncProfileFlag(updated);
          await OfflineSyncStore.writeCache("user_profile", updated);
          await OfflineSyncStore.saveCachedUser(updated);
        }
        if (data["name"] != null) userName = data["name"].toString();
        return true;
      }
      return false;
    } catch (_) {
      // Offline: queue profile update & merge optimistically into local cache
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "PUT",
        path: "/users/profile",
        body: data,
        label: "Update Profile",
      );
      final cached = (await OfflineSyncStore.readCache("user_profile")) as Map<String, dynamic>? ??
          (await OfflineSyncStore.readCachedUser()) ??
          {};
      final merged = {...cached, ...data};
      if (data["name"] != null) userName = data["name"].toString();
      _syncProfileFlag(merged);
      await OfflineSyncStore.writeCache("user_profile", merged);
      await OfflineSyncStore.saveCachedUser(merged);
      await _refreshPendingCount();
      return true;
    }
  }

  // ==================== FOOD CATALOG & BARCODE/QR ====================

  Future<List<dynamic>> searchFoods({String? query, String? category, int limit = 25}) async {
    final params = <String, String>{"limit": limit.toString()};
    if (query != null && query.trim().isNotEmpty) params["q"] = query.trim();
    if (category != null && category.isNotEmpty && category != "All") {
      params["category"] = category;
    }

    try {
      final uri = Uri.parse("$_v1/foods/search").replace(queryParameters: params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        if ((query == null || query.trim().isEmpty) && (category == null || category == "All")) {
          await OfflineSyncStore.writeCache("food_catalog", list);
        }
        return list;
      }
    } catch (_) {
      isOffline = true;
    }

    // Offline local search over cached catalog
    final cached = await OfflineSyncStore.readCache("food_catalog");
    if (cached is List) {
      final q = (query ?? "").trim().toLowerCase();
      return cached.where((item) {
        if (item is! Map) return false;
        if (category != null && category != "All" && item["category"] != category) return false;
        if (q.isEmpty) return true;
        final hay = "${item["productName"] ?? ""} ${item["brand"] ?? ""}".toLowerCase();
        return hay.contains(q);
      }).toList();
    }
    return [];
  }

  Future<List<dynamic>> getFoodCategories() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/foods/categories"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("food_categories", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("food_categories");
    return cached is List ? cached : [];
  }

  Future<Map<String, dynamic>> lookupBarcode(String code) async {
    final trimmed = code.trim();
    try {
      final encoded = Uri.encodeComponent(trimmed);
      final res = await http
          .get(Uri.parse("$_v1/foods/barcode/$encoded"), headers: _headers)
          .timeout(const Duration(seconds: 6));
      final json = jsonDecode(res.body);
      if (res.statusCode == 200 && json["success"] == true) {
        return {"found": true, "product": json["data"]};
      }
      return {
        "found": false,
        "message": json["message"] ?? "Product not found. Would you like to search manually?",
      };
    } catch (_) {
      // Offline fallback: check cached food_catalog by barcode or productId
      final cached = await OfflineSyncStore.readCache("food_catalog");
      if (cached is List) {
        for (final item in cached) {
          if (item is Map<String, dynamic> &&
              (item["barcode"]?.toString() == trimmed ||
                  "liftlog:product:${item["productId"]}" == trimmed)) {
            return {"found": true, "product": item};
          }
        }
      }
      return {
        "found": false,
        "message": "Server offline and barcode not in local cache. Search cached foods manually.",
      };
    }
  }

  Future<Map<String, dynamic>?> createCustomFood(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/foods"), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 201) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/foods",
        body: data,
        label: "Add Custom Food",
      );
      await _refreshPendingCount();
      return data;
    }
    return null;
  }

  // ==================== NUTRITION & DAILY FOOD LOGS ====================

  Future<Map<String, dynamic>?> getDailyNutrition({String? date}) async {
    final key = "daily_nutrition_${date ?? "today"}";
    try {
      final params = date != null ? {"date": date} : null;
      final uri = Uri.parse("$_v1/nutrition/daily").replace(queryParameters: params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        final data = json["data"];
        await OfflineSyncStore.writeCache(key, data);
        return data;
      }
    } catch (_) {
      isOffline = true;
    }
    final cached = await OfflineSyncStore.readCache(key);
    return cached is Map<String, dynamic> ? cached : null;
  }

  Future<List<dynamic>> getNutritionHistory({int days = 7}) async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/nutrition/history?days=$days"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("nutrition_history", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("nutrition_history");
    return cached is List ? cached : [];
  }

  Future<Map<String, dynamic>> addFoodEntry(Map<String, dynamic> entryData) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/nutrition/entries"), headers: _headers, body: jsonEncode(entryData))
          .timeout(const Duration(seconds: 4));
      final json = jsonDecode(res.body);
      return {
        "success": res.statusCode == 201 && json["success"] == true,
        "message": json["message"] ?? "Failed to log food.",
        "data": json["data"],
      };
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/nutrition/entries",
        body: entryData,
        label: "Log Food Entry",
      );
      await _refreshPendingCount();
      return {
        "success": true,
        "offlineQueued": true,
        "message": "Saved offline — will sync to MongoDB when server is back on.",
      };
    }
  }

  Future<bool> updateFoodEntry(String id, Map<String, dynamic> updateData) async {
    try {
      final res = await http
          .put(Uri.parse("$_v1/nutrition/entries/$id"), headers: _headers, body: jsonEncode(updateData))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "PUT",
        path: "/nutrition/entries/$id",
        body: updateData,
        label: "Update Food Entry",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  Future<bool> deleteFoodEntry(String id) async {
    try {
      final res = await http
          .delete(Uri.parse("$_v1/nutrition/entries/$id"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "DELETE",
        path: "/nutrition/entries/$id",
        label: "Delete Food Entry",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  Future<Map<String, dynamic>?> getNutrition() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/nutrition"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        await OfflineSyncStore.writeCache("nutrition_plan", json["data"]);
        return json["data"];
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("nutrition_plan");
    return cached is Map<String, dynamic> ? cached : null;
  }

  Future<Map<String, dynamic>?> calculateNutrition(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/nutrition/calculate"), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        await OfflineSyncStore.writeCache("nutrition_plan", json["data"]);
        return json["data"];
      }
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/nutrition/calculate",
        body: data,
        label: "Recalculate Nutrition Targets",
      );
      await _refreshPendingCount();
    }
    return null;
  }

  Future<Map<String, dynamic>?> getNutritionBudgetPlan(double dailyBudgetPKR) async {
    try {
      final res = await http
          .post(
            Uri.parse("$_v1/nutrition/budget-plan"),
            headers: _headers,
            body: jsonEncode({"dailyBudgetPKR": dailyBudgetPKR}),
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  // ==================== EXERCISES ====================

  Future<List<dynamic>> getExercises({String? muscleGroup, String? query}) async {
    final queryParams = <String, String>{};
    if (muscleGroup != null && muscleGroup.isNotEmpty && muscleGroup != "All") {
      queryParams["muscleGroup"] = muscleGroup;
    }
    if (query != null && query.isNotEmpty) {
      queryParams["q"] = query;
    }

    try {
      final uri = Uri.parse("$_v1/exercises").replace(queryParameters: queryParams.isEmpty ? null : queryParams);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        if (queryParams.isEmpty) {
          await OfflineSyncStore.writeCache("exercises", list);
        }
        return list;
      }
    } catch (_) {
      isOffline = true;
    }

    final cached = await OfflineSyncStore.readCache("exercises");
    if (cached is List) {
      final q = (query ?? "").trim().toLowerCase();
      return cached.where((e) {
        if (e is! Map) return false;
        if (muscleGroup != null && muscleGroup != "All" && e["muscleGroup"] != muscleGroup) return false;
        if (q.isEmpty) return true;
        return (e["name"] ?? "").toString().toLowerCase().contains(q);
      }).toList();
    }
    return [];
  }

  Future<bool> createExercise(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/exercises"), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 201;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/exercises",
        body: data,
        label: "Create Exercise",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  Future<bool> updateExercise(String id, Map<String, dynamic> data) async {
    try {
      final res = await http
          .put(Uri.parse("$_v1/exercises/$id"), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "PUT",
        path: "/exercises/$id",
        body: data,
        label: "Update Exercise",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  // ==================== WORKOUTS ====================

  Future<List<dynamic>> getWorkouts({String? exercise, String? startDate, String? endDate}) async {
    final params = <String, String>{};
    if (exercise != null && exercise.isNotEmpty) params["exercise"] = exercise;
    if (startDate != null && startDate.isNotEmpty) params["startDate"] = startDate;
    if (endDate != null && endDate.isNotEmpty) params["endDate"] = endDate;

    try {
      final uri = Uri.parse("$_v1/workouts").replace(queryParameters: params.isEmpty ? null : params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        if (params.isEmpty) {
          await OfflineSyncStore.writeCache("workouts", list);
        }
        return list;
      }
    } catch (_) {
      isOffline = true;
    }

    final cached = await OfflineSyncStore.readCache("workouts");
    return cached is List ? cached : [];
  }

  Future<Map<String, dynamic>?> getWorkoutById(String id) async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/workouts/$id"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<bool> createWorkout(Map<String, dynamic> workoutData) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/workouts"), headers: _headers, body: jsonEncode(workoutData))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 201;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/workouts",
        body: workoutData,
        label: "Log Workout: ${workoutData["workoutName"] ?? "Session"}",
      );
      // Optimistically prepend into local cached workouts list
      final cached = (await OfflineSyncStore.readCache("workouts")) as List? ?? [];
      final localCopy = {
        ...workoutData,
        "_id": "local_${DateTime.now().millisecondsSinceEpoch}",
        "date": workoutData["date"] ?? DateTime.now().toIso8601String(),
        "pendingSync": true,
      };
      await OfflineSyncStore.writeCache("workouts", [localCopy, ...cached]);
      await _refreshPendingCount();
      return true;
    }
  }

  Future<bool> updateWorkout(String id, Map<String, dynamic> workoutData) async {
    try {
      final res = await http
          .put(Uri.parse("$_v1/workouts/$id"), headers: _headers, body: jsonEncode(workoutData))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "PUT",
        path: "/workouts/$id",
        body: workoutData,
        label: "Update Workout",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  Future<bool> deleteWorkout(String id) async {
    try {
      final res = await http
          .delete(Uri.parse("$_v1/workouts/$id"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "DELETE",
        path: "/workouts/$id",
        label: "Delete Workout",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  // ==================== PERSONAL RECORDS & STATS ====================

  Future<List<dynamic>> getPersonalRecords() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/prs"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("prs", list);
        return list;
      }
    } catch (_) {
      isOffline = true;
    }
    final cached = await OfflineSyncStore.readCache("prs");
    return cached is List ? cached : [];
  }

  Future<bool> syncPersonalRecords() async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/prs/sync"), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getDashboardSummary() async {
    // First attempt to push any queued offline changes if server is back on
    if (pendingSyncCount.value > 0) {
      await syncPendingChanges();
    }
    try {
      final res = await http
          .get(Uri.parse("$_v1/stats/summary"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        await OfflineSyncStore.writeCache("dashboard_summary", json["data"]);
        return json["data"];
      }
    } catch (_) {
      isOffline = true;
    }
    final cached = await OfflineSyncStore.readCache("dashboard_summary");
    return cached is Map<String, dynamic> ? cached : null;
  }

  Future<List<dynamic>> getMuscleGroupStats() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/stats/muscle-groups"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("muscle_stats", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("muscle_stats");
    return cached is List ? cached : [];
  }

  Future<List<dynamic>> getWeeklyStats() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/stats/weekly"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("weekly_stats", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("weekly_stats");
    return cached is List ? cached : [];
  }

  // ==================== BODY PROGRESS ====================

  Future<List<dynamic>> getBodyProgress({String sort = "asc"}) async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/progress?sort=$sort"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        isOffline = false;
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("body_progress_$sort", list);
        return list;
      }
    } catch (_) {
      isOffline = true;
    }
    final cached = await OfflineSyncStore.readCache("body_progress_$sort");
    return cached is List ? cached : [];
  }

  Future<bool> createBodyProgress(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/progress"), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 201;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/progress",
        body: data,
        label: "Log Body Progress (${data["weightKg"] ?? ""} kg)",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  Future<bool> deleteBodyProgress(String id) async {
    try {
      final res = await http
          .delete(Uri.parse("$_v1/progress/$id"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "DELETE",
        path: "/progress/$id",
        label: "Delete Body Progress",
      );
      await _refreshPendingCount();
      return true;
    }
  }

  // ==================== STORE & ORDERS ====================

  Future<List<dynamic>> getStoreProducts({String? category, String? query, String? sort}) async {
    final params = <String, String>{};
    if (category != null && category.isNotEmpty) params["category"] = category;
    if (query != null && query.isNotEmpty) params["q"] = query;
    if (sort != null && sort.isNotEmpty) params["sort"] = sort;

    try {
      final uri = Uri.parse("$_v1/store").replace(queryParameters: params.isEmpty ? null : params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        if (params.isEmpty || (params.length == 1 && params.containsKey("sort"))) {
          await OfflineSyncStore.writeCache("store_products", list);
        }
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("store_products");
    return cached is List ? cached : [];
  }

  Future<List<dynamic>> getStoreCategorySummary() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/store/categories/summary"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("store_categories", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("store_categories");
    return cached is List ? cached : [];
  }

  Future<Map<String, dynamic>?> getStoreBudgetPlan(double budget) async {
    try {
      final res = await http
          .get(
            Uri.parse("$_v1/store/budget-plan/${budget.toStringAsFixed(0)}"),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    try {
      final res = await http
          .post(Uri.parse("$_v1/orders"), headers: _headers, body: jsonEncode(orderData))
          .timeout(const Duration(seconds: 4));
      final json = jsonDecode(res.body);
      if (res.statusCode == 201 && json["success"] == true) {
        return {"success": true, "message": json["message"] ?? "Purchase confirmed!", "data": json["data"]};
      }
      return {"success": false, "message": json["message"] ?? "Order failed"};
    } catch (_) {
      isOffline = true;
      await OfflineSyncStore.enqueue(
        method: "POST",
        path: "/orders",
        body: orderData,
        label: "Place GymStore Order",
      );
      await _refreshPendingCount();
      return {
        "success": true,
        "offlineQueued": true,
        "message": "Order saved offline — will confirm in MongoDB when server is back on.",
      };
    }
  }

  Future<List<dynamic>> getUserOrders() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/orders"), headers: _headers)
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final list = (json["data"] as List?) ?? [];
        await OfflineSyncStore.writeCache("orders", list);
        return list;
      }
    } catch (_) {}
    final cached = await OfflineSyncStore.readCache("orders");
    return cached is List ? cached : [];
  }
}
