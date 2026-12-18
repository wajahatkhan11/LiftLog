import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'login_screen.dart';
import 'main_navigation_screen.dart';

class OnboardingTutorialScreen extends StatefulWidget {
  final bool isReplay;

  const OnboardingTutorialScreen({super.key, this.isReplay = false});

  static const String seenKey = "liftlog_seen_tutorial_v1";

  @override
  State<OnboardingTutorialScreen> createState() => _OnboardingTutorialScreenState();
}

class _OnboardingTutorialScreenState extends State<OnboardingTutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_TutorialStep> _steps = [
    _TutorialStep(
      badge: "STEP 1 OF 4",
      title: "Welcome to LiftLog",
      description:
          "Your all-in-one fitness tracker. Use the bottom bar for Home, Workouts, Nutrition, Progress, and Profile — and open the side drawer menu for Exercise Library & GymStore.",
      icon: Icons.dashboard_rounded,
      highlights: [
        "Open the top-left menu (☰) anytime for Exercise Library & GymStore",
        "All your data syncs live with MongoDB via secure JWT auth",
      ],
    ),
    _TutorialStep(
      badge: "STEP 2 OF 4",
      title: "Log Workouts & Auto PRs",
      description:
          "Tap Start Workout from Home or Workouts to add exercises, sets, reps, and weights. LiftLog calculates total volume and updates your Personal Records automatically.",
      icon: Icons.fitness_center_rounded,
      highlights: [
        "Filter past sessions by exercise name (e.g. Bench Press)",
        "Sync all-time Personal Records with one tap",
      ],
    ),
    _TutorialStep(
      badge: "STEP 3 OF 4",
      title: "Scan & Track Nutrition",
      description:
          "Search real foods like Lays, KFC Kentucky Burger, Coca-Cola, or Boiled Eggs — or tap Scan Food to scan a product barcode/QR code and log calories & macros instantly.",
      icon: Icons.qr_code_scanner_rounded,
      highlights: [
        "Switch between Servings and Grams for live macro math",
        "Supports EAN-13, UPC, QR codes & Open Food Facts fallback",
      ],
    ),
    _TutorialStep(
      badge: "STEP 4 OF 4",
      title: "Monitor Body Progress",
      description:
          "Record weigh-ins and body measurements in the Progress tab, view clean trend charts, and adjust your daily calorie & protein targets in Profile.",
      icon: Icons.show_chart_rounded,
      highlights: [
        "Track weight & body fat trends over time",
        "Replay this tutorial anytime from the side drawer menu",
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingTutorialScreen.seenKey, true);

    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }

    final target = ApiService().isLoggedIn
        ? const MainNavigationScreen()
        : const LoginScreen();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => target),
    );
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _finishTutorial();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // Top Bar with Logo + Theme Toggle + Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const LiftLogLogo(size: 32),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                "Quick Tour",
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.ink(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ThemeToggleButton(),
                          TextButton(
                            onPressed: _finishTutorial,
                            child: Text(
                              widget.isReplay ? "Close" : "Skip",
                              style: TextStyle(
                                color: AppTheme.inkSecondary(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Swipeable Tutorial Pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _steps.length,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemBuilder: (context, index) => _buildStepPage(_steps[index]),
                  ),
                ),

                // Dots + Navigation Controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_steps.length, (i) {
                          final active = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active ? AppTheme.accent(context) : AppTheme.border(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (_currentPage > 0) ...[
                            Expanded(
                              flex: 2,
                              child: SecondaryButton(
                                label: "Back",
                                onPressed: () => _pageController.previousPage(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOut,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: 3,
                            child: PrimaryButton(
                              label: isLast
                                  ? (widget.isReplay ? "Done" : "Get Started")
                                  : "Next",
                              icon: isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                              onPressed: _nextPage,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepPage(_TutorialStep step) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual Hero Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              color: AppTheme.charcoal,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLime.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    step.badge,
                    style: const TextStyle(
                      color: AppTheme.primaryLime,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLime,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(step.icon, size: 36, color: AppTheme.charcoal),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text(
            step.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.ink(context),
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            step.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.inkSecondary(context),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Highlight Tips Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.border(context)),
              boxShadow: AppTheme.shadow(context),
            ),
            child: Column(
              children: step.highlights
                  .map(
                    (tip) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.accent(context),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                color: AppTheme.ink(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorialStep {
  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final List<String> highlights;

  const _TutorialStep({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.highlights,
  });
}
