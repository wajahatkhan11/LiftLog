const { ObjectId } = require("mongodb");
const { getCollection } = require("../config/db");
const {
  calculateFromPer100g,
  calculateFromServings,
  computeNutritionPlan,
  round1
} = require("../services/nutritionMath");

const FOOD_SUGGESTIONS = [
  { name: "Oatmeal with Whey Protein & Banana", category: "Breakfast", portion: "100g oats + 1 scoop whey + 1 banana", calories: 550, protein: 35, carbs: 80, fat: 9, estimatedCostPKR: 250 },
  { name: "Scrambled Eggs with Toast", category: "Breakfast", portion: "3 eggs + 2 slices whole wheat toast", calories: 410, protein: 25, carbs: 30, fat: 20, estimatedCostPKR: 180 },
  { name: "Grilled Chicken Breast with Steamed Rice", category: "Lunch", portion: "200g chicken + 150g cooked rice", calories: 520, protein: 55, carbs: 55, fat: 7, estimatedCostPKR: 380 },
  { name: "Lentil Dal with Basmati Rice", category: "Lunch", portion: "200g cooked dal + 150g rice", calories: 440, protein: 22, carbs: 72, fat: 5, estimatedCostPKR: 120 },
  { name: "Greek Yogurt with Banana & Almonds", category: "Snack", portion: "200g yogurt + 1 banana + 15g almonds", calories: 310, protein: 20, carbs: 35, fat: 10, estimatedCostPKR: 220 },
  { name: "Boiled Eggs with Whole Wheat Roti", category: "Breakfast", portion: "3 boiled eggs + 1 roti", calories: 360, protein: 22, carbs: 32, fat: 16, estimatedCostPKR: 130 },
  { name: "Lean Beef Keema with Whole Wheat Roti", category: "Dinner", portion: "180g lean beef + 2 rotis", calories: 580, protein: 46, carbs: 52, fat: 18, estimatedCostPKR: 360 }
];

function buildBudgetMealPlan(dailyBudgetPKR, targetCalories) {
  const budget = Number(dailyBudgetPKR) || 1000;
  const ranked = FOOD_SUGGESTIONS
    .map((f) => ({ ...f, efficiency: f.calories / f.estimatedCostPKR }))
    .sort((a, b) => b.efficiency - a.efficiency);

  const plan = [];
  let remaining = budget;
  let totalCal = 0;
  let totalProtein = 0;
  let totalCarbs = 0;
  let totalFat = 0;
  let totalCost = 0;

  const categories = ["Breakfast", "Lunch", "Dinner", "Snack"];
  const used = new Set();

  for (const cat of categories) {
    const options = ranked.filter((f) => f.category === cat && !used.has(f.name) && f.estimatedCostPKR <= remaining);
    if (options.length > 0) {
      const pick = options[0];
      plan.push(pick);
      used.add(pick.name);
      remaining -= pick.estimatedCostPKR;
      totalCal += pick.calories;
      totalProtein += pick.protein;
      totalCarbs += pick.carbs;
      totalFat += pick.fat;
      totalCost += pick.estimatedCostPKR;
    }
  }

  if (totalCal < targetCalories && remaining > 0) {
    const extras = ranked.filter((f) => !used.has(f.name) && f.estimatedCostPKR <= remaining);
    for (const pick of extras) {
      if (remaining < pick.estimatedCostPKR) continue;
      plan.push(pick);
      used.add(pick.name);
      remaining -= pick.estimatedCostPKR;
      totalCal += pick.calories;
      totalProtein += pick.protein;
      totalCarbs += pick.carbs;
      totalFat += pick.fat;
      totalCost += pick.estimatedCostPKR;
      if (totalCal >= targetCalories) break;
    }
  }

  return {
    dailyBudgetPKR: budget,
    totalCostPKR: totalCost,
    remainingPKR: remaining,
    totalCalories: totalCal,
    totalProtein,
    totalCarbs,
    totalFat,
    mealsCount: plan.length,
    meals: plan
  };
}

