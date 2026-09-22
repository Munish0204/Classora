const mongoose = require("mongoose");

const adminSchema = new mongoose.Schema(
	{
		user: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, unique: true },
		employeeId: { type: String, required: true, unique: true, trim: true },
		school: { type: mongoose.Schema.Types.ObjectId, ref: "School" },
		permissions: [{ type: String, trim: true }],
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Admin", adminSchema);
