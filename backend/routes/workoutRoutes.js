const express = require("express");
const router = express.Router();
const workoutController = require("../controllers/workoutController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", requireAuth, workoutController.getWorkouts);
router.get("/:id", requireAuth, workoutController.getWorkoutById);
router.post("/", requireAuth, workoutController.createWorkout);
router.put("/:id", requireAuth, workoutController.updateWorkout);
router.delete("/:id", requireAuth, workoutController.deleteWorkout);

module.exports = router;
