const { getCollection } = require("../config/db");

// GET /api/v1/prs - List all personal records for authenticated user
exports.getPersonalRecords = async (req, res) => {
  try {
    const userId = req.user.userId;
    const prs = await getCollection("personal_records")
      .find({ userId })
      .sort({ currentPR: -1 })
      .toArray();

    res.json({ success: true, count: prs.length, data: prs });
  } catch (error) {
    console.error("getPersonalRecords error:", error);
    res.status(500).json({ success: false, message: "Failed to load personal records." });
  }
};

// GET /api/v1/prs/:exercise - Get PR details for specific exercise
exports.getPersonalRecordByExercise = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { exercise } = req.params;

    const escaped = exercise.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    const pr = await getCollection("personal_records").findOne({
      userId,
      exerciseName: { $regex: new RegExp(`^${escaped}$`, "i") }
    });

    if (!pr) {
      return res.status(404).json({ success: false, message: "No PR recorded for this exercise" });
    }

    res.json({ success: true, data: pr });
  } catch (error) {
    console.error("getPersonalRecordByExercise error:", error);
    res.status(500).json({ success: false, message: "Failed to load personal record." });
  }
};

// POST /api/v1/prs/sync - Dynamic recalculation using Aggregation Pipeline
exports.syncPersonalRecords = async (req, res) => {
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
          maxWeight: { $max: "$exercises.sets.weight" },
          bestDate: { $max: "$date" }
        }
      },
      { $sort: { maxWeight: -1 } }
    ];

    const results = await getCollection("workouts").aggregate(pipeline).toArray();

    const prCol = getCollection("personal_records");
    for (const r of results) {
      const existing = await prCol.findOne({ userId, exerciseName: r._id });
      if (!existing) {
        await prCol.insertOne({
          userId,
          exerciseName: r._id,
          muscleGroup: r.muscleGroup || "General",
          currentPR: r.maxWeight,
          previousPR: 0,
          repsAtPR: 1,
          dateAchieved: r.bestDate,
          progressPercentage: 100,
          history: [{ weight: r.maxWeight, reps: 1, date: r.bestDate }]
        });
      } else if (r.maxWeight > (existing.currentPR || 0)) {
        const oldPR = existing.currentPR || 0;
        const progress = oldPR > 0 ? Math.round(((r.maxWeight - oldPR) / oldPR) * 10000) / 100 : 100;
        await prCol.updateOne(
          { _id: existing._id },
          {
            $set: {
              previousPR: oldPR,
              currentPR: r.maxWeight,
              dateAchieved: r.bestDate,
              previousDateAchieved: existing.dateAchieved,
              progressPercentage: progress
            },
            $push: {
              history: { weight: r.maxWeight, reps: 1, date: r.bestDate }
            }
          }
        );
      }
    }

    const updatedPRs = await prCol.find({ userId }).sort({ currentPR: -1 }).toArray();
    res.json({ success: true, message: "PRs synced successfully", data: updatedPRs });
  } catch (error) {
    console.error("syncPersonalRecords error:", error);
    res.status(500).json({ success: false, message: "Failed to sync personal records." });
  }
};
