const express = require("express");
const router = express.Router();
const authController = require("../controllers/authController");
const { requireAuth, authRateLimiter } = require("../middleware/authMiddleware");

router.post("/register", authRateLimiter, authController.register);
router.post("/login", authRateLimiter, authController.login);
router.post("/logout", requireAuth, authController.logout);
router.get("/me", requireAuth, authController.getMe);
router.put("/change-password", requireAuth, authController.changePassword);

module.exports = router;
