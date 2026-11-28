const bcrypt = require("bcryptjs");
const mongoose = require("mongoose");
const User = require("../models/User");
const Parent = require("../models/Parent");
const Student = require("../models/Student");

const formatChild = (student) => {
    if (!student) return null;

    const childUser = student.user || {};
    return {
        id: student._id,
        name: childUser.name || "",
        email: childUser.email || "",
        className: childUser.className || "",
        rollNumber: childUser.rollNumber || student.admissionNumber || "",
        section: childUser.section || "",
    };
};

const createParent = async (req, res, next) => {
    try {
        const {
            name,
            email,
            password,
            phone,
            childId,
            relationship,
            occupation,
            address,
            schoolName,
        } = req.body;

        if (!name || !email || !password || !childId) {
            return res.status(400).json({
                success: false,
                message: "Name, email, password and childId are required",
            });
        }

        if (!mongoose.isValidObjectId(childId)) {
            return res.status(400).json({ success: false, message: "Invalid childId" });
        }

        const [student, existingUser] = await Promise.all([
            Student.findById(childId).populate(
                "user",
                "name email profileImage className section rollNumber"
            ),
            User.findOne({ email: email.toLowerCase().trim() }),
        ]);

        if (!student) {
            return res.status(404).json({ success: false, message: "Student not found" });
        }

        if (existingUser) {
            return res.status(400).json({ success: false, message: "Email already registered" });
        }

        const user = await User.create({
            name: name.trim(),
            email: email.toLowerCase().trim(),
            password: await bcrypt.hash(password, 12),
            phone: phone || "",
            role: "parent",
            schoolName: schoolName || "",
        });

        try {
            const parent = await Parent.create({
                user: user._id,
                children: [student._id],
                relationship: relationship || "parent",
                occupation: occupation || "",
                address: address || "",
            });

            await Student.findByIdAndUpdate(student._id, { parent: parent._id });

            return res.status(201).json({
                success: true,
                message: "Parent created successfully",
                parent: {
                    id: parent._id,
                    name: user.name,
                    email: user.email,
                    phone: user.phone,
                    role: user.role,
                    relationship: parent.relationship,
                    child: formatChild(student),
                },
            });
        } catch (error) {
            await User.findByIdAndDelete(user._id);
            throw error;
        }
    } catch (error) {
        next(error);
    }
};

const getProfile = async (req, res, next) => {
    try {
        const user = await User.findById(req.user.id).select("-password");
        const parent = await Parent.findOne({ user: req.user.id }).populate({
            path: "children",
            populate: { path: "user", select: "name email profileImage className section rollNumber" },
        });

        if (!parent) {
            return res.status(404).json({ success: false, message: "Parent profile not found" });
        }

        res.json({ success: true, user, parent });
    } catch (error) {
        next(error);
    }
};

const getMyChild = async (req, res, next) => {
    try {
        const parent = await Parent.findOne({ user: req.user.id }).populate({
            path: "children",
            populate: { path: "user", select: "name email profileImage className section rollNumber" },
        });

        if (!parent) {
            return res.status(404).json({ success: false, message: "Parent profile not found" });
        }

        const child = formatChild(parent.children[0]);
        if (!child) {
            return res.status(404).json({ success: false, message: "Child not found" });
        }

        res.json({ success: true, child });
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

module.exports = { createParent, getProfile, getMyChild, getDashboard };