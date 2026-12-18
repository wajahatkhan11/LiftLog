/**
 * LiftLog - Main Express REST API Server
 * Versioned (/api/v1/*) SDK-friendly API with JWT authentication, bcrypt hashing, and MongoDB.
 */

require("dotenv").config();
const express = require("express");
const cors = require("cors");
const { connectDB, getCollection } = require("./config/db");

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json({ limit: "1mb" }));

// Safe request logger (never logs request bodies / passwords)
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl}`);
  next();
});

// Health check endpoints (public)
const healthHandler = (req, res) => {
  res.json({
    success: true,
    status: "healthy",
    application: "LiftLog REST API",
    version: "1.0.0",
    database: "MongoDB (liftlog_db)",
    timestamp: new Date().toISOString()
  });
};
app.get("/api/health", healthHandler);
app.get("/api/v1/health", healthHandler);

// Route modules
const authRoutes = require("./routes/authRoutes");
const userRoutes = require("./routes/userRoutes");
const foodRoutes = require("./routes/foodRoutes");
const nutritionRoutes = require("./routes/nutritionRoutes");
const workoutRoutes = require("./routes/workoutRoutes");
const exerciseRoutes = require("./routes/exerciseRoutes");
const prRoutes = require("./routes/prRoutes");
const bodyProgressRoutes = require("./routes/bodyProgressRoutes");
const statsRoutes = require("./routes/statsRoutes");
const storeRoutes = require("./routes/storeRoutes");
const orderRoutes = require("./routes/orderRoutes");

// Versioned SDK-friendly routes (/api/v1/*)
app.use("/api/v1/auth", authRoutes);
app.use("/api/v1/users", userRoutes);
app.use("/api/v1/foods", foodRoutes);
app.use("/api/v1/nutrition", nutritionRoutes);
app.use("/api/v1/workouts", workoutRoutes);
app.use("/api/v1/exercises", exerciseRoutes);
app.use("/api/v1/prs", prRoutes);
app.use("/api/v1/progress", bodyProgressRoutes);
app.use("/api/v1/stats", statsRoutes);
app.use("/api/v1/store", storeRoutes);
app.use("/api/v1/orders", orderRoutes);

// Backwards-compatible aliases (/api/*)
app.use("/api/auth", authRoutes);
app.use("/api/user", userRoutes);
app.use("/api/foods", foodRoutes);
app.use("/api/nutrition", nutritionRoutes);
app.use("/api/workouts", workoutRoutes);
app.use("/api/exercises", exerciseRoutes);
app.use("/api/prs", prRoutes);
app.use("/api/body-progress", bodyProgressRoutes);
app.use("/api/stats", statsRoutes);
app.use("/api/store", storeRoutes);
app.use("/api/orders", orderRoutes);

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: "Route not found" });
});

// Central Error Handler (never leaks stack traces or raw DB internals)
app.use((err, req, res, next) => {
  console.error("Unhandled Server Error:", err);
  res.status(500).json({
    success: false,
    message: "An unexpected server error occurred."
  });
});

async function ensureCriticalIndexes() {
  try {
    await getCollection("users").createIndex({ email: 1 }, { unique: true, name: "idx_users_email_unique" });
    await getCollection("food_products").createIndex({ productId: 1 }, { unique: true, name: "idx_food_products_productId" });
    await getCollection("food_products").createIndex(
      { barcode: 1 },
      { unique: true, partialFilterExpression: { barcode: { $type: "string" } }, name: "idx_food_products_barcode" }
    );
    await getCollection("food_products").createIndex({ productName: 1 }, { name: "idx_food_products_name" });
    await getCollection("food_logs").createIndex({ userId: 1, dateString: -1 }, { name: "idx_food_logs_userId_date" });
    await getCollection("workouts").createIndex({ userId: 1, date: -1 }, { name: "idx_workouts_userId_date" });
    await getCollection("revoked_tokens").createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0, name: "idx_revoked_tokens_ttl" });
  } catch (err) {
    console.warn("Index initialization notice:", err.message);
  }
}

async function startServer() {
  try {
    await connectDB();
    await ensureCriticalIndexes();
    app.listen(PORT, "0.0.0.0", () => {
      console.log(`===============================================`);
      console.log(` LiftLog API v1 is running on port ${PORT}`);
      console.log(` Local:   http://localhost:${PORT}`);
      console.log(` Health:  http://localhost:${PORT}/api/v1/health`);
      console.log(`===============================================`);
    });
  } catch (error) {
    console.error("Server startup failed:", error);
    process.exit(1);
  }
}

startServer();
