const express = require("express");
const router = express.Router();
const storeController = require("../controllers/storeController");

// Important: put specific routes BEFORE parameterized routes
router.get("/categories/summary", storeController.getCategorySummary);
router.get("/budget-plan/:budget", storeController.getBudgetPlan);
router.get("/", storeController.getProducts);
router.get("/:id", storeController.getProductById);
router.post("/", storeController.createProduct);
router.put("/:id", storeController.updateProduct);
router.delete("/:id", storeController.deleteProduct);

module.exports = router;
