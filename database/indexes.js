/**
 * LiftLog - Database Indexes Script
 * Database: liftlog_db
 * 
 * Demonstrates:
 * 1. Single-field indexes (users.userId, exercises.name, exercises.muscleGroup)
 * 2. Compound indexes (workouts: { userId: 1, date: -1 }, body_progress: { userId: 1, date: -1 })
 * 3. Multikey indexes on nested arrays (workouts: { "exercises.name": 1 }, workouts: { "exercises.muscleGroup": 1 })
 * 4. Unique compound index (personal_records: { userId: 1, exerciseName: 1 })
 * 
 * Usage:
 *   mongosh liftlog_db indexes.js
 */

const targetDb = db.getSiblingDB("liftlog_db");

print(`====================================================`);
print(` Creating Indexes for liftlog_db`);
print(`====================================================`);

// 1. Users Collection
targetDb.users.createIndex({ userId: 1 }, { unique: true, name: "idx_users_userId_unique" });
print(`Created unique index on users.userId`);

// 2. Exercises Collection
targetDb.exercises.createIndex({ name: 1 }, { unique: true, name: "idx_exercises_name_unique" });
targetDb.exercises.createIndex({ muscleGroup: 1 }, { name: "idx_exercises_muscleGroup" });
print(`Created indexes on exercises (name unique, muscleGroup)`);

// 3. Workouts Collection
// Compound Index: userId + date descending for user history queries
targetDb.workouts.createIndex({ userId: 1, date: -1 }, { name: "idx_workouts_userId_date" });

// Multikey Index on nested array field: exercises.name
targetDb.workouts.createIndex({ "exercises.name": 1 }, { name: "idx_workouts_exercises_name" });

// Multikey Index on nested array field: exercises.muscleGroup
targetDb.workouts.createIndex({ "exercises.muscleGroup": 1 }, { name: "idx_workouts_exercises_muscleGroup" });
print(`Created compound & multikey indexes on workouts`);

// 4. Personal Records Collection
// Unique Compound Index: userId + exerciseName
targetDb.personal_records.createIndex(
  { userId: 1, exerciseName: 1 },
  { unique: true, name: "idx_pr_userId_exerciseName_unique" }
);
print(`Created unique compound index on personal_records`);

// 5. Body Progress Collection
// Compound Index: userId + date descending
targetDb.body_progress.createIndex({ userId: 1, date: -1 }, { name: "idx_body_progress_userId_date" });
print(`Created compound index on body_progress`);

// 6. Nutrition Collection
targetDb.nutrition.createIndex({ userId: 1 }, { unique: true, name: "idx_nutrition_userId_unique" });
print(`Created unique index on nutrition`);

// 7. Store Collection
targetDb.store.createIndex({ name: 1 }, { name: "idx_store_name" });
targetDb.store.createIndex({ category: 1, price: 1 }, { name: "idx_store_category_price" });
targetDb.store.createIndex({ rating: -1 }, { name: "idx_store_rating" });
// Multikey index on tags array
targetDb.store.createIndex({ tags: 1 }, { name: "idx_store_tags_multikey" });
print(`Created indexes on store (name, category+price compound, rating, tags multikey)`);

// 8. Orders Collection
targetDb.orders.createIndex({ userId: 1, orderDate: -1 }, { name: "idx_orders_userId_date" });
targetDb.orders.createIndex({ orderId: 1 }, { unique: true, name: "idx_orders_orderId_unique" });
print(`Created indexes on orders (userId + orderDate compound, orderId unique)`);

print(`\nAll indexes successfully created.`);
