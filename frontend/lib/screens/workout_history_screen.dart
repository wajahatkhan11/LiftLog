import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/design_system.dart';
import 'workout_logger_screen.dart';
import 'exercise_library_screen.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const WorkoutHistoryScreen({super.key, this.onOpenDrawer});

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  List<dynamic> _workouts = [];
  String _exerciseFilter = "";
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    setState(() => _isLoading = true);
    final workouts = await _api.getWorkouts(
      exercise: _exerciseFilter.isEmpty ? null : _exerciseFilter,
      startDate: _startDate?.toIso8601String(),
      endDate: _endDate?.toIso8601String(),
    );
    if (mounted) {
      setState(() {
        _workouts = workouts;
        _isLoading = false;
      });
    }
  }

  void _showWorkoutDetailsModal(Map<String, dynamic> w) {
    final exercises = (w["exercises"] as List<dynamic>?) ?? [];
    final name = w["workoutName"] ?? "Workout";
    final dateStr = w["dateString"] ?? (w["date"] != null ? w["date"].toString().split("T")[0] : "");
    final volume = w["totalVolumeKg"] ?? 0;
    final duration = w["durationMinutes"] ?? 0;
    final notes = w["notes"] ?? "";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(dateStr, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text("$duration mins", style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  const SizedBox(width: 16),
                  Icon(Icons.fitness_center, size: 16, color: AppTheme.primaryGreen),
                  const SizedBox(width: 4),
                  Text("$volume kg total volume", style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Note: $notes",
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                "Logged Exercises & Sets",
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, exIdx) {
                    final ex = exercises[exIdx];
                    final sets = (ex["sets"] as List<dynamic>?) ?? [];

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ex["name"] ?? "Exercise",
                                style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              Text(
                                ex["muscleGroup"] ?? "",
                                style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: sets.map((s) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.dividerColor),
                                ),
                                child: Text(
                                  "Set ${s["setNumber"]}: ${s["weight"]}kg × ${s["reps"]}",
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WorkoutLoggerScreen(existingWorkout: w),
                          ),
                        );
                        if (updated == true) _loadWorkouts();
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text("Edit Session"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed),
                    tooltip: "Delete Session",
                    onPressed: () {
                      Navigator.pop(ctx);
                      _confirmDeleteWorkout(w["_id"].toString(), name);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteWorkout(String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text("Delete Workout?", style: TextStyle(color: AppTheme.textPrimary)),
          content: Text("Are you sure you want to delete '$name'? This action cannot be undone.",
              style: TextStyle(color: AppTheme.textSecondary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                final success = await _api.deleteWorkout(id);
                if (success) {
                  _loadWorkouts();
                  messenger.showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.surfaceSecondary,
                      content: Text("Workout deleted from MongoDB", style: TextStyle(color: AppTheme.primaryGreen)),
                    ),
                  );
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                tooltip: "Open Menu",
                icon: const Icon(Icons.menu_rounded),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text("Workouts"),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: "Exercise Library",
            icon: Icon(Icons.fitness_center_rounded, color: AppTheme.ink(context)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExerciseLibraryScreen()),
              );
            },
          ),
          IconButton(
            tooltip: "Refresh",
            icon: Icon(Icons.refresh, color: AppTheme.inkSecondary(context)),
            onPressed: _loadWorkouts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WorkoutLoggerScreen()),
          );
          if (created == true) _loadWorkouts();
        },
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.add),
        label: Text("Log Workout", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search workouts by exercise (e.g. Bench Press)...",
                prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
                suffixIcon: _exerciseFilter.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: AppTheme.textMuted),
                        onPressed: () {
                          _exerciseFilter = "";
                          _loadWorkouts();
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                _exerciseFilter = val;
                _loadWorkouts();
              },
            ),
          ),

          // Workouts List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
                : _workouts.isEmpty
                    ? EmptyState(
                        icon: Icons.history,
                        title: "No Workouts Found",
                        message: _exerciseFilter.isNotEmpty
                            ? "No workout sessions contain the exercise '$_exerciseFilter'."
                            : "Start your fitness journey by logging your first workout session!",
                        buttonText: "Log Workout",
                        onButtonPressed: () async {
                          final created = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const WorkoutLoggerScreen()),
                          );
                          if (created == true) _loadWorkouts();
                        },
                      )
                    : RefreshIndicator(
                        color: AppTheme.primaryGreen,
                        backgroundColor: AppTheme.surface,
                        onRefresh: _loadWorkouts,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                          itemCount: _workouts.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, idx) {
                            final w = _workouts[idx];
                            final name = w["workoutName"] ?? "Workout";
                            final dateStr = w["dateString"] ?? (w["date"] != null ? w["date"].toString().split("T")[0] : "");
                            final volume = w["totalVolumeKg"] ?? 0;
                            final duration = w["durationMinutes"] ?? 0;
                            final exercises = (w["exercises"] as List<dynamic>?) ?? [];

                            return InkWell(
                              onTap: () => _showWorkoutDetailsModal(w),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppTheme.dividerColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          name,
                                          style: TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppTheme.surfaceSecondary,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            dateStr,
                                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      exercises.map((e) => "${e["name"]} (${(e["sets"] as List<dynamic>?)?.length ?? 0} sets)").join(" • "),
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.timer_outlined, size: 14, color: AppTheme.textMuted),
                                        const SizedBox(width: 4),
                                        Text("$duration mins", style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                        const SizedBox(width: 16),
                                        const Icon(Icons.fitness_center, size: 14, color: AppTheme.primaryGreen),
                                        const SizedBox(width: 4),
                                        Text(
                                          "$volume kg volume",
                                          style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                        const Spacer(),
                                        const Text("Details", style: TextStyle(color: AppTheme.accentBlue, fontSize: 12, fontWeight: FontWeight.bold)),
                                        const Icon(Icons.chevron_right, size: 16, color: AppTheme.accentBlue),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
