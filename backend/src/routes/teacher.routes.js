const express = require("express");
const authMiddleware = require("../middleware/auth.middleware");
const {
	registerTeacher,
	loginTeacher,
	getTeacherProfile,
	getDashboard,
} = require("../controllers/teacher.controller");

const router = express.Router();

router.post("/register", registerTeacher);
router.post("/login", loginTeacher);

router.use(authMiddleware);
router.get("/profile", getTeacherProfile);
router.get("/dashboard", getDashboard);

module.exports = router;
