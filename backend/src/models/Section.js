const mongoose = require("mongoose");

const sectionSchema = new mongoose.Schema(
    {
        name: { type: String, required: true, trim: true },
        classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class", required: true },
        classTeacher: { type: mongoose.Schema.Types.ObjectId, ref: "Teacher" },
        academicYear: { type: String, required: true, trim: true },
        capacity: { type: Number, min: 1, default: 40 },
    },
    { timestamps: true }
);

sectionSchema.index({ classId: 1, name: 1, academicYear: 1 }, { unique: true });

module.exports = mongoose.model("Section", sectionSchema);