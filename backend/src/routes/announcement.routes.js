const crypto = require("crypto");
const fs = require("fs/promises");
const path = require("path");
const express = require("express");

const Announcement = require("../models/Announcement");
const User = require("../models/User");
const authMiddleware = require("../middleware/auth.middleware");
const upload = require("../middleware/upload.middleware");

const router = express.Router();
const attachmentDirectory = path.resolve(__dirname, "../../uploads/announcements");
router.use(authMiddleware);

const classNumber = (value) => String(value || "").match(/(\d+)/)?.[1] || "";
const classNamesFor = (value, section) => {
    const number = classNumber(value);
    return [
        String(value || "").trim(),
        number,
        `${number}-${section}`,
        `${number} - ${section}`,
        `Class ${number} - ${section}`,
    ].filter(Boolean);
};

router.post("/", upload.single("attachment"), async (req, res) => {
    let savedFilePath;
    try {
        if (!['teacher', 'admin'].includes(req.user.role)) {
            return res.status(403).json({ success: false, message: "Only staff can publish announcements" });
        }

        const { title, message, sendToAll = false } = req.body;
        let targetClasses = req.body.targetClasses || [];
        if (typeof targetClasses === "string") targetClasses = JSON.parse(targetClasses);
        if (!Array.isArray(targetClasses)) {
            return res.status(400).json({ success: false, message: "Invalid announcement targets" });
        }
        const broadcast = sendToAll === true || sendToAll === "true";
        if (!String(title || "").trim() || !String(message || "").trim()) {
            return res.status(400).json({ success: false, message: "Title and message are required" });
        }
        if (!broadcast && targetClasses.length === 0) {
            return res.status(400).json({ success: false, message: "Select at least one class" });
        }

        const normalizedTargets = targetClasses.map((target) => ({
            className: String(target?.className || "").trim(),
            section: String(target?.section || "").trim().toUpperCase(),
        }));
        if (!broadcast && normalizedTargets.some((target) => !target.className || !target.section)) {
            return res.status(400).json({ success: false, message: "Each target needs a class and section" });
        }

        const creator = await User.findById(req.user.id).select("name");
        if (!creator) return res.status(404).json({ success: false, message: "Staff account not found" });

        let attachmentUrl = null;
        if (req.file) {
            const extension = path.extname(req.file.originalname).toLowerCase();
            const storedName = `${crypto.randomUUID()}${extension}`;
            savedFilePath = path.join(attachmentDirectory, storedName);
            await fs.mkdir(attachmentDirectory, { recursive: true });
            await fs.writeFile(savedFilePath, req.file.buffer);
            attachmentUrl = `/api/announcements/files/${storedName}`;
        }

        const announcement = await Announcement.create({
            title: String(title).trim(),
            message: String(message).trim(),
            targetClasses: broadcast ? [] : normalizedTargets,
            sendToAll: broadcast,
            attachmentUrl,
            attachmentName: req.file?.originalname || null,
            createdBy: req.user.id,
            createdByName: creator.name,
        });

        return res.status(201).json({
            success: true,
            message: "Announcement published successfully",
            announcement,
        });
    } catch (error) {
        if (savedFilePath) await fs.unlink(savedFilePath).catch(() => {});
        console.error("Create announcement error:", error);
        return res.status(500).json({ success: false, message: "Failed to create announcement" });
    }
});

router.get("/student", async (req, res) => {
    try {
        if (req.user.role !== "student") {
            return res.status(403).json({ success: false, message: "Students only" });
        }
        const student = await User.findById(req.user.id).select("className section").lean();
        if (!student) return res.status(404).json({ success: false, message: "Student not found" });

        const section = String(student.section || "").trim().toUpperCase();
        const classNames = classNamesFor(student.className, section);
        if (!section || classNames.length === 0) {
            return res.status(400).json({ success: false, message: "Student class and section are not set" });
        }

        const announcements = await Announcement.find({
            status: "published",
            $or: [
                { sendToAll: true },
                { targetClasses: { $elemMatch: { className: { $in: classNames }, section } } },
            ],
        }).sort({ createdAt: -1 }).lean();

        return res.json({ success: true, count: announcements.length, announcements });
    } catch (error) {
        console.error("Student announcements error:", error);
        return res.status(500).json({ success: false, message: "Failed to load announcements" });
    }
});

router.get("/staff", async (req, res) => {
    try {
        if (!['teacher', 'admin'].includes(req.user.role)) {
            return res.status(403).json({ success: false, message: "Staff only" });
        }
        const announcements = await Announcement.find({
            createdBy: req.user.id,
        }).sort({ createdAt: -1 }).lean();
        return res.json({ success: true, count: announcements.length, announcements });
    } catch (error) {
        console.error("Staff announcements error:", error);
        return res.status(500).json({ success: false, message: "Failed to load announcements" });
    }
});

router.get("/school-updates", async (req, res) => {
    try {
        const announcements = await Announcement.find({
            status: "published",
            sendToAll: true,
        }).sort({ createdAt: -1 }).lean();
        return res.json({ success: true, count: announcements.length, announcements });
    } catch (error) {
        console.error("School announcements error:", error);
        return res.status(500).json({ success: false, message: "Failed to load school updates" });
    }
});

router.get("/files/:fileName", async (req, res) => {
    try {
        const url = `/api/announcements/files/${req.params.fileName}`;
        const announcement = await Announcement.findOne({ attachmentUrl: url }).select("attachmentName");
        if (!announcement) return res.status(404).json({ success: false, message: "Attachment not found" });
        return res.download(path.join(attachmentDirectory, req.params.fileName), announcement.attachmentName);
    } catch (error) {
        console.error("Download announcement attachment error:", error);
        return res.status(500).json({ success: false, message: "Failed to download attachment" });
    }
});

router.delete("/:id", async (req, res) => {
    try {
        if (!['teacher', 'admin'].includes(req.user.role)) {
            return res.status(403).json({ success: false, message: "Staff only" });
        }
        const filter = { _id: req.params.id };
        if (req.user.role !== "admin") filter.createdBy = req.user.id;
        const announcement = await Announcement.findOneAndDelete(filter);
        if (!announcement) return res.status(404).json({ success: false, message: "Announcement not found" });
        if (announcement.attachmentUrl) {
            const storedName = path.basename(announcement.attachmentUrl);
            await fs.unlink(path.join(attachmentDirectory, storedName)).catch(() => {});
        }
        return res.json({ success: true, message: "Announcement deleted successfully" });
    } catch (error) {
        console.error("Delete announcement error:", error);
        return res.status(500).json({ success: false, message: "Failed to delete announcement" });
    }
});

module.exports = router;