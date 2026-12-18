# LiftLog – MongoDB Queries & Database Concepts Documentation
### Advanced Database Semester Project Reference Manual
### Database Name: `liftlog_db`

---

## Table of Contents
1. [Section 1: Database Setup](#section-1-database-setup)
2. [Section 2: CRUD Queries](#section-2-crud-queries)
3. [Section 3: Embedded Documents & Nested Arrays](#section-3-embedded-documents--nested-arrays)
4. [Section 4: Array Operations](#section-4-array-operations)
5. [Section 5: Aggregation Pipelines](#section-5-aggregation-pipelines)
6. [Section 6: Lookup Operations ($lookup)](#section-6-lookup-operations-lookup)
7. [Section 7: Indexing & Performance Optimization](#section-7-indexing--performance-optimization)
8. [Section 8: Advanced Query Operators](#section-8-advanced-query-operators)
9. [Section 9: Detailed Query Explanations (Viva Preparation)](#section-9-detailed-query-explanations-viva-preparation)
10. [Section 10: Practical Demonstration Queries (16 Executable mongosh Commands)](#section-10-practical-demonstration-queries)

---

## Section 1: Database Setup

### 1.1 Switching to / Creating the Database
In MongoDB, a database is created automatically when data is first inserted into a collection, or explicitly initialized using the `use` command:

```javascript
use liftlog_db
```

### 1.2 Creating Collections
LiftLog initializes six collections corresponding to its domain entities:

```javascript
db.createCollection("users");
db.createCollection("exercises");
db.createCollection("workouts");
db.createCollection("personal_records");
db.createCollection("nutrition");
db.createCollection("body_progress");
```

### 1.3 Sample Document Insertions
```javascript
// 1. Insert User
db.users.insertOne({
  userId: "demo_user",
  name: "Alex Mercer",
  email: "alex.mercer@liftlog.com",
  age: 24,
  gender: "Male",
  weightKg: 78.5,
  heightCm: 180,
  fitnessGoal: "muscle_gain",
  activityLevel: "moderate",
  joinedDate: new Date("2026-08-15T00:00:00Z"),
  createdAt: new Date("2026-08-15T00:00:00Z")
});

// 2. Insert Exercise
db.exercises.insertOne({
  name: "Barbell Bench Press",
  muscleGroup: "Chest",
  exerciseType: "Compound",
  equipment: "Barbell",
  description: "Primary horizontal pressing movement for pectoralis major and triceps."
});

// 3. Insert Workout Session with Embedded Exercises and Nested Sets
db.workouts.insertOne({
  userId: "demo_user",
  workoutName: "Push Day A",
  date: new Date("2026-11-22T10:00:00Z"),
  dateString: "2026-11-22",
  durationMinutes: 60,
  notes: "Bench felt explosive today.",
  totalVolumeKg: 4756,
  exercises: [
    {
      name: "Barbell Bench Press",
      muscleGroup: "Chest",
      sets: [
        { setNumber: 1, weight: 80, reps: 10 },
        { setNumber: 2, weight: 85, reps: 8 },
        { setNumber: 3, weight: 90, reps: 6 }
      ]
    }
  ],
  createdAt: new Date("2026-11-22T10:00:00Z")
});
```

---

## Section 2: CRUD Queries

This section presents all Create, Read, Update, and Delete queries used by the LiftLog system.

### 2.1 CREATE (Insert Operations)

#### Insert a New Workout Session:
```javascript
db.workouts.insertOne({
  userId: "demo_user",
  workoutName: "Leg Day",
  date: new Date("2026-11-23T09:00:00Z"),
  dateString: "2026-11-23",
  durationMinutes: 70,
  notes: "Heavy back squats",
  totalVolumeKg: 6800,
  exercises: [
    {
      name: "Barbell Back Squat",
      muscleGroup: "Legs",
      sets: [
        { setNumber: 1, weight: 100, reps: 10 },
        { setNumber: 2, weight: 120, reps: 8 },
        { setNumber: 3, weight: 130, reps: 6 }
      ]
    }
  ],
  createdAt: new Date()
});
```

#### Insert Weigh-In Record:
```javascript
db.body_progress.insertOne({
  userId: "demo_user",
  date: new Date("2026-11-23T08:00:00Z"),
  dateString: "2026-11-23",
  weightKg: 78.6,
  bodyFatPercentage: 14.7,
  measurements: { chestCm: 102.5, armsCm: 38.0, waistCm: 82.0, thighsCm: 59.0 },
  notes: "Morning weigh-in after rest day",
  createdAt: new Date()
});
```

---

### 2.2 READ (Find Operations)

#### Find User Profile by `userId` (Excluding internal `_id`):
```javascript
db.users.findOne(
  { userId: "demo_user" },
  { _id: 0, userId: 1, name: 1, age: 1, weightKg: 1, heightCm: 1, fitnessGoal: 1 }
);
```

#### Find Workouts Sorted by Date (Most Recent First):
```javascript
db.workouts.find({ userId: "demo_user" })
  .sort({ date: -1 })
  .limit(10);
```

#### Find Workouts Within a Date Range:
```javascript
db.workouts.find({
  userId: "demo_user",
  date: {
    $gte: new Date("2026-11-01T00:00:00Z"),
    $lte: new Date("2026-11-30T23:59:59Z")
  }
}).sort({ date: -1 });
```

---

### 2.3 UPDATE Operations

#### Update Athlete Profile Details:
```javascript
db.users.updateOne(
  { userId: "demo_user" },
  {
    $set: {
      weightKg: 79.0,
      activityLevel: "very_active",
      updatedAt: new Date()
    }
  }
);
```

#### Update Session Notes & Workout Name:
```javascript
db.workouts.updateOne(
  { _id: ObjectId("6740b9000000000000000010") },
  {
    $set: {
      workoutName: "Push Day Power & Hypertrophy",
      notes: "Increased load on second set of bench.",
      updatedAt: new Date()
    }
  }
);
```

---

### 2.4 DELETE Operations

#### Delete a Workout Session:
```javascript
db.workouts.deleteOne({ _id: ObjectId("6740b9000000000000000010") });
```

#### Delete a Weigh-In Record:
```javascript
db.body_progress.deleteOne({ _id: ObjectId("6740b9000000000000000040") });
```

---

## Section 3: Embedded Documents & Nested Arrays

### Architecture Rationale: Why Embed Exercises and Sets?
In a relational database (SQL), modeling a gym workout requires three normalized tables: `Workouts`, `WorkoutExercises`, and `ExerciseSets`, connected by multiple foreign key constraints. Querying a single workout requires two expensive `JOIN` operations.

In MongoDB, LiftLog leverages **Embedded Documents** and **Nested Arrays**:
```
Workout Document (Level 0)
└── exercises: [                   (Level 1 - Embedded Array)
      {
        name: "Barbell Bench Press",
        muscleGroup: "Chest",
        sets: [                    (Level 2 - Nested Array)
          { setNumber: 1, weight: 80, reps: 10 },
          { setNumber: 2, weight: 85, reps: 8 }
        ]
      }
    ]
```

### Advantages of this Structure:
1. **Single-Round-Trip Read:** An entire workout session—including every exercise, set, weight, and repetition—is retrieved in a single read operation without table joins.
2. **Atomicity:** When an athlete finishes a workout, the entire session is written to disk in a single atomic `$write` operation.
3. **Data Locality:** All related data resides within adjacent storage pages on disk, drastically lowering disk I/O.

---

## Section 4: Array Operations

MongoDB provides specialized query and update operators to inspect and manipulate array elements.

### 4.1 `$elemMatch` (Array Query Operator)
Finds workouts where the `exercises` array contains an element matching a specific condition:

```javascript
db.workouts.find(
  {
    userId: "demo_user",
    exercises: {
      $elemMatch: { name: "Barbell Bench Press" }
    }
  },
  { workoutName: 1, dateString: 1, "exercises.name": 1, totalVolumeKg: 1 }
);
```

### 4.2 Querying Multi-Level Nested Arrays
Finds workouts that contain any set where `weight >= 100 kg`:

```javascript
db.workouts.find(
  {
    userId: "demo_user",
    "exercises.sets.weight": { $gte: 100 }
  },
  { workoutName: 1, dateString: 1, totalVolumeKg: 1 }
);
```

### 4.3 `$push` (Append to Nested Array)
Appends a 4th set to `"Barbell Bench Press"` in a specific workout using the positional operator `$` and increments session volume:

```javascript
db.workouts.updateOne(
  {
    _id: ObjectId("6740b9000000000000000010"),
    "exercises.name": "Barbell Bench Press"
  },
  {
    $push: {
      "exercises.$.sets": { setNumber: 4, weight: 102.5, reps: 2 }
    },
    $inc: { totalVolumeKg: 205 }
  }
);
```

### 4.4 `$[]` and Filtered Positional Operator `$[<identifier>]`
Updates the repetitions in a specific set (`setNumber: 3`) of a specific exercise without replacing the entire array:

```javascript
db.workouts.updateOne(
  { _id: ObjectId("6740b9000000000000000010") },
  { $set: { "exercises.$[ex].sets.$[st].reps": 4 } },
  {
    arrayFilters: [
      { "ex.name": "Barbell Bench Press" },
      { "st.setNumber": 3 }
    ]
  }
);
```

---

## Section 5: Aggregation Pipelines

LiftLog demonstrates sophisticated multi-stage aggregation pipelines for complex analytics.

### Pipeline 1: Total Workout Volume & Tonnage
Calculates the all-time volume lifted, total completed workouts, and average workout duration for an athlete.

```javascript
db.workouts.aggregate([
  // Stage 1: Filter sessions for user
  { $match: { userId: "demo_user" } },

  // Stage 2: Group and accumulate metrics
  {
    $group: {
      _id: "$userId",
      totalVolumeKg: { $sum: "$totalVolumeKg" },
      totalWorkouts: { $sum: 1 },
      avgWorkoutDuration: { $avg: "$durationMinutes" }
    }
  },

  // Stage 3: Reshape output
  {
    $project: {
      _id: 0,
      userId: "$_id",
      totalVolumeKg: { $round: ["$totalVolumeKg", 1] },
      totalWorkouts: 1,
      avgWorkoutDuration: { $round: ["$avgWorkoutDuration", 1] }
    }
  }
]);
```

---

### Pipeline 2: Weekly Workout Frequency & Volume
Groups workout sessions by ISO week and year to plot weekly consistency.

```javascript
db.workouts.aggregate([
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
      year: "$_id.year",
      weekNumber: "$_id.week",
      workoutCount: "$count",
      weeklyVolumeKg: "$weeklyVolume"
    }
  }
]);
```

---

### Pipeline 3: Most Frequently Trained Muscle Groups
Unwinds the `exercises` array and groups by `muscleGroup` to compute total exercises and completed sets.

```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },

  // Unwind the embedded exercises array
  { $unwind: "$exercises" },

  // Group by muscleGroup
  {
    $group: {
      _id: "$exercises.muscleGroup",
      totalExercisesDone: { $sum: 1 },
      totalSetsLogged: { $sum: { $size: "$exercises.sets" } }
    }
  },

  // Sort descending by total sets completed
  { $sort: { totalSetsLogged: -1 } },

  {
    $project: {
      _id: 0,
      muscleGroup: "$_id",
      totalExercisesDone: 1,
      totalSetsLogged: 1
    }
  }
]);
```

---

### Pipeline 4: Best Lifting Performance Per Exercise (Dynamic PR Detection)
Unwinds two levels deep (`exercises` and `exercises.sets`) to dynamically discover the maximum weight ever lifted for each exercise across all history.

```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },

  // Unwind Level 1: Exercises
  { $unwind: "$exercises" },

  // Unwind Level 2: Nested Sets
  { $unwind: "$exercises.sets" },

  // Group by exercise name and find maximum weight lifted
  {
    $group: {
      _id: "$exercises.name",
      muscleGroup: { $first: "$exercises.muscleGroup" },
      maxWeightKg: { $max: "$exercises.sets.weight" },
      totalRepsCompleted: { $sum: "$exercises.sets.reps" }
    }
  },

  { $sort: { maxWeightKg: -1 } },

  {
    $project: {
      _id: 0,
      exercise: "$_id",
      muscleGroup: 1,
      maxWeightKg: 1,
      totalRepsCompleted: 1
    }
  }
]);
```

---

### Pipeline 5: Monthly Workout Statistics
Groups workouts by calendar month and year to track long-term hypertrophy training blocks.

```javascript
db.workouts.aggregate([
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
]);
```

---

## Section 6: Lookup Operations ($lookup)

The `$lookup` operator performs a left outer join to combine documents from another collection within the same database.

### 6.1 Joining `workouts` with `users` Profile
Demonstrates joining workout data with athlete biographical data for reporting:

```javascript
db.workouts.aggregate([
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
      "athlete.weightKg": 1,
      "athlete.fitnessGoal": 1
    }
  }
]);
```

### 6.2 Joining `workouts` with the `exercises` Library for Equipment Metadata
Enriches a logged workout exercise with equipment and type metadata stored in the library:

```javascript
db.workouts.aggregate([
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
]);
```

---

## Section 7: Indexing & Performance Optimization

Indexes prevent full collection scans (`COLLSCAN`), allowing MongoDB to seek directly to index keys (`IXSCAN`) in logarithmic $O(\log N)$ time.

### 7.1 Single-Field Indexes
```javascript
// Unique index on users.userId ensures primary key uniqueness
db.users.createIndex({ userId: 1 }, { unique: true, name: "idx_users_userId_unique" });

// Unique index on exercise name prevents duplicate entries
db.exercises.createIndex({ name: 1 }, { unique: true, name: "idx_exercises_name_unique" });

// Category index on muscleGroup optimizes Flutter filter chips
db.exercises.createIndex({ muscleGroup: 1 }, { name: "idx_exercises_muscleGroup" });
```

### 7.2 Compound Indexes
A compound index indexes multiple fields within a single structure. The order of fields matters (equality fields first, sort/range fields second):

```javascript
// Compound Index: userId (ascending) + date (descending)
// Enables rapid retrieval of user's workouts already sorted chronologically without in-memory sort
db.workouts.createIndex({ userId: 1, date: -1 }, { name: "idx_workouts_userId_date" });

// Unique compound index on personal_records: ensures 1 record document per user per exercise
db.personal_records.createIndex(
  { userId: 1, exerciseName: 1 },
  { unique: true, name: "idx_pr_userId_exerciseName_unique" }
);

// Compound index on body_progress for time-series charts
db.body_progress.createIndex({ userId: 1, date: -1 }, { name: "idx_body_progress_userId_date" });
```

### 7.3 Multikey Indexes on Nested Arrays
When an indexed field is an array, MongoDB automatically creates a **Multikey Index**, indexing every individual element of that array:

```javascript
// Indexes each exercise name within the workouts.exercises array
db.workouts.createIndex({ "exercises.name": 1 }, { name: "idx_workouts_exercises_name" });

// Indexes each muscle group within the workouts.exercises array
db.workouts.createIndex({ "exercises.muscleGroup": 1 }, { name: "idx_workouts_exercises_muscleGroup" });
```

### 7.4 Verification via `explain("executionStats")`
```javascript
db.workouts.find(
  { userId: "demo_user", date: { $gte: new Date("2026-11-01T00:00:00Z") } }
).sort({ date: -1 }).explain("executionStats");
```
*Result:* Returns `executionStages.stage: "FETCH"`, `inputStage.stage: "IXSCAN"`, `indexName: "idx_workouts_userId_date"`, and `totalDocsExamined: 9` (0 unneeded documents scanned).

---

## Section 8: Advanced Query Operators

| Concept | Operator / Stage | Syntax Example | Purpose in LiftLog |
|---|---|---|---|
| **Filter** | `$match` | `{ $match: { userId: "demo_user" } }` | Pre-filters documents before pipeline execution |
| **Transform** | `$unwind` | `{ $unwind: "$exercises" }` | Deconstructs an array field from the input documents to output a document for each element |
| **Aggregate** | `$group` | `{ $group: { _id: "$muscleGroup", total: { $sum: 1 } } }` | Groups documents by specified identifier and calculates statistics |
| **Reshape** | `$project` | `{ $project: { _id: 0, name: 1, volume: "$totalVolumeKg" } }` | Selects, renames, and formats fields for frontend consumption |
| **Join** | `$lookup` | `{ $lookup: { from: "users", ... } }` | Left outer join across collections |
| **Array Search** | `$elemMatch` | `{ exercises: { $elemMatch: { name: "Bench" } } }` | Matches documents containing an array element satisfying all criteria |
| **Array Mutate** | `$push` | `{ $push: { sets: { weight: 100, reps: 5 } } }` | Appends an item to an array |
| **Date Extract** | `$year`, `$month`, `$isoWeek` | `{ $isoWeek: "$date" }` | Extracts calendar year, month, or ISO week number from ISODate |

---

## Section 9: Detailed Query Explanations (Viva Preparation)

### Query A: Weekly Workout Frequency (`$isoWeek`)
- **What does it do?** It extracts the ISO calendar week number and year from each workout's `date` timestamp, groups the sessions by that week, and sums up the weekly tonnage.
- **Why is it needed?** Fitness progress relies on progressive overload across training weeks.
- **Which feature uses it?** Used by the **Dashboard** and **Statistics** screen to display the "Workouts This Week" KPI and weekly workout volume chart.
- **Output representation:** An array of objects, each containing `weekNumber`, `year`, `workoutCount`, and `weeklyVolumeKg`.

### Query B: Muscle Group Distribution (`$unwind` + `$group`)
- **What does it do?** It "flattens" the array of exercises in every workout using `$unwind`. It then groups by `exercises.muscleGroup` and computes the total exercises performed and total sets completed.
- **Why is it needed?** To reveal muscle imbalances (e.g. training chest twice as often as legs).
- **Which feature uses it?** Workout analytics and training split recommendations.
- **Output representation:** An array of muscle groups sorted from most frequently trained to least.

### Query C: Dynamic PR Calculation Pipeline (`$unwind` $\to$ `$unwind` $\to$ `$group` with `$max`)
- **What does it do?** Performs a two-stage deconstruction: first unwinds `exercises`, then unwinds `exercises.sets`. It then groups by exercise name and applies `$max: "$exercises.sets.weight"`.
- **Why is it needed?** To independently verify and recalculate the all-time maximum weight achieved for any movement directly from raw session logs.
- **Which feature uses it?** The "Sync Aggregation" button on the **Personal Records** screen.

---

## Section 10: Practical Demonstration Queries
### 16 Ready-to-Run mongosh Commands

Run all of these queries during your semester project demonstration:

```bash
mongosh liftlog_db demonstration_queries.js
```

Or execute them interactively in `mongosh`:

#### Query 1: Basic Find & Projection
```javascript
db.users.findOne(
  { userId: "demo_user" },
  { _id: 0, userId: 1, name: 1, age: 1, weightKg: 1, heightCm: 1, fitnessGoal: 1 }
);
```
*Expected Output:*
```json
{
  "userId": "demo_user",
  "name": "Alex Mercer",
  "age": 24,
  "weightKg": 78.5,
  "heightCm": 180,
  "fitnessGoal": "muscle_gain"
}
```

---

#### Query 2: Array Query with `$elemMatch`
```javascript
db.workouts.find(
  {
    userId: "demo_user",
    exercises: { $elemMatch: { name: "Barbell Bench Press" } }
  },
  { _id: 0, workoutName: 1, dateString: 1, "exercises.name": 1, totalVolumeKg: 1 }
).limit(3);
```
*Expected Output:* Array of 3 workouts containing Barbell Bench Press.

---

#### Query 3: Multi-Level Nested Array Condition
```javascript
db.workouts.find(
  {
    userId: "demo_user",
    "exercises.sets.weight": { $gte: 100 }
  },
  { _id: 0, workoutName: 1, dateString: 1, totalVolumeKg: 1 }
);
```
*Expected Output:* Returns all heavy sessions where any set was $\ge 100\text{ kg}$.

---

#### Query 4: Date-based Filtering
```javascript
db.workouts.find(
  {
    userId: "demo_user",
    date: {
      $gte: new Date("2026-11-01T00:00:00Z"),
      $lte: new Date("2026-11-30T23:59:59Z")
    }
  },
  { _id: 0, workoutName: 1, dateString: 1, durationMinutes: 1, totalVolumeKg: 1 }
).sort({ date: -1 });
```

---

#### Query 5: Array Update with `$push`
```javascript
db.workouts.updateOne(
  { workoutName: "Push Day B - Heavy Bench", "exercises.name": "Barbell Bench Press" },
  {
    $push: { "exercises.$.sets": { setNumber: 4, weight: 102.5, reps: 2 } },
    $inc: { totalVolumeKg: 205 }
  }
);
```

---

#### Query 6: Array Update with Filtered Positional Operator `$[<id>]`
```javascript
db.workouts.updateOne(
  { workoutName: "Push Day B - Heavy Bench" },
  { $set: { "exercises.$[ex].sets.$[st].reps": 4 } },
  {
    arrayFilters: [
      { "ex.name": "Barbell Bench Press" },
      { "st.setNumber": 3 }
    ]
  }
);
```

---

#### Query 7: Personal Record Upsert & Update
```javascript
db.personal_records.updateOne(
  { userId: "demo_user", exerciseName: "Barbell Bench Press" },
  {
    $set: {
      previousPR: 100,
      currentPR: 102.5,
      repsAtPR: 2,
      dateAchieved: new Date(),
      progressPercentage: 2.5
    },
    $push: {
      history: { weight: 102.5, reps: 2, date: new Date() }
    }
  }
);
```

---

#### Query 8: Aggregation – Total Volume & Workout Metrics
```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: "$userId",
      totalVolumeKg: { $sum: "$totalVolumeKg" },
      totalWorkouts: { $sum: 1 },
      avgDuration: { $avg: "$durationMinutes" }
    }
  },
  {
    $project: {
      _id: 0,
      userId: "$_id",
      totalVolumeKg: { $round: ["$totalVolumeKg", 0] },
      totalWorkouts: 1,
      avgDurationMinutes: { $round: ["$avgDuration", 0] }
    }
  }
]);
```
*Expected Output:*
```json
[
  {
    "userId": "demo_user",
    "totalVolumeKg": 56210,
    "totalWorkouts": 12,
    "avgDurationMinutes": 64
  }
]
```

---

#### Query 9: Aggregation – Weekly Workout Frequency (`$isoWeek`)
```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: { year: { $isoWeekYear: "$date" }, week: { $isoWeek: "$date" } },
      count: { $sum: 1 },
      weeklyVolume: { $sum: "$totalVolumeKg" }
    }
  },
  { $sort: { "_id.year": 1, "_id.week": 1 } },
  {
    $project: {
      _id: 0,
      year: "$_id.year",
      weekNumber: "$_id.week",
      workoutCount: "$count",
      weeklyVolumeKg: "$weeklyVolume"
    }
  }
]);
```

---

#### Query 10: Aggregation – Muscle Group Distribution (`$unwind` + `$group`)
```javascript
db.workouts.aggregate([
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
]);
```
*Expected Output:*
```json
[
  { "muscleGroup": "Back", "totalExercisesDone": 10, "totalSetsLogged": 27 },
  { "muscleGroup": "Chest", "totalExercisesDone": 8, "totalSetsLogged": 24 },
  { "muscleGroup": "Legs", "totalExercisesDone": 7, "totalSetsLogged": 18 },
  { "muscleGroup": "Shoulders", "totalExercisesDone": 7, "totalSetsLogged": 17 },
  { "muscleGroup": "Biceps", "totalExercisesDone": 5, "totalSetsLogged": 12 }
]
```

---

#### Query 11: Aggregation – Best Performance Per Exercise (`$unwind` $\to$ `$unwind` $\to$ `$group`)
```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },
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
  { $limit: 5 },
  {
    $project: {
      _id: 0,
      exercise: "$_id",
      muscleGroup: 1,
      maxWeightKg: 1,
      totalReps: 1
    }
  }
]);
```
*Expected Output:*
```json
[
  { "exercise": "Leg Press", "muscleGroup": "Legs", "maxWeightKg": 200, "totalReps": 22 },
  { "exercise": "Deadlift", "muscleGroup": "Back", "maxWeightKg": 160, "totalReps": 49 },
  { "exercise": "Barbell Back Squat", "muscleGroup": "Legs", "maxWeightKg": 140, "totalReps": 61 },
  { "exercise": "Barbell Bench Press", "muscleGroup": "Chest", "maxWeightKg": 102.5, "totalReps": 81 }
]
```

---

#### Query 12: Aggregation – Monthly Workout Statistics
```javascript
db.workouts.aggregate([
  { $match: { userId: "demo_user" } },
  {
    $group: {
      _id: { year: { $year: "$date" }, month: { $month: "$date" } },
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
]);
```

---

#### Query 13: `$lookup` Relational Join – Workouts with User Profile
```javascript
db.workouts.aggregate([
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
      "athlete.weightKg": 1,
      "athlete.fitnessGoal": 1
    }
  }
]);
```
*Expected Output:*
```json
[
  {
    "workoutName": "Push Day A",
    "dateString": "2026-10-25",
    "totalVolumeKg": 4756,
    "athlete": {
      "name": "Alex Mercer",
      "weightKg": 78.5,
      "fitnessGoal": "muscle_gain"
    }
  }
]
```

---

#### Query 14: `$lookup` Relational Join – Workouts with Exercise Library
```javascript
db.workouts.aggregate([
  { $match: { workoutName: "Upper Body Hypertrophy" } },
  { $unwind: "$exercises" },
  {
    $lookup: {
      from: "exercises",
      localField: "exercises.name",
      foreignField: "name",
      as: "details"
    }
  },
  { $unwind: "$details" },
  {
    $project: {
      _id: 0,
      workoutName: 1,
      exerciseName: "$exercises.name",
      muscleGroup: "$exercises.muscleGroup",
      setsCount: { $size: "$exercises.sets" },
      equipment: "$details.equipment",
      exerciseType: "$details.exerciseType"
    }
  }
]);
```

---

#### Query 15: Body Weight Progression (Time-Series Sorting)
```javascript
db.body_progress.find(
  { userId: "demo_user" },
  { _id: 0, dateString: 1, weightKg: 1, bodyFatPercentage: 1 }
).sort({ date: 1 });
```

---

#### Query 16: Index Verification via `.explain("executionStats")`
```javascript
db.workouts.find(
  { userId: "demo_user", date: { $gte: new Date("2026-11-01T00:00:00Z") } }
).sort({ date: -1 }).explain("executionStats");
```
*Key Inspection Metrics in Output:*
- `executionStages.stage: "FETCH"`
- `executionStages.inputStage.stage: "IXSCAN"`
- `indexName: "idx_workouts_userId_date"`
- `executionTimeMillis: 0`
- `totalDocsExamined: 9` (matches `nReturned: 9`, meaning zero surplus documents scanned!)

---

#### Query 17: Store Product Catalog Aggregation ($match, $group, $round, $avg, $project)
Aggregates products by category to determine available stock count and statistical price boundaries (minimum, maximum, rounded average price) across supplement lines.
```javascript
db.store.aggregate([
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
]);
```

---

#### Query 18: Multikey Array Search on Product Tags
Performs an index-accelerated multikey query on the `tags` array of store items to find equipment suitable for home gym setups.
```javascript
db.store.find(
  { tags: "home gym" },
  { _id: 0, name: 1, category: 1, price: 1, brand: 1, tags: 1 }
);
```

---

#### Query 19: Budget Shopping Filter with Rating Compound Sort
Filters supplements within an athlete's entered budget (e.g. $\le$ Rs. 4,000) and sorts results by highest customer rating and lowest price.
```javascript
db.store.find(
  { inStock: true, price: { $lte: 4000 } },
  { _id: 0, name: 1, category: 1, price: 1, rating: 1 }
).sort({ rating: -1, price: 1 });
```
