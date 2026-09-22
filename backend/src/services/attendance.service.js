const Attendance = require("../models/Attendance");

const getStudentAttendance = (studentId, filters = {}) =>
    Attendance.find({ student: studentId, ...filters })
        .populate("classId", "name grade")
        .sort({ date: -1 });

const markAttendance = (payload) => Attendance.findOneAndUpdate(
    { student: payload.student, date: payload.date },
    payload,
    { new: true, upsert: true, runValidators: true }
);

module.exports = { getStudentAttendance, markAttendance };