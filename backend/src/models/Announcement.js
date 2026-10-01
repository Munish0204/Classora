const mongoose = require("mongoose");

const announcementSchema = new mongoose.Schema(
    {
        title: { type: String, required: true, trim: true },
        message: { type: String, required: true, trim: true },
        targetClasses: [{
            _id: false,
            className: { type: String, required: true, trim: true },
            section: { type: String, required: true, uppercase: true, trim: true },
        }],
        sendToAll: { type: Boolean, default: false },
        attachmentUrl: { type: String, default: null },
        attachmentName: { type: String, default: null },
        createdBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        createdByName: { type: String, required: true, trim: true },
        status: { type: String, enum: ["published", "draft"], default: "published" },
    },
    { timestamps: true }
);

announcementSchema.index({ status: 1, sendToAll: 1, createdAt: -1 });

module.exports = mongoose.model("Announcement", announcementSchema);