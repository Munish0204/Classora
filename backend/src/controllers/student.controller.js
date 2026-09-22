const User = require("../models/User");
const Student = require("../models/Student");
const attendanceService = require("../services/attendance.service");
const resultService = require("../services/result.service");
const feeService = require("../services/fee.service");

const getProfile = async (req, res, next) => {
    try {
        const user = await User.findById(req.user.id).select("-password");
        const student = await Student.findOne({ user: req.user.id })
            .populate("school classId section parent");
        res.json({ success: true, user, student });
    } catch (error) {
        next(error);
    }
};

const getDashboard = async (req, res, next) => {
    try {
        const student = await Student.findOne({ user: req.user.id });
        if (!student) return res.status(404).json({ success: false, message: "Student profile not found" });

        const [attendance, results, fees] = await Promise.all([
            attendanceService.getStudentAttendance(student._id),
            resultService.getStudentResults(student._id),
            feeService.getStudentFees(student._id),
        ]);

        res.json({ success: true, data: { student, attendance, results, fees } });
    } catch (error) {
        next(error);
    }
};

module.exports = { getProfile, getDashboard };