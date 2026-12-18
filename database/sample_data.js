/**
 * LiftLog - Comprehensive Sample Data Population Script
 * Database: liftlog_db
 * 
 * Populates a massive, realistic semester project dataset:
 * - 5 Athlete Users (Wajahat as primary demo athlete + 4 training peers)
 * - 42 Detailed exercises across 8 muscle groups
 * - 30 Realistic workout sessions spanning 4 months with embedded exercises and sets
 * - 12 Personal record documents with full historical milestones
 * - 1 Complete nutrition profile with 20+ budget-friendly food items
 * - 20 Time-series body progress weigh-ins with multi-point circumference measurements
 * - 36 GymStore products with image URLs, tags, and prices
 * - 10 Purchase orders across various statuses (Delivered, In Transit, Confirmed)
 * 
 * Usage:
 *   mongosh liftlog_db sample_data.js
 */

const targetDb = db.getSiblingDB("liftlog_db");

print(`====================================================`);
print(` Seeding Massive Dataset for liftlog_db`);
print(`====================================================`);

// ==========================================
// 1. ATHLETE USERS (5 Accounts)
// ==========================================
targetDb.users.deleteMany({});
const usersList = [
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
    joinedDate: new Date("2026-08-01T00:00:00Z"),
    createdAt: new Date("2026-08-01T00:00:00Z")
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
    joinedDate: new Date("2026-08-15T00:00:00Z"),
    createdAt: new Date("2026-08-15T00:00:00Z")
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
    joinedDate: new Date("2026-09-01T00:00:00Z"),
    createdAt: new Date("2026-09-01T00:00:00Z")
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
    joinedDate: new Date("2026-09-20T00:00:00Z"),
    createdAt: new Date("2026-09-20T00:00:00Z")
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
    joinedDate: new Date("2026-10-05T00:00:00Z"),
    createdAt: new Date("2026-10-05T00:00:00Z")
  }
];

targetDb.users.insertMany(usersList);
print(`Inserted ${usersList.length} user accounts (Primary athlete: Wajahat).`);

