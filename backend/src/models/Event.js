const mongoose = require("mongoose");

const eventSchema = new mongoose.Schema(
	{
		title: { type: String, required: true, trim: true },
		description: { type: String, default: "" },
		startAt: { type: Date, required: true },
		endAt: { type: Date, required: true },
		location: { type: String, default: "" },
		createdBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
		audience: [{ type: String, enum: ["student", "teacher", "parent", "admin"] }],
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Event", eventSchema);
