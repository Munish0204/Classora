const Result = require("../models/Result");

const getStudentResults = (studentId) =>
    Result.find({ student: studentId })
        .populate("exam", "name term startDate")
        .sort({ createdAt: -1 });

const saveResult = (payload) => Result.findOneAndUpdate(
    { student: payload.student, exam: payload.exam },
    payload,
    { new: true, upsert: true, runValidators: true }
);

module.exports = { getStudentResults, saveResult };