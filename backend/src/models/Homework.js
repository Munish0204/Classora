const mongoose = require("mongoose");

const homeworkSchema = new mongoose.Schema(
	{
		teacherId: {
			type: mongoose.Schema.Types.ObjectId,
			ref: "User",
			required: true,
		},
		className: { type: String, required: true, trim: true },
		subject: { type: String, required: true, trim: true },
		title: { type: String, required: true, trim: true },
		description: { type: String, required: true, trim: true },
		dueDate: { type: Date, required: true },
		attachment: {
			name: { type: String, default: "" },
			path: { type: String, default: "" },
			mimeType: { type: String, default: "" },
		},
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Homework", homeworkSchema);
