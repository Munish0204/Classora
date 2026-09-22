const mongoose = require("mongoose");

const leaveSchema = new mongoose.Schema(
    {
        requestedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        fromDate: { type: Date, required: true },
        toDate: { type: Date, required: true },
        reason: { type: String, required: true, trim: true },
        reviewedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User" },
        reviewComment: { type: String, default: "" },
        status: { type: String, enum: ["pending", "approved", "rejected"], default: "pending" },
    },
    { timestamps: true }
);

module.exports = mongoose.model("Leave", leaveSchema);