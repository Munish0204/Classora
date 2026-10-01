const mongoose = require("mongoose");

const studyMaterialSchema = new mongoose.Schema(
    {
        title: { type: String, required: true, trim: true },
        description: { type: String, default: "" },
        subject: { type: mongoose.Schema.Types.ObjectId, ref: "Subject" },
        classId: { type: mongoose.Schema.Types.ObjectId, ref: "Class" },
        className: { type: String, required: true, trim: true },
        section: { type: String, required: true, uppercase: true, trim: true },
        subjectName: { type: String, required: true, trim: true },
        chapter: { type: String, default: "", trim: true },
        uploadedBy: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true },
        fileUrl: { type: String, required: true },
        fileName: { type: String, required: true, trim: true },
        storedFileName: { type: String, required: true, unique: true },
        fileType: { type: String, default: "" },
        isPublished: { type: Boolean, default: true },
    },
    { timestamps: true }
);

studyMaterialSchema.index({ uploadedBy: 1, className: 1, section: 1, subjectName: 1 });

module.exports = mongoose.model("StudyMaterial", studyMaterialSchema);