/**
 * LiftLog - Semester Project Demonstration Queries
 * Database: liftlog_db
 * 
 * Contains 16 ready-to-run queries for your Advanced Database
 * semester demonstration covering CRUD, Embedded Documents,
 * Nested Arrays, Array Operators, Aggregations ($match, $group,
 * $unwind, $lookup, $project), and Index Optimization.
 * 
 * Usage:
 *   mongosh liftlog_db demonstration_queries.js
 */

const targetDb = db.getSiblingDB("liftlog_db");

print("===================================================================");
print(" LIFTLOG - ADVANCED DATABASE DEMONSTRATION QUERIES");
print(" Database: liftlog_db");
print("===================================================================\n");

// QUERY 1: Basic Find & Projection
print("--- [QUERY 1] Read User Profile (Projection: excluding _id) ---");
const q1 = targetDb.users.findOne(
  { userId: "demo_user" },
  { _id: 0, userId: 1, name: 1, age: 1, weightKg: 1, heightCm: 1, fitnessGoal: 1 }
);
printjson(q1);

// QUERY 2: Filter with Array Element Match ($elemMatch)
print("\n--- [QUERY 2] Array Query with $elemMatch (Workouts containing Bench Press) ---");
const q2 = targetDb.workouts.find(
  {
    userId: "demo_user",
    exercises: {
      $elemMatch: { name: "Barbell Bench Press" }
    }
  },
  { _id: 0, workoutName: 1, dateString: 1, "exercises.name": 1, totalVolumeKg: 1 }
).limit(3).toArray();
printjson(q2);

// QUERY 3: Nested Array Query with Multi-level Conditions
print("\n--- [QUERY 3] Nested Array Condition (Heavy sets >= 100 kg) ---");
const q3 = targetDb.workouts.find(
  {
    userId: "demo_user",
    "exercises.sets.weight": { $gte: 100 }
  },
  { _id: 0, workoutName: 1, dateString: 1, totalVolumeKg: 1 }
).toArray();
printjson(q3);

// QUERY 4: Date Range Query
print("\n--- [QUERY 4] Date-based Query (Workouts in November 2026) ---");
const q4 = targetDb.workouts.find(
  {
    userId: "demo_user",
    date: {
      $gte: new Date("2026-11-01T00:00:00Z"),
      $lte: new Date("2026-11-30T23:59:59Z")
    }
  },
  { _id: 0, workoutName: 1, dateString: 1, durationMinutes: 1, totalVolumeKg: 1 }
).sort({ date: -1 }).toArray();
print(`Found ${q4.length} workouts in November 2026.`);

// QUERY 5: Array Update with $push
print("\n--- [QUERY 5] Array Update ($push a 4th set to Bench Press in latest session) ---");
const targetWorkout = targetDb.workouts.findOne({ workoutName: "Push Day B - Heavy Bench" });
if (targetWorkout) {
  const updateRes = targetDb.workouts.updateOne(
    { _id: targetWorkout._id, "exercises.name": "Barbell Bench Press" },
    {
      $push: {
        "exercises.$.sets": { setNumber: 4, weight: 102.5, reps: 2 }
      },
      $inc: { totalVolumeKg: 205 }
    }
  );
  print(`Modified count: ${updateRes.modifiedCount}`);
}

// QUERY 6: Array Update with Positional Filtered Operator ($[<identifier>])
print("\n--- [QUERY 6] Array Update with $[elem] (Update reps in a specific set) ---");
if (targetWorkout) {
  targetDb.workouts.updateOne(
    { _id: targetWorkout._id },
    { $set: { "exercises.$[ex].sets.$[st].reps": 4 } },
    {
      arrayFilters: [
        { "ex.name": "Barbell Bench Press" },
        { "st.setNumber": 3 }
      ]
    }
  );
  print("Updated 3rd set reps from 3 to 4 successfully.");
}

// QUERY 7: Personal Record Upsert & Update
print("\n--- [QUERY 7] Personal Record Update ($set & $push to history) ---");
const prUpdate = targetDb.personal_records.updateOne(
  { userId: "demo_user", exerciseName: "Barbell Bench Press" },
  {
    $set: {
      previousPR: 100,
      currentPR: 102.5,
      repsAtPR: 2,
      dateAchieved: new Date("2026-11-23T01:00:00Z"),
      progressPercentage: 2.5
    },
    $push: {
      history: {
        weight: 102.5,
        reps: 2,
        date: new Date("2026-11-23T01:00:00Z")
      }
    }
  }
);
print(`PR update result: matched ${prUpdate.matchedCount}, modified ${prUpdate.modifiedCount}`);

