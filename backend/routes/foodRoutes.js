const express = require("express");
const router = express.Router();
const foodController = require("../controllers/foodController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/search", foodController.searchFoods);
router.get("/categories", foodController.getCategories);
router.get("/barcode/:code", foodController.getFoodByBarcode);
router.get("/:productId", foodController.getFoodById);
router.post("/", requireAuth, foodController.createCustomFood);

module.exports = router;
