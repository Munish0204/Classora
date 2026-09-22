const mongoose = require("mongoose");

const feePaymentSchema = new mongoose.Schema(
    {
        fee: { type: mongoose.Schema.Types.ObjectId, ref: "Fee", required: true },
        student: { type: mongoose.Schema.Types.ObjectId, ref: "Student", required: true },
        amount: { type: Number, required: true, min: 0 },
        paymentMethod: { type: String, enum: ["cash", "card", "bank_transfer", "online"], required: true },
        transactionId: { type: String, trim: true },
        paidAt: { type: Date, default: Date.now },
        status: { type: String, enum: ["pending", "completed", "failed", "refunded"], default: "completed" },
    },
    { timestamps: true }
);

feePaymentSchema.index({ transactionId: 1 }, { unique: true, sparse: true });

module.exports = mongoose.model("FeePayment", feePaymentSchema);