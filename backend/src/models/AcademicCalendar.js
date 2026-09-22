const mongoose = require("mongoose");

const academicCalendarSchema = new mongoose.Schema(
    {
        title: { type: String, required: true, trim: true },
        description: { type: String, default: "" },
        startDate: { type: Date, required: true },
        endDate: { type: Date, required: true },
        type: { type: String, enum: ["holiday", "exam", "event", "term", "other"], default: "other" },
        school: { type: mongoose.Schema.Types.ObjectId, ref: "School" },
        createdBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
    },
    { timestamps: true }
);

module.exports = mongoose.model("AcademicCalendar", academicCalendarSchema);