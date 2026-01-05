const express = require("express");
const router = express.Router();
const adviceController = require("../controllers/advice.controller");
const { authenticateToken } = require("../middleware/auth");

// Semua routes memerlukan authentication
router.use(authenticateToken);

// GET HEALTH ADVICE
router.get("/", adviceController.getHealthAdvice);

module.exports = router;




