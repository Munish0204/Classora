const express = require("express");

const Homework = require("../models/Homework");
const HomeworkSubmission = require("../models/HomeworkSubmission");
const User = require("../models/User");
const authMiddleware = require("../middleware/auth.middleware");
const upload = require("../middleware/upload.middleware");

const router = express.Router();

router.post(
	"/",
	authMiddleware,
	upload.single("attachment"),
	async (req, res) => {
		try {
			const {
				className,
				subject,
				title,
				description,
				dueDate,
			} = req.body;

			if (!className || !subject || !title || !description || !dueDate) {
				return res.status(400).json({
					success: false,
					message: "Class, subject, title, description and due date are required",
				});
			}

			const homework = await Homework.create({
				teacherId: req.user.id,
				className,
				subject,
				title,
				description,
				dueDate,
				attachment: req.file
					? {
							name: req.file.originalname,
							mimeType: req.file.mimetype,
						}
					: undefined,
			});

			return res.status(201).json({
				success: true,
				message: "Homework assigned successfully",
				homework,
			});
		} catch (error) {
			console.error("Create homework error:", error);
			return res.status(500).json({
				success: false,
				message: "Failed to create homework",
			});
		}
	}
);

router.get(
	"/student",
	authMiddleware,
	async (req, res) => {
		try {
			const student = await User.findOne({
				_id: req.user.id,
				role: "student",
			}).select("className section");

			if (!student) {
				return res.status(404).json({
					success: false,
					message: "Student not found",
				});
			}

			const className = String(student.className || "").trim();
			const classNumber = className.match(/(\d+)/)?.[1];
			const section = String(student.section || "").trim().toUpperCase();
			const classNames = [className];
			if (classNumber) {
				classNames.push(classNumber);
				if (section) {
					classNames.push(
						`${classNumber}-${section}`,
						`${classNumber} - ${section}`,
						`Class ${classNumber} - ${section}`,
					);
				}
			}

			const homework = await Homework.find({
				className: { $in: classNames },
			}).populate("teacherId", "name email").sort({ dueDate: 1 }).lean();

			const submissions = await HomeworkSubmission.find({
				student: req.user.id,
				homework: { $in: homework.map((item) => item._id) },
			}).lean();
			const submissionsByHomework = new Map(
				submissions.map((submission) => [String(submission.homework), submission])
			);
			const homeworkWithSubmission = homework.map((item) => ({
				...item,
				submission: submissionsByHomework.get(String(item._id)) || null,
			}));

			return res.status(200).json({ success: true, homework: homeworkWithSubmission });
		} catch (error) {
			console.error("Get student homework error:", error);
			return res.status(500).json({
				success: false,
				message: "Failed to load homework",
			});
		}
	}
);

router.put("/:homeworkId/submit", authMiddleware, async (req, res) => {
	try {
		if (req.user.role !== "student") {
			return res.status(403).json({ success: false, message: "Students only" });
		}
		if (!require("mongoose").isValidObjectId(req.params.homeworkId)) {
			return res.status(400).json({ success: false, message: "Invalid homework" });
		}

		const answer = String(req.body.answer || "").trim();
		if (!answer) {
			return res.status(400).json({ success: false, message: "Please enter your answer" });
		}

		const student = await User.findOne({ _id: req.user.id, role: "student" })
			.select("className section")
			.lean();
		if (!student) {
			return res.status(404).json({ success: false, message: "Student not found" });
		}

		const className = String(student.className || "").trim();
		const classNumber = className.match(/(\d+)/)?.[1];
		const section = String(student.section || "").trim().toUpperCase();
		const classNames = [className];
		if (classNumber && section) {
			classNames.push(
				classNumber,
				`${classNumber}-${section}`,
				`${classNumber} - ${section}`,
				`Class ${classNumber} - ${section}`,
			);
		}

		const homework = await Homework.findOne({
			_id: req.params.homeworkId,
			className: { $in: classNames },
		}).select("_id");
		if (!homework) {
			return res.status(404).json({ success: false, message: "Homework not found for your class" });
		}

		const submission = await HomeworkSubmission.findOneAndUpdate(
			{ homework: homework._id, student: req.user.id },
			{ $set: { answer, submittedAt: new Date(), status: "submitted" } },
			{ new: true, upsert: true, runValidators: true, setDefaultsOnInsert: true },
		);

		return res.json({
			success: true,
			message: "Homework completed",
			submission,
		});
	} catch (error) {
		console.error("Submit homework error:", error);
		return res.status(500).json({ success: false, message: "Failed to submit homework" });
	}
});

router.get(
	"/teacher",
	authMiddleware,
	async (req, res) => {
		try {
			const homework = await Homework.find({
				teacherId: req.user.id,
			}).populate("teacherId", "name email").sort({ dueDate: 1 });

			return res.status(200).json({ success: true, homework });
		} catch (error) {
			console.error("Get teacher homework error:", error);
			return res.status(500).json({
				success: false,
				message: "Failed to load assigned homework",
			});
		}
	}
);

module.exports = router;
