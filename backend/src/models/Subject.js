const mongoose = require("mongoose");

const subjectSchema = new mongoose.Schema(
	{
		name: { type: String, required: true, trim: true },
		code: { type: String, required: true, uppercase: true, trim: true },
		classes: [{ type: mongoose.Schema.Types.ObjectId, ref: "Class" }],
		teachers: [{ type: mongoose.Schema.Types.ObjectId, ref: "Teacher" }],
		description: { type: String, default: "" },
	},
	{ timestamps: true }
);

subjectSchema.index({ code: 1 }, { unique: true });

module.exports = mongoose.model("Subject", subjectSchema);