function getDateString(input) {
  if (input && /^\d{4}-\d{2}-\d{2}$/.test(String(input))) {
    return String(input);
  }
  return new Date().toISOString().split("T")[0];
}

// GET /api/v1/nutrition - Retrieve user's nutrition targets
exports.getNutrition = async (req, res) => {
  try {
    const userId = req.user.userId;
    let nutrition = await getCollection("nutrition").findOne(
      { userId },
      { projection: { _id: 0 } }
    );

    if (!nutrition) {
      const user = await getCollection("users").findOne({ userId });
      const computed = computeNutritionPlan({
        age: user?.age || 24,
        weightKg: user?.weightKg || 75,
        heightCm: user?.heightCm || 175,
        gender: user?.gender || "Male",
        activityLevel: user?.activityLevel || "moderate",
        fitnessGoal: user?.fitnessGoal || "muscle_gain"
      });

      nutrition = {
        userId,
        age: user?.age || 24,
        weightKg: user?.weightKg || 75,
        heightCm: user?.heightCm || 175,
        gender: user?.gender || "Male",
        activityLevel: user?.activityLevel || "moderate",
        fitnessGoal: user?.fitnessGoal || "muscle_gain",
        ...computed,
        foodSuggestions: FOOD_SUGGESTIONS,
        updatedAt: new Date()
      };

      await getCollection("nutrition").insertOne(nutrition);
    }

    // Normalize flat fields if doc came from legacy nested calculatedTargets
    const normalized = {
      ...nutrition,
      bmr: nutrition.bmr || nutrition.calculatedTargets?.bmr || 1750,
      tdee: nutrition.tdee || nutrition.calculatedTargets?.tdee || 2600,
      targetCalories: nutrition.targetCalories || nutrition.calculatedTargets?.targetCalories || 2600,
      proteinGrams: nutrition.proteinGrams || nutrition.calculatedTargets?.targetProteinGrams || 150,
      carbsGrams: nutrition.carbsGrams || nutrition.calculatedTargets?.targetCarbsGrams || 300,
      fatGrams: nutrition.fatGrams || nutrition.calculatedTargets?.targetFatsGrams || 70,
      foodSuggestions: nutrition.foodSuggestions || FOOD_SUGGESTIONS
    };

    res.json({
      success: true,
      disclaimer: "Nutrition targets are estimated using the Mifflin-St Jeor equation.",
      data: normalized
    });
  } catch (error) {
    console.error("getNutrition error:", error);
    res.status(500).json({ success: false, message: "Failed to load nutrition targets." });
  }
};

// POST /api/v1/nutrition/calculate - Recalculate & save nutrition targets
exports.calculateNutrition = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { age, weightKg, heightCm, gender, activityLevel, fitnessGoal } = req.body;

    const computed = computeNutritionPlan({
      age,
      weightKg,
      heightCm,
      gender,
      activityLevel,
      fitnessGoal
    });

    const updateDoc = {
      userId,
      age: Number(age) || 24,
      weightKg: Number(weightKg) || 75,
      heightCm: Number(heightCm) || 175,
      gender: gender || "Male",
      activityLevel: activityLevel || "moderate",
      fitnessGoal: fitnessGoal || "muscle_gain",
      ...computed,
      calculatedTargets: {
        bmr: computed.bmr,
        tdee: computed.tdee,
        targetCalories: computed.targetCalories,
        targetProteinGrams: computed.proteinGrams,
        targetCarbsGrams: computed.carbsGrams,
        targetFatsGrams: computed.fatGrams
      },
      foodSuggestions: FOOD_SUGGESTIONS,
      updatedAt: new Date()
    };

    await getCollection("nutrition").updateOne(
      { userId },
      { $set: updateDoc },
      { upsert: true }
    );

    await getCollection("users").updateOne(
      { userId },
      {
        $set: {
          dailyCalorieTarget: computed.targetCalories,
          dailyProteinTarget: computed.proteinGrams,
          updatedAt: new Date()
        }
      }
    );

    res.json({
      success: true,
      message: "Nutrition targets calculated and saved",
      data: updateDoc
    });
  } catch (error) {
    console.error("calculateNutrition error:", error);
    res.status(500).json({ success: false, message: "Failed to calculate nutrition targets." });
  }
};

