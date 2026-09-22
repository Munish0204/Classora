const express = require("express");

const router = express.Router();

const {
  saveAttendance,
  getAttendance,
  getAttendanceReport,
  getStudentAttendance,
} = require("../controllers/attendanceController");

const authMiddleware = require("../middleware/auth.middleware");

// Save / Update
router.post(
  "/",
  authMiddleware,
  saveAttendance
);

// Get attendance
router.get(
  "/",
  authMiddleware,
  getAttendance
);

router.get(
  "/report",
  authMiddleware,
  getAttendanceReport
);

router.get(
  "/student",
  authMiddleware,
  getStudentAttendance
);

module.exports = router;