// QUERY 8: Aggregation Pipeline - Total Volume Lifted
print("\n--- [QUERY 8] Aggregation: Total Workout Volume Across All Sessions ---");
const q8 = targetDb.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: "$userId",
      totalVolumeKg: { $sum: "$totalVolumeKg" },
      totalWorkouts: { $sum: 1 },
      avgWorkoutDuration: { $avg: "$durationMinutes" }
    }
  },
  {
    $project: {
      _id: 0,
      userId: "$_id",
      totalVolumeKg: { $round: ["$totalVolumeKg", 1] },
      totalWorkouts: 1,
      avgWorkoutDuration: { $round: ["$avgWorkoutDuration", 1] }
    }
  }
]).toArray();
printjson(q8);

// QUERY 9: Aggregation Pipeline - Weekly Workout Count
print("\n--- [QUERY 9] Aggregation: Weekly Workout Count ($isoWeek) ---");
const q9 = targetDb.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: {
        year: { $isoWeekYear: "$date" },
        week: { $isoWeek: "$date" }
      },
      count: { $sum: 1 },
      weeklyVolume: { $sum: "$totalVolumeKg" }
    }
  },
  { $sort: { "_id.year": 1, "_id.week": 1 } },
  {
    $project: {
      _id: 0,
      weekNumber: "$_id.week",
      year: "$_id.year",
      workoutCount: "$count",
      weeklyVolumeKg: "$weeklyVolume"
    }
  }
]).toArray();
printjson(q9);

// QUERY 10: Aggregation Pipeline - Most Frequently Trained Muscle Group
print("\n--- [QUERY 10] Aggregation: Most Frequently Trained Muscle Groups ($unwind & $group) ---");
const q10 = targetDb.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  { $unwind: "$exercises" },
  {
    $group: {
      _id: "$exercises.muscleGroup",
      totalExercisesDone: { $sum: 1 },
      totalSetsLogged: { $sum: { $size: "$exercises.sets" } }
    }
  },
  { $sort: { totalSetsLogged: -1 } },
  {
    $project: {
      _id: 0,
      muscleGroup: "$_id",
      totalExercisesDone: 1,
      totalSetsLogged: 1
    }
  }
]).toArray();
printjson(q10);

// QUERY 11: Aggregation Pipeline - Best Lifting Performance Per Exercise
print("\n--- [QUERY 11] Aggregation: Best Performance Per Exercise ($unwind $unwind $group) ---");
const q11 = targetDb.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  { $unwind: "$exercises" },
  { $unwind: "$exercises.sets" },
  {
    $group: {
      _id: "$exercises.name",
      muscleGroup: { $first: "$exercises.muscleGroup" },
      maxWeightKg: { $max: "$exercises.sets.weight" },
      totalRepsCompleted: { $sum: "$exercises.sets.reps" }
    }
  },
  { $sort: { maxWeightKg: -1 } },
  { $limit: 6 },
  {
    $project: {
      _id: 0,
      exercise: "$_id",
      muscleGroup: 1,
      maxWeightKg: 1,
      totalRepsCompleted: 1
    }
  }
]).toArray();
printjson(q11);

// QUERY 12: Aggregation Pipeline - Monthly Workout Statistics
print("\n--- [QUERY 12] Aggregation: Monthly Workout Statistics ---");
const q12 = targetDb.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: {
        year: { $year: "$date" },
        month: { $month: "$date" }
      },
      totalSessions: { $sum: 1 },
      totalVolumeKg: { $sum: "$totalVolumeKg" },
      avgDuration: { $avg: "$durationMinutes" }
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
      avgDurationMinutes: { $round: ["$avgDuration", 0] }
    }
  }
]).toArray();
printjson(q12);

