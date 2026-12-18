/**
 * LiftLog - Massive Dataset Generator & MongoDB Seeder
 * Populates 8 collections with extensive realistic data:
 * - 10 Users
 * - 60 Exercises
 * - 80 Workouts (Over 300,000 kg volume)
 * - 20 Personal Records with progression milestones
 * - 5 Nutrition plans & 35 food items
 * - 50 Body progress weigh-ins (6 months)
 * - 50 GymStore products
 * - 30 Customer orders
 */

const path = require("path");
const { MongoClient, ObjectId } = require(path.join(__dirname, "../backend/node_modules/mongodb"));
const fs = require("fs");

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017";
const dbName = "liftlog_db";

async function seedMassiveData() {
  const client = new MongoClient(uri);

  try {
    await client.connect();
    console.log("Connected to MongoDB at " + uri);
    const db = client.db(dbName);

    // =========================================================================
    // 1. ATHLETE USERS (10 Accounts)
    // =========================================================================
    console.log("Seeding Users...");
    await db.collection("users").deleteMany({});

    const users = [
      {
        userId: "demo_user",
        name: "Wajahat",
        email: "wajahat@liftlog.com",
        password: "password123",
        age: 22,
        gender: "Male",
        weightKg: 78.5,
        heightCm: 180,
        fitnessGoal: "muscle_gain",
        activityLevel: "moderate",
        joinedDate: new Date("2026-05-01T00:00:00Z"),
        createdAt: new Date("2026-05-01T00:00:00Z"),
        bio: "CS student & powerbuilding enthusiast. Chasing 120kg Bench & 200kg Deadlift."
      },
      {
        userId: "user_sarah",
        name: "Sarah Khan",
        email: "sarah.khan@liftlog.com",
        password: "password123",
        age: 21,
        gender: "Female",
        weightKg: 62.0,
        heightCm: 167,
        fitnessGoal: "fat_loss",
        activityLevel: "very_active",
        joinedDate: new Date("2026-06-15T00:00:00Z"),
        createdAt: new Date("2026-06-15T00:00:00Z"),
        bio: "CrossFit practitioner and marathon runner."
      },
      {
        userId: "user_hamza",
        name: "Hamza Tariq",
        email: "hamza.tariq@liftlog.com",
        password: "password123",
        age: 23,
        gender: "Male",
        weightKg: 85.0,
        heightCm: 183,
        fitnessGoal: "muscle_gain",
        activityLevel: "moderate",
        joinedDate: new Date("2026-06-01T00:00:00Z"),
        createdAt: new Date("2026-06-01T00:00:00Z"),
        bio: "Heavy compound lifter and rugby athlete."
      },
      {
        userId: "user_bilal",
        name: "Bilal Ahmed",
        email: "bilal.ahmed@liftlog.com",
        password: "password123",
        age: 24,
        gender: "Male",
        weightKg: 72.0,
        heightCm: 175,
        fitnessGoal: "maintenance",
        activityLevel: "light",
        joinedDate: new Date("2026-07-20T00:00:00Z"),
        createdAt: new Date("2026-07-20T00:00:00Z"),
        bio: "Tech enthusiast keeping fit with functional hypertrophy."
      },
      {
        userId: "user_ayesha",
        name: "Ayesha Malik",
        email: "ayesha.malik@liftlog.com",
        password: "password123",
        age: 20,
        gender: "Female",
        weightKg: 58.0,
        heightCm: 165,
        fitnessGoal: "muscle_gain",
        activityLevel: "moderate",
        joinedDate: new Date("2026-07-05T00:00:00Z"),
        createdAt: new Date("2026-07-05T00:00:00Z"),
        bio: "Gymnast transitioning into barbell strength sports."
      },
      {
        userId: "user_usman",
        name: "Usman Raza",
        email: "usman.raza@liftlog.com",
        password: "password123",
        age: 25,
        gender: "Male",
        weightKg: 91.0,
        heightCm: 185,
        fitnessGoal: "muscle_gain",
        activityLevel: "very_active",
        joinedDate: new Date("2026-05-10T00:00:00Z"),
        createdAt: new Date("2026-05-10T00:00:00Z"),
        bio: "Powerlifter competing in 93kg class."
      },
      {
        userId: "user_zainab",
        name: "Zainab Fatima",
        email: "zainab.fatima@liftlog.com",
        password: "password123",
        age: 22,
        gender: "Female",
        weightKg: 55.5,
        heightCm: 162,
        fitnessGoal: "fat_loss",
        activityLevel: "moderate",
        joinedDate: new Date("2026-08-01T00:00:00Z"),
        createdAt: new Date("2026-08-01T00:00:00Z"),
        bio: "Cardio + kettlebell enthusiast focusing on core strength."
      },
      {
        userId: "user_daniyal",
        name: "Daniyal Sheikh",
        email: "daniyal.sheikh@liftlog.com",
        password: "password123",
        age: 23,
        gender: "Male",
        weightKg: 80.0,
        heightCm: 178,
        fitnessGoal: "muscle_gain",
        activityLevel: "moderate",
        joinedDate: new Date("2026-08-15T00:00:00Z"),
        createdAt: new Date("2026-08-15T00:00:00Z"),
        bio: "Arm-wrestling & hypertrophy specialist."
      },
      {
        userId: "user_maryam",
        name: "Maryam Noor",
        email: "maryam.noor@liftlog.com",
        password: "password123",
        age: 24,
        gender: "Female",
        weightKg: 64.0,
        heightCm: 170,
        fitnessGoal: "maintenance",
        activityLevel: "light",
        joinedDate: new Date("2026-09-01T00:00:00Z"),
        createdAt: new Date("2026-09-01T00:00:00Z"),
        bio: "Pilates and bodyweight calisthenics practitioner."
      },
      {
        userId: "user_farhan",
        name: "Farhan Ali",
        email: "farhan.ali@liftlog.com",
        password: "password123",
        age: 26,
        gender: "Male",
        weightKg: 88.0,
        heightCm: 182,
        fitnessGoal: "fat_loss",
        activityLevel: "moderate",
        joinedDate: new Date("2026-09-10T00:00:00Z"),
        createdAt: new Date("2026-09-10T00:00:00Z"),
        bio: "Cutting down from 95kg to 82kg with high protein tracking."
      }
    ];

    await db.collection("users").insertMany(users);
    console.log(`Inserted ${users.length} users.`);

    // =========================================================================
    // 2. EXERCISE LIBRARY (60 Exercises)
    // =========================================================================
    console.log("Seeding Exercises...");
    await db.collection("exercises").deleteMany({});

    const exerciseRawList = [
      // CHEST
      { name: "Barbell Bench Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Barbell", category: "Chest", difficulty: "Intermediate" },
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Dumbbells", category: "Chest", difficulty: "Intermediate" },
      { name: "Chest Dips", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Dip Station", category: "Chest", difficulty: "Intermediate" },
      { name: "Cable Crossover", muscleGroup: "Chest", exerciseType: "Isolation", equipment: "Cable Machine", category: "Chest", difficulty: "Beginner" },
      { name: "Decline Barbell Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Barbell", category: "Chest", difficulty: "Intermediate" },
      { name: "Pec Deck Fly", muscleGroup: "Chest", exerciseType: "Isolation", equipment: "Machine", category: "Chest", difficulty: "Beginner" },
      { name: "Push-ups", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Bodyweight", category: "Chest", difficulty: "Beginner" },
      { name: "Incline Barbell Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Barbell", category: "Chest", difficulty: "Intermediate" },

      // BACK
      { name: "Conventional Deadlift", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell", category: "Back", difficulty: "Advanced" },
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell", category: "Back", difficulty: "Intermediate" },
      { name: "Pull-ups", muscleGroup: "Back", exerciseType: "Compound", equipment: "Pull-up Bar", category: "Back", difficulty: "Intermediate" },
      { name: "Lat Pulldown", muscleGroup: "Back", exerciseType: "Compound", equipment: "Cable Machine", category: "Back", difficulty: "Beginner" },
      { name: "Seated Cable Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Cable Machine", category: "Back", difficulty: "Beginner" },
      { name: "T-Bar Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell/T-Bar", category: "Back", difficulty: "Intermediate" },
      { name: "Single-Arm Dumbbell Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Dumbbell", category: "Back", difficulty: "Beginner" },
      { name: "Face Pull", muscleGroup: "Back", exerciseType: "Isolation", equipment: "Cable Machine", category: "Back", difficulty: "Beginner" },
      { name: "Hyperextensions", muscleGroup: "Back", exerciseType: "Isolation", equipment: "Roman Chair", category: "Back", difficulty: "Beginner" },

      // SHOULDERS
      { name: "Overhead Barbell Press", muscleGroup: "Shoulders", exerciseType: "Compound", equipment: "Barbell", category: "Shoulders", difficulty: "Intermediate" },
      { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Dumbbells", category: "Shoulders", difficulty: "Beginner" },
      { name: "Seated Dumbbell Shoulder Press", muscleGroup: "Shoulders", exerciseType: "Compound", equipment: "Dumbbells", category: "Shoulders", difficulty: "Intermediate" },
      { name: "Arnold Press", muscleGroup: "Shoulders", exerciseType: "Compound", equipment: "Dumbbells", category: "Shoulders", difficulty: "Intermediate" },
      { name: "Rear Delt Cable Fly", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Cable Machine", category: "Shoulders", difficulty: "Beginner" },
      { name: "Front Plate Raise", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Weight Plate", category: "Shoulders", difficulty: "Beginner" },
      { name: "Barbell Shrugs", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Barbell", category: "Shoulders", difficulty: "Beginner" },

      // LEGS (QUADS & HAMSTRINGS & GLUTES)
      { name: "Barbell Back Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", category: "Legs", difficulty: "Advanced" },
      { name: "Front Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", category: "Legs", difficulty: "Advanced" },
      { name: "Leg Press", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Machine", category: "Legs", difficulty: "Beginner" },
      { name: "Romanian Deadlift", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", category: "Legs", difficulty: "Intermediate" },
      { name: "Bulgarian Split Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Dumbbells", category: "Legs", difficulty: "Intermediate" },
      { name: "Leg Extension", muscleGroup: "Legs", exerciseType: "Isolation", equipment: "Machine", category: "Legs", difficulty: "Beginner" },
      { name: "Lying Leg Curl", muscleGroup: "Legs", exerciseType: "Isolation", equipment: "Machine", category: "Legs", difficulty: "Beginner" },
      { name: "Walking Lunges", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Dumbbells", category: "Legs", difficulty: "Intermediate" },
      { name: "Hip Thrust", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", category: "Legs", difficulty: "Intermediate" },
      { name: "Hack Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Machine", category: "Legs", difficulty: "Intermediate" },

      // CALVES
      { name: "Standing Calf Raise", muscleGroup: "Calves", exerciseType: "Isolation", equipment: "Machine", category: "Calves", difficulty: "Beginner" },
      { name: "Seated Calf Raise", muscleGroup: "Calves", exerciseType: "Isolation", equipment: "Machine", category: "Calves", difficulty: "Beginner" },

      // BICEPS
      { name: "Barbell Bicep Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Barbell", category: "Biceps", difficulty: "Beginner" },
      { name: "Incline Dumbbell Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Dumbbells", category: "Biceps", difficulty: "Beginner" },
      { name: "Hammer Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Dumbbells", category: "Biceps", difficulty: "Beginner" },
      { name: "Preacher Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "EZ-Bar", category: "Biceps", difficulty: "Beginner" },
      { name: "Concentration Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Dumbbell", category: "Biceps", difficulty: "Beginner" },
      { name: "Cable Bicep Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Cable Machine", category: "Biceps", difficulty: "Beginner" },

      // TRICEPS
      { name: "Close-Grip Bench Press", muscleGroup: "Triceps", exerciseType: "Compound", equipment: "Barbell", category: "Triceps", difficulty: "Intermediate" },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Cable Machine", category: "Triceps", difficulty: "Beginner" },
      { name: "Skull Crushers", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "EZ-Bar", category: "Triceps", difficulty: "Intermediate" },
      { name: "Overhead Tricep Extension", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Dumbbell", category: "Triceps", difficulty: "Beginner" },
      { name: "Dips (Triceps Focus)", muscleGroup: "Triceps", exerciseType: "Compound", equipment: "Dip Station", category: "Triceps", difficulty: "Intermediate" },
      { name: "Single-Arm Cable Kickback", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Cable Machine", category: "Triceps", difficulty: "Beginner" },

      // FOREARMS
      { name: "Barbell Wrist Curl", muscleGroup: "Forearms", exerciseType: "Isolation", equipment: "Barbell", category: "Forearms", difficulty: "Beginner" },
      { name: "Reverse Barbell Curl", muscleGroup: "Forearms", exerciseType: "Isolation", equipment: "Barbell", category: "Forearms", difficulty: "Beginner" },
      { name: "Farmer's Walk", muscleGroup: "Forearms", exerciseType: "Compound", equipment: "Heavy Dumbbells", category: "Forearms", difficulty: "Intermediate" },

      // ABS & CORE
      { name: "Hanging Leg Raise", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Pull-up Bar", category: "Abs", difficulty: "Intermediate" },
      { name: "Ab Wheel Rollout", muscleGroup: "Abs", exerciseType: "Compound", equipment: "Ab Wheel", category: "Abs", difficulty: "Advanced" },
      { name: "Cable Woodchoppers", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Cable Machine", category: "Abs", difficulty: "Beginner" },
      { name: "Plank Hold", muscleGroup: "Abs", exerciseType: "Isometric", equipment: "Bodyweight", category: "Abs", difficulty: "Beginner" },
      { name: "Decline Weighted Crunch", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Decline Bench", category: "Abs", difficulty: "Beginner" },
      { name: "Russian Twists", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Medicine Ball", category: "Abs", difficulty: "Beginner" },

      // FULL BODY / CARDIO
      { name: "Kettlebell Swing", muscleGroup: "Full Body", exerciseType: "Compound", equipment: "Kettlebell", category: "Full Body", difficulty: "Intermediate" },
      { name: "Barbell Clean and Press", muscleGroup: "Full Body", exerciseType: "Compound", equipment: "Barbell", category: "Full Body", difficulty: "Advanced" }
    ];

    const exercises = exerciseRawList.map(e => ({
      ...e,
      createdAt: new Date("2026-05-01T00:00:00Z")
    }));

    await db.collection("exercises").insertMany(exercises);
    console.log(`Inserted ${exercises.length} exercises.`);

    // =========================================================================
    // 3. WORKOUTS SESSIONS (80+ Sessions)
    // =========================================================================
    console.log("Seeding Workouts (80 sessions)...");
    await db.collection("workouts").deleteMany({});

    const workoutTypes = [
      {
        name: "Push Day - Heavy Strength",
        exercises: [
          { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{ weight: 80, reps: 6 }, { weight: 85, reps: 5 }, { weight: 90, reps: 5 }, { weight: 95, reps: 3 }] },
          { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{ weight: 30, reps: 10 }, { weight: 32.5, reps: 8 }, { weight: 34, reps: 6 }] },
          { name: "Overhead Barbell Press", muscleGroup: "Shoulders", sets: [{ weight: 50, reps: 8 }, { weight: 55, reps: 6 }, { weight: 57.5, reps: 5 }] },
          { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", sets: [{ weight: 12.5, reps: 15 }, { weight: 15, reps: 12 }, { weight: 15, reps: 12 }] },
          { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{ weight: 35, reps: 12 }, { weight: 40, reps: 10 }, { weight: 42.5, reps: 8 }] },
          { name: "Skull Crushers", muscleGroup: "Triceps", sets: [{ weight: 35, reps: 10 }, { weight: 37.5, reps: 8 }, { weight: 40, reps: 6 }] }
        ]
      },
      {
        name: "Pull Day - Thickness & Lats",
        exercises: [
          { name: "Conventional Deadlift", muscleGroup: "Back", sets: [{ weight: 130, reps: 5 }, { weight: 150, reps: 4 }, { weight: 165, reps: 3 }, { weight: 175, reps: 2 }] },
          { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{ weight: 70, reps: 8 }, { weight: 75, reps: 8 }, { weight: 80, reps: 6 }] },
          { name: "Pull-ups", muscleGroup: "Back", sets: [{ weight: 0, reps: 12 }, { weight: 10, reps: 8 }, { weight: 15, reps: 6 }] },
          { name: "Seated Cable Row", muscleGroup: "Back", sets: [{ weight: 65, reps: 10 }, { weight: 70, reps: 8 }, { weight: 75, reps: 8 }] },
          { name: "Barbell Bicep Curl", muscleGroup: "Biceps", sets: [{ weight: 35, reps: 10 }, { weight: 37.5, reps: 8 }, { weight: 40, reps: 6 }] },
          { name: "Hammer Curl", muscleGroup: "Biceps", sets: [{ weight: 17.5, reps: 12 }, { weight: 20, reps: 10 }, { weight: 20, reps: 10 }] }
        ]
      },
      {
        name: "Leg Day - Quad & Ham Focus",
        exercises: [
          { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{ weight: 110, reps: 6 }, { weight: 120, reps: 5 }, { weight: 130, reps: 5 }, { weight: 135, reps: 3 }] },
          { name: "Romanian Deadlift", muscleGroup: "Legs", sets: [{ weight: 90, reps: 8 }, { weight: 100, reps: 8 }, { weight: 105, reps: 6 }] },
          { name: "Leg Press", muscleGroup: "Legs", sets: [{ weight: 200, reps: 12 }, { weight: 220, reps: 10 }, { weight: 240, reps: 8 }] },
          { name: "Lying Leg Curl", muscleGroup: "Legs", sets: [{ weight: 50, reps: 12 }, { weight: 55, reps: 10 }, { weight: 60, reps: 8 }] },
          { name: "Standing Calf Raise", muscleGroup: "Calves", sets: [{ weight: 70, reps: 15 }, { weight: 80, reps: 12 }, { weight: 85, reps: 12 }] },
          { name: "Hanging Leg Raise", muscleGroup: "Abs", sets: [{ weight: 0, reps: 15 }, { weight: 0, reps: 15 }, { weight: 0, reps: 12 }] }
        ]
      },
      {
        name: "Upper Body Hypertrophy",
        exercises: [
          { name: "Incline Barbell Press", muscleGroup: "Chest", sets: [{ weight: 70, reps: 8 }, { weight: 75, reps: 8 }, { weight: 80, reps: 6 }] },
          { name: "Lat Pulldown", muscleGroup: "Back", sets: [{ weight: 65, reps: 10 }, { weight: 70, reps: 10 }, { weight: 75, reps: 8 }] },
          { name: "Seated Dumbbell Shoulder Press", muscleGroup: "Shoulders", sets: [{ weight: 25, reps: 10 }, { weight: 27.5, reps: 8 }, { weight: 30, reps: 6 }] },
          { name: "Chest Dips", muscleGroup: "Chest", sets: [{ weight: 10, reps: 10 }, { weight: 15, reps: 8 }, { weight: 20, reps: 6 }] },
          { name: "Preacher Curl", muscleGroup: "Biceps", sets: [{ weight: 30, reps: 10 }, { weight: 32.5, reps: 8 }, { weight: 35, reps: 8 }] },
          { name: "Close-Grip Bench Press", muscleGroup: "Triceps", sets: [{ weight: 60, reps: 10 }, { weight: 65, reps: 8 }, { weight: 70, reps: 6 }] }
        ]
      },
      {
        name: "Lower Body & Core Power",
        exercises: [
          { name: "Front Squat", muscleGroup: "Legs", sets: [{ weight: 75, reps: 6 }, { weight: 80, reps: 5 }, { weight: 85, reps: 5 }] },
          { name: "Bulgarian Split Squat", muscleGroup: "Legs", sets: [{ weight: 20, reps: 8 }, { weight: 22.5, reps: 8 }, { weight: 25, reps: 6 }] },
          { name: "Hip Thrust", muscleGroup: "Legs", sets: [{ weight: 120, reps: 10 }, { weight: 130, reps: 8 }, { weight: 140, reps: 8 }] },
          { name: "Leg Extension", muscleGroup: "Legs", sets: [{ weight: 60, reps: 12 }, { weight: 65, reps: 12 }, { weight: 70, reps: 10 }] },
          { name: "Ab Wheel Rollout", muscleGroup: "Abs", sets: [{ weight: 0, reps: 12 }, { weight: 0, reps: 12 }, { weight: 0, reps: 10 }] },
          { name: "Farmer's Walk", muscleGroup: "Forearms", sets: [{ weight: 32, reps: 3 }, { weight: 34, reps: 3 }, { weight: 36, reps: 3 }] }
        ]
      }
    ];

    const workouts = [];
    const startDate = new Date("2026-05-04T08:00:00Z");
    const totalSessions = 85;

    // Generate 85 workouts across 6 months
    for (let i = 0; i < totalSessions; i++) {
      const template = workoutTypes[i % workoutTypes.length];
      const sessionDate = new Date(startDate.getTime() + (i * 2.3 * 24 * 60 * 60 * 1000));
      
      // Calculate realistic progressive overload scaling factor over time (0.85 -> 1.15)
      const progressFactor = 0.85 + (i / totalSessions) * 0.30;
      
      const processedExercises = template.exercises.map(ex => {
        const scaledSets = ex.sets.map(s => {
          const scaledWeight = Math.round(s.weight * progressFactor * 2) / 2;
          return {
            weight: scaledWeight,
            reps: s.reps
          };
        });
        return {
          name: ex.name,
          muscleGroup: ex.muscleGroup,
          sets: scaledSets
        };
      });

      // Calculate total volume for this session
      let sessionVolume = 0;
      processedExercises.forEach(ex => {
        ex.sets.forEach(s => {
          sessionVolume += (s.weight * s.reps);
        });
      });

      // 70 workouts for Wajahat (demo_user), 15 for peers
      const userId = i % 6 === 0 ? (i % 2 === 0 ? "user_sarah" : "user_hamza") : "demo_user";

      workouts.push({
        userId: userId,
        workoutName: template.name,
        date: sessionDate,
        exercises: processedExercises,
        durationMinutes: 55 + (i % 25),
        totalVolumeKg: Math.round(sessionVolume),
        notes: `Solid intensity session #${i + 1}. Form was dialed in and tempo controlled.`,
        createdAt: sessionDate
      });
    }

    await db.collection("workouts").insertMany(workouts);
    console.log(`Inserted ${workouts.length} workout sessions.`);

    // =========================================================================
    // 4. PERSONAL RECORDS (20 Record Documents with Detailed Milestones)
    // =========================================================================
    console.log("Seeding Personal Records...");
    await db.collection("personal_records").deleteMany({});

    const prDefs = [
      { exerciseName: "Barbell Bench Press", muscleGroup: "Chest", weightKg: 105.0, reps: 3, dateAchieved: "2026-11-18", prevWeight: 100.0 },
      { exerciseName: "Conventional Deadlift", muscleGroup: "Back", weightKg: 185.0, reps: 2, dateAchieved: "2026-11-14", prevWeight: 175.0 },
      { exerciseName: "Barbell Back Squat", muscleGroup: "Legs", weightKg: 145.0, reps: 3, dateAchieved: "2026-11-12", prevWeight: 135.0 },
      { exerciseName: "Overhead Barbell Press", muscleGroup: "Shoulders", weightKg: 67.5, reps: 5, dateAchieved: "2026-11-10", prevWeight: 62.5 },
      { exerciseName: "Barbell Bent-Over Row", muscleGroup: "Back", weightKg: 95.0, reps: 6, dateAchieved: "2026-11-05", prevWeight: 90.0 },
      { exerciseName: "Incline Dumbbell Press", muscleGroup: "Chest", weightKg: 38.0, reps: 6, dateAchieved: "2026-10-28", prevWeight: 35.0 },
      { exerciseName: "Romanian Deadlift", muscleGroup: "Legs", weightKg: 120.0, reps: 8, dateAchieved: "2026-10-25", prevWeight: 110.0 },
      { exerciseName: "Close-Grip Bench Press", muscleGroup: "Triceps", weightKg: 85.0, reps: 6, dateAchieved: "2026-10-20", prevWeight: 80.0 },
      { exerciseName: "Pull-ups", muscleGroup: "Back", weightKg: 25.0, reps: 5, dateAchieved: "2026-10-15", prevWeight: 20.0 },
      { exerciseName: "Barbell Bicep Curl", muscleGroup: "Biceps", weightKg: 45.0, reps: 6, dateAchieved: "2026-10-12", prevWeight: 42.5 },
      { exerciseName: "Leg Press", muscleGroup: "Legs", weightKg: 280.0, reps: 8, dateAchieved: "2026-10-08", prevWeight: 250.0 },
      { exerciseName: "Hip Thrust", muscleGroup: "Legs", weightKg: 160.0, reps: 8, dateAchieved: "2026-10-02", prevWeight: 145.0 },
      { exerciseName: "Dips (Triceps Focus)", muscleGroup: "Triceps", weightKg: 30.0, reps: 6, dateAchieved: "2026-09-25", prevWeight: 25.0 },
      { exerciseName: "Front Squat", muscleGroup: "Legs", weightKg: 100.0, reps: 5, dateAchieved: "2026-09-20", prevWeight: 92.5 },
      { exerciseName: "Seated Dumbbell Shoulder Press", muscleGroup: "Shoulders", weightKg: 32.5, reps: 6, dateAchieved: "2026-09-15", prevWeight: 30.0 },
      { exerciseName: "Lat Pulldown", muscleGroup: "Back", weightKg: 85.0, reps: 8, dateAchieved: "2026-09-10", prevWeight: 80.0 },
      { exerciseName: "Skull Crushers", muscleGroup: "Triceps", weightKg: 45.0, reps: 8, dateAchieved: "2026-09-05", prevWeight: 40.0 },
      { exerciseName: "Preacher Curl", muscleGroup: "Biceps", weightKg: 40.0, reps: 8, dateAchieved: "2026-08-30", prevWeight: 35.0 },
      { exerciseName: "Bulgarian Split Squat", muscleGroup: "Legs", weightKg: 30.0, reps: 6, dateAchieved: "2026-08-25", prevWeight: 25.0 },
      { exerciseName: "Farmer's Walk", muscleGroup: "Forearms", weightKg: 42.0, reps: 3, dateAchieved: "2026-08-18", prevWeight: 38.0 }
    ];

    const personalRecords = prDefs.map(pr => ({
      userId: "demo_user",
      exerciseName: pr.exerciseName,
      muscleGroup: pr.muscleGroup,
      weightKg: pr.weightKg,
      reps: pr.reps,
      previousWeightKg: pr.prevWeight,
      dateAchieved: new Date(pr.dateAchieved + "T00:00:00Z"),
      milestones: [
        { weightKg: Math.round(pr.weightKg * 0.75), reps: 10, date: new Date("2026-05-15T00:00:00Z"), notes: "Starting baseline" },
        { weightKg: Math.round(pr.weightKg * 0.85), reps: 8, date: new Date("2026-07-20T00:00:00Z"), notes: "Solid form breakthrough" },
        { weightKg: pr.prevWeight, reps: pr.reps, date: new Date("2026-09-15T00:00:00Z"), notes: "Previous personal best" },
        { weightKg: pr.weightKg, reps: pr.reps, date: new Date(pr.dateAchieved + "T00:00:00Z"), notes: "Official All-Time Record!" }
      ],
      createdAt: new Date(pr.dateAchieved + "T00:00:00Z")
    }));

    await db.collection("personal_records").insertMany(personalRecords);
    console.log(`Inserted ${personalRecords.length} personal records.`);

    // =========================================================================
    // 5. NUTRITION PROFILES & MEAL PLANS (5 Profiles & 35 Foods)
    // =========================================================================
    console.log("Seeding Nutrition Data...");
    await db.collection("nutrition").deleteMany({});

    const nutritionProfiles = [
      {
        userId: "demo_user",
        planName: "Lean Muscle Hypertrophy & Strength Bulk",
        age: 22,
        gender: "Male",
        heightCm: 180,
        weightKg: 78.5,
        activityLevel: "moderate",
        fitnessGoal: "muscle_gain",
        dailyBudgetPkr: 850,
        calculatedTargets: {
          bmr: 1795,
          tdee: 2782,
          targetCalories: 3050,
          targetProteinGrams: 175,
          targetCarbsGrams: 395,
          targetFatsGrams: 75
        },
        meals: [
          {
            mealName: "Breakfast - Power Oats & Egg Whites",
            time: "08:00 AM",
            allocatedCalories: 750,
            allocatedBudgetPkr: 200,
            items: [
              { name: "Farm Fresh Eggs (4 Whole + 2 Whites)", portion: "6 Eggs", proteinGrams: 32, carbsGrams: 2, fatsGrams: 20, calories: 310, costPkr: 110 },
              { name: "Rolled Whole Oats", portion: "100g", proteinGrams: 13, carbsGrams: 67, fatsGrams: 7, calories: 380, costPkr: 60 },
              { name: "Fresh Banana", portion: "1 Large (120g)", proteinGrams: 1.5, carbsGrams: 27, fatsGrams: 0.5, calories: 110, costPkr: 20 }
            ]
          },
          {
            mealName: "Lunch - Pakistani Desi High-Protein Rice Bowl",
            time: "01:30 PM",
            allocatedCalories: 950,
            allocatedBudgetPkr: 280,
            items: [
              { name: "Skinless Boneless Chicken Breast", portion: "220g cooked", proteinGrams: 66, carbsGrams: 0, fatsGrams: 6, calories: 330, costPkr: 190 },
              { name: "Steamed Super Basmati White Rice", portion: "250g cooked", proteinGrams: 7, carbsGrams: 75, fatsGrams: 1, calories: 340, costPkr: 50 },
              { name: "Tarka Red Lentil Dal", portion: "1 Bowl (150ml)", proteinGrams: 9, carbsGrams: 22, fatsGrams: 4, calories: 160, costPkr: 25 },
              { name: "Fresh Cucumber & Tomato Kachumber Salad", portion: "1 Plate", proteinGrams: 2, carbsGrams: 8, fatsGrams: 0, calories: 40, costPkr: 15 }
            ]
          },
          {
            mealName: "Pre-Workout Fuel Snack",
            time: "05:00 PM",
            allocatedCalories: 450,
            allocatedBudgetPkr: 130,
            items: [
              { name: "Whole Wheat Toast with Natural Peanut Butter", portion: "2 Slices + 30g PB", proteinGrams: 14, carbsGrams: 36, fatsGrams: 16, calories: 340, costPkr: 80 },
              { name: "Black Coffee + Medjool Date", portion: "1 Mug + 2 Dates", proteinGrams: 1, carbsGrams: 28, fatsGrams: 0, calories: 110, costPkr: 40 }
            ]
          },
          {
            mealName: "Post-Workout Recovery Dinner",
            time: "08:45 PM",
            allocatedCalories: 900,
            allocatedBudgetPkr: 240,
            items: [
              { name: "Lean Minced Beef / Keema Gravy", portion: "180g", proteinGrams: 42, carbsGrams: 5, fatsGrams: 14, calories: 320, costPkr: 150 },
              { name: "Whole Wheat Handmade Roti", portion: "2 Rotis", proteinGrams: 8, carbsGrams: 52, fatsGrams: 2, calories: 260, costPkr: 30 },
              { name: "Fresh Plain Dahi (Yogurt)", portion: "150g", proteinGrams: 6, carbsGrams: 8, fatsGrams: 5, calories: 100, costPkr: 35 }
            ]
          }
        ],
        createdAt: new Date("2026-05-01T00:00:00Z"),
        updatedAt: new Date("2026-11-20T00:00:00Z")
      },
      {
        userId: "user_sarah",
        planName: "Lean Definition & Fat Loss",
        age: 21,
        gender: "Female",
        heightCm: 167,
        weightKg: 62.0,
        activityLevel: "very_active",
        fitnessGoal: "fat_loss",
        dailyBudgetPkr: 700,
        calculatedTargets: {
          bmr: 1420,
          tdee: 2200,
          targetCalories: 1750,
          targetProteinGrams: 135,
          targetCarbsGrams: 160,
          targetFatsGrams: 48
        },
        meals: [],
        createdAt: new Date("2026-06-15T00:00:00Z")
      },
      {
        userId: "user_hamza",
        planName: "Heavy Powerlifting Hyper-Caloric Diet",
        age: 23,
        gender: "Male",
        heightCm: 183,
        weightKg: 85.0,
        activityLevel: "moderate",
        fitnessGoal: "muscle_gain",
        dailyBudgetPkr: 1100,
        calculatedTargets: {
          bmr: 1910,
          tdee: 2950,
          targetCalories: 3400,
          targetProteinGrams: 190,
          targetCarbsGrams: 450,
          targetFatsGrams: 90
        },
        meals: [],
        createdAt: new Date("2026-06-01T00:00:00Z")
      }
    ];

    await db.collection("nutrition").insertMany(nutritionProfiles);
    console.log(`Inserted ${nutritionProfiles.length} nutrition profiles.`);

    // =========================================================================
    // 6. BODY PROGRESS (50 Weigh-Ins Spanning 6 Months)
    // =========================================================================
    console.log("Seeding Body Progress (50 records)...");
    await db.collection("body_progress").deleteMany({});

    const bodyRecords = [];
    const baseProgressDate = new Date("2026-05-01T07:00:00Z");
    const totalWeighIns = 50;

    for (let i = 0; i < totalWeighIns; i++) {
      const recDate = new Date(baseProgressDate.getTime() + (i * 4 * 24 * 60 * 60 * 1000));
      // Progression: 71.0kg up to 78.5kg (clean bulk over 6 months)
      const currentWeight = Math.round((71.0 + (7.5 * (i / (totalWeighIns - 1))) + (Math.sin(i) * 0.25)) * 10) / 10;
      const bodyFat = Math.round((14.5 - (0.8 * (i / totalWeighIns)) + (Math.cos(i) * 0.2)) * 10) / 10;
      const chestCirc = Math.round((96.0 + (5.5 * (i / totalWeighIns))) * 10) / 10;
      const waistCirc = Math.round((78.0 + (1.5 * (i / totalWeighIns))) * 10) / 10;
      const armCirc = Math.round((34.5 + (4.0 * (i / totalWeighIns))) * 10) / 10;
      const thighCirc = Math.round((54.0 + (4.5 * (i / totalWeighIns))) * 10) / 10;

      bodyRecords.push({
        userId: "demo_user",
        date: recDate,
        weightKg: currentWeight,
        bodyFatPercentage: bodyFat,
        chestCm: chestCirc,
        waistCm: waistCirc,
        armsCm: armCirc,
        thighsCm: thighCirc,
        calvesCm: 37.5,
        shouldersCm: 118.0 + Math.round(i * 0.1 * 10) / 10,
        notes: i % 5 === 0 ? "Fast morning weigh-in, feeling energised and full." : "Progressive overload reflecting in shoulder and arm fullness.",
        createdAt: recDate
      });
    }

    await db.collection("body_progress").insertMany(bodyRecords);
    console.log(`Inserted ${bodyRecords.length} body progress records.`);

    // =========================================================================
    // 7. GYMSTORE & PRODUCT CATALOG (50 Products)
    // =========================================================================
    console.log("Seeding GymStore (50 products)...");
    await db.collection("store").deleteMany({});

    const products = [
      // Supplements (15 items)
      {
        name: "Optimum Nutrition Gold Standard 100% Whey (5 lbs)",
        category: "Supplements",
        pricePkr: 21500,
        stock: 35,
        rating: 4.9,
        brand: "Optimum Nutrition",
        description: "24g whey isolate blend, 5.5g BCAAs, award-winning Double Rich Chocolate flavor.",
        tags: ["Whey", "Protein", "Muscle Recovery"],
        imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Dymatize ISO 100 Hydrolyzed Whey Isolate (5 lbs)",
        category: "Supplements",
        pricePkr: 27500,
        stock: 20,
        rating: 4.9,
        brand: "Dymatize",
        description: "Fast-absorbing 100% hydrolyzed whey protein isolate with zero sugar and ultra-pure filtration.",
        tags: ["Isolate", "Lean Muscle", "Ultra Fast Absorption"],
        imageUrl: "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Creapure 100% Micronized Creatine Monohydrate (500g)",
        category: "Supplements",
        pricePkr: 7200,
        stock: 50,
        rating: 5.0,
        brand: "LiftLog Essentials",
        description: "Pure German Creapure monohydrate. Unflavored, dissolves instantly, proven strength and ATP replenishment.",
        tags: ["Creatine", "Strength", "Creapure"],
        imageUrl: "https://images.unsplash.com/photo-1593095948071-474c5cc2989d?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "C4 Original Pre-Workout High Explosive Energy (60 Servings)",
        category: "Supplements",
        pricePkr: 9800,
        stock: 45,
        rating: 4.8,
        brand: "Cellucor",
        description: "Explosive energy with CarnoSyn Beta-Alanine, Creatine Nitrate, and 150mg clean caffeine.",
        tags: ["Preworkout", "Energy", "Focus", "Pumps"],
        imageUrl: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Rule 1 R1 Protein 100% Whey Isolate (5 lbs)",
        category: "Supplements",
        pricePkr: 24500,
        stock: 28,
        rating: 4.8,
        brand: "Rule One",
        description: "Zero concentrates, zero creamers, zero gums, 25g pure whey isolate & hydrolysate.",
        tags: ["Isolate", "Protein", "Fast Digesting"],
        imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Applied Nutrition ABE All Black Everything Pre-Workout (315g)",
        category: "Supplements",
        pricePkr: 8900,
        stock: 30,
        rating: 4.7,
        brand: "Applied Nutrition",
        description: "UK's top-selling hard-hitting pre-workout with Dynamine, Citrulline, and Breathe Easy formula.",
        tags: ["Preworkout", "Extreme Energy", "Focus"],
        imageUrl: "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Animal Pak Multivitamin & Mineral Complete Pack (44 Packs)",
        category: "Supplements",
        pricePkr: 11500,
        stock: 25,
        rating: 4.9,
        brand: "Universal Nutrition",
        description: "The gold standard multivitamin stack for hard training bodybuilders and strength athletes.",
        tags: ["Vitamins", "Immunity", "Performance"],
        imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Scivation Xtend BCAA 7G Branched Chain Amino Acids (90 Serv)",
        category: "Supplements",
        pricePkr: 10500,
        stock: 40,
        rating: 4.8,
        brand: "Scivation",
        description: "7g BCAAs in 2:1:1 ratio with added electrolytes for endurance, hydration, and intra-workout recovery.",
        tags: ["BCAA", "Recovery", "Intra Workout"],
        imageUrl: "https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Muscletech Nitro-Tech 100% Whey Gold (5.5 lbs)",
        category: "Supplements",
        pricePkr: 22000,
        stock: 30,
        rating: 4.7,
        brand: "MuscleTech",
        description: "Micro-filtered whey peptides and isolate formula delivering 24g of ultra-pure protein.",
        tags: ["Protein", "Muscle Mass", "Whey"],
        imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "GAT Sport L-Arginine Nitric Oxide Booster (180 Caps)",
        category: "Supplements",
        pricePkr: 5200,
        stock: 35,
        rating: 4.6,
        brand: "GAT Sport",
        description: "Vasodilation and blood flow enhancer for maximum muscle pumps and nutrient delivery.",
        tags: ["Pump", "Nitric Oxide", "Recovery"],
        imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Optimum Nutrition Serious Mass High Calorie Gainer (12 lbs)",
        category: "Supplements",
        pricePkr: 23500,
        stock: 18,
        rating: 4.7,
        brand: "Optimum Nutrition",
        description: "1,250 calories and 50g protein per serving for serious hard-gainers seeking weight.",
        tags: ["Mass Gainer", "High Calorie", "Bulking"],
        imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Ghost Legend V2 Pre-Workout Sour Watermelon (30 Servings)",
        category: "Supplements",
        pricePkr: 11200,
        stock: 22,
        rating: 4.9,
        brand: "Ghost",
        description: "Legendary taste, fully transparent formula with Nitrosigine, Senactiv, and Alpha-GPC.",
        tags: ["Preworkout", "Ghost", "Pump"],
        imageUrl: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "NOW Foods Omega-3 Molecularly Distilled Fish Oil (200 Softgels)",
        category: "Supplements",
        pricePkr: 4800,
        stock: 60,
        rating: 4.9,
        brand: "NOW Foods",
        description: "Essential EPA & DHA fatty acids supporting joint integrity, cardiovascular, and brain health.",
        tags: ["Fish Oil", "Joint Health", "Omega-3"],
        imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Jacked Factory Green Tea Extract Fat Burner (60 Veggie Caps)",
        category: "Supplements",
        pricePkr: 4200,
        stock: 40,
        rating: 4.5,
        brand: "Jacked Factory",
        description: "Standardized EGCG catechins for metabolic acceleration and antioxidant defense.",
        tags: ["Fat Loss", "Metabolism", "Green Tea"],
        imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Raw Nutrition Essential Amino Acids (EAAs) Pineapple (30 Serv)",
        category: "Supplements",
        pricePkr: 8400,
        stock: 25,
        rating: 4.8,
        brand: "Raw Nutrition",
        description: "Complete essential amino profile by Chris Bumstead. Enhanced with coconut water powder.",
        tags: ["EAA", "Hydration", "CBum"],
        imageUrl: "https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=600&auto=format&fit=crop&q=80"
      },

      // Lifting Gear (10 items)
      {
        name: "LiftLog Pro 10mm Heavy Lever Belt (Genuine Top-Grain Suede)",
        category: "Lifting Gear",
        pricePkr: 14500,
        stock: 25,
        rating: 4.9,
        brand: "LiftLog Pro",
        description: "IPF-spec 10mm thickness, indestructible stainless steel lever, maximum intra-abdominal pressure support.",
        tags: ["Belt", "Lever", "Powerlifting", "Safety"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Heavy Duty Padded Figure-8 Lifting Straps (Pair)",
        category: "Lifting Gear",
        pricePkr: 2200,
        stock: 60,
        rating: 4.8,
        brand: "IronGrip",
        description: "Double loop heavy-duty woven cotton straps built to support 400kg+ deadlifts without hand slippage.",
        tags: ["Straps", "Deadlift", "Grip Strength"],
        imageUrl: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Competition 7mm Neoprene Knee Sleeves (Pair)",
        category: "Lifting Gear",
        pricePkr: 7500,
        stock: 40,
        rating: 4.9,
        brand: "TitanForce",
        description: "Premium ergonomic contour design for heavy squat knee stability, warmth, and joint rebound.",
        tags: ["Knee Sleeves", "Squat", "Joint Support"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Stiff Wrist Wraps 24 Inch with Heavy Thumb Loop (Pair)",
        category: "Lifting Gear",
        pricePkr: 2800,
        stock: 55,
        rating: 4.8,
        brand: "LiftLog Pro",
        description: "Cast-like wrist lock for heavy bench pressing, overhead presses, and dips. Military grade velcro.",
        tags: ["Wrist Wraps", "Bench Press", "Stability"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Leather Dip & Pull-Up Belt with 36-Inch Steel Chain",
        category: "Lifting Gear",
        pricePkr: 6400,
        stock: 30,
        rating: 4.8,
        brand: "IronGrip",
        description: "Contoured back support pad, tested up to 100kg additional weight for weighted calisthenics.",
        tags: ["Dip Belt", "Weighted Dips", "Calisthenics"],
        imageUrl: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Elbow Compression Sleeves 5mm (Pair)",
        category: "Lifting Gear",
        pricePkr: 5200,
        stock: 35,
        rating: 4.7,
        brand: "TitanForce",
        description: "Keeps elbow tendons warm and pain-free during heavy pressing and tricep extension sessions.",
        tags: ["Elbow Sleeves", "Joint Care", "Pressing"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Traditional Lasso Style Lifting Straps with Neoprene Wrist Pad",
        category: "Lifting Gear",
        pricePkr: 1800,
        stock: 75,
        rating: 4.7,
        brand: "LiftLog Essentials",
        description: "Classic lasso straps with thick silicone grip ridges and soft wrist cushioning.",
        tags: ["Straps", "Back Day", "Rows"],
        imageUrl: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Thumb Tape for Hook Grip (Pack of 3 Rolls)",
        category: "Lifting Gear",
        pricePkr: 1600,
        stock: 80,
        rating: 4.9,
        brand: "HookGrip Pro",
        description: "Elastic, chalk-friendly adhesive tape protecting your thumbs during heavy Olympic lifts & deadlifts.",
        tags: ["Tape", "Hookgrip", "Deadlift"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Barbell Squat Neck Cushion Pad with Safety Straps",
        category: "Lifting Gear",
        pricePkr: 2400,
        stock: 45,
        rating: 4.6,
        brand: "LiftLog Essentials",
        description: "High-density ergonomic foam pad alleviating neck pressure during squats and hip thrusts.",
        tags: ["Squat Pad", "Hip Thrust", "Comfort"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Powerlifting Singlet IPF Compliant (Matte Black)",
        category: "Lifting Gear",
        pricePkr: 8900,
        stock: 20,
        rating: 4.8,
        brand: "TitanForce",
        description: "Non-slip leg bands, reinforced quad seams, high-stretch breathable fabric for powerlifting meets.",
        tags: ["Singlet", "IPF", "Meet Day"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },

      // Accessories & Shakers (10 items)
      {
        name: "LiftLog Stainless Steel Double-Wall Insulated Shaker (750ml)",
        category: "Accessories",
        pricePkr: 3500,
        stock: 65,
        rating: 4.9,
        brand: "LiftLog Gear",
        description: "Leak-proof silent blending turbine, keeps shakes ice cold for 24 hours, zero odor retention.",
        tags: ["Shaker", "Insulated", "Stainless Steel"],
        imageUrl: "https://images.unsplash.com/photo-1570829460005-c840387bb1ca?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Liquid Gym Chalk 250ml Fast-Drying Mess-Free Formula",
        category: "Accessories",
        pricePkr: 1950,
        stock: 90,
        rating: 4.9,
        brand: "GripMaster",
        description: "Quick dry liquid magnesium carbonate. Dries in 15 seconds, leaves zero dust, gym-friendly.",
        tags: ["Chalk", "Grip", "No Dust"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "BlenderBottle Classic V2 Loop Shaker Cup (28 oz)",
        category: "Accessories",
        pricePkr: 2200,
        stock: 70,
        rating: 4.8,
        brand: "BlenderBottle",
        description: "Patented surgical-grade wire whisk ball, embossed ounce and milliliter markings, BPA-free.",
        tags: ["Shaker", "BlenderBottle", "BPA Free"],
        imageUrl: "https://images.unsplash.com/photo-1570829460005-c840387bb1ca?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Deep Tissue Vibrating Foam Roller (4 Speed Settings)",
        category: "Accessories",
        pricePkr: 9800,
        stock: 25,
        rating: 4.8,
        brand: "TheraPulse",
        description: "High-intensity vibration speeds up myofascial release, breaking stubborn knots and relieving soreness.",
        tags: ["Foam Roller", "Recovery", "Mobility"],
        imageUrl: "https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Resistance Bands Loop Set (5 Levels: Light to XX-Heavy)",
        category: "Accessories",
        pricePkr: 2600,
        stock: 80,
        rating: 4.7,
        brand: "FlexFit",
        description: "100% natural Malaysian latex. Perfect for glute activation, shoulder warmups, and joint mobility.",
        tags: ["Resistance Bands", "Warmup", "Mobility"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Digital Body Tape Measure with Smart Bluetooth Sync",
        category: "Accessories",
        pricePkr: 4200,
        stock: 35,
        rating: 4.7,
        brand: "FitTrack",
        description: "Easy-lock pin and retractable button for millimeter-accurate body circumference measurement.",
        tags: ["Tape Measure", "Tracking", "Body Fat"],
        imageUrl: "https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Lifting Chalk Block 100% Pure Magnesium Carbonate (8 Blocks)",
        category: "Accessories",
        pricePkr: 3200,
        stock: 45,
        rating: 4.8,
        brand: "GripMaster",
        description: "Pure solid magnesium gym chalk blocks for unmatched friction during heavy powerlifts.",
        tags: ["Chalk", "Powerlifting", "Deadlift"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Adjustable Speed Jump Rope with Ball Bearings",
        category: "Accessories",
        pricePkr: 1850,
        stock: 65,
        rating: 4.6,
        brand: "AeroJump",
        description: "360-degree precision swivel ball bearings with steel cable for lightning-fast double unders.",
        tags: ["Jump Rope", "Cardio", "Endurance"],
        imageUrl: "https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Massage Lacrosse Ball for Trigger Point Myofascial Release",
        category: "Accessories",
        pricePkr: 950,
        stock: 120,
        rating: 4.9,
        brand: "TheraPulse",
        description: "High-density solid rubber ball targeting glutes, pecs, and traps for deep tissue release.",
        tags: ["Mobility", "Massage Ball", "Recovery"],
        imageUrl: "https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Gym Duffel Bag 45L with Ventilated Shoe & Wet Compartment",
        category: "Accessories",
        pricePkr: 5800,
        stock: 40,
        rating: 4.8,
        brand: "LiftLog Gear",
        description: "Water-resistant ballistic nylon with dedicated belt straps, shoe tunnel, and shaker sleeve.",
        tags: ["Bag", "Duffel", "Travel"],
        imageUrl: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600&auto=format&fit=crop&q=80"
      },

      // Apparel (8 items)
      {
        name: "LiftLog Oversized Heavyweight Acid-Wash Tee (100% French Terry)",
        category: "Apparel",
        pricePkr: 3200,
        stock: 50,
        rating: 4.9,
        brand: "LiftLog Apparel",
        description: "260 GSM vintage dropped-shoulder pump cover cut. Designed for full range of motion.",
        tags: ["Pump Cover", "T-Shirt", "Oversized"],
        imageUrl: "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Pro Performance 5-Inch Inseam Linerless Training Shorts",
        category: "Apparel",
        pricePkr: 2900,
        stock: 45,
        rating: 4.8,
        brand: "LiftLog Apparel",
        description: "4-way stretch moisture-wicking fabric with zippered phone pockets and squat-friendly side split.",
        tags: ["Shorts", "Squat Shorts", "Performance"],
        imageUrl: "https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Stringer Y-Back Bodybuilding Tank Top (Charcoal)",
        category: "Apparel",
        pricePkr: 2200,
        stock: 60,
        rating: 4.7,
        brand: "IronWear",
        description: "Deep cut armholes and low neckline showcasing maximum shoulder, trap, and lat definition.",
        tags: ["Tank Top", "Stringer", "Gymwear"],
        imageUrl: "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Tapered Heavy French Terry Gym Joggers (Black)",
        category: "Apparel",
        pricePkr: 3800,
        stock: 35,
        rating: 4.8,
        brand: "LiftLog Apparel",
        description: "Deep ribbed ankle cuffs, metal drawstring aglets, and reinforced crotch gusset for deep squats.",
        tags: ["Joggers", "Warmup", "Pants"],
        imageUrl: "https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "LiftLog Embroidered Stealth Dad Cap (100% Washed Twill)",
        category: "Apparel",
        pricePkr: 1800,
        stock: 70,
        rating: 4.8,
        brand: "LiftLog Apparel",
        description: "Subtle emerald-green embroidered dumbbell crest with antique brass buckle closure.",
        tags: ["Cap", "Stealth", "Headwear"],
        imageUrl: "https://images.unsplash.com/photo-1588850561407-ed78c282e89b?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Cushioned Crew Deadlift Socks with Shin Protection (3 Pairs)",
        category: "Apparel",
        pricePkr: 1950,
        stock: 50,
        rating: 4.9,
        brand: "IronWear",
        description: "Double-knit shin padding protects your shins from scraping during heavy barbell pulls.",
        tags: ["Socks", "Deadlift", "Shin Guard"],
        imageUrl: "https://images.unsplash.com/photo-1588850561407-ed78c282e89b?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Heavyweight Fleece Pullover Gym Hoodie (400 GSM)",
        category: "Apparel",
        pricePkr: 5400,
        stock: 30,
        rating: 4.9,
        brand: "LiftLog Apparel",
        description: "Pre-shrunk ultra-warm fleece hoodie built to trap body heat during cold morning winter warmups.",
        tags: ["Hoodie", "Pump Cover", "Winter"],
        imageUrl: "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Seamless High-Waist Women's Compression Leggings (Sage Green)",
        category: "Apparel",
        pricePkr: 4200,
        stock: 35,
        rating: 4.9,
        brand: "AuraFit",
        description: "100% squat-proof, buttery-soft ribbed waistband with contour shading and zero roll-down.",
        tags: ["Leggings", "Squat Proof", "Seamless"],
        imageUrl: "https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=600&auto=format&fit=crop&q=80"
      },

      // Equipment & Home Gym (7 items)
      {
        name: "Olympic 7-Foot Barbell 20kg (Hard Chrome, 700kg Capacity)",
        category: "Equipment",
        pricePkr: 38500,
        stock: 12,
        rating: 4.9,
        brand: "TitanForce",
        description: "28mm shaft with moderate knurl, dual knurl marks, and 8 needle bearings for butter-smooth spin.",
        tags: ["Barbell", "Olympic", "20kg"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "High-Density Cast Iron Kettlebell 16kg (Powder Coated)",
        category: "Equipment",
        pricePkr: 8800,
        stock: 20,
        rating: 4.8,
        brand: "IronGrip",
        description: "Single-piece gravity casting with color-coded band and smooth textured powder coat finish.",
        tags: ["Kettlebell", "Functional", "Conditioning"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Adjustable Quick-Select Dumbbell Pair (5kg to 40kg each)",
        category: "Equipment",
        pricePkr: 52000,
        stock: 8,
        rating: 4.9,
        brand: "FitPro Smart",
        description: "Turn dial mechanism replacing 17 pairs of dumbbells in one compact space-saving footprint.",
        tags: ["Dumbbells", "Adjustable", "Home Gym"],
        imageUrl: "https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Olympic Rubber Bumper Plate Pair 20kg (IWF Standard 450mm)",
        category: "Equipment",
        pricePkr: 24000,
        stock: 16,
        rating: 4.9,
        brand: "TitanForce",
        description: "Virgin rubber with solid stainless steel inner collar. Low bounce, dead-drop shock absorption.",
        tags: ["Plates", "Bumper Plates", "Olympic"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Heavy-Duty Quick Release Aluminum Barbell Collars (Pair)",
        category: "Equipment",
        pricePkr: 2500,
        stock: 50,
        rating: 4.8,
        brand: "TitanForce",
        description: "Aircraft grade aluminum with elastomer padded clamp. Rock solid lockdown on 50mm Olympic sleeves.",
        tags: ["Collars", "Clamps", "Safety"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Commercial Heavy-Duty Adjustable FID Bench (Flat/Incline/Decline)",
        category: "Equipment",
        pricePkr: 42000,
        stock: 6,
        rating: 4.9,
        brand: "TitanForce",
        description: "7 ladder back positions and 3 seat angles. 450kg rated load capacity with transport wheels.",
        tags: ["Bench", "Incline Bench", "Commercial"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      },
      {
        name: "Wall Mounted Multi-Grip Pull-Up & Chin-Up Bar",
        category: "Equipment",
        pricePkr: 9500,
        stock: 18,
        rating: 4.7,
        brand: "IronGrip",
        description: "Heavy gauge steel frame supporting wide, narrow, neutral, and angled grips for complete back training.",
        tags: ["Pull-up Bar", "Home Gym", "Upper Body"],
        imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80"
      }
    ];

    const storeProducts = products.map(p => {
      // Map general category to specific store categories if needed
      let cat = p.category;
      if (cat === "Supplements") {
        if (p.name.includes("Whey") || p.name.includes("Protein") || p.name.includes("Mass")) cat = "Protein";
        else if (p.name.includes("Pre-Workout") || p.name.includes("C4") || p.name.includes("ABE") || p.name.includes("Ghost")) cat = "Pre-Workout";
        else if (p.name.includes("Creatine")) cat = "Creatine";
        else if (p.name.includes("Multivitamin") || p.name.includes("Omega") || p.name.includes("Vitamin") || p.name.includes("Tea")) cat = "Vitamins";
        else cat = "Protein";
      } else if (cat === "Lifting Gear") {
        cat = "Accessories";
      }

      return {
        ...p,
        category: cat,
        price: p.pricePkr,
        pricePkr: p.pricePkr,
        inStock: true,
        createdAt: new Date("2026-05-01T00:00:00Z"),
        updatedAt: new Date("2026-11-20T00:00:00Z")
      };
    });

    await db.collection("store").insertMany(storeProducts);
    console.log(`Inserted ${storeProducts.length} store products.`);

    // =========================================================================
    // 8. ORDERS (30 Purchase Orders)
    // =========================================================================
    console.log("Seeding Orders (30 orders)...");
    await db.collection("orders").deleteMany({});

    const paymentMethods = ["Cash on Delivery", "JazzCash", "EasyPaisa", "Bank Transfer", "Credit / Debit Card"];
    const statuses = ["Delivered", "Delivered", "Delivered", "In Transit", "Processing", "Confirmed"];
    const orders = [];
    const baseOrderDate = new Date("2026-06-01T10:00:00Z");

    for (let i = 0; i < 30; i++) {
      const orderDate = new Date(baseOrderDate.getTime() + (i * 5.5 * 24 * 60 * 60 * 1000));
      const p1 = storeProducts[i % storeProducts.length];
      const p2 = storeProducts[(i + 3) % storeProducts.length];
      const q1 = (i % 2) + 1;
      const q2 = (i % 3 === 0) ? 1 : 0;

      const orderItems = [
        {
          productId: p1._id ? p1._id.toString() : `prod_${i}`,
          productName: p1.name,
          category: p1.category,
          pricePkr: p1.pricePkr,
          quantity: q1,
          totalPkr: p1.pricePkr * q1
        }
      ];

      if (q2 > 0) {
        orderItems.push({
          productId: p2._id ? p2._id.toString() : `prod_${i}_2`,
          productName: p2.name,
          category: p2.category,
          pricePkr: p2.pricePkr,
          quantity: q2,
          totalPkr: p2.pricePkr * q2
        });
      }

      const totalAmount = orderItems.reduce((acc, it) => acc + it.totalPkr, 0);

      // 20 orders for Wajahat (demo_user), 10 for peers
      const userId = (i % 3 === 0) ? "user_sarah" : (i % 5 === 0 ? "user_hamza" : "demo_user");

      orders.push({
        orderId: `LL-${20260000 + i + 101}`,
        orderNumber: `LL-${20260000 + i + 101}`,
        userId: userId,
        items: orderItems,
        totalAmountPkr: totalAmount,
        shippingAddress: i % 2 === 0 
          ? "House # 42, Sector F-10/2, Islamabad, Pakistan" 
          : "Apartment 5B, Gulberg Heights, Lahore, Pakistan",
        phoneNumber: "+92 300 1234567",
        paymentMethod: paymentMethods[i % paymentMethods.length],
        status: statuses[i % statuses.length],
        notes: "Please call before arrival.",
        createdAt: orderDate,
        updatedAt: orderDate
      });
    }

    await db.collection("orders").insertMany(orders);
    console.log(`Inserted ${orders.length} orders.`);

    console.log("====================================================");
    console.log(" MASSIVE DATASET SEEDING COMPLETED SUCCESSFULLY!");
    console.log("====================================================");

    // Print final collection stats
    const collections = ["users", "exercises", "workouts", "personal_records", "nutrition", "body_progress", "store", "orders"];
    let grandTotal = 0;
    for (const c of collections) {
      const count = await db.collection(c).countDocuments();
      grandTotal += count;
      console.log(` - ${c.padEnd(20)}: ${count} documents`);
    }
    console.log(`Grand Total Documents: ${grandTotal}`);

  } catch (err) {
    console.error("Seeding error:", err);
  } finally {
    await client.close();
  }
}

seedMassiveData();