// POST /api/v1/nutrition/budget-plan
exports.getBudgetPlan = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { dailyBudgetPKR } = req.body;

    if (!dailyBudgetPKR || Number(dailyBudgetPKR) <= 0) {
      return res.status(400).json({ success: false, message: "Provide a valid daily budget in PKR" });
    }

    const nutrition = await getCollection("nutrition").findOne({ userId });
    const targetCalories =
      nutrition?.targetCalories || nutrition?.calculatedTargets?.targetCalories || 2600;

    const plan = buildBudgetMealPlan(Number(dailyBudgetPKR), targetCalories);
    res.json({
      success: true,
      disclaimer: "Budget meal plan is an estimate. Actual costs may vary.",
      data: plan
    });
  } catch (error) {
    console.error("getBudgetPlan error:", error);
    res.status(500).json({ success: false, message: "Failed to generate budget plan." });
  }
};

// ==================== DAILY FOOD LOGS (food_logs collection) ====================

// GET /api/v1/nutrition/daily?date=YYYY-MM-DD
exports.getDailyNutrition = async (req, res) => {
  try {
    const userId = req.user.userId;
    const dateString = getDateString(req.query.date);

    const entries = await getCollection("food_logs")
      .find({ userId, dateString })
      .sort({ loggedAt: -1 })
      .toArray();

    // Aggregate totals in MongoDB
    const agg = await getCollection("food_logs").aggregate([
      { $match: { userId, dateString } },
      {
        $group: {
          _id: null,
          calories: { $sum: "$calories" },
          protein: { $sum: "$protein" },
          carbohydrates: { $sum: "$carbohydrates" },
          fat: { $sum: "$fat" },
          count: { $sum: 1 }
        }
      }
    ]).toArray();

    const totals = agg[0] || { calories: 0, protein: 0, carbohydrates: 0, fat: 0, count: 0 };

    const mealTotalsAgg = await getCollection("food_logs").aggregate([
      { $match: { userId, dateString } },
      {
        $group: {
          _id: "$mealType",
          calories: { $sum: "$calories" },
          protein: { $sum: "$protein" },
          carbohydrates: { $sum: "$carbohydrates" },
          fat: { $sum: "$fat" },
          itemsCount: { $sum: 1 }
        }
      }
    ]).toArray();

    const nutritionDoc = await getCollection("nutrition").findOne({ userId });
    const userDoc = await getCollection("users").findOne({ userId });
    const targets = {
      calories:
        nutritionDoc?.targetCalories ||
        nutritionDoc?.calculatedTargets?.targetCalories ||
        userDoc?.dailyCalorieTarget ||
        2400,
      protein:
        nutritionDoc?.proteinGrams ||
        nutritionDoc?.calculatedTargets?.targetProteinGrams ||
        userDoc?.dailyProteinTarget ||
        150,
      carbohydrates:
        nutritionDoc?.carbsGrams ||
        nutritionDoc?.calculatedTargets?.targetCarbsGrams ||
        280,
      fat:
        nutritionDoc?.fatGrams ||
        nutritionDoc?.calculatedTargets?.targetFatsGrams ||
        70
    };

    res.json({
      success: true,
      data: {
        date: dateString,
        totals: {
          calories: Math.round(totals.calories),
          protein: round1(totals.protein),
          carbohydrates: round1(totals.carbohydrates),
          fat: round1(totals.fat),
          entriesCount: totals.count
        },
        targets,
        remainingCalories: Math.max(targets.calories - Math.round(totals.calories), 0),
        mealsBreakdown: mealTotalsAgg,
        entries
      }
    });
  } catch (error) {
    console.error("getDailyNutrition error:", error);
    res.status(500).json({ success: false, message: "Failed to load daily nutrition log." });
  }
};

