const { getCollection } = require("../config/db");

// GET /api/v1/stats/summary - Dashboard Summary metrics (workouts, nutrition today, PRs, body progress)
exports.getSummary = async (req, res) => {
  try {
    const userId = req.user.userId;

    // 1. Overall volume & workout count aggregation
    const volumeAgg = await getCollection("workouts").aggregate([
      { $match: { userId } },
      {
        $group: {
          _id: null,
          totalVolumeKg: { $sum: "$totalVolumeKg" },
          totalWorkouts: { $sum: 1 },
          avgDurationMinutes: { $avg: "$durationMinutes" }
        }
      }
    ]).toArray();

    const overall = volumeAgg[0] || { totalVolumeKg: 0, totalWorkouts: 0, avgDurationMinutes: 0 };

    // 2. Workouts completed this week + today
    const now = new Date();
    const startOfToday = new Date(now);
    startOfToday.setHours(0, 0, 0, 0);
    const todayString = now.toISOString().split("T")[0];

    const startOfWeek = new Date(now);
    const day = startOfWeek.getDay() || 7;
    startOfWeek.setHours(0, 0, 0, 0);
    startOfWeek.setDate(startOfWeek.getDate() - day + 1);

    const workoutsThisWeek = await getCollection("workouts").countDocuments({
      userId,
      date: { $gte: startOfWeek }
    });

    const todayWorkouts = await getCollection("workouts")
      .find({ userId, date: { $gte: startOfToday } })
      .sort({ date: -1 })
      .toArray();

    // 3. Recent 3 personal records
    const recentPRs = await getCollection("personal_records")
      .find({ userId })
      .sort({ dateAchieved: -1 })
      .limit(3)
      .toArray();

    // 4. Recent 3 workout sessions
    const recentWorkouts = await getCollection("workouts")
      .find({ userId })
      .sort({ date: -1 })
      .limit(3)
      .toArray();

    // 5. Latest body weight
    const latestProgress = await getCollection("body_progress")
      .find({ userId })
      .sort({ date: -1 })
      .limit(1)
      .toArray();

    // 6. Today's nutrition intake from food_logs
    const todayFoodAgg = await getCollection("food_logs").aggregate([
      { $match: { userId, dateString: todayString } },
      {
        $group: {
          _id: null,
          calories: { $sum: "$calories" },
          protein: { $sum: "$protein" },
          carbs: { $sum: "$carbohydrates" },
          fat: { $sum: "$fat" },
          entriesCount: { $sum: 1 }
        }
      }
    ]).toArray();

    const todayNutrition = todayFoodAgg[0] || {
      calories: 0,
      protein: 0,
      carbs: 0,
      fat: 0,
      entriesCount: 0
    };

    const recentFoodLogs = await getCollection("food_logs")
      .find({ userId })
      .sort({ loggedAt: -1 })
      .limit(4)
      .toArray();

    const nutritionTargetsDoc = await getCollection("nutrition").findOne({ userId });
    const userDoc = await getCollection("users").findOne({ userId });
    const targetCalories =
      nutritionTargetsDoc?.targetCalories ||
      nutritionTargetsDoc?.calculatedTargets?.targetCalories ||
      userDoc?.dailyCalorieTarget ||
      2400;
    const targetProtein =
      nutritionTargetsDoc?.proteinGrams ||
      nutritionTargetsDoc?.calculatedTargets?.targetProteinGrams ||
      userDoc?.dailyProteinTarget ||
      150;
    const targetCarbs =
      nutritionTargetsDoc?.carbsGrams ||
      nutritionTargetsDoc?.calculatedTargets?.targetCarbsGrams ||
      280;
    const targetFat =
      nutritionTargetsDoc?.fatGrams ||
      nutritionTargetsDoc?.calculatedTargets?.targetFatsGrams ||
      70;

    res.json({
      success: true,
      data: {
        totalWorkouts: overall.totalWorkouts,
        workoutsThisWeek,
        todayWorkoutsCount: todayWorkouts.length,
        todayWorkoutVolumeKg: Math.round(todayWorkouts.reduce((acc, w) => acc + (w.totalVolumeKg || 0), 0)),
        totalVolumeKg: Math.round(overall.totalVolumeKg),
        avgDurationMinutes: Math.round(overall.avgDurationMinutes || 0),
        latestWeightKg: latestProgress.length > 0 ? latestProgress[0].weightKg : (userDoc?.weightKg || null),
        nutritionToday: {
          date: todayString,
          calories: Math.round(todayNutrition.calories),
          protein: Math.round(todayNutrition.protein * 10) / 10,
          carbs: Math.round(todayNutrition.carbs * 10) / 10,
          fat: Math.round(todayNutrition.fat * 10) / 10,
          entriesCount: todayNutrition.entriesCount,
          targetCalories,
          targetProtein,
          targetCarbs,
          targetFat
        },
        recentPRs,
        recentWorkouts,
        recentFoodLogs
      }
    });
  } catch (error) {
    console.error("getSummary error:", error);
    res.status(500).json({ success: false, message: "Failed to load dashboard summary." });
  }
};

