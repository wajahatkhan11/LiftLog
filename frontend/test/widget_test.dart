import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftlog_frontend/main.dart';
import 'package:liftlog_frontend/screens/login_screen.dart';
import 'package:liftlog_frontend/screens/onboarding_tutorial_screen.dart';
import 'package:liftlog_frontend/screens/profile_setup_screen.dart';
import 'package:liftlog_frontend/screens/signup_screen.dart';
import 'package:liftlog_frontend/services/nutrition_calculator.dart';
import 'package:liftlog_frontend/services/offline_sync_store.dart';
import 'package:liftlog_frontend/services/scanner_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:liftlog_frontend/theme/app_theme.dart';
import 'package:liftlog_frontend/widgets/app_drawer.dart';
import 'package:liftlog_frontend/widgets/design_system.dart';
import 'package:liftlog_frontend/widgets/stat_card.dart';

void main() {
  test('NutritionCalculator calculates per-100g values accurately (Lays 28g)', () {
    final result = NutritionCalculator.fromPer100g(
      per100g: {
        'calories': 536,
        'protein': 7.0,
        'carbohydrates': 53.0,
        'fat': 34.0,
      },
      grams: 28,
    );

    expect(result.calories, 150);
    expect(result.protein, 2.0);
    expect(result.carbohydrates, 14.8);
    expect(result.fat, 9.5);
  });

  test('ScannerService parses EAN-13 barcodes and LiftLog QR codes safely', () {
    final ean = ScannerService.parse('0028400090858');
    expect(ean.isValid, isTrue);
    expect(ean.type, ScanPayloadType.barcode);
    expect(ean.value, '0028400090858');

    final qr = ScannerService.parse('liftlog:product:kfc_kentucky_burger');
    expect(qr.isValid, isTrue);
    expect(qr.type, ScanPayloadType.productId);
    expect(qr.value, 'kfc_kentucky_burger');

    final unsafeUrl = ScannerService.parse('https://evil.example.com/phish');
    expect(unsafeUrl.isValid, isFalse);
    expect(unsafeUrl.type, ScanPayloadType.unsupported);
  });

  testWidgets('SplashScreen renders cleanly on 360x800 (Redmi Note 12S) without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const LiftLogApp());
    expect(find.byType(LiftLogApp), findsOneWidget);
    expect(find.text('Train Smarter. Track Everything.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('OnboardingTutorialScreen renders all steps cleanly on 360x800 phone', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.lightTheme, home: const OnboardingTutorialScreen()));
    expect(find.text('Welcome to LiftLog'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Log Workouts & Auto PRs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LoginScreen, SignUpScreen, Drawer & Core Cards have zero overflow on 360dp width', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.lightTheme, home: const SignUpScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              NutritionCard(
                consumedCalories: 1850,
                targetCalories: 2600,
                protein: 140,
                targetProtein: 175,
                carbs: 210,
                targetCarbs: 320,
                fat: 55,
                targetFat: 75,
                onScanFood: () {},
                onAddFood: () {},
              ),
              const SizedBox(height: 12),
              GridView(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 118,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  StatCard(title: "This Week", value: "4", subtitle: "Workouts logged", icon: Icons.calendar_today),
                  StatCard(title: "Body Weight", value: "78.5 kg", subtitle: "Latest weigh-in", icon: Icons.monitor_weight),
                ],
              ),
            ],
          ),
          drawer: const LiftLogDrawer(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Open drawer and verify Exercise Library, GymStore, and App Tutorial
    final ScaffoldState scaffoldState = tester.firstState(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    expect(find.text('Exercise Library'), findsOneWidget);
    expect(find.text('GymStore'), findsOneWidget);
    expect(find.text('App Tutorial & Demo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileSetupScreen starts empty and validates cleanly on 360dp phone', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.lightTheme, home: const ProfileSetupScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Save & Continue'), findsOneWidget);
    // Tap Save while empty -> triggers validation errors cleanly without overflow
    await tester.ensureVisible(find.text('Save & Continue'));
    await tester.tap(find.text('Save & Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your age.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Light & Dark mode toggle works cleanly across LoginScreen and Cards', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    ThemeController.themeMode.value = ThemeMode.light;
    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeController.themeMode,
        builder: (_, mode, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(ThemeController.isDark, isFalse);

    // Tap the dark mode toggle button
    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();
    expect(ThemeController.isDark, isTrue);
    expect(tester.takeException(), isNull);

    // Toggle back to light mode
    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();
    expect(ThemeController.isDark, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('OfflineSyncStore caches data and queues offline writes cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    await OfflineSyncStore.writeCache('workouts', [
      {'workoutName': 'Push Day', 'totalVolumeKg': 4200}
    ]);
    final cached = await OfflineSyncStore.readCache('workouts');
    expect(cached, isA<List>());
    expect((cached as List).first['workoutName'], 'Push Day');

    await OfflineSyncStore.enqueue(
      method: 'POST',
      path: '/workouts',
      body: {'workoutName': 'Offline Pull Day'},
      label: 'Log Workout',
    );
    expect(await OfflineSyncStore.pendingCount(), 1);

    await OfflineSyncStore.clearAllForLogout();
    expect(await OfflineSyncStore.pendingCount(), 0);
  });
}
