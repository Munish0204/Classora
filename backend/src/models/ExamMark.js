const mongoose = require("mongoose");

const examMarkSchema = new mongoose.Schema(
    {
        student: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        className: { type: String, required: true, trim: true },
        subject: { type: String, required: true, trim: true },
        examName: { type: String, required: true, trim: true },
        studentName: { type: String, required: true, trim: true },
        rollNumber: { type: String, required: true, trim: true },
        marksObtained: { type: Number, required: true, min: 0 },
        maxMarks: { type: Number, required: true, min: 1 },
        updatedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User" },
    },
    { timestamps: true }
);

examMarkSchema.index(
    { student: 1, className: 1, subject: 1, examName: 1 },
    { unique: true }
);

module.exports = mongoose.model("ExamMark", examMarkSchema);