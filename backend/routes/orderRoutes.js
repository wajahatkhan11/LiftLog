const express = require("express");
const router = express.Router();
const orderController = require("../controllers/orderController");
const { requireAuth } = require("../middleware/authMiddleware");

router.post("/", requireAuth, orderController.createOrder);
router.get("/", requireAuth, orderController.getUserOrders);

module.exports = router;
