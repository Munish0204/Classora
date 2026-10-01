const crypto = require("crypto");
const fs = require("fs/promises");
const path = require("path");
const express = require("express");

const StudyMaterial = require("../models/StudyMaterial");
const User = require("../models/User");
const authMiddleware = require("../middleware/auth.middleware");
const upload = require("../middleware/upload.middleware");

const router = express.Router();
const materialsDirectory = path.resolve(__dirname, "../../uploads/materials");

router.use(authMiddleware);

router.get("/teacher", async (req, res) => {
	try {
		if (!['teacher', 'admin'].includes(req.user.role)) {
			return res.status(403).json({ success: false, message: "Teachers only" });
		}

		const filter = { uploadedBy: req.user.id };
		if (req.query.className) filter.className = String(req.query.className);
		if (req.query.section) filter.section = String(req.query.section).toUpperCase();
		if (req.query.subject) filter.subjectName = String(req.query.subject);

		const materials = await StudyMaterial.find(filter)
			.sort({ createdAt: -1 })
			.lean();

		return res.json({ success: true, materials });
	} catch (error) {
		console.error("Load study materials error:", error);
		return res.status(500).json({ success: false, message: "Failed to load study materials" });
	}
});

router.get("/student", async (req, res) => {
	try {
		if (req.user.role !== "student") {
			return res.status(403).json({ success: false, message: "Students only" });
		}

		const student = await User.findById(req.user.id).select("className section").lean();
		if (!student) {
			return res.status(404).json({ success: false, message: "Student not found" });
		}

		const classMatch = String(student.className || "").match(
			/^(?:class\s*)?(\d+)(?:st|nd|rd|th)?(?:\s*-\s*([A-D]))?$/i
		);
		const section = String(student.section || classMatch?.[2] || "").toUpperCase();
		if (!classMatch || !section) {
			return res.status(400).json({
				success: false,
				message: "Student class and section are not set",
			});
		}

		const standard = classMatch[1];
		const classNames = [
			`${standard}-${section}`,
			`${standard} - ${section}`,
			`Class ${standard} - ${section}`,
			standard,
			student.className,
		];
		const materials = await StudyMaterial.find({
			isPublished: true,
			section,
			className: { $in: classNames },
		})
			.select("title description className section subjectName chapter fileUrl fileName fileType createdAt")
			.sort({ createdAt: -1 })
			.lean();

		return res.json({ success: true, className: `${standard}-${section}`, materials });
	} catch (error) {
		console.error("Load student materials error:", error);
		return res.status(500).json({ success: false, message: "Failed to load study materials" });
	}
});

router.post("/", upload.single("file"), async (req, res) => {
	let storedPath;
	try {
		if (!['teacher', 'admin'].includes(req.user.role)) {
			return res.status(403).json({ success: false, message: "Teachers only" });
		}

		const { className, section, subject, title, chapter = "" } = req.body;
		if (!className || !section || !subject || !title || !req.file) {
			return res.status(400).json({
				success: false,
				message: "Class, section, subject, title, and file are required",
			});
		}

		const extension = path.extname(req.file.originalname).toLowerCase();
		const storedFileName = `${crypto.randomUUID()}${extension}`;
		storedPath = path.join(materialsDirectory, storedFileName);
		await fs.mkdir(materialsDirectory, { recursive: true });
		await fs.writeFile(storedPath, req.file.buffer);

		const material = await StudyMaterial.create({
			title: String(title).trim(),
			description: chapter ? `Chapter: ${String(chapter).trim()}` : "",
			className: String(className).trim(),
			section: String(section).trim().toUpperCase(),
			subjectName: String(subject).trim(),
			chapter: String(chapter).trim(),
			uploadedBy: req.user.id,
			fileUrl: `/api/materials/files/${storedFileName}`,
			fileName: path.basename(req.file.originalname),
			storedFileName,
			fileType: req.file.mimetype,
		});

		return res.status(201).json({
			success: true,
			message: "Study material uploaded",
			material,
		});
	} catch (error) {
		if (storedPath) await fs.unlink(storedPath).catch(() => {});
		console.error("Upload study material error:", error);
		return res.status(500).json({ success: false, message: "Failed to upload study material" });
	}
});

router.get("/files/:fileName", async (req, res) => {
	try {
		const material = await StudyMaterial.findOne({ storedFileName: req.params.fileName });
		if (!material) {
			return res.status(404).json({ success: false, message: "Study material not found" });
		}
		if (req.user.role === "teacher" && String(material.uploadedBy) !== req.user.id) {
			return res.status(403).json({ success: false, message: "Access denied" });
		}
		if (!['teacher', 'admin', 'student'].includes(req.user.role)) {
			return res.status(403).json({ success: false, message: "Access denied" });
		}

		const filePath = path.join(materialsDirectory, material.storedFileName);
		return res.download(filePath, material.fileName);
	} catch (error) {
		console.error("Download study material error:", error);
		return res.status(500).json({ success: false, message: "Failed to download study material" });
	}
});

module.exports = router;
