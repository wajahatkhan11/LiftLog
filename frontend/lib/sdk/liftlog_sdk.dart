/// LiftLog Reusable SDK Entry Point
/// Import this single library in any Flutter app to use LiftLog's
/// authentication, workout tracking, food search, barcode/QR scanner parsing,
/// nutrition calculation engine, and design system components.
library;

import '../services/api_service.dart';
import '../theme/app_theme.dart';

export '../services/api_service.dart';
export '../services/offline_sync_store.dart';
export '../services/nutrition_calculator.dart';
export '../services/scanner_service.dart';
export '../theme/app_theme.dart';
export '../widgets/design_system.dart';
export '../widgets/stat_card.dart';
export '../widgets/empty_state.dart';

class LiftLogSDK {
  static final ApiService api = ApiService();

  /// Initialize LiftLog SDK with optional custom API server URL (e.g. laptop LAN IP or deployed server).
  static Future<bool> initialize({String? baseUrl}) async {
    await ThemeController.loadTheme();
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      await api.setBaseUrl(baseUrl);
    }
    return api.restoreSession();
  }
}
