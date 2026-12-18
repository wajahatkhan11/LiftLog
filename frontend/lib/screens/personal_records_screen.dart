import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class PersonalRecordsScreen extends StatefulWidget {
  const PersonalRecordsScreen({super.key});

  @override
  State<PersonalRecordsScreen> createState() => _PersonalRecordsScreenState();
}

class _PersonalRecordsScreenState extends State<PersonalRecordsScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  bool _isSyncing = false;
  List<dynamic> _prs = [];

  @override
  void initState() {
    super.initState();
    _loadPRs();
  }

  Future<void> _loadPRs() async {
    setState(() => _isLoading = true);
    final prs = await _api.getPersonalRecords();
    if (mounted) {
      setState(() {
        _prs = prs;
        _isLoading = false;
      });
    }
  }

  Future<void> _syncPRs() async {
    setState(() => _isSyncing = true);
    final success = await _api.syncPersonalRecords();
    if (mounted) {
      setState(() => _isSyncing = false);
      if (success) {
        _loadPRs();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.surfaceSecondary,
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                SizedBox(width: 8),
                Text(
                  "PRs recalculated using MongoDB Aggregation Pipeline!",
                  style: TextStyle(color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  void _showPRHistoryDialog(Map<String, dynamic> pr) {
    final history = (pr["history"] as List<dynamic>?) ?? [];
    final name = pr["exerciseName"] ?? "Exercise";

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Text(
                "$name - Progression History",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Chronological record breakthroughs:",
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 16),
              if (history.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Text("No detailed history logged", style: TextStyle(color: AppTheme.textMuted)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: history.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final h = history[idx];
                      final weight = h["weight"] ?? 0;
                      final reps = h["reps"] ?? 0;
                      final dateStr = h["date"] != null ? h["date"].toString().split("T")[0] : "Recent";

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.15),
                          child: Text("${idx + 1}", style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(
                          "$weight kg × $reps reps",
                          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(dateStr, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        trailing: idx == history.length - 1
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGreen,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text("CURRENT PR", style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                              )
                            : null,
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Personal Records"),
        actions: [
          TextButton.icon(
            onPressed: _isSyncing ? null : _syncPRs,
            icon: _isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGreen),
                  )
                : Icon(Icons.sync, color: AppTheme.primaryGreen, size: 18),
            label: Text(
              _isSyncing ? "Syncing..." : "Sync Aggregation",
              style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : _prs.isEmpty
              ? EmptyState(
                  icon: Icons.emoji_events_outlined,
                  title: "No Records Found",
                  message: "Log workouts with heavy sets to automatically generate Personal Records.",
                  buttonText: "Sync Records",
                  onButtonPressed: _syncPRs,
                )
              : RefreshIndicator(
                  color: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.surface,
                  onRefresh: _loadPRs,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _prs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final pr = _prs[idx];
                      final name = pr["exerciseName"] ?? "Exercise";
                      final muscle = pr["muscleGroup"] ?? "Muscle";
                      final currentPR = pr["currentPR"] ?? 0;
                      final prevPR = pr["previousPR"] ?? 0;
                      final reps = pr["repsAtPR"] ?? 1;
                      final progress = pr["progressPercentage"] ?? 0;
                      final dateAchieved = pr["dateAchieved"] != null
                          ? pr["dateAchieved"].toString().split("T")[0]
                          : "Recently";

                      return InkWell(
                        onTap: () => _showPRHistoryDialog(pr),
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
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          muscle,
                                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      "+$progress%",
                                      style: TextStyle(
                                        color: AppTheme.primaryGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("CURRENT PR", style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 2),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            "$currentPR",
                                            style: TextStyle(
                                              color: AppTheme.primaryGreen,
                                              fontSize: 26,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            "kg × $reps reps",
                                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text("PREVIOUS", style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 2),
                                      Text(
                                        prevPR > 0 ? "$prevPR kg" : "First Record",
                                        style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.event_available, size: 14, color: AppTheme.textMuted),
                                      const SizedBox(width: 4),
                                      Text("Achieved on $dateAchieved", style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                    ],
                                  ),
                                  const Row(
                                    children: [
                                      Text("View History", style: TextStyle(color: AppTheme.accentBlue, fontSize: 12, fontWeight: FontWeight.bold)),
                                      SizedBox(width: 2),
                                      Icon(Icons.chevron_right, size: 16, color: AppTheme.accentBlue),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
