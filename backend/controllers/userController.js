const { getCollection } = require("../config/db");
const { sanitizeUser } = require("../middleware/authMiddleware");
const { computeNutritionPlan } = require("../services/nutritionMath");

// GET /api/v1/users/profile (also mounted at /api/user)
exports.getUserProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const user = await getCollection("users").findOne({ userId });

    if (!user) {
      return res.status(404).json({ success: false, message: "User not found" });
    }

    res.json({ success: true, data: sanitizeUser(user) });
  } catch (error) {
    console.error("getUserProfile error:", error);
    res.status(500).json({ success: false, message: "Failed to load user profile." });
  }
};

// PUT /api/v1/users/profile (also mounted at /api/user)
exports.updateUserProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const {
      name,
      age,
      weightKg,
      heightCm,
      gender,
      fitnessGoal,
      activityLevel,
      bio,
      dailyCalorieTarget,
      dailyProteinTarget
    } = req.body;

    const updateFields = {};
    if (name !== undefined && String(name).trim().length >= 2) {
      updateFields.name = String(name).trim();
    }
    if (age !== undefined && age !== "" && !Number.isNaN(Number(age)) && Number(age) > 0) {
      updateFields.age = Number(age);
    }
    if (weightKg !== undefined && weightKg !== "" && !Number.isNaN(Number(weightKg)) && Number(weightKg) > 0) {
      updateFields.weightKg = Number(weightKg);
    }
    if (heightCm !== undefined && heightCm !== "" && !Number.isNaN(Number(heightCm)) && Number(heightCm) > 0) {
      updateFields.heightCm = Number(heightCm);
    }
    if (gender !== undefined && gender !== "") updateFields.gender = String(gender);
    if (fitnessGoal !== undefined && fitnessGoal !== "") updateFields.fitnessGoal = String(fitnessGoal);
    if (activityLevel !== undefined && activityLevel !== "") updateFields.activityLevel = String(activityLevel);
    if (bio !== undefined) updateFields.bio = String(bio).trim();
    if (dailyCalorieTarget !== undefined && Number(dailyCalorieTarget) > 0) {
      updateFields.dailyCalorieTarget = Math.round(Number(dailyCalorieTarget));
    }
    if (dailyProteinTarget !== undefined && Number(dailyProteinTarget) > 0) {
      updateFields.dailyProteinTarget = Math.round(Number(dailyProteinTarget));
    }

    const existingUser = await getCollection("users").findOne({ userId });
    const finalAge = updateFields.age ?? existingUser?.age;
    const finalWeight = updateFields.weightKg ?? existingUser?.weightKg;
    const finalHeight = updateFields.heightCm ?? existingUser?.heightCm;

    if (finalAge && finalWeight && finalHeight) {
      updateFields.profileCompleted = true;

      // Auto-compute initial calorie/protein targets if not explicitly set
      if (!updateFields.dailyCalorieTarget && !existingUser?.dailyCalorieTarget) {
        const plan = computeNutritionPlan({
          age: finalAge,
          weightKg: finalWeight,
          heightCm: finalHeight,
          gender: updateFields.gender || existingUser?.gender || "Male",
          activityLevel: updateFields.activityLevel || existingUser?.activityLevel || "moderate",
          fitnessGoal: updateFields.fitnessGoal || existingUser?.fitnessGoal || "muscle_gain"
        });
        updateFields.dailyCalorieTarget = plan.targetCalories;
        updateFields.dailyProteinTarget = plan.proteinGrams;
      }

      // Log initial body_progress entry if user has none yet
      const progressCount = await getCollection("body_progress").countDocuments({ userId });
      if (progressCount === 0) {
        const now = new Date();
        await getCollection("body_progress").insertOne({
          userId,
          date: now,
          dateString: now.toISOString().split("T")[0],
          weightKg: finalWeight,
          heightCm: finalHeight,
          bodyFatPercentage: null,
          measurements: {},
          notes: "Initial body stats",
          createdAt: now
        });
      }
    }

    updateFields.updatedAt = new Date();

    await getCollection("users").updateOne(
      { userId },
      { $set: updateFields }
    );

    // Keep nutrition targets in sync if calorie/protein targets were explicitly updated
    if (updateFields.dailyCalorieTarget || updateFields.dailyProteinTarget) {
      const nutSet = { updatedAt: new Date() };
      if (updateFields.dailyCalorieTarget) {
        nutSet.targetCalories = updateFields.dailyCalorieTarget;
        nutSet["calculatedTargets.targetCalories"] = updateFields.dailyCalorieTarget;
      }
      if (updateFields.dailyProteinTarget) {
        nutSet.proteinGrams = updateFields.dailyProteinTarget;
        nutSet["calculatedTargets.targetProteinGrams"] = updateFields.dailyProteinTarget;
      }
      await getCollection("nutrition").updateOne(
        { userId },
        { $set: nutSet },
        { upsert: true }
      );
    }

    const updatedUser = await getCollection("users").findOne({ userId });

    res.json({
      success: true,
      message: "Profile updated successfully",
      data: sanitizeUser(updatedUser)
    });
  } catch (error) {
    console.error("updateUserProfile error:", error);
    res.status(500).json({ success: false, message: "Failed to update user profile." });
  }
};
