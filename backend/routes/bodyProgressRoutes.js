const express = require("express");
const router = express.Router();
const bodyProgressController = require("../controllers/bodyProgressController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", requireAuth, bodyProgressController.getBodyProgress);
router.post("/", requireAuth, bodyProgressController.createBodyProgress);
router.delete("/:id", requireAuth, bodyProgressController.deleteBodyProgress);

module.exports = router;
