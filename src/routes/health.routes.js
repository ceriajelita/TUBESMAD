const express = require("express");
const router = express.Router();
const healthController = require("../controllers/health.controller");
const { authenticateToken } = require("../middleware/auth");

// Semua routes memerlukan authentication
router.use(authenticateToken);

// CREATE RECORD
router.post("/", healthController.createRecord);

// GET MY RECORDS (records dari user yang login)
router.get("/", healthController.getMyRecords);

// GET CHART DATA
router.get("/charts", healthController.getChartData);

// GET RECORD BY ID
router.get("/:id", healthController.getRecordById);

// UPDATE RECORD
router.put("/:id", healthController.updateRecord);

// DELETE RECORD
router.delete("/:id", healthController.deleteRecord);

module.exports = router;
