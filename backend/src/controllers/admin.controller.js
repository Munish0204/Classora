const User = require("../models/User");
const School = require("../models/School");

const getDashboard = async (_req, res, next) => {
    try {
        const [users, schools] = await Promise.all([
            User.countDocuments(),
            School.countDocuments(),
        ]);

        res.json({ success: true, data: { counts: { users, schools } } });
    } catch (error) {
        next(error);
    }
};

const listUsers = async (req, res, next) => {
    try {
        const filter = req.query.role ? { role: req.query.role } : {};
        const users = await User.find(filter).select("-password").sort({ createdAt: -1 });
        res.json({ success: true, data: users });
    } catch (error) {
        next(error);
    }
};

module.exports = { getDashboard, listUsers };