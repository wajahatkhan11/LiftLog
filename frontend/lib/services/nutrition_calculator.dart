/// Independent, SDK-friendly Nutrition Calculator module.
/// Pure Dart logic with zero UI dependencies.
class MacroResult {
  final int calories;
  final double protein;
  final double carbohydrates;
  final double fat;

  const MacroResult({
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
  });
}

class NutritionCalculator {
  static double _round1(double v) => (v * 10).roundToDouble() / 10;

  /// Formula: Selected nutritional value = (Per 100g value * Selected quantity) / 100
  static MacroResult fromPer100g({
    required Map<String, dynamic> per100g,
    required double grams,
  }) {
    final safeGrams = grams < 0 ? 0.0 : grams;
    final factor = safeGrams / 100.0;

    final cal = ((per100g["calories"] as num?)?.toDouble() ?? 0) * factor;
    final pro = ((per100g["protein"] as num?)?.toDouble() ?? 0) * factor;
    final carb = ((per100g["carbohydrates"] as num?)?.toDouble() ?? 0) * factor;
    final fat = ((per100g["fat"] as num?)?.toDouble() ?? 0) * factor;

    return MacroResult(
      calories: cal.round(),
      protein: _round1(pro),
      carbohydrates: _round1(carb),
      fat: _round1(fat),
    );
  }

  /// Scale per-serving nutrition by serving count.
  static MacroResult fromServings({
    required Map<String, dynamic> perServing,
    required double servings,
  }) {
    final safeServings = servings < 0 ? 0.0 : servings;

    final cal = ((perServing["calories"] as num?)?.toDouble() ?? 0) * safeServings;
    final pro = ((perServing["protein"] as num?)?.toDouble() ?? 0) * safeServings;
    final carb = ((perServing["carbohydrates"] as num?)?.toDouble() ?? 0) * safeServings;
    final fat = ((perServing["fat"] as num?)?.toDouble() ?? 0) * safeServings;

    return MacroResult(
      calories: cal.round(),
      protein: _round1(pro),
      carbohydrates: _round1(carb),
      fat: _round1(fat),
    );
  }
}
