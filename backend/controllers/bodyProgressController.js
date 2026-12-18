const { ObjectId } = require("mongodb");
const { getCollection } = require("../config/db");

// GET /api/v1/progress - List authenticated user's body progress records
exports.getBodyProgress = async (req, res) => {
  try {
    const userId = req.user.userId;
    const sortOrder = req.query.sort === "asc" ? 1 : -1;

    const entries = await getCollection("body_progress")
      .find({ userId })
      .sort({ date: sortOrder })
      .toArray();

    res.json({ success: true, count: entries.length, data: entries });
  } catch (error) {
    console.error("getBodyProgress error:", error);
    res.status(500).json({ success: false, message: "Failed to load body progress." });
  }
};

// POST /api/v1/progress - Record new body weight, height & measurements
exports.createBodyProgress = async (req, res) => {
  try {
    const userId = req.user.userId;
    const { weightKg, heightCm, date, bodyFatPercentage, measurements, notes } = req.body;

    if (!weightKg || Number(weightKg) <= 0) {
      return res.status(400).json({ success: false, message: "Valid weightKg is required" });
    }

    const entryDate = date ? new Date(date) : new Date();
    const dateString = entryDate.toISOString().split("T")[0];

    const newEntry = {
      userId,
      date: entryDate,
      dateString,
      weightKg: Number(weightKg),
      heightCm: heightCm ? Number(heightCm) : null,
      bodyFatPercentage: bodyFatPercentage ? Number(bodyFatPercentage) : null,
      measurements: measurements || {},
      notes: notes ? String(notes).trim() : "",
      createdAt: new Date()
    };

    const result = await getCollection("body_progress").insertOne(newEntry);
    newEntry._id = result.insertedId;

    const userUpdate = { weightKg: Number(weightKg), updatedAt: new Date() };
    if (heightCm && Number(heightCm) > 0) {
      userUpdate.heightCm = Number(heightCm);
    }

    await getCollection("users").updateOne(
      { userId },
      { $set: userUpdate }
    );

    res.status(201).json({
      success: true,
      message: "Body progress logged successfully",
      data: newEntry
    });
  } catch (error) {
    console.error("createBodyProgress error:", error);
    res.status(500).json({ success: false, message: "Failed to save body progress." });
  }
};

// DELETE /api/v1/progress/:id - Delete an entry owned by user
exports.deleteBodyProgress = async (req, res) => {
  try {
    const { id } = req.params;
    if (!ObjectId.isValid(id)) {
      return res.status(400).json({ success: false, message: "Invalid ID" });
    }

    const result = await getCollection("body_progress").deleteOne({
      _id: new ObjectId(id),
      userId: req.user.userId
    });
    if (result.deletedCount === 0) {
      return res.status(404).json({ success: false, message: "Entry not found" });
    }

    res.json({ success: true, message: "Body progress entry deleted" });
  } catch (error) {
    console.error("deleteBodyProgress error:", error);
    res.status(500).json({ success: false, message: "Failed to delete entry." });
  }
};
