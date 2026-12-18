const express = require("express");
const router = express.Router();
const exerciseController = require("../controllers/exerciseController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", exerciseController.getExercises);
router.post("/", requireAuth, exerciseController.createExercise);
router.put("/:id", requireAuth, exerciseController.updateExercise);

module.exports = router;
