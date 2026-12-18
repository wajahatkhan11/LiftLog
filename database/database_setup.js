/**
 * LiftLog - Database Setup Script
 * Database: liftlog_db
 * 
 * Usage:
 *   mongosh liftlog_db database_setup.js
 */

const dbName = "liftlog_db";
const targetDb = db.getSiblingDB(dbName);

print(`====================================================`);
print(` Initializing database: ${dbName}`);
print(`====================================================`);

// Drop existing collections to ensure a clean state
const collections = [
  "users",
  "exercises",
  "workouts",
  "personal_records",
  "nutrition",
  "body_progress",
  "store",
  "orders"
];

collections.forEach(colName => {
  if (targetDb.getCollectionNames().includes(colName)) {
    targetDb.getCollection(colName).drop();
    print(`Dropped existing collection: ${colName}`);
  }
});

// Create collections
collections.forEach(colName => {
  targetDb.createCollection(colName);
  print(`Created collection: ${colName}`);
});

print(`\nDatabase setup completed successfully!`);
print(`Collections initialized: ${targetDb.getCollectionNames().join(", ")}`);

