const express = require("express");
const router = express.Router();
const prController = require("../controllers/prController");
const { requireAuth } = require("../middleware/authMiddleware");

router.get("/", requireAuth, prController.getPersonalRecords);
router.post("/sync", requireAuth, prController.syncPersonalRecords);
router.get("/:exercise", requireAuth, prController.getPersonalRecordByExercise);

module.exports = router;