// QUERY 13: $lookup - Join Workouts with User Details
print("\n--- [QUERY 13] Lookup: Join Workouts with User Profile ($lookup) ---");
const q13 = targetDb.workouts.aggregate([
  { $match: { workoutName: "Push Day A" } },
  { $limit: 1 },
  {
    $lookup: {
      from: "users",
      localField: "userId",
      foreignField: "userId",
      as: "athlete"
    }
  },
  { $unwind: "$athlete" },
  {
    $project: {
      _id: 0,
      workoutName: 1,
      dateString: 1,
      totalVolumeKg: 1,
      "athlete.name": 1,
      "athlete.fitnessGoal": 1,
      "athlete.weightKg": 1
    }
  }
]).toArray();
printjson(q13);

// QUERY 14: $lookup - Join Workouts with Exercise Library
print("\n--- [QUERY 14] Lookup: Join Workouts with Exercise Library ($lookup) ---");
const q14 = targetDb.workouts.aggregate([
  { $match: { workoutName: "Upper Body Hypertrophy" } },
  { $unwind: "$exercises" },
  {
    $lookup: {
      from: "exercises",
      localField: "exercises.name",
      foreignField: "name",
      as: "exerciseDetails"
    }
  },
  { $unwind: "$exerciseDetails" },
  {
    $project: {
      _id: 0,
      workoutName: 1,
      exerciseName: "$exercises.name",
      muscleGroup: "$exercises.muscleGroup",
      setsCount: { $size: "$exercises.sets" },
      equipment: "$exerciseDetails.equipment",
      exerciseType: "$exerciseDetails.exerciseType"
    }
  }
]).toArray();
printjson(q14);

// QUERY 15: Body Weight Progression
print("\n--- [QUERY 15] Body Weight Progression (Sorted for Line Chart) ---");
const q15 = targetDb.body_progress.find(
  { userId: "demo_user" },
  { _id: 0, dateString: 1, weightKg: 1, bodyFatPercentage: 1 }
).sort({ date: 1 }).toArray();
printjson(q15);

// QUERY 16: Index Performance Verification (.explain("executionStats"))
print("\n--- [QUERY 16] Query Execution Plan via .explain('executionStats') ---");
const q16 = targetDb.workouts.find(
  { userId: "demo_user", date: { $gte: new Date("2026-11-01T00:00:00Z") } }
).sort({ date: -1 }).explain("executionStats");

print(`Execution Stage: ${q16.executionStats.executionStages.stage}`);
print(`Index Name Used: ${q16.executionStats.executionStages.indexName || (q16.executionStats.executionStages.inputStage ? q16.executionStats.executionStages.inputStage.indexName : "N/A")}`);
print(`Total Documents Examined: ${q16.executionStats.totalDocsExamined}`);
print(`Execution Time (ms): ${q16.executionStats.executionTimeMillis}`);

// QUERY 17: Store Aggregation Pipeline ($match, $group, $round, $avg, $project)
print("\n--- [QUERY 17] Store Catalog Aggregation: Categories & Price Statistics ---");
const q17 = targetDb.store.aggregate([
  { $match: { inStock: true } },
  {
    $group: {
      _id: "$category",
      totalProducts: { $sum: 1 },
      avgPrice: { $avg: "$price" },
      minPrice: { $min: "$price" },
      maxPrice: { $max: "$price" }
    }
  },
  { $sort: { totalProducts: -1 } },
  {
    $project: {
      category: "$_id",
      totalProducts: 1,
      avgPrice: { $round: ["$avgPrice", 2] },
      minPrice: 1,
      maxPrice: 1,
      _id: 0
    }
  }
]).toArray();
printjson(q17);

// QUERY 18: Multikey Index Query on Store Product Tags Array
print("\n--- [QUERY 18] Store Multikey Array Search: Products tagged 'home gym' ---");
const q18 = targetDb.store.find(
  { tags: "home gym" },
  { _id: 0, name: 1, category: 1, price: 1, brand: 1, tags: 1 }
).toArray();
printjson(q18);

// QUERY 19: Budget Shopping Filter with Rating Sort
print("\n--- [QUERY 19] Budget Query: High-rated supplements under Rs. 4,000 ---");
const q19 = targetDb.store.find(
  { inStock: true, price: { $lte: 4000 } },
  { _id: 0, name: 1, category: 1, price: 1, rating: 1 }
).sort({ rating: -1, price: 1 }).toArray();
printjson(q19);

print("\n===================================================================");
print(" DEMONSTRATION COMPLETE - ALL 19 QUERIES EXECUTED SUCCESSFULLY!");
print("===================================================================");
