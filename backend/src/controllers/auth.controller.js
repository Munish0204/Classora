const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const User = require("../models/User");

// Generate JWT
const generateToken = (user) => {
    return jwt.sign(
        {
            id: user._id,
            role: user.role,
        },
        process.env.JWT_SECRET,
        {
            expiresIn: "7d",
        }
    );
};

// ============================
// REGISTER
// ============================
const register = async (req, res) => {
    try {
        const {
            name,
            email,
            password,
            phone,
            role,
            schoolName,
            className,
            section,
            rollNumber,
            parentName,
            parentPhone,
            academicYear,
        } = req.body;

        // Validate required fields
        if (!name || !email || !password) {
            return res.status(400).json({
                success: false,
                message: "Name, email and password are required",
            });
        }

        // Validate password
        if (password.length < 6) {
            return res.status(400).json({
                success: false,
                message: "Password must be at least 6 characters",
            });
        }

        // Check existing user
        const existingUser = await User.findOne({
            email: email.toLowerCase(),
        });

        if (existingUser) {
            return res.status(409).json({
                success: false,
                message: "Email already registered",
            });
        }

        // Validate role
        const allowedRoles = [
            "student",
            "teacher",
            "parent",
            "admin",
        ];

        const userRole = role || "student";

        if (!allowedRoles.includes(userRole)) {
            return res.status(400).json({
                success: false,
                message: "Invalid role",
            });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(
            password,
            12
        );

        // Create user
        const user = await User.create({
            name: name.trim(),
            email: email.toLowerCase().trim(),
            password: hashedPassword,
            phone: phone || "",
            role: userRole,
            schoolName: schoolName || "",
            className: className || "",
            section: section || "",
            rollNumber: rollNumber || "",
            parentName: parentName || "",
            parentPhone: parentPhone || "",
            academicYear: academicYear || "",
        });

        // Generate token
        const token = generateToken(user);

        return res.status(201).json({
            success: true,
            message: "Registration successful",
            token,
            user: {
                _id: user._id,
                name: user.name,
                email: user.email,
                phone: user.phone,
                role: user.role,
                profileImage: user.profileImage,
                schoolName: user.schoolName,
                className: user.className,
                section: user.section,
                rollNumber: user.rollNumber,
                parentName: user.parentName,
                parentPhone: user.parentPhone,
                academicYear: user.academicYear,
                isActive: user.isActive,
            },
        });
    } catch (error) {
        console.error("Register Error:", error);

        return res.status(500).json({
            success: false,
            message: "Server error during registration",
        });
    }
};

// ============================
// LOGIN
// ============================
const login = async (req, res) => {
    try {
        const {
            email,
            password,
            role,
        } = req.body;

        // Validate
        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: "Email and password are required",
            });
        }

        // Find user
        const user = await User.findOne({
            email: email.toLowerCase().trim(),
        });

        if (!user) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password",
            });
        }

        if (role && user.role !== role) {
            return res.status(403).json({
                success: false,
                message: `This account is not registered as ${role}`,
            });
        }

        // Check active status
        if (!user.isActive) {
            return res.status(403).json({
                success: false,
                message: "Your account is inactive",
            });
        }

        // Compare password
        const passwordMatch = await bcrypt.compare(
            password,
            user.password
        );

        if (!passwordMatch) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password",
            });
        }

        // Generate token
        const token = generateToken(user);

        return res.status(200).json({
            success: true,
            message: "Login successful",
            token,
            user: {
                _id: user._id,
                name: user.name,
                email: user.email,
                phone: user.phone,
                role: user.role,
                profileImage: user.profileImage,
                schoolName: user.schoolName,
                className: user.className,
                section: user.section,
                rollNumber: user.rollNumber,
                parentName: user.parentName,
                parentPhone: user.parentPhone,
                academicYear: user.academicYear,
                isActive: user.isActive,
            },
        });
    } catch (error) {
        console.error("Login Error:", error);

        return res.status(500).json({
            success: false,
            message: "Server error during login",
        });
    }
};

// ============================
// GET CURRENT USER
// ============================
const getMe = async (req, res) => {
    try {
        const user = await User.findById(req.user.id)
            .select("-password");

        if (!user) {
            return res.status(404).json({
                success: false,
                message: "User not found",
            });
        }

        return res.status(200).json({
            success: true,
            user,
        });
    } catch (error) {
        console.error("Get Me Error:", error);

        return res.status(500).json({
            success: false,
            message: "Server error",
        });
    }
};

// ============================
// UPDATE CURRENT USER
// ============================
const updateMe = async (req, res) => {
    try {
        const allowedFields = [
            "name",
            "phone",
            "profileImage",
            "schoolName",
            "className",
            "section",
            "rollNumber",
            "parentName",
            "parentPhone",
            "academicYear",
        ];

        const updates = {};

        for (const field of allowedFields) {
            if (req.body[field] !== undefined) {
                updates[field] = req.body[field];
            }
        }

        const user = await User.findByIdAndUpdate(
            req.user.id,
            updates,
            { new: true, runValidators: true }
        ).select("-password");

        if (!user) {
            return res.status(404).json({
                success: false,
                message: "User not found",
            });
        }

        return res.status(200).json({
            success: true,
            message: "Profile updated successfully",
            user,
        });
    } catch (error) {
        console.error("Update Me Error:", error);

        return res.status(500).json({
            success: false,
            message: "Server error while updating profile",
        });
    }
};

const changePassword = async (req, res) => {
    try {
        const { currentPassword, newPassword } = req.body;
        if (!currentPassword || !newPassword || newPassword.length < 6) {
            return res.status(400).json({
                success: false,
                message: "Current password and a new password of at least 6 characters are required",
            });
        }

        const user = await User.findById(req.user.id);
        if (!user) {
            return res.status(404).json({ success: false, message: "User not found" });
        }
        const currentMatches = await bcrypt.compare(currentPassword, user.password);
        if (!currentMatches) {
            return res.status(400).json({ success: false, message: "Current password is incorrect" });
        }

        user.password = await bcrypt.hash(newPassword, 12);
        await user.save();
        return res.json({ success: true, message: "Password changed successfully" });
    } catch (error) {
        console.error("Change password error:", error);
        return res.status(500).json({ success: false, message: "Failed to change password" });
    }
};

module.exports = {
    register,
    login,
    getMe,
    updateMe,
    changePassword,
};