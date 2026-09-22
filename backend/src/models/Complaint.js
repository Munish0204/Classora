const mongoose = require("mongoose");

const complaintSchema = new mongoose.Schema(
    {
        submittedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        subject: { type: String, required: true, trim: true },
        description: { type: String, required: true, trim: true },
        assignedTo: { type: mongoose.Schema.Types.ObjectId, ref: "User" },
        resolution: { type: String, default: "" },
        status: { type: String, enum: ["open", "in_progress", "resolved", "closed"], default: "open" },
    },
    { timestamps: true }
);

module.exports = mongoose.model("Complaint", complaintSchema);