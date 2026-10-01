const express = require("express");

const Homework = require("../models/Homework");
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
			const student = await require("../models/User")
				.findById(req.user.id)
				.select("className");

			if (!student) {
				return res.status(404).json({
					success: false,
					message: "Student not found",
				});
			}

			const className = String(student.className || "").trim();
			const classNumber = className.match(/(\d+)/)?.[1];
			const classNames = [className];
			if (classNumber) {
				classNames.push(classNumber, `Class ${classNumber} - A`);
			}

			const homework = await Homework.find({
				className: { $in: classNames },
			}).populate("teacherId", "name email").sort({ dueDate: 1 });

			return res.status(200).json({ success: true, homework });
		} catch (error) {
			console.error("Get student homework error:", error);
			return res.status(500).json({
				success: false,
				message: "Failed to load homework",
			});
		}
	}
);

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
