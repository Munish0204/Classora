const mongoose = require("mongoose");

const feeSchema = new mongoose.Schema(
	{
		student: { type: mongoose.Schema.Types.ObjectId, ref: "Student", required: true },
		title: { type: String, required: true, trim: true },
		amount: { type: Number, required: true, min: 0 },
		dueDate: { type: Date, required: true },
		paidAmount: { type: Number, default: 0, min: 0 },
		status: { type: String, enum: ["pending", "partial", "paid", "overdue"], default: "pending" },
	},
	{ timestamps: true }
);

module.exports = mongoose.model("Fee", feeSchema);