// ==========================================
// 2. EXERCISE LIBRARY (42 Exercises)
// ==========================================
targetDb.exercises.deleteMany({});
const exerciseList = [
  // Chest (6)
  { name: "Barbell Bench Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Barbell", description: "Primary compound chest movement targeting pectoralis major and triceps." },
  { name: "Incline Dumbbell Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Dumbbell", description: "Targets upper clavicular head of the chest and front delts." },
  { name: "Cable Chest Fly", muscleGroup: "Chest", exerciseType: "Isolation", equipment: "Cable", description: "Continuous tension on inner and middle pectoralis fibers." },
  { name: "Chest Dips", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Bodyweight", description: "Bodyweight compound movement for lower chest and triceps." },
  { name: "Decline Barbell Press", muscleGroup: "Chest", exerciseType: "Compound", equipment: "Barbell", description: "Targets the lower sternal head of the pectorals." },
  { name: "Dumbbell Pullover", muscleGroup: "Chest", exerciseType: "Isolation", equipment: "Dumbbell", description: "Expands the ribcage and stretches pectoralis and serratus." },

  // Back (7)
  { name: "Deadlift", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell", description: "King of posterior chain exercises targeting spinal erectors, lats, and glutes." },
  { name: "Barbell Bent-Over Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell", description: "Builds back thickness, targeting lats, rhomboids, and lower traps." },
  { name: "Lat Pulldown", muscleGroup: "Back", exerciseType: "Compound", equipment: "Cable", description: "Vertical pulling movement building upper lat width." },
  { name: "Seated Cable Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Cable", description: "Horizontal cable pulling for middle back and rhomboids." },
  { name: "Pull-Ups", muscleGroup: "Back", exerciseType: "Compound", equipment: "Bodyweight", description: "Calisthenic vertical pulling exercise for back width." },
  { name: "T-Bar Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Barbell", description: "Heavy back builder focusing on mid and upper back density." },
  { name: "Single-Arm Dumbbell Row", muscleGroup: "Back", exerciseType: "Compound", equipment: "Dumbbell", description: "Unilateral row allowing deeper stretch and full contraction." },

  // Shoulders (6)
  { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", exerciseType: "Compound", equipment: "Barbell", description: "Overhead pressing movement hitting anterior and lateral deltoid heads." },
  { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Dumbbell", description: "Direct isolation for side delts creating shoulder width." },
  { name: "Face Pull", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Cable", description: "Targets rear deltoids, rotator cuff, and upper back posture." },
  { name: "Dumbbell Arnold Press", muscleGroup: "Shoulders", exerciseType: "Compound", equipment: "Dumbbell", description: "Rotational press activating all three deltoid heads." },
  { name: "Cable Lateral Raise", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Cable", description: "Constant tension across the full range of motion for side delts." },
  { name: "Reverse Pec Deck Fly", muscleGroup: "Shoulders", exerciseType: "Isolation", equipment: "Machine", description: "Isolates the posterior deltoid head." },

  // Biceps (5)
  { name: "Barbell Bicep Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Barbell", description: "Standard bicep builder targeting short and long heads." },
  { name: "Incline Dumbbell Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Dumbbell", description: "Emphasizes the stretched position of the long head." },
  { name: "Hammer Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Dumbbell", description: "Focuses on the brachialis and brachioradialis for arm thickness." },
  { name: "Preacher Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Barbell", description: "Prevents body English and strictly isolates the lower biceps." },
  { name: "Cable Concentration Curl", muscleGroup: "Biceps", exerciseType: "Isolation", equipment: "Cable", description: "Peak contraction exercise for bicep height." },

  // Triceps (5)
  { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Cable", description: "Isolates lateral and medial tricep heads." },
  { name: "Skull Crushers (Lying Tricep Extension)", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Barbell", description: "Mass builder focusing on the long head of the triceps." },
  { name: "Overhead Dumbbell Tricep Extension", muscleGroup: "Triceps", exerciseType: "Isolation", equipment: "Dumbbell", description: "Stretches and builds long head mass." },
  { name: "Close-Grip Bench Press", muscleGroup: "Triceps", exerciseType: "Compound", equipment: "Barbell", description: "Heavy pressing movement loading the triceps." },
  { name: "Tricep Dips on Bench", muscleGroup: "Triceps", exerciseType: "Compound", equipment: "Bodyweight", description: "High-rep burnout exercise for triceps." },

  // Legs (7)
  { name: "Barbell Back Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", description: "Premier lower body movement for quads, glutes, and core strength." },
  { name: "Romanian Deadlift", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Barbell", description: "Hip-hinge movement targeting hamstrings and glutes." },
  { name: "Leg Press", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Machine", description: "Heavy volume quad builder without spinal loading." },
  { name: "Leg Extension", muscleGroup: "Legs", exerciseType: "Isolation", equipment: "Machine", description: "Direct quad isolation for rectus femoris." },
  { name: "Lying Hamstring Leg Curl", muscleGroup: "Legs", exerciseType: "Isolation", equipment: "Machine", description: "Isolates biceps femoris and hamstring flexors." },
  { name: "Bulgarian Split Squat", muscleGroup: "Legs", exerciseType: "Compound", equipment: "Dumbbell", description: "Unilateral leg builder testing balance and quad power." },
  { name: "Standing Calf Raise", muscleGroup: "Legs", exerciseType: "Isolation", equipment: "Machine", description: "Isolates gastrocnemius calf muscle." },

  // Abs & Core (6)
  { name: "Hanging Leg Raise", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Bodyweight", description: "Targets lower rectus abdominis and hip flexors." },
  { name: "Cable Woodchoppers", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Cable", description: "Rotational movement for internal and external obliques." },
  { name: "Ab Wheel Rollout", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Bodyweight", description: "Anti-extension core powerhouse." },
  { name: "Cable Crunch", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Cable", description: "Loaded spinal flexion targeting upper abs." },
  { name: "Plank", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Bodyweight", description: "Isometric core stability builder." },
  { name: "Russian Twist", muscleGroup: "Abs", exerciseType: "Isolation", equipment: "Bodyweight", description: "Rotational oblique conditioning." }
];

targetDb.exercises.insertMany(exerciseList);
print(`Inserted ${exerciseList.length} exercises across 8 muscle groups.`);

// Helper function to calculate total volume for a workout
function computeVolume(exercises) {
  let vol = 0;
  exercises.forEach(ex => {
    ex.sets.forEach(s => {
      vol += (s.weight * s.reps);
    });
  });
  return vol;
}

// ==========================================
// 3. WORKOUT SESSIONS (30 Detailed Sessions)
// ==========================================
targetDb.workouts.deleteMany({});

const rawWorkouts = [
  // AUGUST 2026 (6 Sessions)
  { name: "Push Day Foundation", date: "2026-08-05T09:30:00Z", duration: 55, notes: "First session of training cycle. Focus on form.",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:70, reps:10}, {setNumber:2, weight:75, reps:8}, {setNumber:3, weight:80, reps:6}] },
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:45, reps:8}, {setNumber:2, weight:50, reps:6}] },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{setNumber:1, weight:20, reps:12}, {setNumber:2, weight:25, reps:10}] }
    ]},
  { name: "Pull Day Strength", date: "2026-08-08T17:00:00Z", duration: 60, notes: "Deadlifts felt smooth and explosive.",
    exercises: [
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:120, reps:8}, {setNumber:2, weight:130, reps:6}, {setNumber:3, weight:140, reps:5}] },
      { name: "Lat Pulldown", muscleGroup: "Back", sets: [{setNumber:1, weight:55, reps:10}, {setNumber:2, weight:60, reps:8}] },
      { name: "Barbell Bicep Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:25, reps:10}, {setNumber:2, weight:30, reps:8}] }
    ]},
  { name: "Leg Day Wheels", date: "2026-08-12T10:00:00Z", duration: 65, notes: "Deep back squats, knees feeling great.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:100, reps:10}, {setNumber:2, weight:110, reps:8}, {setNumber:3, weight:115, reps:6}] },
      { name: "Romanian Deadlift", muscleGroup: "Legs", sets: [{setNumber:1, weight:80, reps:10}, {setNumber:2, weight:85, reps:8}] },
      { name: "Standing Calf Raise", muscleGroup: "Legs", sets: [{setNumber:1, weight:60, reps:15}, {setNumber:2, weight:70, reps:12}] }
    ]},
  { name: "Upper Body Hypertrophy", date: "2026-08-16T11:00:00Z", duration: 60, notes: "Great chest and lat pump.",
    exercises: [
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:26, reps:10}, {setNumber:2, weight:28, reps:8}] },
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{setNumber:1, weight:65, reps:10}, {setNumber:2, weight:70, reps:8}] },
      { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:10, reps:15}, {setNumber:2, weight:12, reps:12}] },
      { name: "Hammer Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:14, reps:12}, {setNumber:2, weight:16, reps:10}] }
    ]},
  { name: "Lower Body & Core", date: "2026-08-20T16:30:00Z", duration: 55, notes: "Leg press heavy volume.",
    exercises: [
      { name: "Leg Press", muscleGroup: "Legs", sets: [{setNumber:1, weight:160, reps:12}, {setNumber:2, weight:180, reps:10}, {setNumber:3, weight:200, reps:8}] },
      { name: "Hanging Leg Raise", muscleGroup: "Abs", sets: [{setNumber:1, weight:0, reps:15}, {setNumber:2, weight:0, reps:15}] },
      { name: "Ab Wheel Rollout", muscleGroup: "Abs", sets: [{setNumber:1, weight:0, reps:12}, {setNumber:2, weight:0, reps:12}] }
    ]},
  { name: "Push Day Hypertrophy", date: "2026-08-26T18:00:00Z", duration: 60, notes: "Chest dips burnout at the end.",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:75, reps:8}, {setNumber:2, weight:80, reps:8}, {setNumber:3, weight:85, reps:5}] },
      { name: "Chest Dips", muscleGroup: "Chest", sets: [{setNumber:1, weight:0, reps:12}, {setNumber:2, weight:0, reps:10}] },
      { name: "Skull Crushers (Lying Tricep Extension)", muscleGroup: "Triceps", sets: [{setNumber:1, weight:28, reps:10}, {setNumber:2, weight:32, reps:8}] }
    ]},

  // SEPTEMBER 2026 (7 Sessions)
  { name: "Pull Day Lat Focus", date: "2026-09-02T10:00:00Z", duration: 60, notes: "Weighted pull-ups and heavy barbell rows.",
    exercises: [
      { name: "Pull-Ups", muscleGroup: "Back", sets: [{setNumber:1, weight:0, reps:10}, {setNumber:2, weight:10, reps:6}] },
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{setNumber:1, weight:70, reps:10}, {setNumber:2, weight:75, reps:8}] },
      { name: "Incline Dumbbell Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:14, reps:10}, {setNumber:2, weight:16, reps:8}] }
    ]},
  { name: "Leg Day Squat Focus", date: "2026-09-06T11:00:00Z", duration: 70, notes: "Squatted 120kg for clean sets.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:105, reps:10}, {setNumber:2, weight:115, reps:8}, {setNumber:3, weight:120, reps:6}] },
      { name: "Bulgarian Split Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:18, reps:10}, {setNumber:2, weight:20, reps:8}] },
      { name: "Lying Hamstring Leg Curl", muscleGroup: "Legs", sets: [{setNumber:1, weight:45, reps:12}, {setNumber:2, weight:50, reps:10}] }
    ]},
  { name: "Push Day Power", date: "2026-09-10T17:30:00Z", duration: 60, notes: "Hit 87.5kg on bench press smoothly.",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:80, reps:8}, {setNumber:2, weight:85, reps:6}, {setNumber:3, weight:87.5, reps:5}] },
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:47.5, reps:8}, {setNumber:2, weight:52.5, reps:6}] },
      { name: "Close-Grip Bench Press", muscleGroup: "Triceps", sets: [{setNumber:1, weight:55, reps:10}, {setNumber:2, weight:60, reps:8}] }
    ]},
  { name: "Deadlift & Back Blast", date: "2026-09-15T18:00:00Z", duration: 65, notes: "Deadlift 145kg for 4 reps.",
    exercises: [
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:125, reps:8}, {setNumber:2, weight:135, reps:6}, {setNumber:3, weight:145, reps:4}] },
      { name: "Seated Cable Row", muscleGroup: "Back", sets: [{setNumber:1, weight:60, reps:10}, {setNumber:2, weight:65, reps:8}] },
      { name: "Face Pull", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:20, reps:15}, {setNumber:2, weight:22.5, reps:12}] }
    ]},
  { name: "Leg Hypertrophy", date: "2026-09-19T09:00:00Z", duration: 60, notes: "Leg extension burnouts.",
    exercises: [
      { name: "Leg Press", muscleGroup: "Legs", sets: [{setNumber:1, weight:180, reps:12}, {setNumber:2, weight:200, reps:10}] },
      { name: "Romanian Deadlift", muscleGroup: "Legs", sets: [{setNumber:1, weight:85, reps:10}, {setNumber:2, weight:90, reps:8}] },
      { name: "Standing Calf Raise", muscleGroup: "Legs", sets: [{setNumber:1, weight:70, reps:15}, {setNumber:2, weight:75, reps:12}] }
    ]},
  { name: "Upper Body Density", date: "2026-09-24T16:00:00Z", duration: 65, notes: "Arnold press feels great on front delts.",
    exercises: [
      { name: "Dumbbell Arnold Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:20, reps:10}, {setNumber:2, weight:22, reps:8}] },
      { name: "T-Bar Row", muscleGroup: "Back", sets: [{setNumber:1, weight:50, reps:10}, {setNumber:2, weight:60, reps:8}] },
      { name: "Cable Chest Fly", muscleGroup: "Chest", sets: [{setNumber:1, weight:15, reps:12}, {setNumber:2, weight:17.5, reps:10}] },
      { name: "Preacher Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:25, reps:10}, {setNumber:2, weight:30, reps:8}] }
    ]},
  { name: "Core & Conditioning", date: "2026-09-29T11:30:00Z", duration: 45, notes: "Cable crunches with steady tempo.",
    exercises: [
      { name: "Cable Crunch", muscleGroup: "Abs", sets: [{setNumber:1, weight:35, reps:15}, {setNumber:2, weight:40, reps:12}] },
      { name: "Cable Woodchoppers", muscleGroup: "Abs", sets: [{setNumber:1, weight:17.5, reps:12}, {setNumber:2, weight:20, reps:12}] },
      { name: "Plank", muscleGroup: "Abs", sets: [{setNumber:1, weight:0, reps:60}, {setNumber:2, weight:0, reps:60}] }
    ]},

  // OCTOBER 2026 (8 Sessions)
  { name: "Push Day A", date: "2026-10-04T09:30:00Z", duration: 60, notes: "Bench felt steady. 90kg touched for 5 reps.",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:80, reps:10}, {setNumber:2, weight:85, reps:8}, {setNumber:3, weight:90, reps:5}] },
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:28, reps:10}, {setNumber:2, weight:30, reps:8}] },
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:50, reps:8}, {setNumber:2, weight:55, reps:6}] },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{setNumber:1, weight:25, reps:12}, {setNumber:2, weight:30, reps:10}] }
    ]},
  { name: "Pull Day A", date: "2026-10-08T17:00:00Z", duration: 65, notes: "Explosive deadlifts and lat pulldowns.",
    exercises: [
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:130, reps:8}, {setNumber:2, weight:140, reps:6}, {setNumber:3, weight:150, reps:4}] },
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{setNumber:1, weight:70, reps:10}, {setNumber:2, weight:75, reps:8}, {setNumber:3, weight:80, reps:6}] },
      { name: "Barbell Bicep Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:30, reps:10}, {setNumber:2, weight:35, reps:8}] }
    ]},
  { name: "Leg Day A", date: "2026-10-12T10:00:00Z", duration: 70, notes: "Squatted 130kg for 6 reps clean.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:110, reps:10}, {setNumber:2, weight:120, reps:8}, {setNumber:3, weight:130, reps:6}] },
      { name: "Romanian Deadlift", muscleGroup: "Legs", sets: [{setNumber:1, weight:90, reps:10}, {setNumber:2, weight:100, reps:8}] },
      { name: "Leg Press", muscleGroup: "Legs", sets: [{setNumber:1, weight:180, reps:12}, {setNumber:2, weight:200, reps:10}] },
      { name: "Hanging Leg Raise", muscleGroup: "Abs", sets: [{setNumber:1, weight:0, reps:15}, {setNumber:2, weight:0, reps:15}] }
    ]},
  { name: "Push Day B", date: "2026-10-16T11:00:00Z", duration: 55, notes: "Shoulder focus with overhead press PR.",
    exercises: [
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:52.5, reps:8}, {setNumber:2, weight:57.5, reps:6}, {setNumber:3, weight:60, reps:5}] },
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:85, reps:8}, {setNumber:2, weight:90, reps:6}, {setNumber:3, weight:92.5, reps:5}] },
      { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:12, reps:15}, {setNumber:2, weight:14, reps:12}] },
      { name: "Skull Crushers (Lying Tricep Extension)", muscleGroup: "Triceps", sets: [{setNumber:1, weight:32.5, reps:10}, {setNumber:2, weight:35, reps:8}] }
    ]},
  { name: "Pull Day B", date: "2026-10-20T18:00:00Z", duration: 60, notes: "Rows and hammer curls pump.",
    exercises: [
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{setNumber:1, weight:75, reps:10}, {setNumber:2, weight:80, reps:8}, {setNumber:3, weight:85, reps:6}] },
      { name: "Seated Cable Row", muscleGroup: "Back", sets: [{setNumber:1, weight:65, reps:10}, {setNumber:2, weight:70, reps:8}] },
      { name: "Face Pull", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:20, reps:15}, {setNumber:2, weight:25, reps:12}] },
      { name: "Hammer Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:16, reps:12}, {setNumber:2, weight:18, reps:10}] }
    ]},
  { name: "Leg Day B", date: "2026-10-24T10:30:00Z", duration: 65, notes: "Targeting quads with 135kg squats.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:120, reps:8}, {setNumber:2, weight:130, reps:6}, {setNumber:3, weight:135, reps:5}] },
      { name: "Leg Extension", muscleGroup: "Legs", sets: [{setNumber:1, weight:55, reps:12}, {setNumber:2, weight:65, reps:10}] },
      { name: "Cable Woodchoppers", muscleGroup: "Abs", sets: [{setNumber:1, weight:20, reps:12}, {setNumber:2, weight:25, reps:10}] }
    ]},
  { name: "Arms & Weak Points", date: "2026-10-28T16:00:00Z", duration: 50, notes: "Arm day pump.",
    exercises: [
      { name: "Barbell Bicep Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:32.5, reps:10}, {setNumber:2, weight:37.5, reps:8}] },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{setNumber:1, weight:27.5, reps:12}, {setNumber:2, weight:32.5, reps:10}] },
      { name: "Cable Concentration Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:12.5, reps:12}, {setNumber:2, weight:15, reps:10}] }
    ]},
  { name: "Chest & Shoulders Hypertrophy", date: "2026-10-31T10:00:00Z", duration: 60, notes: "Incline dumbbell pressing 34kg.",
    exercises: [
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:30, reps:10}, {setNumber:2, weight:34, reps:8}] },
      { name: "Cable Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:8, reps:15}, {setNumber:2, weight:10, reps:12}] },
      { name: "Dips on Bench", muscleGroup: "Triceps", sets: [{setNumber:1, weight:0, reps:15}, {setNumber:2, weight:0, reps:15}] }
    ]},

  // NOVEMBER 2026 (9 Sessions)
  { name: "Push Day A", date: "2026-11-04T09:00:00Z", duration: 65, notes: "Bench felt great. Hit 95kg for 5 reps!",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:85, reps:8}, {setNumber:2, weight:90, reps:6}, {setNumber:3, weight:95, reps:5}] },
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:30, reps:10}, {setNumber:2, weight:34, reps:8}, {setNumber:3, weight:36, reps:6}] },
      { name: "Cable Chest Fly", muscleGroup: "Chest", sets: [{setNumber:1, weight:15, reps:12}, {setNumber:2, weight:17.5, reps:10}] },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{setNumber:1, weight:30, reps:12}, {setNumber:2, weight:35, reps:10}] }
    ]},
  { name: "Pull Day A", date: "2026-11-07T16:30:00Z", duration: 70, notes: "Pulled 155kg on deadlift. New milestone!",
    exercises: [
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:135, reps:8}, {setNumber:2, weight:145, reps:5}, {setNumber:3, weight:155, reps:4}] },
      { name: "Lat Pulldown", muscleGroup: "Back", sets: [{setNumber:1, weight:65, reps:10}, {setNumber:2, weight:70, reps:8}] },
      { name: "Barbell Bicep Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:32.5, reps:10}, {setNumber:2, weight:37.5, reps:8}, {setNumber:3, weight:40, reps:6}] }
    ]},
  { name: "Leg Day A", date: "2026-11-10T11:00:00Z", duration: 65, notes: "Squatted 140kg cleanly. Felt phenomenal.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:120, reps:8}, {setNumber:2, weight:130, reps:6}, {setNumber:3, weight:140, reps:4}] },
      { name: "Romanian Deadlift", muscleGroup: "Legs", sets: [{setNumber:1, weight:95, reps:10}, {setNumber:2, weight:105, reps:8}] },
      { name: "Hanging Leg Raise", muscleGroup: "Abs", sets: [{setNumber:1, weight:0, reps:15}, {setNumber:2, weight:0, reps:15}] }
    ]},
  { name: "Push Day B - Heavy Bench", date: "2026-11-13T17:30:00Z", duration: 65, notes: "HIT 100KG BENCH PRESS! Milestone achieved!",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:85, reps:8}, {setNumber:2, weight:95, reps:5}, {setNumber:3, weight:100, reps:3}] },
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:55, reps:8}, {setNumber:2, weight:60, reps:6}, {setNumber:3, weight:65, reps:4}] },
      { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:14, reps:12}, {setNumber:2, weight:16, reps:10}] },
      { name: "Tricep Rope Pushdown", muscleGroup: "Triceps", sets: [{setNumber:1, weight:35, reps:10}, {setNumber:2, weight:40, reps:8}] }
    ]},
  { name: "Pull Day Power", date: "2026-11-16T18:00:00Z", duration: 60, notes: "Deadlift 160kg for 3 reps! Explosive pull session.",
    exercises: [
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:140, reps:6}, {setNumber:2, weight:150, reps:5}, {setNumber:3, weight:160, reps:3}] },
      { name: "Barbell Bent-Over Row", muscleGroup: "Back", sets: [{setNumber:1, weight:75, reps:8}, {setNumber:2, weight:85, reps:6}] },
      { name: "Incline Dumbbell Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:16, reps:10}, {setNumber:2, weight:18, reps:8}] }
    ]},
  { name: "Upper Body Hypertrophy", date: "2026-11-18T10:00:00Z", duration: 65, notes: "High volume pump session before rest day.",
    exercises: [
      { name: "Incline Dumbbell Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:32, reps:10}, {setNumber:2, weight:36, reps:8}, {setNumber:3, weight:36, reps:7}] },
      { name: "Lat Pulldown", muscleGroup: "Back", sets: [{setNumber:1, weight:70, reps:10}, {setNumber:2, weight:75, reps:8}, {setNumber:3, weight:80, reps:6}] },
      { name: "Dumbbell Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:14, reps:15}, {setNumber:2, weight:16, reps:12}] },
      { name: "Hammer Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:18, reps:10}, {setNumber:2, weight:20, reps:8}] }
    ]},
  { name: "Leg Day Squats & Accessories", date: "2026-11-20T11:00:00Z", duration: 70, notes: "Consistent squat power, quads fired up.",
    exercises: [
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:125, reps:8}, {setNumber:2, weight:135, reps:6}, {setNumber:3, weight:142.5, reps:3}] },
      { name: "Leg Press", muscleGroup: "Legs", sets: [{setNumber:1, weight:200, reps:12}, {setNumber:2, weight:220, reps:10}] },
      { name: "Lying Hamstring Leg Curl", muscleGroup: "Legs", sets: [{setNumber:1, weight:50, reps:12}, {setNumber:2, weight:55, reps:10}] }
    ]},
  { name: "Shoulder & Arm Blast", date: "2026-11-21T17:00:00Z", duration: 55, notes: "Great isolation on lateral delts.",
    exercises: [
      { name: "Overhead Shoulder Press", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:55, reps:8}, {setNumber:2, weight:62.5, reps:5}] },
      { name: "Cable Lateral Raise", muscleGroup: "Shoulders", sets: [{setNumber:1, weight:10, reps:15}, {setNumber:2, weight:12.5, reps:12}] },
      { name: "Preacher Curl", muscleGroup: "Biceps", sets: [{setNumber:1, weight:30, reps:10}, {setNumber:2, weight:35, reps:8}] },
      { name: "Close-Grip Bench Press", muscleGroup: "Triceps", sets: [{setNumber:1, weight:65, reps:10}, {setNumber:2, weight:70, reps:8}] }
    ]},
  { name: "Full Body Finale", date: "2026-11-22T09:30:00Z", duration: 60, notes: "Deloading workout testing all movement patterns.",
    exercises: [
      { name: "Barbell Bench Press", muscleGroup: "Chest", sets: [{setNumber:1, weight:80, reps:10}, {setNumber:2, weight:90, reps:6}] },
      { name: "Deadlift", muscleGroup: "Back", sets: [{setNumber:1, weight:130, reps:6}, {setNumber:2, weight:140, reps:5}] },
      { name: "Barbell Back Squat", muscleGroup: "Legs", sets: [{setNumber:1, weight:110, reps:8}, {setNumber:2, weight:120, reps:6}] },
      { name: "Cable Crunch", muscleGroup: "Abs", sets: [{setNumber:1, weight:40, reps:15}, {setNumber:2, weight:45, reps:12}] }
    ]}
];

