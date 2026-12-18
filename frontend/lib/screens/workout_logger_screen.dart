import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class WorkoutLoggerScreen extends StatefulWidget {
  final Map<String, dynamic>? existingWorkout;

  const WorkoutLoggerScreen({super.key, this.existingWorkout});

  @override
  State<WorkoutLoggerScreen> createState() => _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends State<WorkoutLoggerScreen> {
  final ApiService _api = ApiService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController = TextEditingController(text: "60");
  final TextEditingController _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;
  List<dynamic> _availableExercises = [];

  List<Map<String, dynamic>> _workoutExercises = [];

  @override
  void initState() {
    super.initState();
    _loadAvailableExercises();
    _initializeData();
  }

  void _initializeData() {
    if (widget.existingWorkout != null) {
      final w = widget.existingWorkout!;
      _nameController.text = w["workoutName"] ?? "";
      _durationController.text = (w["durationMinutes"] ?? 60).toString();
      _notesController.text = w["notes"] ?? "";
      if (w["date"] != null) {
        _selectedDate = DateTime.tryParse(w["date"].toString()) ?? DateTime.now();
      }

      final rawExs = w["exercises"] as List<dynamic>? ?? [];
      _workoutExercises = rawExs.map((e) {
        final rawSets = e["sets"] as List<dynamic>? ?? [];
        return {
          "name": e["name"] ?? "Exercise",
          "muscleGroup": e["muscleGroup"] ?? "General",
          "sets": rawSets.map((s) => {
            "setNumber": s["setNumber"] ?? 1,
            "weight": s["weight"] ?? 0,
            "reps": s["reps"] ?? 0,
          }).toList()
        };
      }).toList();
    } else {
      _nameController.text = "Push Day";
      _workoutExercises = [
        {
          "name": "Barbell Bench Press",
          "muscleGroup": "Chest",
          "sets": [
            {"setNumber": 1, "weight": 60, "reps": 10},
            {"setNumber": 2, "weight": 70, "reps": 8},
            {"setNumber": 3, "weight": 75, "reps": 5},
          ]
        }
      ];
    }
  }

  Future<void> _loadAvailableExercises() async {
    final list = await _api.getExercises();
    if (mounted) {
      setState(() {
        _availableExercises = list;
      });
    }
  }

  double _calculateTotalVolume() {
    double vol = 0;
    for (var ex in _workoutExercises) {
      final sets = ex["sets"] as List<dynamic>;
      for (var s in sets) {
        final w = (s["weight"] is num) ? (s["weight"] as num).toDouble() : (double.tryParse(s["weight"].toString()) ?? 0);
        final r = (s["reps"] is num) ? (s["reps"] as num).toInt() : (int.tryParse(s["reps"].toString()) ?? 0);
        vol += (w * r);
      }
    }
    return vol;
  }

  void _addSet(int exerciseIndex) {
    setState(() {
      final sets = _workoutExercises[exerciseIndex]["sets"] as List<dynamic>;
      final lastSet = sets.isNotEmpty ? sets.last : {"weight": 50, "reps": 10};
      sets.add({
        "setNumber": sets.length + 1,
        "weight": lastSet["weight"],
        "reps": lastSet["reps"],
      });
    });
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    setState(() {
      final sets = _workoutExercises[exerciseIndex]["sets"] as List<dynamic>;
      if (sets.length > 1) {
        sets.removeAt(setIndex);
        for (int i = 0; i < sets.length; i++) {
          sets[i]["setNumber"] = i + 1;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An exercise must have at least one set")),
        );
      }
    });
  }

  void _showAddExerciseDialog() {
    String searchQuery = "";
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
            final filtered = _availableExercises.where((e) {
              final name = (e["name"] ?? "").toString().toLowerCase();
              final muscle = (e["muscleGroup"] ?? "").toString().toLowerCase();
              final q = searchQuery.toLowerCase();
              return name.contains(q) || muscle.contains(q);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(16),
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
                  Text(
                    "Select Exercise to Add",
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      hintText: "Search exercise or muscle...",
                      prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        searchQuery = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text("No exercises found", style: TextStyle(color: AppTheme.textSecondary)),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (context, index) => const Divider(height: 1),
                            itemBuilder: (context, idx) {
                              final ex = filtered[idx];
                              return ListTile(
                                title: Text(
                                  ex["name"] ?? "",
                                  style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  "${ex["muscleGroup"]} • ${ex["equipment"] ?? "Equipment"}",
                                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                ),
                                trailing: const Icon(Icons.add_circle_outline, color: AppTheme.primaryGreen),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(() {
                                    _workoutExercises.add({
                                      "name": ex["name"],
                                      "muscleGroup": ex["muscleGroup"],
                                      "sets": [
                                        {"setNumber": 1, "weight": 40, "reps": 10},
                                        {"setNumber": 2, "weight": 45, "reps": 8},
                                        {"setNumber": 3, "weight": 50, "reps": 6},
                                      ]
                                    });
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveWorkout() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a workout name")),
      );
      return;
    }

    if (_workoutExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add at least one exercise")),
      );
      return;
    }

    setState(() => _isSaving = true);

    final payload = {
      "workoutName": name,
      "date": _selectedDate.toIso8601String(),
      "durationMinutes": int.tryParse(_durationController.text) ?? 60,
      "notes": _notesController.text.trim(),
      "exercises": _workoutExercises,
    };

    bool success = false;
    if (widget.existingWorkout != null) {
      final id = widget.existingWorkout!["_id"].toString();
      success = await _api.updateWorkout(id, payload);
    } else {
      success = await _api.createWorkout(payload);
    }

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.surfaceSecondary,
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                const SizedBox(width: 10),
                Text(
                  widget.existingWorkout != null
                      ? "Workout updated successfully!"
                      : "Workout session saved to MongoDB!",
                  style: TextStyle(color: AppTheme.textPrimary),
                ),
              ],
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.errorRed,
            content: Text("Failed to save workout. Please check your backend connection."),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalVol = _calculateTotalVolume();
    final isEditing = widget.existingWorkout != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Workout Session" : "Log Workout Session"),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveWorkout,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryGreen),
                  )
                : Icon(Icons.save, color: AppTheme.primaryGreen),
            label: Text(
              _isSaving ? "Saving..." : "Save",
              style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Workout Name & Date Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    decoration: const InputDecoration(
                      labelText: "Workout Name",
                      hintText: "e.g. Push Day, Heavy Legs, Chest & Triceps",
                      prefixIcon: Icon(Icons.edit_outlined, color: AppTheme.primaryGreen),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                              builder: (context, child) {
                                return Theme(
                                  data: (AppTheme.isDark(context) ? AppTheme.darkTheme : AppTheme.lightTheme),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() => _selectedDate = picked);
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
                                Icon(Icons.calendar_month, color: AppTheme.textSecondary, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat("yyyy-MM-dd").format(_selectedDate),
                                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                          decoration: InputDecoration(
                            labelText: "Duration (min)",
                            prefixIcon: Icon(Icons.timer_outlined, color: AppTheme.textSecondary, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: "Session Notes (Optional)",
                      hintText: "e.g. High intensity, clean lockouts, felt strong",
                      prefixIcon: Icon(Icons.notes, color: AppTheme.textSecondary, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Live Volume Meter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt, color: AppTheme.primaryGreen, size: 20),
                      const SizedBox(width: 8),
                      Text("Estimated Total Volume:", style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                  Text(
                    "${totalVol.toStringAsFixed(0)} kg",
                    style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Exercises Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Exercises (${_workoutExercises.length})",
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddExerciseDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text("Add Exercise"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Exercises and Sets List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _workoutExercises.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, exIdx) {
                final ex = _workoutExercises[exIdx];
                final sets = ex["sets"] as List<dynamic>;

                return Container(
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
                                  ex["name"] ?? "Exercise",
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    ex["muscleGroup"] ?? "Muscle",
                                    style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed, size: 20),
                            tooltip: "Remove Exercise",
                            onPressed: () {
                              setState(() {
                                _workoutExercises.removeAt(exIdx);
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Row(
                          children: [
                            SizedBox(width: 40, child: Text("SET", style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold))),
                            Expanded(child: Text("WEIGHT (KG)", style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold))),
                            const SizedBox(width: 12),
                            Expanded(child: Text("REPS", style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold))),
                            SizedBox(width: 40),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: sets.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, setIdx) {
                          final s = sets[setIdx];
                          return Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  "${s["setNumber"]}",
                                  style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ),
                              Expanded(
                                child: TextFormField(
                                  initialValue: "${s["weight"]}",
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                                  decoration: const InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                  onChanged: (val) {
                                    s["weight"] = double.tryParse(val) ?? 0;
                                    setState(() {});
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  initialValue: "${s["reps"]}",
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                                  decoration: const InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                  onChanged: (val) {
                                    s["reps"] = int.tryParse(val) ?? 0;
                                    setState(() {});
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 40,
                                child: IconButton(
                                  icon: Icon(Icons.close, color: AppTheme.textMuted, size: 18),
                                  onPressed: () => _removeSet(exIdx, setIdx),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 10),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => _addSet(exIdx),
                          icon: const Icon(Icons.add, size: 16, color: AppTheme.primaryGreen),
                          label: const Text(
                            "Add Set",
                            style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveWorkout,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : const Icon(Icons.check, color: Colors.black),
                label: Text(
                  _isSaving ? "Saving to MongoDB..." : (isEditing ? "Update Workout" : "Save Workout Session"),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
