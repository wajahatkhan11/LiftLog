import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  List<dynamic> _exercises = [];
  String _selectedMuscle = "All";
  String _searchQuery = "";

  final List<String> _muscleGroups = [
    "All",
    "Chest",
    "Back",
    "Shoulders",
    "Biceps",
    "Triceps",
    "Legs",
    "Abs"
  ];

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() => _isLoading = true);
    final list = await _api.getExercises(
      muscleGroup: _selectedMuscle == "All" ? null : _selectedMuscle,
      query: _searchQuery.isEmpty ? null : _searchQuery,
    );
    if (mounted) {
      setState(() {
        _exercises = list;
        _isLoading = false;
      });
    }
  }

  void _showAddExerciseDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedMuscle = "Chest";
    String selectedType = "Compound";
    String selectedEquipment = "Barbell";

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppTheme.dividerColor),
              ),
              title: Text(
                "Add Custom Exercise",
                style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      style: TextStyle(color: AppTheme.textPrimary),
                      decoration: InputDecoration(
                        labelText: "Exercise Name",
                        hintText: "e.g. Bulgarian Split Squat",
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedMuscle,
                      dropdownColor: AppTheme.surfaceSecondary,
                      decoration: InputDecoration(labelText: "Muscle Group"),
                      items: _muscleGroups
                          .where((m) => m != "All")
                          .map((m) => DropdownMenuItem(value: m, child: Text(m, style: TextStyle(color: AppTheme.textPrimary))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedMuscle = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      dropdownColor: AppTheme.surfaceSecondary,
                      decoration: InputDecoration(labelText: "Exercise Type"),
                      items: ["Compound", "Isolation"]
                          .map((t) => DropdownMenuItem(value: t, child: Text(t, style: TextStyle(color: AppTheme.textPrimary))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedType = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedEquipment,
                      dropdownColor: AppTheme.surfaceSecondary,
                      decoration: InputDecoration(labelText: "Equipment"),
                      items: ["Barbell", "Dumbbell", "Cable", "Machine", "Bodyweight"]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: AppTheme.textPrimary))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedEquipment = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      style: TextStyle(color: AppTheme.textPrimary),
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: "Description",
                        hintText: "Primary cues and muscle targets",
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text("Cancel", style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;

                    Navigator.pop(ctx);
                    final success = await _api.createExercise({
                      "name": name,
                      "muscleGroup": selectedMuscle,
                      "exerciseType": selectedType,
                      "equipment": selectedEquipment,
                      "description": descCtrl.text.trim(),
                    });

                    if (success) {
                      _loadExercises();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppTheme.surfaceSecondary,
                            content: Text("Exercise '$name' added to MongoDB!", style: const TextStyle(color: AppTheme.primaryGreen)),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text("Save Exercise"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Exercise Library"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: _loadExercises,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddExerciseDialog,
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.black,
        icon: Icon(Icons.add),
        label: Text("New Exercise", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search exercises by name...",
                prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
              ),
              onChanged: (val) {
                _searchQuery = val;
                _loadExercises();
              },
            ),
          ),

          // Muscle Group Filter Chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              scrollDirection: Axis.horizontal,
              itemCount: _muscleGroups.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final muscle = _muscleGroups[idx];
                final isSelected = _selectedMuscle == muscle;

                return ChoiceChip(
                  label: Text(muscle),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.surfaceSecondary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppTheme.primaryGreen : AppTheme.dividerColor,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedMuscle = muscle);
                      _loadExercises();
                    }
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Exercises List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
                : _exercises.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: "No Exercises Found",
                        message: "Try searching with a different term or select another muscle group.",
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        itemCount: _exercises.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final ex = _exercises[idx];
                          final name = ex["name"] ?? "Exercise";
                          final muscle = ex["muscleGroup"] ?? "General";
                          final type = ex["exerciseType"] ?? "Compound";
                          final equipment = ex["equipment"] ?? "Barbell";
                          final description = ex["description"] ?? "";

                          return Container(
                            padding: const EdgeInsets.all(16),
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
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: type == "Compound"
                                            ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                                            : AppTheme.accentBlue.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        type,
                                        style: TextStyle(
                                          color: type == "Compound" ? AppTheme.primaryGreen : AppTheme.accentBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        muscle,
                                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        equipment,
                                        style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    description,
                                    style: TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