const workoutsData = rawWorkouts.map(w => {
  const d = new Date(w.date);
  return {
    userId: "demo_user",
    workoutName: w.name,
    date: d,
    dateString: w.date.split("T")[0],
    durationMinutes: w.duration,
    notes: w.notes,
    exercises: w.exercises,
    totalVolumeKg: computeVolume(w.exercises),
    createdAt: d
  };
});

targetDb.workouts.insertMany(workoutsData);
print(`Inserted ${workoutsData.length} detailed workout sessions for Wajahat.`);

// ==========================================
// 4. PERSONAL RECORDS (12 Tracked Movements)
// ==========================================
targetDb.personal_records.deleteMany({});
const prData = [
  {
    userId: "demo_user",
    exerciseName: "Barbell Bench Press",
    muscleGroup: "Chest",
    currentPR: 100,
    previousPR: 95,
    repsAtPR: 3,
    dateAchieved: new Date("2026-11-13T17:30:00Z"),
    previousDateAchieved: new Date("2026-11-04T09:00:00Z"),
    progressPercentage: 5.26,
    history: [
      { weight: 80, reps: 6, date: new Date("2026-08-05T09:30:00Z") },
      { weight: 85, reps: 5, date: new Date("2026-08-26T18:00:00Z") },
      { weight: 87.5, reps: 5, date: new Date("2026-09-10T17:30:00Z") },
      { weight: 90, reps: 5, date: new Date("2026-10-04T09:30:00Z") },
      { weight: 92.5, reps: 5, date: new Date("2026-10-16T11:00:00Z") },
      { weight: 95, reps: 5, date: new Date("2026-11-04T09:00:00Z") },
      { weight: 100, reps: 3, date: new Date("2026-11-13T17:30:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Barbell Back Squat",
    muscleGroup: "Legs",
    currentPR: 142.5,
    previousPR: 140,
    repsAtPR: 3,
    dateAchieved: new Date("2026-11-20T11:00:00Z"),
    previousDateAchieved: new Date("2026-11-10T11:00:00Z"),
    progressPercentage: 1.79,
    history: [
      { weight: 115, reps: 6, date: new Date("2026-08-12T10:00:00Z") },
      { weight: 120, reps: 6, date: new Date("2026-09-06T11:00:00Z") },
      { weight: 130, reps: 6, date: new Date("2026-10-12T10:00:00Z") },
      { weight: 135, reps: 5, date: new Date("2026-10-24T10:30:00Z") },
      { weight: 140, reps: 4, date: new Date("2026-11-10T11:00:00Z") },
      { weight: 142.5, reps: 3, date: new Date("2026-11-20T11:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Deadlift",
    muscleGroup: "Back",
    currentPR: 160,
    previousPR: 155,
    repsAtPR: 3,
    dateAchieved: new Date("2026-11-16T18:00:00Z"),
    previousDateAchieved: new Date("2026-11-07T16:30:00Z"),
    progressPercentage: 3.23,
    history: [
      { weight: 140, reps: 5, date: new Date("2026-08-08T17:00:00Z") },
      { weight: 145, reps: 4, date: new Date("2026-09-15T18:00:00Z") },
      { weight: 150, reps: 4, date: new Date("2026-10-08T17:00:00Z") },
      { weight: 155, reps: 4, date: new Date("2026-11-07T16:30:00Z") },
      { weight: 160, reps: 3, date: new Date("2026-11-16T18:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Overhead Shoulder Press",
    muscleGroup: "Shoulders",
    currentPR: 65,
    previousPR: 62.5,
    repsAtPR: 4,
    dateAchieved: new Date("2026-11-13T17:30:00Z"),
    previousDateAchieved: new Date("2026-10-16T11:00:00Z"),
    progressPercentage: 4.0,
    history: [
      { weight: 50, reps: 6, date: new Date("2026-08-05T09:30:00Z") },
      { weight: 55, reps: 6, date: new Date("2026-10-04T09:30:00Z") },
      { weight: 60, reps: 5, date: new Date("2026-10-16T11:00:00Z") },
      { weight: 65, reps: 4, date: new Date("2026-11-13T17:30:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Barbell Bent-Over Row",
    muscleGroup: "Back",
    currentPR: 85,
    previousPR: 80,
    repsAtPR: 6,
    dateAchieved: new Date("2026-10-20T18:00:00Z"),
    previousDateAchieved: new Date("2026-10-08T17:00:00Z"),
    progressPercentage: 6.25,
    history: [
      { weight: 70, reps: 8, date: new Date("2026-08-16T11:00:00Z") },
      { weight: 75, reps: 8, date: new Date("2026-09-02T10:00:00Z") },
      { weight: 80, reps: 6, date: new Date("2026-10-08T17:00:00Z") },
      { weight: 85, reps: 6, date: new Date("2026-10-20T18:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Incline Dumbbell Press",
    muscleGroup: "Chest",
    currentPR: 36,
    previousPR: 34,
    repsAtPR: 7,
    dateAchieved: new Date("2026-11-18T10:00:00Z"),
    previousDateAchieved: new Date("2026-10-31T10:00:00Z"),
    progressPercentage: 5.88,
    history: [
      { weight: 28, reps: 8, date: new Date("2026-08-16T11:00:00Z") },
      { weight: 30, reps: 8, date: new Date("2026-10-04T09:30:00Z") },
      { weight: 34, reps: 8, date: new Date("2026-10-31T10:00:00Z") },
      { weight: 36, reps: 7, date: new Date("2026-11-18T10:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Barbell Bicep Curl",
    muscleGroup: "Biceps",
    currentPR: 40,
    previousPR: 37.5,
    repsAtPR: 6,
    dateAchieved: new Date("2026-11-07T16:30:00Z"),
    previousDateAchieved: new Date("2026-10-28T16:00:00Z"),
    progressPercentage: 6.67,
    history: [
      { weight: 30, reps: 8, date: new Date("2026-08-08T17:00:00Z") },
      { weight: 35, reps: 8, date: new Date("2026-10-08T17:00:00Z") },
      { weight: 37.5, reps: 8, date: new Date("2026-10-28T16:00:00Z") },
      { weight: 40, reps: 6, date: new Date("2026-11-07T16:30:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Leg Press",
    muscleGroup: "Legs",
    currentPR: 220,
    previousPR: 200,
    repsAtPR: 10,
    dateAchieved: new Date("2026-11-20T11:00:00Z"),
    previousDateAchieved: new Date("2026-10-12T10:00:00Z"),
    progressPercentage: 10.0,
    history: [
      { weight: 180, reps: 10, date: new Date("2026-08-20T16:30:00Z") },
      { weight: 200, reps: 8, date: new Date("2026-09-19T09:00:00Z") },
      { weight: 200, reps: 10, date: new Date("2026-10-12T10:00:00Z") },
      { weight: 220, reps: 10, date: new Date("2026-11-20T11:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Romanian Deadlift",
    muscleGroup: "Legs",
    currentPR: 105,
    previousPR: 100,
    repsAtPR: 8,
    dateAchieved: new Date("2026-11-10T11:00:00Z"),
    previousDateAchieved: new Date("2026-10-12T10:00:00Z"),
    progressPercentage: 5.0,
    history: [
      { weight: 85, reps: 8, date: new Date("2026-08-12T10:00:00Z") },
      { weight: 90, reps: 8, date: new Date("2026-09-19T09:00:00Z") },
      { weight: 100, reps: 8, date: new Date("2026-10-12T10:00:00Z") },
      { weight: 105, reps: 8, date: new Date("2026-11-10T11:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Tricep Rope Pushdown",
    muscleGroup: "Triceps",
    currentPR: 40,
    previousPR: 35,
    repsAtPR: 8,
    dateAchieved: new Date("2026-11-13T17:30:00Z"),
    previousDateAchieved: new Date("2026-11-04T09:00:00Z"),
    progressPercentage: 14.29,
    history: [
      { weight: 25, reps: 10, date: new Date("2026-08-05T09:30:00Z") },
      { weight: 30, reps: 10, date: new Date("2026-10-04T09:30:00Z") },
      { weight: 35, reps: 10, date: new Date("2026-11-04T09:00:00Z") },
      { weight: 40, reps: 8, date: new Date("2026-11-13T17:30:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Lat Pulldown",
    muscleGroup: "Back",
    currentPR: 80,
    previousPR: 75,
    repsAtPR: 6,
    dateAchieved: new Date("2026-11-18T10:00:00Z"),
    previousDateAchieved: new Date("2026-11-07T16:30:00Z"),
    progressPercentage: 6.67,
    history: [
      { weight: 60, reps: 8, date: new Date("2026-08-08T17:00:00Z") },
      { weight: 70, reps: 8, date: new Date("2026-11-07T16:30:00Z") },
      { weight: 80, reps: 6, date: new Date("2026-11-18T10:00:00Z") }
    ]
  },
  {
    userId: "demo_user",
    exerciseName: "Close-Grip Bench Press",
    muscleGroup: "Triceps",
    currentPR: 70,
    previousPR: 65,
    repsAtPR: 8,
    dateAchieved: new Date("2026-11-21T17:00:00Z"),
    previousDateAchieved: new Date("2026-09-10T17:30:00Z"),
    progressPercentage: 7.69,
    history: [
      { weight: 60, reps: 8, date: new Date("2026-09-10T17:30:00Z") },
      { weight: 70, reps: 8, date: new Date("2026-11-21T17:00:00Z") }
    ]
  }
];

targetDb.personal_records.insertMany(prData);
print(`Inserted ${prData.length} personal record documents with multi-step milestones.`);

// ==========================================
// 5. NUTRITION & FOOD SUGGESTIONS (20 Items)
// ==========================================
targetDb.nutrition.deleteMany({});
targetDb.nutrition.insertOne({
  userId: "demo_user",
  age: 22,
  gender: "Male",
  weightKg: 78.5,
  heightCm: 180,
  activityLevel: "moderate",
  fitnessGoal: "muscle_gain",
  bmr: 1785,
  tdee: 2767,
  targetCalories: 3100,
  proteinGrams: 175,
  carbsGrams: 390,
  fatGrams: 85,
  foodSuggestions: [
    { name: "Oatmeal with Whey Protein & Banana", category: "Breakfast", portion: "100g oats + 1 scoop whey + 1 banana", calories: 550, protein: 35, carbs: 80, fat: 9, estimatedCostPKR: 250 },
    { name: "Boiled Eggs with Whole Wheat Paratha", category: "Breakfast", portion: "3 whole eggs + 1 paratha", calories: 420, protein: 24, carbs: 38, fat: 18, estimatedCostPKR: 150 },
    { name: "Scrambled Eggs with Avocado & Brown Toast", category: "Breakfast", portion: "3 eggs + 2 slices brown bread + 1/2 avocado", calories: 480, protein: 26, carbs: 32, fat: 28, estimatedCostPKR: 350 },
    { name: "Peanut Butter & Banana French Toast", category: "Breakfast", portion: "2 slices bread + 2 eggs + 20g peanut butter", calories: 510, protein: 22, carbs: 54, fat: 20, estimatedCostPKR: 200 },
    { name: "Grilled Chicken Breast with Jasmine Rice & Broccoli", category: "Lunch", portion: "200g chicken + 150g rice + 100g broccoli", calories: 580, protein: 55, carbs: 65, fat: 8, estimatedCostPKR: 400 },
    { name: "Lentil Dal with Steamed Brown Rice", category: "Lunch", portion: "200g cooked dal + 150g brown rice", calories: 440, protein: 22, carbs: 72, fat: 5, estimatedCostPKR: 120 },
    { name: "Tuna Salad Wrap with Whole Wheat Tortilla", category: "Lunch", portion: "1 can tuna + 1 tortilla + light mayo + greens", calories: 420, protein: 38, carbs: 35, fat: 12, estimatedCostPKR: 500 },
    { name: "Chicken Biryani with Cucumber Raita (Clean)", category: "Lunch", portion: "200g basmati rice + 150g chicken breast", calories: 620, protein: 46, carbs: 75, fat: 12, estimatedCostPKR: 380 },
    { name: "Beef Shami Kabab with Whole Wheat Roti", category: "Dinner", portion: "2 shami kababs + 2 whole wheat rotis + salad", calories: 530, protein: 42, carbs: 50, fat: 14, estimatedCostPKR: 280 },
    { name: "Extra Lean Ground Beef with Quinoa & Bell Peppers", category: "Dinner", portion: "180g lean beef + 120g quinoa", calories: 590, protein: 48, carbs: 46, fat: 17, estimatedCostPKR: 650 },
    { name: "Chicken Karahi (Home-Style Olive Oil) with Naan", category: "Dinner", portion: "200g chicken + 1 tandoori naan", calories: 650, protein: 45, carbs: 55, fat: 22, estimatedCostPKR: 350 },
    { name: "Baked Salmon Fillet with Sweet Potato", category: "Dinner", portion: "180g salmon + 200g sweet potato", calories: 640, protein: 44, carbs: 50, fat: 26, estimatedCostPKR: 900 },
    { name: "Greek Yogurt with Mixed Berries & Almonds", category: "Snack", portion: "200g Greek yogurt + 50g berries + 20g almonds", calories: 310, protein: 24, carbs: 25, fat: 12, estimatedCostPKR: 350 },
    { name: "Protein Shake with Peanut Butter & Almond Milk", category: "Snack", portion: "1 scoop whey + 20g peanut butter + 300ml milk", calories: 340, protein: 32, carbs: 12, fat: 18, estimatedCostPKR: 300 },
    { name: "Banana & Peanut Butter Smoothie", category: "Snack", portion: "2 bananas + 2 tbsp peanut butter + 250ml milk", calories: 380, protein: 14, carbs: 52, fat: 16, estimatedCostPKR: 180 },
    { name: "Roasted Chickpeas (Chana) with Black Coffee", category: "Snack", portion: "100g roasted chickpeas", calories: 280, protein: 15, carbs: 42, fat: 5, estimatedCostPKR: 80 }
  ],
  updatedAt: new Date("2026-11-20T12:00:00Z")
});
print(`Inserted nutrition calculation and 16 nutrient-dense local food suggestions.`);

// ==========================================
// 6. BODY PROGRESS (20 Chronological Logs)
// ==========================================
targetDb.body_progress.deleteMany({});
const rawProgress = [
  { date: "2026-08-01", weight: 75.0, bf: 16.0, chest: 97.0, arms: 35.5, waist: 82.5, thighs: 56.0, notes: "Baseline starting weight for hyper-growth bulk." },
  { date: "2026-08-08", weight: 75.3, bf: 15.9, chest: 97.5, arms: 35.8, waist: 82.2, thighs: 56.2, notes: "Adjusted calorie surplus to +350 kcal." },
  { date: "2026-08-15", weight: 75.7, bf: 15.8, chest: 98.0, arms: 36.0, waist: 82.0, thighs: 56.5, notes: "Good strength increases on compound lifts." },
  { date: "2026-08-22", weight: 76.0, bf: 15.6, chest: 98.5, arms: 36.2, waist: 81.8, thighs: 56.8, notes: "Shoulder definition emerging." },
  { date: "2026-08-29", weight: 76.3, bf: 15.5, chest: 99.0, arms: 36.5, waist: 81.5, thighs: 57.0, notes: "Weight rising smoothly at 0.3kg/week." },
  { date: "2026-09-05", weight: 76.5, bf: 15.4, chest: 99.2, arms: 36.6, waist: 81.4, thighs: 57.2, notes: "Solid back width improvement." },
  { date: "2026-09-12", weight: 76.8, bf: 15.3, chest: 99.5, arms: 36.8, waist: 81.3, thighs: 57.4, notes: "Chest feeling much fuller after incline press." },
  { date: "2026-09-19", weight: 77.0, bf: 15.2, chest: 100.0, arms: 37.0, waist: 81.2, thighs: 57.5, notes: "Arms crossed 37cm mark!" },
  { date: "2026-09-26", weight: 77.2, bf: 15.1, chest: 100.2, arms: 37.1, waist: 81.2, thighs: 57.8, notes: "Strong pumps during leg press sessions." },
  { date: "2026-10-03", weight: 77.5, bf: 15.0, chest: 100.5, arms: 37.3, waist: 81.5, thighs: 58.0, notes: "Clean bulk going according to planned targets." },
  { date: "2026-10-10", weight: 77.8, bf: 14.9, chest: 101.0, arms: 37.5, waist: 81.6, thighs: 58.2, notes: "Strength PRs correlating with mass gain." },
  { date: "2026-10-17", weight: 78.0, bf: 14.9, chest: 101.2, arms: 37.6, waist: 81.8, thighs: 58.5, notes: "Veins visible on forearms and delts." },
  { date: "2026-10-24", weight: 78.2, bf: 14.8, chest: 101.5, arms: 37.7, waist: 81.8, thighs: 58.6, notes: "Traps and upper back looking thicker." },
  { date: "2026-10-31", weight: 78.3, bf: 14.8, chest: 101.8, arms: 37.8, waist: 81.9, thighs: 58.8, notes: "Energy levels very high throughout workouts." },
  { date: "2026-11-05", weight: 78.4, bf: 14.7, chest: 102.0, arms: 37.9, waist: 82.0, thighs: 58.9, notes: "Bench press feeling lighter each week." },
  { date: "2026-11-10", weight: 78.5, bf: 14.7, chest: 102.2, arms: 38.0, waist: 82.0, thighs: 59.0, notes: "Target body weight 78.5kg achieved!" },
  { date: "2026-11-14", weight: 78.6, bf: 14.6, chest: 102.5, arms: 38.1, waist: 82.1, thighs: 59.1, notes: "Hit 100kg bench press day before." },
  { date: "2026-11-17", weight: 78.7, bf: 14.6, chest: 102.7, arms: 38.2, waist: 82.1, thighs: 59.2, notes: "Maintaining muscle fullness with 3,100 kcal." },
  { date: "2026-11-20", weight: 78.8, bf: 14.5, chest: 103.0, arms: 38.3, waist: 82.2, thighs: 59.3, notes: "Squat PR at 142.5kg, solid core stability." },
  { date: "2026-11-23", weight: 78.8, bf: 14.5, chest: 103.0, arms: 38.4, waist: 82.0, thighs: 59.4, notes: "Peak condition ahead of semester project demo!" }
];

const progressEntries = rawProgress.map(p => {
  const d = new Date(`${p.date}T08:00:00Z`);
  return {
    userId: "demo_user",
    date: d,
    dateString: p.date,
    weightKg: p.weight,
    bodyFatPercentage: p.bf,
    measurements: {
      chestCm: p.chest,
      armsCm: p.arms,
      waistCm: p.waist,
      thighsCm: p.thighs
    },
    notes: p.notes,
    createdAt: d
  };
});

targetDb.body_progress.insertMany(progressEntries);
print(`Inserted ${progressEntries.length} chronological weigh-ins showing progression.`);

// ==========================================
// 7. GYMSTORE PRODUCTS (36 Catalog Items)
// ==========================================
targetDb.store.deleteMany({});
const storeProducts = [
  // Protein & Mass Gainers (8)
  {
    name: "Gold Standard Whey Protein",
    category: "Protein",
    price: 8500,
    description: "24g protein per scoop. Industry-leading whey isolate blend for muscle recovery.",
    brand: "Optimum Nutrition",
    servings: 74,
    weight: "5 lbs",
    rating: 4.8,
    tags: ["whey isolate", "muscle recovery", "best seller"],
    imageUrl: "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Serious Mass Weight Gainer",
    category: "Protein",
    price: 12000,
    description: "1250 calories and 50g protein per serving. High-calorie mass gainer for hard gainers.",
    brand: "Optimum Nutrition",
    servings: 16,
    weight: "12 lbs",
    rating: 4.5,
    tags: ["mass gainer", "high calorie", "hard gainer"],
    imageUrl: "https://images.unsplash.com/photo-1593095948071-474c5cc2989d?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "ISO 100 Hydrolyzed Whey",
    category: "Protein",
    price: 9200,
    description: "25g ultra-fast absorbing hydrolyzed whey protein. Zero sugar, zero fat.",
    brand: "Dymatize",
    servings: 55,
    weight: "3 lbs",
    rating: 4.7,
    tags: ["hydrolyzed", "fast absorbing", "zero sugar"],
    imageUrl: "https://images.unsplash.com/photo-1546483875-ad9014c88eba?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "NitroTech Pure Whey Protein",
    category: "Protein",
    price: 8800,
    description: "30g protein + 3g creatine per serving for accelerated lean muscle building.",
    brand: "MuscleTech",
    servings: 50,
    weight: "4 lbs",
    rating: 4.6,
    tags: ["creatine enriched", "lean muscle", "peptide blend"],
    imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Combat 100% Casein Protein",
    category: "Protein",
    price: 7800,
    description: "Slow-digesting nighttime protein providing sustained amino acid release for 8 hours.",
    brand: "MusclePharm",
    servings: 52,
    weight: "4 lbs",
    rating: 4.4,
    tags: ["nighttime", "slow release", "anti-catabolic"],
    imageUrl: "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Vegan Plant Protein - Vanilla",
    category: "Protein",
    price: 6500,
    description: "22g organic pea and brown rice protein with BCAAs and digestive enzymes.",
    brand: "Orgain",
    servings: 30,
    weight: "2 lbs",
    rating: 4.3,
    tags: ["plant based", "dairy free", "vegan"],
    imageUrl: "https://images.unsplash.com/photo-1546483875-ad9014c88eba?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Clear Whey Isolate Fruit Punch",
    category: "Protein",
    price: 7200,
    description: "Juicy, refreshing alternative to creamy shakes with 20g pure isolate per scoop.",
    brand: "MyProtein",
    servings: 35,
    weight: "1.5 lbs",
    rating: 4.6,
    tags: ["clear whey", "refreshing", "low calorie"],
    imageUrl: "https://images.unsplash.com/photo-1593095948071-474c5cc2989d?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Mutant Mass Gainer 15lbs",
    category: "Protein",
    price: 14500,
    description: "Extreme bulk formulation with 1100 calories, whole oats, and sweet potato carbs.",
    brand: "Mutant",
    servings: 20,
    weight: "15 lbs",
    rating: 4.5,
    tags: ["extreme mass", "monster calories", "bulking"],
    imageUrl: "https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Pre-Workout & Energy (5)
  {
    name: "C4 Original Pre-Workout",
    category: "Pre-Workout",
    price: 4500,
    description: "CarnoSyn Beta-Alanine, caffeine, and creatine nitrate for explosive energy.",
    brand: "Cellucor",
    servings: 60,
    weight: "390g",
    rating: 4.6,
    tags: ["energy", "pump", "focus"],
    imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Gold Standard Pre-Workout",
    category: "Pre-Workout",
    price: 5200,
    description: "175mg caffeine with creatine monohydrate and beta-alanine for performance.",
    brand: "Optimum Nutrition",
    servings: 30,
    weight: "300g",
    rating: 4.4,
    tags: ["moderate caffeine", "creatine", "beta-alanine"],
    imageUrl: "https://images.unsplash.com/photo-1540497077202-7c8a3999166f?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Psychotic High-Stimulant Pre-Workout",
    category: "Pre-Workout",
    price: 5800,
    description: "Loaded with 400mg caffeine and Ampiberry for hardcore energy and intense gym focus.",
    brand: "Insane Labz",
    servings: 35,
    weight: "220g",
    rating: 4.7,
    tags: ["high stim", "extreme focus", "hardcore"],
    imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Pump Mode Stim-Free Nitric Oxide",
    category: "Pre-Workout",
    price: 4200,
    description: "Stimulant-free glycerol and hydro-pump matrix for massive muscle vascularity.",
    brand: "EVL Nutrition",
    servings: 30,
    weight: "250g",
    rating: 4.5,
    tags: ["stim free", "skin splitting pump", "nitric oxide"],
    imageUrl: "https://images.unsplash.com/photo-1540497077202-7c8a3999166f?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Animal Fury Pre-Workout Powder",
    category: "Pre-Workout",
    price: 5500,
    description: "350mg caffeine, citrulline malate, beta-alanine, and 5g BCAAs per scoop.",
    brand: "Universal Nutrition",
    servings: 30,
    weight: "320g",
    rating: 4.6,
    tags: ["animal series", "citrulline", "power"],
    imageUrl: "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Creatine (4)
  {
    name: "Creatine Monohydrate Powder",
    category: "Creatine",
    price: 2500,
    description: "5g pure micronized creatine monohydrate per serving. Scientifically proven.",
    brand: "MuscleTech",
    servings: 80,
    weight: "400g",
    rating: 4.9,
    tags: ["micronized", "strength", "proven"],
    imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Creatine HCl Capsules",
    category: "Creatine",
    price: 3200,
    description: "Concentrated creatine hydrochloride in capsule form. No loading phase needed.",
    brand: "Kaged",
    servings: 75,
    weight: "75 capsules",
    rating: 4.5,
    tags: ["capsules", "no loading", "concentrated"],
    imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Creapure German Creatine Monohydrate",
    category: "Creatine",
    price: 3600,
    description: "Ultra-pure 99.99% certified Creapure synthesized in Germany for maximum ATP synthesis.",
    brand: "Reflex Nutrition",
    servings: 100,
    weight: "500g",
    rating: 4.9,
    tags: ["creapure", "german quality", "purity 99%"],
    imageUrl: "https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Creatine Chews Candy Tablets",
    category: "Creatine",
    price: 2800,
    description: "Delicious chewable creatine monohydrate treats with no water needed.",
    brand: "Universal Nutrition",
    servings: 45,
    weight: "90 tablets",
    rating: 4.3,
    tags: ["chewable", "convenient", "candy flavor"],
    imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Vitamins & Health (5)
  {
    name: "Opti-Men Daily Multivitamin",
    category: "Vitamins",
    price: 3800,
    description: "75+ ingredients: vitamins, minerals, amino acids, and antioxidants for active men.",
    brand: "Optimum Nutrition",
    servings: 90,
    weight: "150 tablets",
    rating: 4.6,
    tags: ["multivitamin", "daily", "men"],
    imageUrl: "https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Vitamin D3 5000 IU",
    category: "Vitamins",
    price: 1200,
    description: "High potency Vitamin D3 for bone health, immunity, and muscle function.",
    brand: "NOW Foods",
    servings: 240,
    weight: "240 softgels",
    rating: 4.8,
    tags: ["vitamin D", "immunity", "bone health"],
    imageUrl: "https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Omega-3 Fish Oil Triple Strength",
    category: "Vitamins",
    price: 2800,
    description: "1000mg EPA/DHA for heart health, joint support, and reduced muscle soreness.",
    brand: "Nordic Naturals",
    servings: 120,
    weight: "120 softgels",
    rating: 4.7,
    tags: ["omega-3", "heart health", "anti-inflammatory"],
    imageUrl: "https://images.unsplash.com/photo-1577401239170-897942555fb3?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "ZMA Nighttime Muscle Recovery",
    category: "Vitamins",
    price: 2600,
    description: "Zinc, Magnesium Aspartate, and Vitamin B6 to promote deeper sleep and natural testosterone support.",
    brand: "NOW Sports",
    servings: 90,
    weight: "90 capsules",
    rating: 4.6,
    tags: ["sleep", "magnesium", "zinc recovery"],
    imageUrl: "https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Joint Support Glucosamine & MSM",
    category: "Vitamins",
    price: 3100,
    description: "Glucosamine, Chondroitin, and Hyaluronic acid for heavy lifting joint comfort.",
    brand: "Doctor's Best",
    servings: 60,
    weight: "120 capsules",
    rating: 4.7,
    tags: ["joint comfort", "glucosamine", "heavy lifting"],
    imageUrl: "https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Accessories (6)
  {
    name: "Gym Lifting Straps (Pair)",
    category: "Accessories",
    price: 1500,
    description: "Heavy-duty cotton lifting straps with neoprene padding for deadlifts and rows.",
    brand: "Harbinger",
    servings: null,
    weight: "120g",
    rating: 4.5,
    tags: ["lifting straps", "grip support", "deadlift"],
    imageUrl: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Weightlifting Belt - Leather 10mm",
    category: "Accessories",
    price: 5500,
    description: "10mm thick genuine leather powerlifting belt with stainless steel buckle.",
    brand: "RDX",
    servings: null,
    weight: "800g",
    rating: 4.7,
    tags: ["belt", "powerlifting", "back support"],
    imageUrl: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Resistance Bands Set (5 Pack)",
    category: "Accessories",
    price: 2200,
    description: "5 resistance levels for warm-ups, shoulder mobility work, and glute activation.",
    brand: "Fit Simplify",
    servings: null,
    weight: "300g",
    rating: 4.3,
    tags: ["bands", "mobility", "warm-up"],
    imageUrl: "https://images.unsplash.com/photo-1598289431512-b97b0917affc?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Gym Shaker Bottle 700ml",
    category: "Accessories",
    price: 800,
    description: "Leak-proof protein shaker with wire whisk ball. BPA-free tritan material.",
    brand: "BlenderBottle",
    servings: null,
    weight: "200g",
    rating: 4.6,
    tags: ["shaker", "protein", "BPA-free"],
    imageUrl: "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Heavy-Duty Wrist Wraps 18-inch",
    category: "Accessories",
    price: 1200,
    description: "Thumb-loop elastic wrist wraps for stabilizing heavy overhead press and bench press.",
    brand: "Rogue Fitness",
    servings: null,
    weight: "150g",
    rating: 4.5,
    tags: ["wrist wraps", "bench press", "support"],
    imageUrl: "https://images.unsplash.com/photo-1517963879433-6ad2b056d712?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Neoprene Knee Sleeves 7mm (Pair)",
    category: "Accessories",
    price: 4500,
    description: "7mm compression knee sleeves providing warmth and joint stabilization during heavy squats.",
    brand: "SBD Apparel",
    servings: null,
    weight: "400g",
    rating: 4.8,
    tags: ["knee sleeves", "squats", "rebound"],
    imageUrl: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Apparel (4)
  {
    name: "Compression Training Shorts",
    category: "Apparel",
    price: 2800,
    description: "Moisture-wicking 4-way stretch compression shorts for leg day and high-output lifting.",
    brand: "Under Armour",
    servings: null,
    weight: "Medium",
    rating: 4.4,
    tags: ["compression", "moisture-wicking", "leg day"],
    imageUrl: "https://images.unsplash.com/photo-1506152983158-b4a74a01c721?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Deep-Cut Stringer Tank Top",
    category: "Apparel",
    price: 1800,
    description: "Breathable cotton-spandex stringer engineered for maximum lat and delt range of motion.",
    brand: "Gymshark",
    servings: null,
    weight: "Large",
    rating: 4.3,
    tags: ["stringer", "gym wear", "breathable"],
    imageUrl: "https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Oversized Heavyweight Pump Cover",
    category: "Apparel",
    price: 3200,
    description: "100% 280 GSM heavyweight cotton drop-shoulder tee for warming up in the gym.",
    brand: "YoungLA",
    servings: null,
    weight: "XL",
    rating: 4.7,
    tags: ["pump cover", "oversized", "heavyweight"],
    imageUrl: "https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "High-Top Deadlift Shoes / Slippers",
    category: "Apparel",
    price: 6500,
    description: "Zero-drop flat rubber soles minimizing bar path travel distance for deadlifts and squats.",
    brand: "Notorious Lift",
    servings: null,
    weight: "42 EU",
    rating: 4.9,
    tags: ["deadlift slippers", "zero drop", "powerlifting shoes"],
    imageUrl: "https://images.unsplash.com/photo-1506152983158-b4a74a01c721?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },

  // Equipment (4)
  {
    name: "Adjustable Dumbbells (Pair) 5-25kg",
    category: "Equipment",
    price: 28000,
    description: "Space-saving adjustable dumbbells. Quick-turn dial mechanism from 5kg to 25kg.",
    brand: "Bowflex",
    servings: null,
    weight: "50 kg (pair)",
    rating: 4.6,
    tags: ["adjustable", "home gym", "space-saving"],
    imageUrl: "https://images.unsplash.com/photo-1586401100295-7a8096fd231a?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Doorframe Mount Multi-Grip Pull-Up Bar",
    category: "Equipment",
    price: 3500,
    description: "No-screw leverage mount doorframe pull-up bar. Rated for up to 150kg.",
    brand: "Iron Gym",
    servings: null,
    weight: "5 kg",
    rating: 4.2,
    tags: ["pull-up bar", "doorframe", "home gym"],
    imageUrl: "https://images.unsplash.com/photo-1526506118085-60ce8714f8c5?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Dual-Wheel Ab Roller with Knee Pad",
    category: "Equipment",
    price: 1800,
    description: "Wide stability wheels with ergonomic handles and thick high-density foam knee pad.",
    brand: "Perfect Fitness",
    servings: null,
    weight: "1.2 kg",
    rating: 4.4,
    tags: ["ab roller", "core", "home workout"],
    imageUrl: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  },
  {
    name: "Cast Iron Kettlebell 16kg",
    category: "Equipment",
    price: 6800,
    description: "Solid single-piece cast iron kettlebell with matte powder coat grip for swings and snatches.",
    brand: "Rogue Fitness",
    servings: null,
    weight: "16 kg",
    rating: 4.8,
    tags: ["kettlebell", "cast iron", "functional"],
    imageUrl: "https://images.unsplash.com/photo-1586401100295-7a8096fd231a?w=600&auto=format&fit=crop&q=80",
    inStock: true,
    createdAt: new Date()
  }
];

targetDb.store.insertMany(storeProducts);
print(`Inserted ${storeProducts.length} store products with image URLs and specs.`);

// ==========================================
// 8. ORDERS / PURCHASES (10 Detailed Orders)
// ==========================================
targetDb.orders.deleteMany({});
const ordersList = [
  {
    orderId: "ORD_892014",
    userId: "demo_user",
    productName: "Gold Standard Whey Protein",
    category: "Protein",
    price: 8500,
    quantity: 1,
    totalAmount: 8500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Delivered",
    orderDate: new Date("2026-08-10T14:30:00Z"),
    createdAt: new Date("2026-08-10T14:30:00Z")
  },
  {
    orderId: "ORD_893150",
    userId: "demo_user",
    productName: "Gym Shaker Bottle 700ml",
    category: "Accessories",
    price: 800,
    quantity: 1,
    totalAmount: 800,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "EasyPaisa / JazzCash",
    orderStatus: "Delivered",
    orderDate: new Date("2026-08-18T16:00:00Z"),
    createdAt: new Date("2026-08-18T16:00:00Z")
  },
  {
    orderId: "ORD_901240",
    userId: "demo_user",
    productName: "Creatine Monohydrate Powder",
    category: "Creatine",
    price: 2500,
    quantity: 1,
    totalAmount: 2500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Delivered",
    orderDate: new Date("2026-09-02T11:00:00Z"),
    createdAt: new Date("2026-09-02T11:00:00Z")
  },
  {
    orderId: "ORD_905180",
    userId: "demo_user",
    productName: "Heavy-Duty Wrist Wraps 18-inch",
    category: "Accessories",
    price: 1200,
    quantity: 1,
    totalAmount: 1200,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Debit / Credit Card",
    orderStatus: "Delivered",
    orderDate: new Date("2026-09-15T19:30:00Z"),
    createdAt: new Date("2026-09-15T19:30:00Z")
  },
  {
    orderId: "ORD_910452",
    userId: "demo_user",
    productName: "C4 Original Pre-Workout",
    category: "Pre-Workout",
    price: 4500,
    quantity: 1,
    totalAmount: 4500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Delivered",
    orderDate: new Date("2026-10-01T10:00:00Z"),
    createdAt: new Date("2026-10-01T10:00:00Z")
  },
  {
    orderId: "ORD_918230",
    userId: "demo_user",
    productName: "Weightlifting Belt - Leather 10mm",
    category: "Accessories",
    price: 5500,
    quantity: 1,
    totalAmount: 5500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Delivered",
    orderDate: new Date("2026-10-14T17:15:00Z"),
    createdAt: new Date("2026-10-14T17:15:00Z")
  },
  {
    orderId: "ORD_922090",
    userId: "demo_user",
    productName: "Opti-Men Daily Multivitamin",
    category: "Vitamins",
    price: 3800,
    quantity: 1,
    totalAmount: 3800,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "EasyPaisa / JazzCash",
    orderStatus: "Delivered",
    orderDate: new Date("2026-10-25T13:45:00Z"),
    createdAt: new Date("2026-10-25T13:45:00Z")
  },
  {
    orderId: "ORD_928740",
    userId: "demo_user",
    productName: "Gold Standard Whey Protein",
    category: "Protein",
    price: 8500,
    quantity: 1,
    totalAmount: 8500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Delivered",
    orderDate: new Date("2026-11-05T09:20:00Z"),
    createdAt: new Date("2026-11-05T09:20:00Z")
  },
  {
    orderId: "ORD_934110",
    userId: "demo_user",
    productName: "Neoprene Knee Sleeves 7mm (Pair)",
    category: "Accessories",
    price: 4500,
    quantity: 1,
    totalAmount: 4500,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Debit / Credit Card",
    orderStatus: "In Transit",
    orderDate: new Date("2026-11-18T15:10:00Z"),
    createdAt: new Date("2026-11-18T15:10:00Z")
  },
  {
    orderId: "ORD_940250",
    userId: "demo_user",
    productName: "Omega-3 Fish Oil Triple Strength",
    category: "Vitamins",
    price: 2800,
    quantity: 2,
    totalAmount: 5600,
    shippingAddress: "Hostel 4, FAST-NUCES Campus, Islamabad",
    paymentMethod: "Cash on Delivery",
    orderStatus: "Confirmed",
    orderDate: new Date("2026-11-22T18:00:00Z"),
    createdAt: new Date("2026-11-22T18:00:00Z")
  }
];

targetDb.orders.insertMany(ordersList);
print(`Inserted ${ordersList.length} orders across multiple statuses.`);

print(`\n====================================================`);
print(` All Massive Sample Data Loaded Successfully into liftlog_db!`);
print(`====================================================`);
