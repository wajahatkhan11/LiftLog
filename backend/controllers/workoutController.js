const { ObjectId } = require("mongodb");
const { getCollection } = require("../config/db");

// Helper function to calculate total volume for a workout session
function computeWorkoutVolume(exercises) {
  let vol = 0;
  if (Array.isArray(exercises)) {
    exercises.forEach((ex) => {
      if (Array.isArray(ex.sets)) {
        ex.sets.forEach((s) => {
          const w = Number(s.weight) || 0;
          const r = Number(s.reps) || 0;
          vol += w * r;
        });
      }
    });
  }
  return Math.round(vol * 10) / 10;
}

// Automatically update personal records when higher weights are lifted
async function checkAndUpdatePRs(userId, exercises, workoutDate) {
  const prCollection = getCollection("personal_records");

  for (const ex of exercises) {
    if (!ex.name || !Array.isArray(ex.sets)) continue;

    let maxWeight = 0;
    let repsForMax = 0;

    for (const s of ex.sets) {
      const w = Number(s.weight) || 0;
      const r = Number(s.reps) || 0;
      if (w > maxWeight) {
        maxWeight = w;
        repsForMax = r;
      }
    }

    if (maxWeight <= 0) continue;

    const existingPR = await prCollection.findOne({
      userId,
      exerciseName: ex.name
    });

    if (!existingPR) {
      await prCollection.insertOne({
        userId,
        exerciseName: ex.name,
        muscleGroup: ex.muscleGroup || "General",
        currentPR: maxWeight,
        previousPR: 0,
        repsAtPR: repsForMax,
        dateAchieved: workoutDate,
        previousDateAchieved: null,
        progressPercentage: 100,
        history: [{ weight: maxWeight, reps: repsForMax, date: workoutDate }]
      });
    } else if (maxWeight > (existingPR.currentPR || 0)) {
      const oldPR = existingPR.currentPR || 0;
      const progress = oldPR > 0 ? Math.round(((maxWeight - oldPR) / oldPR) * 10000) / 100 : 100;

      await prCollection.updateOne(
        { _id: existingPR._id },
        {
          $set: {
            previousPR: oldPR,
            currentPR: maxWeight,
            repsAtPR: repsForMax,
            dateAchieved: workoutDate,
            previousDateAchieved: existingPR.dateAchieved,
            progressPercentage: progress
          },
          $push: {
            history: { weight: maxWeight, reps: repsForMax, date: workoutDate }
          }
        }
      );
    }
  }
}

// GET /api/v1/workouts - List authenticated user's workouts
exports.getWorkouts = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { exercise, startDate, endDate, limit } = req.query;

    const filter = { userId };

    if (exercise && exercise.trim() !== "") {
      filter.exercises = {
        $elemMatch: { name: { $regex: exercise.trim(), $options: "i" } }
      };
    }

    if (startDate || endDate) {
      filter.date = {};
      if (startDate) filter.date.$gte = new Date(startDate);
      if (endDate) filter.date.$lte = new Date(endDate);
    }

    const maxResults = Math.min(Math.max(parseInt(limit, 10) || 50, 1), 200);

    const workouts = await getCollection("workouts")
      .find(filter)
      .sort({ date: -1 })
      .limit(maxResults)
      .toArray();

    res.json({ success: true, count: workouts.length, data: workouts });
  } catch (error) {
    console.error("getWorkouts error:", error);
    res.status(500).json({ success: false, message: "Failed to load workouts." });
  }
};

// GET /api/v1/workouts/:id - Retrieve single workout owned by user
exports.getWorkoutById = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid workout ID" });
    }

    const workout = await getCollection("workouts").findOne({
      _id: new ObjectId(id),
      userId: req.user.userId
    });
    if (!workout) {
      return res.status(404).json({ success: false, message: "Workout not found" });
    }

    res.json({ success: true, data: workout });
  } catch (error) {
    console.error("getWorkoutById error:", error);
    res.status(500).json({ success: false, message: "Failed to load workout." });
  }
};

// POST /api/v1/workouts - Create a new workout session
exports.createWorkout = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { workoutName, date, durationMinutes, notes, exercises } = req.body;

    if (!workoutName || !exercises || !Array.isArray(exercises) || exercises.length === 0) {
      return res.status(400).json({
        success: false,
        message: "Workout name and at least one exercise are required"
      });
    }

    const sessionDate = date ? new Date(date) : new Date();
    const dateString = sessionDate.toISOString().split("T")[0];
    const totalVolumeKg = computeWorkoutVolume(exercises);

    const workoutDoc = {
      userId,
      workoutName: String(workoutName).trim(),
      date: sessionDate,
      dateString,
      durationMinutes: Number(durationMinutes) || 45,
      notes: notes ? String(notes).trim() : "",
      totalVolumeKg,
      exercises,
      createdAt: new Date()
    };

    const result = await getCollection("workouts").insertOne(workoutDoc);
    workoutDoc._id = result.insertedId;

    await checkAndUpdatePRs(userId, exercises, sessionDate);

    res.status(201).json({
      success: true,
      message: "Workout logged successfully",
      data: workoutDoc
    });
  } catch (error) {
    console.error("createWorkout error:", error);
    res.status(500).json({ success: false, message: "Failed to save workout." });
  }
};

// PUT /api/v1/workouts/:id - Update an existing workout owned by user
exports.updateWorkout = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid workout ID" });
    }

    const { workoutName, date, durationMinutes, notes, exercises } = req.body;
    const updateDoc = {};

    if (workoutName) updateDoc.workoutName = String(workoutName).trim();
    if (notes !== undefined) updateDoc.notes = String(notes).trim();
    if (durationMinutes !== undefined) updateDoc.durationMinutes = Number(durationMinutes);
    if (date) {
      const d = new Date(date);
      updateDoc.date = d;
      updateDoc.dateString = d.toISOString().split("T")[0];
    }
    if (exercises && Array.isArray(exercises)) {
      updateDoc.exercises = exercises;
      updateDoc.totalVolumeKg = computeWorkoutVolume(exercises);
    }
    updateDoc.updatedAt = new Date();

    const result = await getCollection("workouts").findOneAndUpdate(
      { _id: new ObjectId(id), userId: req.user.userId },
      { $set: updateDoc },
      { returnDocument: "after" }
    );

    if (!result) {
      return res.status(404).json({ success: false, message: "Workout not found" });
    }

    if (exercises && Array.isArray(exercises)) {
      const workoutDate = updateDoc.date || result.date;
      await checkAndUpdatePRs(result.userId, exercises, workoutDate);
    }

    res.json({
      success: true,
      message: "Workout updated successfully",
      data: result
    });
  } catch (error) {
    console.error("updateWorkout error:", error);
    res.status(500).json({ success: false, message: "Failed to update workout." });
  }
};

// DELETE /api/v1/workouts/:id - Delete a workout owned by user
exports.deleteWorkout = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid workout ID" });
    }

    const result = await getCollection("workouts").deleteOne({
      _id: new ObjectId(id),
      userId: req.user.userId
    });
    if (result.deletedCount === 0) {
      return res.status(404).json({ success: false, message: "Workout not found" });
    }

    res.json({ success: true, message: "Workout deleted successfully" });
  } catch (error) {
    console.error("deleteWorkout error:", error);
    res.status(500).json({ success: false, message: "Failed to delete workout." });
  }
};
