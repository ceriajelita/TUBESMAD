const express = require("express");
const router = express.Router();
const userController = require("../controllers/user.controller");
const { authenticateToken } = require("../middleware/auth");

// REGISTER
router.post("/register", userController.register);

// LOGIN
router.post("/login", userController.login);

// GET PROFILE (requires authentication)
router.get("/profile", authenticateToken, userController.getProfile);

module.exports = router;
