import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import '../widgets/stat_card.dart';
import '../widgets/empty_state.dart';
import 'workout_logger_screen.dart';
import 'food_scanner_screen.dart';
import 'food_search_screen.dart';
import 'profile_setup_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigate;
  final VoidCallback? onOpenDrawer;

  const DashboardScreen({super.key, required this.onNavigate, this.onOpenDrawer});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  String? _errorMessage;

  Map<String, dynamic>? _summary;
  Map<String, dynamic>? _user;
  List<dynamic> _weeklyStats = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _api.getDashboardSummary(),
        _api.getUserProfile(),
        _api.getWeeklyStats(),
      ]);

      if (!mounted) return;
      final summary = results[0] as Map<String, dynamic>?;
      final user = results[1] as Map<String, dynamic>?;
      final weekly = results[2] as List<dynamic>;

      setState(() {
        _summary = summary;
        _user = user;
        _weeklyStats = weekly;
        _isLoading = false;
        if (summary == null && user == null) {
          _errorMessage = "Could not load dashboard data. Please check your connection.";
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = "Could not connect to LiftLog server.";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: "Loading your fitness overview..."),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: "Connection Issue",
          message: _errorMessage!,
          buttonText: "Retry",
          onButtonPressed: _loadDashboardData,
        ),
      );
    }

    final userName = _user?["name"] ?? _api.userName;
    final totalWorkouts = (_summary?["totalWorkouts"] as num?)?.toInt() ?? 0;
    final workoutsThisWeek = (_summary?["workoutsThisWeek"] as num?)?.toInt() ?? 0;
    final todayWorkoutsCount = (_summary?["todayWorkoutsCount"] as num?)?.toInt() ?? 0;
    final todayVolume = (_summary?["todayWorkoutVolumeKg"] as num?)?.toInt() ?? 0;
    final latestWeight = _summary?["latestWeightKg"] ?? _user?["weightKg"];

    final nutToday = (_summary?["nutritionToday"] as Map<String, dynamic>?) ?? {};
    final consumedCal = (nutToday["calories"] as num?)?.toInt() ?? 0;
    final targetCal = (nutToday["targetCalories"] as num?)?.toInt() ?? 2400;
    final consumedProtein = (nutToday["protein"] as num?)?.toDouble() ?? 0;
    final targetProtein = (nutToday["targetProtein"] as num?)?.toDouble() ?? 150;
    final consumedCarbs = (nutToday["carbs"] as num?)?.toDouble() ?? 0;
    final targetCarbs = (nutToday["targetCarbs"] as num?)?.toDouble() ?? 280;
    final consumedFat = (nutToday["fat"] as num?)?.toDouble() ?? 0;
    final targetFat = (nutToday["targetFat"] as num?)?.toDouble() ?? 70;

    final recentWorkouts = (_summary?["recentWorkouts"] as List<dynamic>?) ?? [];
    final recentFoods = (_summary?["recentFoodLogs"] as List<dynamic>?) ?? [];
    final recentPRs = (_summary?["recentPRs"] as List<dynamic>?) ?? [];

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                tooltip: "Open Menu",
                icon: const Icon(Icons.menu_rounded),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: Row(
          children: [
            const LiftLogLogo(size: 34),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.4),
                children: [
                  TextSpan(text: "Lift", style: TextStyle(color: AppTheme.ink(context))),
                  TextSpan(text: "Log", style: TextStyle(color: AppTheme.accent(context))),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDashboardData,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.charcoal,
        backgroundColor: AppTheme.primaryLime,
        onRefresh: _loadDashboardData,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // Offline / Pending Auto-Sync Status Banner
                ValueListenableBuilder<int>(
                  valueListenable: _api.pendingSyncCount,
                  builder: (context, pending, _) {
                    if (!_api.isOffline && pending == 0) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.card(context),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: _api.isOffline ? AppTheme.warningOrange : AppTheme.primaryLime,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _api.isOffline ? Icons.cloud_off_rounded : Icons.sync_rounded,
                            color: _api.isOffline ? AppTheme.warningOrange : AppTheme.accent(context),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              pending > 0
                                  ? "$pending offline update(s) queued — auto-syncs when server is online."
                                  : "Offline Mode — showing cached data. Changes will sync when server turns on.",
                              style: TextStyle(
                                color: AppTheme.ink(context),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final synced = await _api.syncPendingChanges();
                              if (!context.mounted) return;
                              if (synced > 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Synced $synced offline update(s) to MongoDB!")),
                                );
                              }
                              _loadDashboardData();
                            },
                            child: Text(
                              "Sync Now",
                              style: TextStyle(
                                color: AppTheme.accent(context),
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                if (_user != null &&
                    (_user!["weightKg"] == null ||
                        _user!["heightCm"] == null ||
                        _user!["age"] == null)) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.limeTint(context),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: AppTheme.primaryLime, width: 1.4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.person_add_alt_1_rounded, color: AppTheme.ink(context), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Complete Your Body Stats",
                                style: TextStyle(
                                  color: AppTheme.ink(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Enter your age, height, and weight to personalize your daily calorie & macro goals.",
                          style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 12.5),
                        ),
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: "Enter Height & Weight",
                          icon: Icons.straighten_rounded,
                          onPressed: () async {
                            final saved = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ProfileSetupScreen(fromDashboardPrompt: true),
                              ),
                            );
                            if (saved == true) _loadDashboardData();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 1. Welcome Banner + Today's Workout CTA
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.charcoal,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMM d').format(DateTime.now()),
                        style: const TextStyle(color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Welcome back, ${userName.isNotEmpty ? userName : 'Athlete'}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        todayWorkoutsCount > 0
                            ? "Today: $todayWorkoutsCount session(s) completed  •  $todayVolume kg lifted"
                            : "No workout logged yet today. Ready to train?",
                        style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          PrimaryButton(
                            label: "Start Workout",
                            icon: Icons.play_arrow_rounded,
                            fullWidth: false,
                            onPressed: () async {
                              final saved = await Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()),
                              );
                              if (saved == true) _loadDashboardData();
                            },
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final logged = await Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const FoodScannerScreen()),
                              );
                              if (logged == true) _loadDashboardData();
                            },
                            icon: const Icon(Icons.qr_code_scanner, size: 18, color: AppTheme.primaryLime),
                            label: const Text("Scan Food", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Daily Nutrition Summary Card
                NutritionCard(
                  consumedCalories: consumedCal,
                  targetCalories: targetCal,
                  protein: consumedProtein,
                  targetProtein: targetProtein,
                  carbs: consumedCarbs,
                  targetCarbs: targetCarbs,
                  fat: consumedFat,
                  targetFat: targetFat,
                  onScanFood: () async {
                    final logged = await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const FoodScannerScreen()),
                    );
                    if (logged == true) _loadDashboardData();
                  },
                  onAddFood: () async {
                    final logged = await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const FoodSearchScreen()),
                    );
                    if (logged == true) _loadDashboardData();
                  },
                ),
                const SizedBox(height: 18),

                // 3. Key Activity KPI Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 600 ? 4 : 2;
                    return GridView(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: 118,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          title: "This Week",
                          value: "$workoutsThisWeek",
                          subtitle: "Workouts logged",
                          icon: Icons.calendar_today_rounded,
                          accentColor: AppTheme.primaryLimeDark,
                        ),
                        StatCard(
                          title: "Total Sessions",
                          value: "$totalWorkouts",
                          subtitle: "All-time workouts",
                          icon: Icons.fitness_center_rounded,
                          accentColor: AppTheme.charcoal,
                        ),
                        StatCard(
                          title: "Body Weight",
                          value: latestWeight != null ? "$latestWeight kg" : "--",
                          subtitle: "Latest weigh-in",
                          icon: Icons.monitor_weight_outlined,
                          accentColor: AppTheme.accentBlue,
                        ),
                        StatCard(
                          title: "Personal Bests",
                          value: "${recentPRs.length}+",
                          subtitle: "Tracked lifts",
                          icon: Icons.emoji_events_outlined,
                          accentColor: AppTheme.warningOrange,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // 4. Weekly Activity Chart
                if (_weeklyStats.isNotEmpty) ...[
                  _sectionHeader("Weekly Activity", "View Progress", () => widget.onNavigate(3)),
                  const SizedBox(height: 10),
                  _buildWeeklyActivityChart(),
                  const SizedBox(height: 20),
                ],

                // 5. Recent Food Entries
                _sectionHeader("Recent Food Entries", "Nutrition", () => widget.onNavigate(2)),
                const SizedBox(height: 10),
                if (recentFoods.isEmpty)
                  _emptyInlineCard("No foods logged yet today. Tap Scan Food or Search Food to start tracking.")
                else
                  ...recentFoods.map((entry) => _buildFoodEntryTile(entry)),
                const SizedBox(height: 20),

                // 6. Recent Workouts
                _sectionHeader("Recent Workouts", "See All", () => widget.onNavigate(1)),
                const SizedBox(height: 10),
                if (recentWorkouts.isEmpty)
                  _emptyInlineCard("No workouts recorded yet. Tap Start Workout above to log your first session.")
                else
                  ...recentWorkouts.map((w) {
                    final dateStr = w["date"] != null
                        ? DateFormat('MMM d, yyyy').format(DateTime.parse(w["date"].toString()))
                        : "Recent";
                    final exCount = (w["exercises"] as List?)?.length ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: WorkoutCard(
                        title: w["workoutName"] ?? "Workout Session",
                        subtitle: "$dateStr  •  $exCount exercises",
                        volumeText: "${w["totalVolumeKg"] ?? 0} kg",
                        durationText: "${w["durationMinutes"] ?? 45} min",
                        onTap: () => widget.onNavigate(1),
                      ),
                    );
                  }),
                const SizedBox(height: 14),

                // 7. Personal Records
                _sectionHeader("Personal Records", "All PRs", () => widget.onNavigate(3)),
                const SizedBox(height: 10),
                if (recentPRs.isEmpty)
                  _emptyInlineCard("Log workouts to automatically track your Personal Records.")
                else
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentPRs.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final pr = recentPRs[index];
                        final weight = pr["currentPR"] ?? pr["weightKg"] ?? 0;
                        return Container(
                          width: 175,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.card(context),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(color: AppTheme.border(context)),
                            boxShadow: AppTheme.shadow(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.emoji_events_rounded, color: AppTheme.warningOrange, size: 16),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      pr["muscleGroup"] ?? "PR",
                                      style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11.5, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                pr["exerciseName"] ?? "Exercise",
                                style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 13.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "$weight kg",
                                style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w900, fontSize: 18),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyActivityChart() {
    final recentWeeks = _weeklyStats.length > 6
        ? _weeklyStats.sublist(_weeklyStats.length - 6)
        : _weeklyStats;
    double maxY = 5;
    for (final w in recentWeeks) {
      final count = (w["workoutCount"] as num?)?.toDouble() ?? 0;
      if (count + 1 > maxY) maxY = count + 1;
    }

    return Container(
      height: 185,
      padding: const EdgeInsets.fromLTRB(14, 18, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: AppTheme.shadow(context),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border(context), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (val, _) => Text(
                  val.toInt().toString(),
                  style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= recentWeeks.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "W${recentWeeks[idx]["week"]}",
                      style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(recentWeeks.length, (i) {
            final count = (recentWeeks[i]["workoutCount"] as num?)?.toDouble() ?? 0;
            final barColor = i == recentWeeks.length - 1
                ? AppTheme.primaryLime
                : (AppTheme.isDark(context) ? AppTheme.darkTextSecondary : AppTheme.charcoal);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: count,
                  color: barColor,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFoodEntryTile(dynamic entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.limeTint(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.restaurant, color: AppTheme.accent(context), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry["productName"] ?? "Food",
                  style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "${entry["mealType"] ?? "Meal"}  •  P:${entry["protein"] ?? 0}g  C:${entry["carbohydrates"] ?? 0}g  F:${entry["fat"] ?? 0}g",
                  style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            "${entry["calories"] ?? 0} kcal",
            style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
        ],
      ),
    );
  }

  Widget _emptyInlineCard(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Text(text, style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13.5)),
    );
  }

  Widget _sectionHeader(String title, String actionText, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppTheme.ink(context),
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionText,
            style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