// GET /api/v1/nutrition/history?days=7
exports.getNutritionHistory = async (req, res) => {
  try {
    const userId = req.user.userId;
    const days = Math.min(Math.max(parseInt(req.query.days, 10) || 7, 1), 60);
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - days + 1);
    const startStr = startDate.toISOString().split("T")[0];

    const history = await getCollection("food_logs").aggregate([
      { $match: { userId, dateString: { $gte: startStr } } },
      {
        $group: {
          _id: "$dateString",
          calories: { $sum: "$calories" },
          protein: { $sum: "$protein" },
          carbohydrates: { $sum: "$carbohydrates" },
          fat: { $sum: "$fat" },
          entriesCount: { $sum: 1 }
        }
      },
      { $sort: { _id: -1 } },
      {
        $project: {
          _id: 0,
          date: "$_id",
          calories: { $round: ["$calories", 0] },
          protein: { $round: ["$protein", 1] },
          carbohydrates: { $round: ["$carbohydrates", 1] },
          fat: { $round: ["$fat", 1] },
          entriesCount: 1
        }
      }
    ]).toArray();

    res.json({ success: true, data: history });
  } catch (error) {
    console.error("getNutritionHistory error:", error);
    res.status(500).json({ success: false, message: "Failed to load nutrition history." });
  }
};

// POST /api/v1/nutrition/entries - Log a food item
exports.addFoodEntry = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      productId,
      productName,
      brand,
      barcode,
      category,
      mealType = "Lunch",
      entryMode = "servings", // "servings" or "grams"
      quantity = 1,
      date,
      source = "catalog",
      // Optional direct values for custom food entries
      servingSizeGrams,
      servingSizeLabel,
      calories,
      protein,
      carbohydrates,
      fat
    } = req.body;

    const validMealTypes = ["Breakfast", "Lunch", "Dinner", "Snack"];
    const safeMealType = validMealTypes.includes(mealType) ? mealType : "Lunch";
    const qty = Number(quantity);
    if (!qty || qty <= 0) {
      return res.status(400).json({ success: false, message: "Quantity must be greater than 0." });
    }

    let resolvedProduct = null;
    if (productId) {
      resolvedProduct = await getCollection("food_products").findOne({ productId });
    } else if (barcode) {
      resolvedProduct = await getCollection("food_products").findOne({ barcode: String(barcode) });
    }

    let finalName = productName;
    let finalBrand = brand || "Custom";
    let finalCategory = category || "Custom";
    let finalServingGrams = Number(servingSizeGrams) || 100;
    let finalServingLabel = servingSizeLabel || `${finalServingGrams}g`;
    let per100g = null;
    let perServing = null;
    let computedMacros = null;

    if (resolvedProduct) {
      finalName = resolvedProduct.productName;
      finalBrand = resolvedProduct.brand;
      finalCategory = resolvedProduct.category;
      finalServingGrams = resolvedProduct.servingSizeGrams || 100;
      finalServingLabel = resolvedProduct.servingSizeLabel || `${finalServingGrams}g`;
      per100g = resolvedProduct.per100g;
      perServing = resolvedProduct.perServing;

      if (entryMode === "grams" && per100g) {
        computedMacros = calculateFromPer100g(per100g, qty);
      } else {
        computedMacros = calculateFromServings(perServing, qty);
      }
    } else {
      if (!finalName || String(finalName).trim().length < 1) {
        return res.status(400).json({ success: false, message: "Food name is required." });
      }
      perServing = {
        calories: Math.max(Math.round(Number(calories) || 0), 0),
        protein: Math.max(round1(protein), 0),
        carbohydrates: Math.max(round1(carbohydrates), 0),
        fat: Math.max(round1(fat), 0)
      };
      const scale = 100 / Math.max(finalServingGrams, 1);
      per100g = {
        calories: Math.round(perServing.calories * scale),
        protein: round1(perServing.protein * scale),
        carbohydrates: round1(perServing.carbohydrates * scale),
        fat: round1(perServing.fat * scale)
      };
      computedMacros =
        entryMode === "grams"
          ? calculateFromPer100g(per100g, qty)
          : calculateFromServings(perServing, qty);
    }

    const dateString = getDateString(date);
    const now = new Date();
    const entryDoc = {
      userId,
      date: new Date(`${dateString}T12:00:00.000Z`),
      dateString,
      mealType: safeMealType,
      productId: resolvedProduct ? resolvedProduct.productId : null,
      barcode: resolvedProduct ? resolvedProduct.barcode : (barcode || null),
      productName: String(finalName).trim(),
      brand: String(finalBrand).trim(),
      category: String(finalCategory).trim(),
      entryMode: entryMode === "grams" ? "grams" : "servings",
      quantity: qty,
      servingSizeGrams: finalServingGrams,
      servingSizeLabel: finalServingLabel,
      per100g,
      perServing,
      calories: computedMacros.calories,
      protein: computedMacros.protein,
      carbohydrates: computedMacros.carbohydrates,
      fat: computedMacros.fat,
      source,
      loggedAt: now,
      createdAt: now
    };

    const result = await getCollection("food_logs").insertOne(entryDoc);
    entryDoc._id = result.insertedId;

    res.status(201).json({
      success: true,
      message: `${entryDoc.productName} added to ${safeMealType}.`,
      data: entryDoc
    });
  } catch (error) {
    console.error("addFoodEntry error:", error);
    res.status(500).json({ success: false, message: "Failed to log food entry." });
  }
};