// GET /api/v1/stats/muscle-groups
exports.getMuscleGroupStats = async (req, res) => {
  try {
    const userId = req.user.userId;

    const pipeline = [
      { $match: { userId } },
      { $unwind: "$exercises" },
      {
        $group: {
          _id: "$exercises.muscleGroup",
          exercisesDone: { $sum: 1 },
          setsCompleted: { $sum: { $size: "$exercises.sets" } }
        }
      },
      { $sort: { setsCompleted: -1 } },
      {
        $project: {
          _id: 0,
          muscleGroup: "$_id",
          exercisesDone: 1,
          setsCompleted: 1
        }
      }
    ];

    const distribution = await getCollection("workouts").aggregate(pipeline).toArray();
    res.json({ success: true, data: distribution });
  } catch (error) {
    console.error("getMuscleGroupStats error:", error);
    res.status(500).json({ success: false, message: "Failed to load muscle group stats." });
  }
};

// GET /api/v1/stats/weekly
exports.getWeeklyStats = async (req, res) => {
  try {
    const userId = req.user.userId;

    const pipeline = [
      { $match: { userId } },
      {
        $group: {
          _id: {
            year: { $isoWeekYear: "$date" },
            week: { $isoWeek: "$date" }
          },
          workoutCount: { $sum: 1 },
          weeklyVolumeKg: { $sum: "$totalVolumeKg" }
        }
      },
      { $sort: { "_id.year": 1, "_id.week": 1 } },
      {
        $project: {
          _id: 0,
          year: "$_id.year",
          week: "$_id.week",
          workoutCount: 1,
          weeklyVolumeKg: { $round: ["$weeklyVolumeKg", 0] }
        }
      }
    ];

    const weekly = await getCollection("workouts").aggregate(pipeline).toArray();
    res.json({ success: true, data: weekly });
  } catch (error) {
    console.error("getWeeklyStats error:", error);
    res.status(500).json({ success: false, message: "Failed to load weekly stats." });
  }
};

// GET /api/v1/stats/monthly
exports.getMonthlyStats = async (req, res) => {
  try {
    const userId = req.user.userId;

    const pipeline = [
      { $match: { userId } },
      {
        $group: {
          _id: {
            year: { $year: "$date" },
            month: { $month: "$date" }
          },
          totalSessions: { $sum: 1 },
          totalVolumeKg: { $sum: "$totalVolumeKg" },
          avgDurationMinutes: { $avg: "$durationMinutes" }
        }
      },
      { $sort: { "_id.year": 1, "_id.month": 1 } },
      {
        $project: {
          _id: 0,
          year: "$_id.year",
          month: "$_id.month",
          totalSessions: 1,
          totalVolumeKg: { $round: ["$totalVolumeKg", 0] },
          avgDurationMinutes: { $round: ["$avgDurationMinutes", 0] }
        }
      }
    ];

    const monthly = await getCollection("workouts").aggregate(pipeline).toArray();
    res.json({ success: true, data: monthly });
  } catch (error) {
    console.error("getMonthlyStats error:", error);
    res.status(500).json({ success: false, message: "Failed to load monthly stats." });
  }
};

// GET /api/v1/stats/top-exercises
exports.getTopExercises = async (req, res) => {
  try {
    const userId = req.user.userId;

    const pipeline = [
      { $match: { userId } },
      { $unwind: "$exercises" },
      { $unwind: "$exercises.sets" },
      {
        $group: {
          _id: "$exercises.name",
          muscleGroup: { $first: "$exercises.muscleGroup" },
          maxWeightKg: { $max: "$exercises.sets.weight" },
          totalReps: { $sum: "$exercises.sets.reps" }
        }
      },
      { $sort: { maxWeightKg: -1 } },
      { $limit: 10 },
      {
        $project: {
          _id: 0,
          exerciseName: "$_id",
          muscleGroup: 1,
          maxWeightKg: 1,
          totalReps: 1
        }
      }
    ];

    const topExercises = await getCollection("workouts").aggregate(pipeline).toArray();
    res.json({ success: true, data: topExercises });
  } catch (error) {
    console.error("getTopExercises error:", error);
    res.status(500).json({ success: false, message: "Failed to load top exercises." });
  }
};
