/**
 * LiftLog - Database Connection Configuration
 * Uses official MongoDB Node.js native driver
 */

const { MongoClient } = require("mongodb");
require("dotenv").config();

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017";
const dbName = process.env.DB_NAME || "liftlog_db";

let client = null;
let db = null;

async function connectDB() {
  if (db) return db;

  try {
    client = new MongoClient(uri);
    await client.connect();
    db = client.db(dbName);
    console.log(`Connected to MongoDB: ${dbName} at ${uri}`);
    return db;
  } catch (error) {
    console.error("Failed to connect to MongoDB:", error.message);
    process.exit(1);
  }
}

function getDb() {
  if (!db) {
    throw new Error("Database not initialized. Call connectDB first.");
  }
  return db;
}

function getCollection(name) {
  return getDb().collection(name);
}

module.exports = {
  connectDB,
  getDb,
  getCollection
};
