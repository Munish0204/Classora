const User = require("../models/User");
const Parent = require("../models/Parent");

const getProfile = async (req, res, next) => {
    try {
        const user = await User.findById(req.user.id).select("-password");
        const parent = await Parent.findOne({ user: req.user.id }).populate({
            path: "children",
            populate: { path: "user", select: "name email profileImage" },
        });
        res.json({ success: true, user, parent });
    } catch (error) {
        next(error);
    }
};

const getDashboard = async (req, res, next) => {
    try {
        const parent = await Parent.findOne({ user: req.user.id }).populate("children");
        res.json({ success: true, data: { parent, children: parent?.children || [] } });
    } catch (error) {
        next(error);
    }
};

module.exports = { getProfile, getDashboard };