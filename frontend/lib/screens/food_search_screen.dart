import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/nutrition_calculator.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import '../widgets/empty_state.dart';
import 'food_scanner_screen.dart';

class FoodSearchScreen extends StatefulWidget {
  final String initialMealType;
  final String? selectedDate;

  const FoodSearchScreen({
    super.key,
    this.initialMealType = "Lunch",
    this.selectedDate,
  });

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<dynamic> _results = [];
  String _selectedCategory = "All";
  bool _isLoading = true;
  bool _didLogFood = false;

  static const List<String> _categories = [
    "All",
    "Snacks",
    "Fast Food",
    "Beverages",
    "Dairy",
    "Protein & Eggs",
    "Pakistani Cuisine",
    "Grains & Bread",
    "Chocolate & Confectionery",
  ];

  @override
  void initState() {
    super.initState();
    _performSearch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      _performSearch();
    });
  }

  Future<void> _performSearch() async {
    setState(() => _isLoading = true);
    final items = await _api.searchFoods(
      query: _searchController.text,
      category: _selectedCategory,
    );
    if (mounted) {
      setState(() {
        _results = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddFoodSheet(Map<String, dynamic> product) async {
    String mealType = widget.initialMealType;
    String entryMode = "servings"; // "servings" or "grams"
    final qtyController = TextEditingController(text: "1");
    final servingGrams = (product["servingSizeGrams"] as num?)?.toDouble() ?? 100.0;
    final per100g = (product["per100g"] as Map<String, dynamic>?) ??
        {
          "calories": product["calories"] ?? 0,
          "protein": product["protein"] ?? 0,
          "carbohydrates": product["carbohydrates"] ?? 0,
          "fat": product["fat"] ?? 0,
        };
    final perServing = (product["perServing"] as Map<String, dynamic>?) ??
        {
          "calories": product["calories"] ?? 0,
          "protein": product["protein"] ?? 0,
          "carbohydrates": product["carbohydrates"] ?? 0,
          "fat": product["fat"] ?? 0,
        };

    bool isSaving = false;

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final qty = double.tryParse(qtyController.text) ?? 0;
            final macros = entryMode == "grams"
                ? NutritionCalculator.fromPer100g(per100g: per100g, grams: qty)
                : NutritionCalculator.fromServings(perServing: perServing, servings: qty);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    const SizedBox(height: 14),
                    Text(
                      product["productName"] ?? "Food Item",
                      style: TextStyle(
                        color: AppTheme.ink(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${product["brand"] ?? ""}  •  Serving: ${product["servingSizeLabel"] ?? "${servingGrams.toInt()}g"}  •  ${product["price"] != null ? "${product["currency"] ?? "PKR"} ${product["price"]}" : "Price unavailable"}",
                      style: TextStyle(color: AppTheme.inkSecondary(context), fontSize: 12.5),
                    ),
                    if (product["source"] != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        "Source: ${product["source"]}",
                        style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11.5),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Meal Type Selector
                    Text("Meal", style: TextStyle(color: AppTheme.ink(context), fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ["Breakfast", "Lunch", "Dinner", "Snack"].map((m) {
                        final selected = mealType == m;
                        return ChoiceChip(
                          label: Text(m),
                          selected: selected,
                          selectedColor: AppTheme.primaryLime,
                          backgroundColor: AppTheme.cardAlt(context),
                          labelStyle: TextStyle(
                            color: selected ? AppTheme.charcoal : AppTheme.ink(context),
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          onSelected: (_) => setModalState(() => mealType = m),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Mode & Quantity (stacked for narrow phone safety)
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: "servings", label: Text("Servings")),
                        ButtonSegment(value: "grams", label: Text("Grams (g)")),
                      ],
                      selected: {entryMode},
                      onSelectionChanged: (val) {
                        setModalState(() {
                          entryMode = val.first;
                          qtyController.text =
                              entryMode == "grams" ? servingGrams.toStringAsFixed(0) : "1";
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    InputField(
                      controller: qtyController,
                      label: entryMode == "grams" ? "Quantity (grams)" : "Number of servings",
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: 16),

                    // Live Calculated Macros Preview
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.cardAlt(context),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _previewStat("Calories", "${macros.calories}", "kcal"),
                          _previewStat("Protein", "${macros.protein}", "g"),
                          _previewStat("Carbs", "${macros.carbohydrates}", "g"),
                          _previewStat("Fat", "${macros.fat}", "g"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    PrimaryButton(
                      label: "Add to $mealType (${macros.calories} kcal)",
                      isLoading: isSaving,
                      onPressed: qty <= 0
                          ? null
                          : () async {
                              setModalState(() => isSaving = true);
                              final res = await _api.addFoodEntry({
                                "productId": product["productId"],
                                "mealType": mealType,
                                "entryMode": entryMode,
                                "quantity": qty,
                                "date": widget.selectedDate,
                                "source": "catalog",
                              });
                              if (ctx.mounted) {
                                Navigator.of(ctx).pop(res["success"] == true);
                              }
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (added == true && mounted) {
      _didLogFood = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product["productName"]} logged successfully.")),
      );
    }
  }

  Future<void> _showCustomFoodDialog() async {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final gramsCtrl = TextEditingController(text: "100");
    final calCtrl = TextEditingController();
    final proCtrl = TextEditingController(text: "0");
    final carbCtrl = TextEditingController(text: "0");
    final fatCtrl = TextEditingController(text: "0");
    String mealType = widget.initialMealType;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text("Add Custom Food", style: TextStyle(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InputField(controller: nameCtrl, label: "Food name", hint: "e.g. Homemade Chicken Sandwich"),
                const SizedBox(height: 10),
                InputField(controller: brandCtrl, label: "Brand / Source (optional)", hint: "Homemade"),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InputField(
                        controller: gramsCtrl,
                        label: "Serving (g)",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InputField(
                        controller: calCtrl,
                        label: "Calories (kcal)",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InputField(
                        controller: proCtrl,
                        label: "Protein (g)",
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InputField(
                        controller: carbCtrl,
                        label: "Carbs (g)",
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InputField(
                        controller: fatCtrl,
                        label: "Fat (g)",
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: mealType,
                  decoration: const InputDecoration(labelText: "Meal"),
                  items: ["Breakfast", "Lunch", "Dinner", "Snack"]
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => mealType = v ?? "Lunch"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
            PrimaryButton(
              label: "Log Food",
              fullWidth: false,
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final res = await _api.addFoodEntry({
                  "productName": nameCtrl.text.trim(),
                  "brand": brandCtrl.text.trim().isEmpty ? "Custom Entry" : brandCtrl.text.trim(),
                  "servingSizeGrams": double.tryParse(gramsCtrl.text) ?? 100,
                  "calories": double.tryParse(calCtrl.text) ?? 0,
                  "protein": double.tryParse(proCtrl.text) ?? 0,
                  "carbohydrates": double.tryParse(carbCtrl.text) ?? 0,
                  "fat": double.tryParse(fatCtrl.text) ?? 0,
                  "mealType": mealType,
                  "entryMode": "servings",
                  "quantity": 1,
                  "date": widget.selectedDate,
                  "source": "custom",
                });
                if (ctx.mounted) Navigator.pop(ctx, res["success"] == true);
              },
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      _didLogFood = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Custom food logged to your daily intake.")),
      );
    }
  }

  Widget _previewStat(String label, String value, String unit) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: AppTheme.ink(context), fontSize: 17, fontWeight: FontWeight.w900)),
        Text(unit, style: TextStyle(color: AppTheme.inkMuted(context), fontSize: 11)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_didLogFood);
      },
      child: Scaffold(
        backgroundColor: AppTheme.bg(context),
        appBar: AppBar(
          title: const Text("Search Food"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(_didLogFood),
          ),
          actions: [
            IconButton(
              tooltip: "Scan Barcode / QR",
              icon: const Icon(Icons.qr_code_scanner_rounded),
              onPressed: () async {
                final logged = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FoodScannerScreen(
                      initialMealType: widget.initialMealType,
                      selectedDate: widget.selectedDate,
                    ),
                  ),
                );
                if (logged == true) _didLogFood = true;
              },
            ),
            IconButton(
              tooltip: "Add Custom Food",
              icon: Icon(Icons.add_circle_outline_rounded),
              onPressed: _showCustomFoodDialog,
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: "Search Lays, KFC Kentucky Burger, Coca-Cola, Eggs...",
                      prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final cat = _categories[idx];
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: AppTheme.primaryLime,
                        backgroundColor: AppTheme.card(context),
                        side: BorderSide(color: selected ? AppTheme.primaryLime : AppTheme.border(context)),
                        labelStyle: TextStyle(
                          color: selected ? AppTheme.charcoal : AppTheme.ink(context),
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12.5,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategory = cat);
                          _performSearch();
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _isLoading
                      ? const LoadingIndicator(message: "Searching food catalog...")
                      : _results.isEmpty
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: "No Matching Products",
                              message:
                                  "We couldn't find that product in the catalog. You can log it as a custom food entry.",
                              buttonText: "Add Custom Food",
                              onButtonPressed: _showCustomFoodDialog,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: _results.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _results[index] as Map<String, dynamic>;
                                return ProductCard(
                                  product: item,
                                  onTap: () => _showAddFoodSheet(item),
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
}