// PUT /api/v1/nutrition/entries/:id - Update serving quantity or meal type
exports.updateFoodEntry = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid entry ID." });
    }

    const col = getCollection("food_logs");
    const existing = await col.findOne({ _id: new ObjectId(id), userId: req.user.userId });
    if (!existing) {
      return res.status(404).json({ success: false, message: "Food entry not found." });
    }

    const nextMode = req.body.entryMode === "grams" ? "grams" : (req.body.entryMode === "servings" ? "servings" : existing.entryMode);
    const nextQty = req.body.quantity !== undefined ? Number(req.body.quantity) : existing.quantity;
    if (!nextQty || nextQty <= 0) {
      return res.status(400).json({ success: false, message: "Quantity must be greater than 0." });
    }

    const validMealTypes = ["Breakfast", "Lunch", "Dinner", "Snack"];
    const nextMealType =
      req.body.mealType && validMealTypes.includes(req.body.mealType)
        ? req.body.mealType
        : existing.mealType;

    const computed =
      nextMode === "grams" && existing.per100g
        ? calculateFromPer100g(existing.per100g, nextQty)
        : calculateFromServings(existing.perServing || existing, nextQty);

    const updated = await col.findOneAndUpdate(
      { _id: existing._id, userId: req.user.userId },
      {
        $set: {
          entryMode: nextMode,
          quantity: nextQty,
          mealType: nextMealType,
          calories: computed.calories,
          protein: computed.protein,
          carbohydrates: computed.carbohydrates,
          fat: computed.fat,
          updatedAt: new Date()
        }
      },
      { returnDocument: "after" }
    );

    res.json({
      success: true,
      message: "Food entry updated.",
      data: updated
    });
  } catch (error) {
    console.error("updateFoodEntry error:", error);
    res.status(500).json({ success: false, message: "Failed to update food entry." });
  }
};

// DELETE /api/v1/nutrition/entries/:id - Delete a food entry
exports.deleteFoodEntry = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid entry ID." });
    }

    const result = await getCollection("food_logs").deleteOne({
      _id: new ObjectId(id),
      userId: req.user.userId
    });

    if (result.deletedCount === 0) {
      return res.status(404).json({ success: false, message: "Food entry not found." });
    }

    res.json({ success: true, message: "Food entry deleted." });
  } catch (error) {
    console.error("deleteFoodEntry error:", error);
    res.status(500).json({ success: false, message: "Failed to delete food entry." });
  }
};
