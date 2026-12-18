const { ObjectId } = require("mongodb");
const { getCollection } = require("../config/db");

// GET /api/v1/exercises - List exercises with optional category filter & keyword search
exports.getExercises = async (req, res) => {
  try {
    const { muscleGroup, q } = req.query;
    const filter = {};

    if (muscleGroup && muscleGroup !== "All") {
      filter.muscleGroup = muscleGroup;
    }

    if (q && q.trim() !== "") {
      filter.name = { $regex: q.trim(), $options: "i" };
    }

    const exercises = await getCollection("exercises")
      .find(filter)
      .sort({ muscleGroup: 1, name: 1 })
      .toArray();

    res.json({ success: true, count: exercises.length, data: exercises });
  } catch (error) {
    console.error("getExercises error:", error);
    res.status(500).json({ success: false, message: "Failed to load exercises." });
  }
};

// POST /api/v1/exercises - Create a new exercise
exports.createExercise = async (req, res) => {
  try {
    const { name, muscleGroup, exerciseType, equipment, description, difficulty } = req.body;

    if (!name || !muscleGroup) {
      return res.status(400).json({ success: false, message: "Name and muscleGroup are required" });
    }

    const newExercise = {
      name: String(name).trim(),
      muscleGroup: String(muscleGroup).trim(),
      exerciseType: exerciseType || "Compound",
      equipment: equipment || "Barbell",
      difficulty: difficulty || "Intermediate",
      description: description ? String(description).trim() : "",
      createdBy: req.user ? req.user.userId : "system",
      createdAt: new Date()
    };

    const result = await getCollection("exercises").insertOne(newExercise);

    res.status(201).json({
      success: true,
      message: "Exercise created successfully",
      data: { _id: result.insertedId, ...newExercise }
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({ success: false, message: "Exercise already exists" });
    }
    console.error("createExercise error:", error);
    res.status(500).json({ success: false, message: "Failed to create exercise." });
  }
};

// PUT /api/v1/exercises/:id - Update an exercise
exports.updateExercise = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid exercise ID" });
    }

    const { name, muscleGroup, exerciseType, equipment, description, difficulty } = req.body;
    const updateDoc = { updatedAt: new Date() };
    if (name !== undefined) updateDoc.name = String(name).trim();
    if (muscleGroup !== undefined) updateDoc.muscleGroup = String(muscleGroup).trim();
    if (exerciseType !== undefined) updateDoc.exerciseType = String(exerciseType).trim();
    if (equipment !== undefined) updateDoc.equipment = String(equipment).trim();
    if (description !== undefined) updateDoc.description = String(description).trim();
    if (difficulty !== undefined) updateDoc.difficulty = String(difficulty).trim();

    const updated = await getCollection("exercises").findOneAndUpdate(
      { _id: new ObjectId(id) },
      { $set: updateDoc },
      { returnDocument: "after" }
    );

    if (!updated) {
      return res.status(404).json({ success: false, message: "Exercise not found" });
    }

    res.json({
      success: true,
      message: "Exercise updated successfully",
      data: updated
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({ success: false, message: "An exercise with this name already exists" });
    }
    console.error("updateExercise error:", error);
    res.status(500).json({ success: false, message: "Failed to update exercise." });
  }
};
