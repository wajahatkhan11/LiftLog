/**
 * LiftLog - MongoDB Data Exporter for MongoDB Compass
 * Exports all 8 collections into structured, pretty-printed JSON files
 * ready for viewing or importing directly into MongoDB Compass.
 *
 * Output Folder: database/compass_data/
 *
 * Usage:
 *   node export_for_compass.js
 */

const path = require("path");
const { MongoClient } = require(path.join(__dirname, "../backend/node_modules/mongodb"));
const fs = require("fs");

const uri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017";
const dbName = "liftlog_db";
const outputDir = path.join(__dirname, "compass_data");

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

async function exportForCompass() {
  const client = new MongoClient(uri);

  try {
    await client.connect();
    console.log(`Connected to MongoDB: ${dbName}`);

    if (!fs.existsSync(outputDir)) {
      fs.mkdirSync(outputDir, { recursive: true });
      console.log(`Created directory: ${outputDir}`);
    }

    const db = client.db(dbName);
    let totalDocs = 0;

    for (const colName of collections) {
      const data = await db.collection(colName).find({}).toArray();
      const filePath = path.join(outputDir, `${colName}.json`);

      fs.writeFileSync(filePath, JSON.stringify(data, null, 2), "utf8");
      console.log(`✓ Exported ${data.length.toString().padStart(2, " ")} documents -> ${colName}.json`);
      totalDocs += data.length;
    }

    console.log(`\n======================================================`);
    console.log(` COMPASS EXPORT COMPLETE: ${totalDocs} total documents`);
    console.log(` Folder: ${outputDir}`);
    console.log(`======================================================`);
  } catch (error) {
    console.error("Export error:", error.message);
  } finally {
    await client.close();
  }
}

exportForCompass();
