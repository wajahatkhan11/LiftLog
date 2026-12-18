const express = require("express");
const router = express.Router();
const nutritionController = require("../controllers/nutritionController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", requireAuth, nutritionController.getNutrition);
router.post("/calculate", requireAuth, nutritionController.calculateNutrition);
router.post("/budget-plan", requireAuth, nutritionController.getBudgetPlan);

// Daily Food Log & History endpoints
router.get("/daily", requireAuth, nutritionController.getDailyNutrition);
router.get("/history", requireAuth, nutritionController.getNutritionHistory);
router.post("/entries", requireAuth, nutritionController.addFoodEntry);
router.put("/entries/:id", requireAuth, nutritionController.updateFoodEntry);
router.delete("/entries/:id", requireAuth, nutritionController.deleteFoodEntry);

module.exports = router;
