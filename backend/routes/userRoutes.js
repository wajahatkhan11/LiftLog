const express = require("express");
const router = express.Router();
const userController = require("../controllers/userController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", requireAuth, userController.getUserProfile);
router.put("/", requireAuth, userController.updateUserProfile);
router.get("/profile", requireAuth, userController.getUserProfile);
router.put("/profile", requireAuth, userController.updateUserProfile);

module.exports = router;
