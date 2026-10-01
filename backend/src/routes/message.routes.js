const express = require("express");
const mongoose = require("mongoose");

const Message = require("../models/Message");
const User = require("../models/User");
const authMiddleware = require("../middleware/auth.middleware");

const router = express.Router();
router.use(authMiddleware);

router.get("/sent", async (req, res) => {
	try {
		if (!['teacher', 'admin'].includes(req.user.role)) {
			return res.status(403).json({ success: false, message: "Teachers only" });
		}
		const messages = await Message.find({ sender: req.user.id })
			.populate("recipient", "name email className section rollNumber")
			.sort({ createdAt: -1 })
			.limit(100)
			.lean();
		return res.json({ success: true, messages });
	} catch (error) {
		console.error("Load sent messages error:", error);
		return res.status(500).json({ success: false, message: "Failed to load messages" });
	}
});

router.get("/inbox", async (req, res) => {
	try {
		if (req.user.role !== "student") {
			return res.status(403).json({ success: false, message: "Students only" });
		}
		const messages = await Message.find({ recipient: req.user.id })
			.populate("sender", "name role")
			.sort({ createdAt: -1 })
			.limit(100)
			.lean();
		return res.json({ success: true, messages });
	} catch (error) {
		console.error("Load student messages error:", error);
		return res.status(500).json({ success: false, message: "Failed to load messages" });
	}
});

router.post("/", async (req, res) => {
	try {
		if (!['teacher', 'admin'].includes(req.user.role)) {
			return res.status(403).json({ success: false, message: "Teachers only" });
		}

		const { recipientId, subject = "", body } = req.body;
		if (!mongoose.isValidObjectId(recipientId) || !String(body || "").trim()) {
			return res.status(400).json({
				success: false,
				message: "A student recipient and message are required",
			});
		}
		const recipient = await User.findOne({ _id: recipientId, role: "student" }).select("_id");
		if (!recipient) {
			return res.status(404).json({ success: false, message: "Student not found" });
		}

		const message = await Message.create({
			sender: req.user.id,
			recipient: recipient._id,
			subject: String(subject).trim(),
			body: String(body).trim(),
		});
		return res.status(201).json({ success: true, message: "Message sent", data: message });
	} catch (error) {
		console.error("Send student message error:", error);
		return res.status(500).json({ success: false, message: "Failed to send message" });
	}
});

module.exports = router;
