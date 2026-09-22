const mongoose = require("mongoose");

const examSchema = new mongoose.Schema(
	{
		name: { type: String, required: true, trim: true },
		term: { type: String, required: true, trim: true },
		classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class", required: true },
		startDate: { type: Date, required: true },
		endDate: { type: Date, required: true },
		status: { type: String, enum: ["scheduled", "ongoing", "completed"], default: "scheduled" },
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Exam", examSchema);
