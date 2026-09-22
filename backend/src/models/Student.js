const mongoose = require("mongoose");

const studentSchema = new mongoose.Schema(
	{
		user: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, unique: true },
		admissionNumber: { type: String, required: true, unique: true, trim: true },
		school: { type: mongoose.Schema.Types.ObjectId, ref: "School" },
		classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class" },
		section: { type: mongoose.Schema.Types.ObjectId, ref: "Section" },
		parent: { type: mongoose.Schema.Types.ObjectId, ref: "Parent" },
		dateOfBirth: Date,
		admissionDate: { type: Date, default: Date.now },
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Student", studentSchema);
