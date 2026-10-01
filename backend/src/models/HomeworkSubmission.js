const mongoose = require("mongoose");

const homeworkSubmissionSchema = new mongoose.Schema(
    {
        homework: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "Homework",
            required: true,
        },
        student: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "User",
            required: true,
        },
        answer: { type: String, required: true, trim: true },
        submittedAt: { type: Date, default: Date.now },
        status: { type: String, enum: ["submitted", "graded"], default: "submitted" },
        feedback: { type: String, default: "" },
        marks: { type: Number, min: 0 },
    },
    { timestamps: true }
);

homeworkSubmissionSchema.index({ homework: 1, student: 1 }, { unique: true });

module.exports = mongoose.model("HomeworkSubmission", homeworkSubmissionSchema);