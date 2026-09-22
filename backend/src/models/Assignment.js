const mongoose = require("mongoose");

const assignmentSchema = new mongoose.Schema(
	{
		title: { type: String, required: true, trim: true },
		description: { type: String, default: "" },
		subject: { type: mongoose.Schema.Types.ObjectId, ref: "Subject", required: true },
		classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class", required: true },
		assignedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
		dueDate: { type: Date, required: true },
		attachmentUrl: { type: String, default: "" },
		status: { type: String, enum: ["draft", "published", "closed"], default: "published" },
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Assignment", assignmentSchema);
