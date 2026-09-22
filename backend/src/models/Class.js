const mongoose = require("mongoose");

const classSchema = new mongoose.Schema(
	{
		name: { type: String, required: true, trim: true },
		grade: { type: Number, required: true, min: 1 },
		school: { type: mongoose.Schema.Types.ObjectId, ref: "School", required: true },
		academicYear: { type: String, required: true, trim: true },
		sections: [{ type: mongoose.Schema.Types.ObjectId, ref: "Section" }],
	},
	{ timestamps: true }
);

classSchema.index({ school: 1, grade: 1, academicYear: 1 }, { unique: true });

module.exports = mongoose.model("Class", classSchema);
