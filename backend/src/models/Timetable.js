const mongoose = require("mongoose");

const timetableSchema = new mongoose.Schema(
	{
		classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class", required: true },
		dayOfWeek: { type: Number, required: true, min: 1, max: 7 },
		period: { type: Number, required: true, min: 1 },
		subject: { type: mongoose.Schema.Types.ObjectId, ref: "Subject", required: true },
		teacher: { type: mongoose.Schema.Types.ObjectId, ref: "Teacher" },
		room: { type: String, default: "" },
		startsAt: { type: String, required: true },
		endsAt: { type: String, required: true },
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Timetable", timetableSchema);
