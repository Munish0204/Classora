const express = require("express");

const AcademicCalendar = require("../models/AcademicCalendar");
const authMiddleware = require("../middleware/auth.middleware");

const router = express.Router();
router.use(authMiddleware);

router.get("/", async (req, res) => {
    try {
        const month = String(req.query.month || "");
        const filter = {};
        if (/^\d{4}-\d{2}$/.test(month)) {
            const start = new Date(`${month}-01T00:00:00.000Z`);
            const end = new Date(Date.UTC(start.getUTCFullYear(), start.getUTCMonth() + 1, 1));
            filter.startDate = { $lt: end };
            filter.endDate = { $gte: start };
        }

        const events = await AcademicCalendar.find(filter)
            .sort({ startDate: 1 })
            .lean();
        return res.json({ success: true, events });
    } catch (error) {
        console.error("Load academic calendar error:", error);
        return res.status(500).json({ success: false, message: "Failed to load calendar events" });
    }
});

router.post("/", async (req, res) => {
    try {
        if (!['teacher', 'admin'].includes(req.user.role)) {
            return res.status(403).json({ success: false, message: "Teachers only" });
        }

        const { title, description = "", startDate, endDate, type = "event" } = req.body;
        const start = new Date(startDate);
        const end = new Date(endDate);
        if (!title || Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end < start) {
            return res.status(400).json({
                success: false,
                message: "A title and valid event date range are required",
            });
        }

        const event = await AcademicCalendar.create({
            title: String(title).trim(),
            description: String(description).trim(),
            startDate: start,
            endDate: end,
            type,
            createdBy: req.user.id,
        });
        return res.status(201).json({ success: true, event });
    } catch (error) {
        console.error("Create academic calendar event error:", error);
        return res.status(500).json({ success: false, message: "Failed to create calendar event" });
    }
});

module.exports = router;