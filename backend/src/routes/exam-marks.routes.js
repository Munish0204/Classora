const express = require("express");
const mongoose = require("mongoose");
const authMiddleware = require("../middleware/auth.middleware");
const ExamMark = require("../models/ExamMark");
const User = require("../models/User");

const router = express.Router();

const normalizeClassName = (value) =>
    String(value || "")
        .trim()
        .toUpperCase()
        .replace(/^CLASS\s*/, "")
        .replace(/\s+/g, "");

router.use(authMiddleware);

router.get("/", async (req, res, next) => {
    try {
        if (req.user.role !== "teacher" && req.user.role !== "admin") {
            return res.status(403).json({
                success: false,
                message: "Only teachers and admins can view class results",
            });
        }

        const { className, subject, examName } = req.query;
        if (!className || !subject || !examName) {
            return res.status(400).json({
                success: false,
                message: "Class, subject, and exam are required",
            });
        }

        const marks = await ExamMark.find({ className, subject, examName })
            .sort({ rollNumber: 1 })
            .lean();

        return res.json({ success: true, marks });
    } catch (error) {
        return next(error);
    }
});

router.get("/mine", async (req, res, next) => {
    try {
        if (req.user.role !== "student") {
            return res.status(403).json({ success: false, message: "Students only" });
        }

        const marks = await ExamMark.find({ student: req.user.id })
            .sort({ createdAt: -1, subject: 1 })
            .lean();

        return res.json({ success: true, marks });
    } catch (error) {
        return next(error);
    }
});

router.post("/", async (req, res, next) => {
    try {
        if (req.user.role !== "teacher" && req.user.role !== "admin") {
            return res.status(403).json({
                success: false,
                message: "Only teachers and admins can save exam marks",
            });
        }

        const { className, subject, examName, marks } = req.body;
        if (!className || !subject || !examName || !Array.isArray(marks)) {
            return res.status(400).json({
                success: false,
                message: "Class, subject, exam, and marks are required",
            });
        }

        const maxMarks = Number(req.body.maxMarks);
        if (!Number.isFinite(maxMarks) || maxMarks <= 0) {
            return res.status(400).json({ success: false, message: "Invalid maximum mark" });
        }

        const studentIds = marks.map((mark) => mark.studentId);
        if (studentIds.some((id) => !mongoose.isValidObjectId(id))) {
            return res.status(400).json({ success: false, message: "Invalid student" });
        }

        const students = await User.find({ _id: { $in: studentIds }, role: "student" })
            .select("_id name className section rollNumber")
            .lean();
        const studentsById = new Map(students.map((student) => [String(student._id), student]));
        const expectedClass = normalizeClassName(className);

        for (const mark of marks) {
            const student = studentsById.get(String(mark.studentId));
            const storedClass = normalizeClassName(student?.className);
            const actualClass = storedClass.includes("-")
                ? storedClass
                : `${storedClass}-${normalizeClassName(student?.section)}`;
            const obtained = Number(mark.marksObtained);

            if (!student || actualClass !== expectedClass) {
                return res.status(400).json({
                    success: false,
                    message: "A selected student does not belong to this class",
                });
            }
            if (!Number.isFinite(obtained) || obtained < 0 || obtained > maxMarks) {
                return res.status(400).json({ success: false, message: "Invalid student mark" });
            }
        }

        await ExamMark.deleteMany({
            className,
            subject,
            examName,
            student: { $nin: studentIds },
        });

        if (marks.length > 0) {
            await ExamMark.bulkWrite(marks.map((mark) => {
                const student = studentsById.get(String(mark.studentId));
                return {
                    updateOne: {
                        filter: {
                            student: student._id,
                            className,
                            subject,
                            examName,
                        },
                        update: {
                            $set: {
                                studentName: student.name,
                                rollNumber: student.rollNumber || "",
                                marksObtained: Number(mark.marksObtained),
                                maxMarks,
                                updatedBy: req.user.id,
                            },
                        },
                        upsert: true,
                    },
                };
            }));
        }

        return res.json({ success: true, message: "Exam marks saved" });
    } catch (error) {
        return next(error);
    }
});

module.exports = router;