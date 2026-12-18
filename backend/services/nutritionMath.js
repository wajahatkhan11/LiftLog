/**
 * LiftLog Nutrition Math Service (SDK-friendly pure module)
 * Handles Mifflin-St Jeor BMR/TDEE targets and consistent per-100g / per-serving macro calculations.
 */

function round1(val) {
  return Math.round((Number(val) || 0) * 10) / 10;
}

/**
 * Calculate nutrition values from per-100g data and selected weight in grams:
 * Selected value = (Per 100g value * Selected quantity) / 100
 */
function calculateFromPer100g(per100g, grams) {
  const qty = Math.max(Number(grams) || 0, 0);
  const factor = qty / 100;
  return {
    calories: Math.round((Number(per100g?.calories) || 0) * factor),
    protein: round1((Number(per100g?.protein) || 0) * factor),
    carbohydrates: round1((Number(per100g?.carbohydrates) || 0) * factor),
    fat: round1((Number(per100g?.fat) || 0) * factor)
  };
}

/**
 * Calculate nutrition values from per-serving data and serving count.
 */
function calculateFromServings(perServing, servings) {
  const count = Math.max(Number(servings) || 0, 0);
  return {
    calories: Math.round((Number(perServing?.calories) || 0) * count),
    protein: round1((Number(perServing?.protein) || 0) * count),
    carbohydrates: round1((Number(perServing?.carbohydrates) || 0) * count),
    fat: round1((Number(perServing?.fat) || 0) * count)
  };
}

/**
 * Calculate daily BMR, TDEE, and macro targets using Mifflin-St Jeor equation.
 */
function computeNutritionPlan({
  age,
  weightKg,
  heightCm,
  gender = "Male",
  activityLevel = "moderate",
  fitnessGoal = "muscle_gain"
}) {
  const w = Number(weightKg) || 75;
  const h = Number(heightCm) || 175;
  const a = Number(age) || 25;

  let bmr = 10 * w + 6.25 * h - 5 * a;
  if (String(gender).toLowerCase() === "female") {
    bmr -= 161;
  } else {
    bmr += 5;
  }

  const multipliers = {
    sedentary: 1.2,
    light: 1.375,
    moderate: 1.55,
    very_active: 1.725
  };
  const multiplier = multipliers[String(activityLevel).toLowerCase()] || 1.55;
  const tdee = Math.round(bmr * multiplier);

  let targetCalories = tdee;
  if (fitnessGoal === "muscle_gain") {
    targetCalories += 350;
  } else if (fitnessGoal === "fat_loss") {
    targetCalories -= 450;
  }

  const proteinGrams = Math.round(w * 2.0);
  const proteinCalories = proteinGrams * 4;
  const fatCalories = targetCalories * 0.25;
  const fatGrams = Math.round(fatCalories / 9);
  const carbsCalories = Math.max(0, targetCalories - proteinCalories - fatCalories);
  const carbsGrams = Math.round(carbsCalories / 4);

  return {
    bmr: Math.round(bmr),
    tdee,
    targetCalories,
    proteinGrams,
    carbsGrams,
    fatGrams
  };
}

module.exports = {
  calculateFromPer100g,
  calculateFromServings,
  computeNutritionPlan,
  round1
};
