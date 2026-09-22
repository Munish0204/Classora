const mongoose = require("mongoose");

const notificationSchema = new mongoose.Schema(
	{
		recipient: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
		title: { type: String, required: true, trim: true },
		message: { type: String, required: true },
		type: { type: String, default: "general" },
		readAt: Date,
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Notification", notificationSchema);
