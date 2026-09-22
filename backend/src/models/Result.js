const mongoose = require("mongoose");

const resultSchema = new mongoose.Schema(
	{
		student: { type: mongoose.Schema.Types.ObjectId, ref: "Student", required: true },
		exam: { type: mongoose.Schema.Types.ObjectId, ref: "Exam", required: true },
		totalMarks: { type: Number, required: true, min: 0 },
		obtainedMarks: { type: Number, required: true, min: 0 },
		percentage: { type: Number, required: true, min: 0, max: 100 },
		grade: { type: String, default: "" },
		rank: { type: Number, min: 1 },
	},
	{ timestamps: true }
);

resultSchema.index({ student: 1, exam: 1 }, { unique: true });

module.exports = mongoose.model("Result", resultSchema);
