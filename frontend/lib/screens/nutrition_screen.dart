import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'food_scanner_screen.dart';
import 'food_search_screen.dart';

class NutritionScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const NutritionScreen({super.key, this.onOpenDrawer});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late final TabController _tabController;

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  Map<String, dynamic>? _dailyData;
  List<dynamic> _history = [];
  Map<String, dynamic>? _targetsPlan;

  // Macro calculator controllers
  final _ageCtrl = TextEditingController(text: "22");
  final _weightCtrl = TextEditingController(text: "78");
  final _heightCtrl = TextEditingController(text: "180");
  final _budgetCtrl = TextEditingController(text: "1000");
  String _gender = "Male";
  String _activity = "moderate";
  String _goal = "muscle_gain";
  Map<String, dynamic>? _budgetPlan;
  bool _isCalculating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  String get _dateString => DateFormat('yyyy-MM-dd').format(_selectedDate);

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _api.getDailyNutrition(date: _dateString),
      _api.getNutritionHistory(days: 7),
      _api.getNutrition(),
    ]);

    if (!mounted) return;
    final daily = results[0] as Map<String, dynamic>?;
    final history = results[1] as List<dynamic>;
    final plan = results[2] as Map<String, dynamic>?;

    if (plan != null) {
      _ageCtrl.text = (plan["age"] ?? 22).toString();
      _weightCtrl.text = (plan["weightKg"] ?? 78).toString();
      _heightCtrl.text = (plan["heightCm"] ?? 180).toString();
      _gender = plan["gender"] ?? "Male";
      _activity = plan["activityLevel"] ?? "moderate";
      _goal = plan["fitnessGoal"] ?? "muscle_gain";
    }

    setState(() {
      _dailyData = daily;
      _history = history;
      _targetsPlan = plan;
      _isLoading = false;
    });
  }

  Future<void> _openScanner([String mealType = "Snack"]) async {
    final logged = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodScannerScreen(
          initialMealType: mealType,
          selectedDate: _dateString,
        ),
      ),
    );
    if (logged == true) _loadAll();
  }

  Future<void> _openSearch([String mealType = "Lunch"]) async {
    final logged = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(
          initialMealType: mealType,
          selectedDate: _dateString,
        ),
      ),
    );
    if (logged == true) _loadAll();
  }

  Future<void> _editEntryQuantity(Map<String, dynamic> entry) async {
    final qtyCtrl = TextEditingController(text: (entry["quantity"] ?? 1).toString());
    String mode = entry["entryMode"] ?? "servings";

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(entry["productName"] ?? "Edit Entry", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: "servings", label: Text("Servings")),
                  ButtonSegment(value: "grams", label: Text("Grams")),
                ],
                selected: {mode},
                onSelectionChanged: (v) => setDialogState(() => mode = v.first),
              ),
              const SizedBox(height: 12),
              InputField(
                controller: qtyCtrl,
                label: mode == "grams" ? "Quantity (grams)" : "Number of servings",
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
            PrimaryButton(
              label: "Update",
              fullWidth: false,
              onPressed: () async {
                final q = double.tryParse(qtyCtrl.text) ?? 0;
                if (q <= 0) return;
                final ok = await _api.updateFoodEntry(entry["_id"].toString(), {
                  "entryMode": mode,
                  "quantity": q,
                });
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
            ),
          ],
        ),
      ),
    );

    if (updated == true) _loadAll();
  }

  Future<void> _deleteEntry(String id) async {
    final ok = await _api.deleteFoodEntry(id);
    if (ok) _loadAll();
  }

  Future<void> _recalculateTargets() async {
    setState(() => _isCalculating = true);
    final res = await _api.calculateNutrition({
      "age": int.tryParse(_ageCtrl.text) ?? 22,
      "weightKg": double.tryParse(_weightCtrl.text) ?? 78,
      "heightCm": double.tryParse(_heightCtrl.text) ?? 180,
      "gender": _gender,
      "activityLevel": _activity,
      "fitnessGoal": _goal,
    });
    if (!mounted) return;
    setState(() => _isCalculating = false);
    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Daily calorie and macro targets updated!")),
      );
      _loadAll();
    }
  }

  Future<void> _generateBudgetPlan() async {
    final budget = double.tryParse(_budgetCtrl.text) ?? 1000;
    final res = await _api.getNutritionBudgetPlan(budget);
    if (mounted) setState(() => _budgetPlan = res);
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text("Nutrition"),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: "Scan Barcode / QR",
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _openScanner(),
          ),
          IconButton(
            tooltip: "Search Food",
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _openSearch(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.ink(context),
          unselectedLabelColor: AppTheme.inkMuted(context),
          indicatorColor: AppTheme.primaryLime,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: "Daily Log"),
            Tab(text: "Targets & Planner"),
          ],
        ),
      ),
      body: _isLoading
          ? const LoadingIndicator(message: "Loading nutrition data...")
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDailyLogTab(),
                _buildTargetsTab(),
              ],
            ),
    );
  }

  Widget _buildDailyLogTab() {
    final totals = (_dailyData?["totals"] as Map<String, dynamic>?) ?? {};
    final targets = (_dailyData?["targets"] as Map<String, dynamic>?) ?? {};
    final entries = (_dailyData?["entries"] as List<dynamic>?) ?? [];

    final isToday = _dateString == DateFormat('yyyy-MM-dd').format(DateTime.now());

    return RefreshIndicator(
      color: AppTheme.charcoal,
      backgroundColor: AppTheme.primaryLime,
      onRefresh: _loadAll,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // Date Switcher
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.card(context),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: AppTheme.border(context)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () {
                        setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
                        _loadAll();
                      },
                    ),
                    Text(
                      isToday ? "Today, ${DateFormat('MMM d').format(_selectedDate)}" : DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                      style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: isToday
                          ? null
                          : () {
                              setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));
                              _loadAll();
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Daily Calorie & Macro Summary Card
              NutritionCard(
                consumedCalories: (totals["calories"] as num?)?.toInt() ?? 0,
                targetCalories: (targets["calories"] as num?)?.toInt() ?? 2400,
                protein: (totals["protein"] as num?)?.toDouble() ?? 0,
                targetProtein: (targets["protein"] as num?)?.toDouble() ?? 150,
                carbs: (totals["carbohydrates"] as num?)?.toDouble() ?? 0,
                targetCarbs: (targets["carbohydrates"] as num?)?.toDouble() ?? 280,
                fat: (totals["fat"] as num?)?.toDouble() ?? 0,
                targetFat: (targets["fat"] as num?)?.toDouble() ?? 70,
                onScanFood: () => _openScanner(),
                onAddFood: () => _openSearch(),
              ),
              const SizedBox(height: 18),

              // Meal Sections
              ...["Breakfast", "Lunch", "Dinner", "Snack"].map((meal) {
                final mealEntries = entries.where((e) => (e["mealType"] ?? "Lunch") == meal).toList();
                final mealCalories = mealEntries.fold<int>(
                  0,
                  (sum, e) => sum + ((e["calories"] as num?)?.toInt() ?? 0),
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.card(context),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: AppTheme.border(context)),
                    boxShadow: AppTheme.shadow(context),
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
                                meal,
                                style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w800, fontSize: 15.5),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "$mealCalories kcal",
                                style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => _openSearch(meal),
                            icon: Icon(Icons.add_rounded, size: 18, color: AppTheme.ink(context)),
                            label: Text("Add", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      if (mealEntries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text("No items logged.", style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12.5)),
                        )
                      else
                        ...mealEntries.map((item) {
                          final map = item as Map<String, dynamic>;
                          final qty = map["quantity"] ?? 1;
                          final mode = map["entryMode"] == "grams" ? "${qty}g" : "${qty}x ${map["servingSizeLabel"] ?? "serving"}";
                          return Column(
                            children: [
                              const Divider(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => _editEntryQuantity(map),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            map["productName"] ?? "Food",
                                            style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 14),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "$mode  •  P:${map["protein"] ?? 0}g  C:${map["carbohydrates"] ?? 0}g  F:${map["fat"] ?? 0}g",
                                            style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Text(
                                    "${map["calories"] ?? 0} kcal",
                                    style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w800, fontSize: 13.5),
                                  ),
                                  IconButton(
                                    tooltip: "Edit quantity",
                                    icon: Icon(Icons.edit_outlined, size: 18, color: AppTheme.inkMuted(context)),
                                    onPressed: () => _editEntryQuantity(map),
                                  ),
                                  IconButton(
                                    tooltip: "Delete",
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.errorRed),
                                    onPressed: () => _deleteEntry(map["_id"].toString()),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }),
                    ],
                  ),
                );
              }),

              // Recent 7-Day History Summary
              if (_history.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  "Recent Daily History",
                  style: TextStyle(color: AppTheme.ink(context), fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ..._history.map((day) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.card(context),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: AppTheme.border(context)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day["date"] ?? "",
                              style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700),
                            ),
                            Text(
                              "${day["entriesCount"] ?? 0} items  •  P:${day["protein"] ?? 0}g  C:${day["carbohydrates"] ?? 0}g  F:${day["fat"] ?? 0}g",
                              style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 12),
                            ),
                          ],
                        ),
                        Text(
                          "${day["calories"] ?? 0} kcal",
                          style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetsTab() {
    final targetCal = _targetsPlan?["targetCalories"] ?? 2400;
    final bmr = _targetsPlan?["bmr"] ?? 1750;
    final tdee = _targetsPlan?["tdee"] ?? 2500;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.card(context),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: AppTheme.border(context)),
                boxShadow: AppTheme.shadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Macro Target Calculator (Mifflin-St Jeor)",
                    style: TextStyle(color: AppTheme.ink(context), fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Current: $targetCal kcal/day  •  BMR: $bmr  •  TDEE: $tdee",
                    style: TextStyle(color: AppTheme.accent(context), fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: InputField(controller: _ageCtrl, label: "Age", keyboardType: TextInputType.number)),
                      const SizedBox(width: 8),
                      Expanded(child: InputField(controller: _weightCtrl, label: "Weight", keyboardType: TextInputType.number)),
                      const SizedBox(width: 8),
                      Expanded(child: InputField(controller: _heightCtrl, label: "Height", keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: "Gender"),
                    items: const [
                      DropdownMenuItem(value: "Male", child: Text("Male")),
                      DropdownMenuItem(value: "Female", child: Text("Female")),
                    ],
                    onChanged: (v) => setState(() => _gender = v ?? "Male"),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _activity,
                    decoration: const InputDecoration(labelText: "Activity Level"),
                    items: const [
                      DropdownMenuItem(value: "sedentary", child: Text("Sedentary")),
                      DropdownMenuItem(value: "light", child: Text("Lightly Active")),
                      DropdownMenuItem(value: "moderate", child: Text("Moderately Active")),
                      DropdownMenuItem(value: "very_active", child: Text("Very Active")),
                    ],
                    onChanged: (v) => setState(() => _activity = v ?? "moderate"),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _goal,
                    decoration: const InputDecoration(labelText: "Fitness Goal"),
                    items: const [
                      DropdownMenuItem(value: "muscle_gain", child: Text("Muscle Gain (+350 kcal)")),
                      DropdownMenuItem(value: "maintenance", child: Text("Maintenance")),
                      DropdownMenuItem(value: "fat_loss", child: Text("Fat Loss (-450 kcal)")),
                    ],
                    onChanged: (v) => setState(() => _goal = v ?? "muscle_gain"),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: "Calculate & Save Targets",
                    isLoading: _isCalculating,
                    onPressed: _recalculateTargets,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Budget Meal Planner (preserved existing feature)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.card(context),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: AppTheme.border(context)),
                boxShadow: AppTheme.shadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "PKR Budget Meal Planner",
                    style: TextStyle(color: AppTheme.ink(context), fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Generate a high-protein whole-food meal outline within your daily PKR budget.",
                    style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InputField(
                          controller: _budgetCtrl,
                          label: "Daily Budget (PKR)",
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      PrimaryButton(
                        label: "Generate",
                        fullWidth: false,
                        onPressed: _generateBudgetPlan,
                      ),
                    ],
                  ),
                  if (_budgetPlan != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      "Est. Total: PKR ${_budgetPlan!["totalCostPKR"]}  •  ${_budgetPlan!["totalCalories"]} kcal  •  ${_budgetPlan!["totalProtein"]}g protein",
                      style: const TextStyle(color: AppTheme.primaryLimeDark, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    ...((_budgetPlan!["meals"] as List?) ?? []).map((m) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(m["name"] ?? "", style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          subtitle: Text("${m["category"]} • ${m["portion"]}", style: const TextStyle(fontSize: 12)),
                          trailing: Text("PKR ${m["estimatedCostPKR"]}", style: const TextStyle(fontWeight: FontWeight.w700)),
                        )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
