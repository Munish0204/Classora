const mongoose = require("mongoose");

const studyMaterialSchema = new mongoose.Schema(
    {
        title: { type: String, required: true, trim: true },
        description: { type: String, default: "" },
        subject: { type: mongoose.Schema.Types.ObjectId, ref: "Subject" },
        classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class" },
        uploadedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        fileUrl: { type: String, required: true },
        fileType: { type: String, default: "" },
        isPublished: { type: Boolean, default: true },
    },
    { timestamps: true }
);

module.exports = mongoose.model("StudyMaterial", studyMaterialSchema);