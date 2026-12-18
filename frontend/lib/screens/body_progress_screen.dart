import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class BodyProgressScreen extends StatefulWidget {
  const BodyProgressScreen({super.key});

  @override
  State<BodyProgressScreen> createState() => _BodyProgressScreenState();
}

class _BodyProgressScreenState extends State<BodyProgressScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  List<dynamic> _entriesAsc = [];
  List<dynamic> _entriesDesc = [];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _isLoading = true);
    final asc = await _api.getBodyProgress(sort: "asc");
    final desc = await _api.getBodyProgress(sort: "desc");
    if (mounted) {
      setState(() {
        _entriesAsc = asc;
        _entriesDesc = desc;
        _isLoading = false;
      });
    }
  }

  void _showAddWeighInDialog() {
    final weightCtrl = TextEditingController();
    final fatCtrl = TextEditingController();
    final chestCtrl = TextEditingController();
    final armsCtrl = TextEditingController();
    final waistCtrl = TextEditingController();
    final thighsCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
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
                      "Log Body Weight & Measurements",
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: "Weight (kg) *",
                              hintText: "e.g. 78.5",
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: fatCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: "Body Fat % (Optional)",
                              hintText: "e.g. 14.8",
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setModalState(() => selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceSecondary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.dividerColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: AppTheme.primaryGreen),
                            const SizedBox(width: 10),
                            Text(
                              "Date: ${DateFormat("yyyy-MM-dd").format(selectedDate)}",
                              style: TextStyle(color: AppTheme.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Body Measurements (cm - Optional)",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: chestCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: "Chest"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: armsCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: "Arms"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: waistCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: "Waist"),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: thighsCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: "Thighs"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(
                        labelText: "Notes (Optional)",
                        hintText: "e.g. Clean weigh-in, feeling hydrated",
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          final w = double.tryParse(weightCtrl.text);
                          if (w == null || w <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Please enter a valid weight in kg")),
                            );
                            return;
                          }

                          Navigator.pop(ctx);
                          final success = await _api.createBodyProgress({
                            "weightKg": w,
                            "date": selectedDate.toIso8601String(),
                            "bodyFatPercentage": double.tryParse(fatCtrl.text),
                            "measurements": {
                              "chestCm": double.tryParse(chestCtrl.text),
                              "armsCm": double.tryParse(armsCtrl.text),
                              "waistCm": double.tryParse(waistCtrl.text),
                              "thighsCm": double.tryParse(thighsCtrl.text),
                            },
                            "notes": notesCtrl.text.trim(),
                          });

                          if (success) {
                            _loadProgress();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppTheme.surfaceSecondary,
                                  content: Text("Weigh-in recorded in MongoDB!", style: TextStyle(color: AppTheme.primaryGreen)),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text("Save Weigh-In", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteProgress(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text("Delete Record?", style: TextStyle(color: AppTheme.textPrimary)),
        content: Text("Remove this weigh-in entry from MongoDB?", style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await _api.deleteBodyProgress(id);
              if (success) _loadProgress();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Body Progress Tracker"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: _loadProgress,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddWeighInDialog,
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.add),
        label: Text("Log Weight", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : _entriesAsc.isEmpty
              ? EmptyState(
                  icon: Icons.monitor_weight_outlined,
                  title: "No Progress Data",
                  message: "Start logging your body weight to view progression trends and charts.",
                  buttonText: "Log First Weight",
                  onButtonPressed: _showAddWeighInDialog,
                )
              : RefreshIndicator(
                  color: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.surface,
                  onRefresh: _loadProgress,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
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
                                    "Weight Progression (kg)",
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_entriesDesc.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "Current: ${_entriesDesc.first["weightKg"]} kg",
                                        style: TextStyle(
                                          color: AppTheme.primaryGreen,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 220,
                                child: _buildWeightChart(),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        Text(
                          "Weigh-In Logs",
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _entriesDesc.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final entry = _entriesDesc[idx];
                            final id = entry["_id"].toString();
                            final weight = entry["weightKg"] ?? 0;
                            final fat = entry["bodyFatPercentage"];
                            final dateStr = entry["dateString"] ?? (entry["date"] != null ? entry["date"].toString().split("T")[0] : "");
                            final measurements = entry["measurements"] as Map<String, dynamic>? ?? {};
                            final notes = entry["notes"] ?? "";

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.dividerColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "$weight kg",
                                            style: TextStyle(
                                              color: AppTheme.primaryGreen,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (fat != null) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              "($fat% BF)",
                                              style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            dateStr,
                                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.delete_outline, size: 18, color: AppTheme.textMuted),
                                            onPressed: () => _confirmDeleteProgress(id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (measurements.isNotEmpty && measurements.values.any((v) => v != null)) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      "Measurements: ${measurements.entries.where((e) => e.value != null).map((e) => "${e.key.replaceAll("Cm", "")}: ${e.value}cm").join(" • ")}",
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                    ),
                                  ],
                                  if (notes.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      notes,
                                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontStyle: FontStyle.italic),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildWeightChart() {
    if (_entriesAsc.isEmpty) {
      return const Center(child: Text("No chart data"));
    }

    final spots = <FlSpot>[];
    double minW = 200;
    double maxW = 0;

    for (int i = 0; i < _entriesAsc.length; i++) {
      final w = (_entriesAsc[i]["weightKg"] as num).toDouble();
      spots.add(FlSpot(i.toDouble(), w));
      if (w < minW) minW = w;
      if (w > maxW) maxW = w;
    }

    final yMin = (minW - 1).floorToDouble();
    final yMax = (maxW + 1).ceilToDouble();

    return LineChart(
      LineChartData(
        minY: yMin,
        maxY: yMax,
        gridData: const FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (val, meta) => Text(
                "${val.toInt()}",
                style: TextStyle(color: AppTheme.textMuted, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, meta) {
                final idx = val.toInt();
                if (idx >= 0 && idx < _entriesAsc.length && (idx == 0 || idx == _entriesAsc.length - 1 || idx % 2 == 0)) {
                  final d = _entriesAsc[idx]["dateString"] ?? "";
                  final parts = d.split("-");
                  final label = parts.length >= 3 ? "${parts[1]}/${parts[2]}" : "$idx";
                  return Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 10));
                }
                return const SizedBox();
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppTheme.primaryGreen,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primaryGreen.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
