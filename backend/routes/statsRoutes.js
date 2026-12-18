const express = require("express");
const router = express.Router();
const statsController = require("../controllers/statsController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/summary", requireAuth, statsController.getSummary);
router.get("/muscle-groups", requireAuth, statsController.getMuscleGroupStats);
router.get("/weekly", requireAuth, statsController.getWeeklyStats);
router.get("/monthly", requireAuth, statsController.getMonthlyStats);
router.get("/top-exercises", requireAuth, statsController.getTopExercises);

module.exports = router;
