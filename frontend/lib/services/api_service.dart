import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// SDK-friendly LiftLog API Client using versioned /api/v1/* endpoints and JWT Bearer auth.
/// Never stores plain-text passwords in local storage or logs.
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _tokenKey = "liftlog_jwt_token";
  static const String _baseUrlKey = "liftlog_base_url";
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

  /// Default API base URL:
  /// - Uses --dart-define=API_BASE_URL if provided at build time
  /// - Uses this laptop's LAN IP (192.168.18.157:5000) on Android phones so accounts sync directly to local MongoDB
  /// - Uses localhost:5000 on Web & Desktop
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

  Future<void> setBaseUrl(String url) async {
    baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, baseUrl);
  }

  /// Restore persisted JWT session (if any) and validate against /api/v1/auth/me.
  Future<bool> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUrl = prefs.getString(_baseUrlKey);
      if (savedUrl != null && savedUrl.isNotEmpty) {
        baseUrl = savedUrl;
      }

      final token = prefs.getString(_tokenKey);
      if (token == null || token.isEmpty) {
        isLoggedIn = false;
    needsProfileSetup = false;
        return false;
      }

      _authToken = token;
      final res = await http
          .get(Uri.parse("$_v1/auth/me"), headers: _headers)
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final user = json["data"];
        if (user != null) {
          userId = user["userId"] ?? "";
          userName = user["name"] ?? "";
          userEmail = user["email"] ?? "";
          isLoggedIn = true;
          _syncProfileFlag(user as Map<String, dynamic>);
          return true;
        }
      }

      // Invalid/expired token — clear local session
      await _clearSession();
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
    _syncProfileFlag(user);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> _clearSession() async {
    _authToken = null;
    userId = "";
    userName = "";
    userEmail = "";
    isLoggedIn = false;
    needsProfileSetup = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ==================== HEALTH ====================

  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse("$_v1/health"))
          .timeout(const Duration(seconds: 4));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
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
            .timeout(const Duration(seconds: 4));
      }
    } catch (_) {}
    await _clearSession();
  }

  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    try {
      final res = await http.put(
        Uri.parse("$_v1/auth/change-password"),
        headers: _headers,
        body: jsonEncode({
          "currentPassword": currentPassword,
          "newPassword": newPassword,
        }),
      );
      final json = jsonDecode(res.body);
      return {
        "success": res.statusCode == 200 && json["success"] == true,
        "message": json["message"] ?? "Could not change password.",
      };
    } catch (_) {
      return {"success": false, "message": "Connection error while updating password."};
    }
  }

  // ==================== USER PROFILE ====================

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final res = await http.get(Uri.parse("$_v1/users/profile"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final data = json["data"];
        if (data != null && data["name"] != null) {
          userName = data["name"];
        }
        return data;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final res = await http.put(
        Uri.parse("$_v1/users/profile"),
        headers: _headers,
        body: jsonEncode(data),
      );
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        if (json["data"] is Map<String, dynamic>) {
          _syncProfileFlag(json["data"] as Map<String, dynamic>);
        }
        if (data["name"] != null) userName = data["name"].toString();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ==================== FOOD CATALOG & BARCODE/QR ====================

  Future<List<dynamic>> searchFoods({String? query, String? category, int limit = 25}) async {
    try {
      final params = <String, String>{"limit": limit.toString()};
      if (query != null && query.trim().isNotEmpty) params["q"] = query.trim();
      if (category != null && category.isNotEmpty && category != "All") {
        params["category"] = category;
      }

      final uri = Uri.parse("$_v1/foods/search").replace(queryParameters: params);
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<List<dynamic>> getFoodCategories() async {
    try {
      final res = await http.get(Uri.parse("$_v1/foods/categories"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> lookupBarcode(String code) async {
    try {
      final encoded = Uri.encodeComponent(code.trim());
      final res = await http
          .get(Uri.parse("$_v1/foods/barcode/$encoded"), headers: _headers)
          .timeout(const Duration(seconds: 8));
      final json = jsonDecode(res.body);
      if (res.statusCode == 200 && json["success"] == true) {
        return {"found": true, "product": json["data"]};
      }
      return {
        "found": false,
        "message": json["message"] ?? "Product not found. Would you like to search manually?",
      };
    } catch (_) {
      return {
        "found": false,
        "message": "Could not reach product database. Would you like to search manually?",
      };
    }
  }

  Future<Map<String, dynamic>?> createCustomFood(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/foods"),
        headers: _headers,
        body: jsonEncode(data),
      );
      if (res.statusCode == 201) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  // ==================== NUTRITION & DAILY FOOD LOGS ====================

  Future<Map<String, dynamic>?> getDailyNutrition({String? date}) async {
    try {
      final params = date != null ? {"date": date} : null;
      final uri = Uri.parse("$_v1/nutrition/daily").replace(queryParameters: params);
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<List<dynamic>> getNutritionHistory({int days = 7}) async {
    try {
      final res = await http.get(
        Uri.parse("$_v1/nutrition/history?days=$days"),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> addFoodEntry(Map<String, dynamic> entryData) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/nutrition/entries"),
        headers: _headers,
        body: jsonEncode(entryData),
      );
      final json = jsonDecode(res.body);
      return {
        "success": res.statusCode == 201 && json["success"] == true,
        "message": json["message"] ?? "Failed to log food.",
        "data": json["data"],
      };
    } catch (_) {
      return {"success": false, "message": "Connection error while logging food."};
    }
  }

  Future<bool> updateFoodEntry(String id, Map<String, dynamic> updateData) async {
    try {
      final res = await http.put(
        Uri.parse("$_v1/nutrition/entries/$id"),
        headers: _headers,
        body: jsonEncode(updateData),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteFoodEntry(String id) async {
    try {
      final res = await http.delete(
        Uri.parse("$_v1/nutrition/entries/$id"),
        headers: _headers,
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getNutrition() async {
    try {
      final res = await http.get(Uri.parse("$_v1/nutrition"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> calculateNutrition(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/nutrition/calculate"),
        headers: _headers,
        body: jsonEncode(data),
      );
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> getNutritionBudgetPlan(double dailyBudgetPKR) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/nutrition/budget-plan"),
        headers: _headers,
        body: jsonEncode({"dailyBudgetPKR": dailyBudgetPKR}),
      );
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  // ==================== EXERCISES ====================

  Future<List<dynamic>> getExercises({String? muscleGroup, String? query}) async {
    try {
      final queryParams = <String, String>{};
      if (muscleGroup != null && muscleGroup.isNotEmpty && muscleGroup != "All") {
        queryParams["muscleGroup"] = muscleGroup;
      }
      if (query != null && query.isNotEmpty) {
        queryParams["q"] = query;
      }

      final uri = Uri.parse("$_v1/exercises").replace(queryParameters: queryParams.isEmpty ? null : queryParams);
      final res = await http.get(uri, headers: _headers);

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<bool> createExercise(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/exercises"),
        headers: _headers,
        body: jsonEncode(data),
      );
      return res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateExercise(String id, Map<String, dynamic> data) async {
    try {
      final res = await http.put(
        Uri.parse("$_v1/exercises/$id"),
        headers: _headers,
        body: jsonEncode(data),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==================== WORKOUTS ====================

  Future<List<dynamic>> getWorkouts({String? exercise, String? startDate, String? endDate}) async {
    try {
      final params = <String, String>{};
      if (exercise != null && exercise.isNotEmpty) params["exercise"] = exercise;
      if (startDate != null && startDate.isNotEmpty) params["startDate"] = startDate;
      if (endDate != null && endDate.isNotEmpty) params["endDate"] = endDate;

      final uri = Uri.parse("$_v1/workouts").replace(queryParameters: params.isEmpty ? null : params);
      final res = await http.get(uri, headers: _headers);

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>?> getWorkoutById(String id) async {
    try {
      final res = await http.get(Uri.parse("$_v1/workouts/$id"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<bool> createWorkout(Map<String, dynamic> workoutData) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/workouts"),
        headers: _headers,
        body: jsonEncode(workoutData),
      );
      return res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateWorkout(String id, Map<String, dynamic> workoutData) async {
    try {
      final res = await http.put(
        Uri.parse("$_v1/workouts/$id"),
        headers: _headers,
        body: jsonEncode(workoutData),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteWorkout(String id) async {
    try {
      final res = await http.delete(Uri.parse("$_v1/workouts/$id"), headers: _headers);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==================== PERSONAL RECORDS & STATS ====================

  Future<List<dynamic>> getPersonalRecords() async {
    try {
      final res = await http.get(Uri.parse("$_v1/prs"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<bool> syncPersonalRecords() async {
    try {
      final res = await http.post(Uri.parse("$_v1/prs/sync"), headers: _headers);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getDashboardSummary() async {
    try {
      final res = await http.get(Uri.parse("$_v1/stats/summary"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"];
      }
    } catch (_) {}
    return null;
  }

  Future<List<dynamic>> getMuscleGroupStats() async {
    try {
      final res = await http.get(Uri.parse("$_v1/stats/muscle-groups"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<List<dynamic>> getWeeklyStats() async {
    try {
      final res = await http.get(Uri.parse("$_v1/stats/weekly"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  // ==================== BODY PROGRESS ====================

  Future<List<dynamic>> getBodyProgress({String sort = "asc"}) async {
    try {
      final res = await http.get(Uri.parse("$_v1/progress?sort=$sort"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<bool> createBodyProgress(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/progress"),
        headers: _headers,
        body: jsonEncode(data),
      );
      return res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteBodyProgress(String id) async {
    try {
      final res = await http.delete(Uri.parse("$_v1/progress/$id"), headers: _headers);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==================== STORE & ORDERS ====================

  Future<List<dynamic>> getStoreProducts({String? category, String? query, String? sort}) async {
    try {
      final params = <String, String>{};
      if (category != null && category.isNotEmpty) params["category"] = category;
      if (query != null && query.isNotEmpty) params["q"] = query;
      if (sort != null && sort.isNotEmpty) params["sort"] = sort;

      final uri = Uri.parse("$_v1/store").replace(queryParameters: params.isEmpty ? null : params);
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<List<dynamic>> getStoreCategorySummary() async {
    try {
      final res = await http.get(Uri.parse("$_v1/store/categories/summary"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>?> getStoreBudgetPlan(double budget) async {
    try {
      final res = await http.get(
        Uri.parse("$_v1/store/budget-plan/${budget.toStringAsFixed(0)}"),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    try {
      final res = await http.post(
        Uri.parse("$_v1/orders"),
        headers: _headers,
        body: jsonEncode(orderData),
      );
      final json = jsonDecode(res.body);
      if (res.statusCode == 201 && json["success"] == true) {
        return {"success": true, "message": json["message"] ?? "Purchase confirmed!", "data": json["data"]};
      }
      return {"success": false, "message": json["message"] ?? "Order failed"};
    } catch (_) {
      return {"success": false, "message": "Connection error while placing order."};
    }
  }

  Future<List<dynamic>> getUserOrders() async {
    try {
      final res = await http.get(Uri.parse("$_v1/orders"), headers: _headers);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        return json["data"] ?? [];
      }
    } catch (_) {}
    return [];
  }
}
