const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const User = require("../models/User");
const Teacher = require("../models/Teacher");

const createToken = (user) => jwt.sign(
  { id: user._id, role: user.role },
  process.env.JWT_SECRET,
  { expiresIn: "7d" }
);

// ===============================
// REGISTER STAFF / TEACHER
// ===============================
exports.registerTeacher = async (req, res) => {
  try {
    const {
      name,
      email,
      password,
      role,
      employeeId,
      designation = "Staff",
      subject = "General",
      department = "General",
      qualification = "Not specified",
      phone,
      schoolName = "",
    } = req.body;

    // Validate required fields
    if (
      !name ||
      !email ||
      !password ||
      !employeeId ||
      !phone
    ) {
      return res.status(400).json({
        success: false,
        message: "All fields are required",
      });
    }

    // Only teacher role allowed
    if (role !== "teacher") {
      return res.status(400).json({
        success: false,
        message: "Role must be teacher",
      });
    }

    // Check existing email
    const existingUser = await User.findOne({
      email: email.toLowerCase(),
    });

    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: "Email already registered",
      });
    }

    // Check employee ID
    const existingEmployee = await Teacher.findOne({
      employeeId,
    });

    if (existingEmployee) {
      return res.status(409).json({
        success: false,
        message: "Employee ID already exists",
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create User
    const user = await User.create({
      name,
      email: email.toLowerCase(),
      password: hashedPassword,
      role: "teacher",
    });

    // Create Teacher profile
    const teacher = await Teacher.create({
      userId: user._id,
      employeeId,
      designation,
      subject,
      department,
      qualification,
      phone,
      schoolName,
    });

    return res.status(201).json({
      success: true,
      message: "Staff registered successfully",

      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
      },

      teacher: {
        id: teacher._id,
        employeeId: teacher.employeeId,
        designation: teacher.designation,
        subject: teacher.subject,
        department: teacher.department,
        qualification: teacher.qualification,
        phone: teacher.phone,
        schoolName: teacher.schoolName,
      },
    });
  } catch (error) {
    console.error("Teacher registration error:", error);

    return res.status(500).json({
      success: false,
      message: "Server error",
      error: error.message,
    });
  }
};

exports.getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select("-password");
    const teacher = await Teacher.findOne({ userId: req.user.id });

    if (!user || !teacher) {
      return res.status(404).json({
        success: false,
        message: "Teacher profile not found",
      });
    }

    return res.json({ success: true, user, teacher });
  } catch (error) {
    return res.status(500).json({ success: false, message: "Server error" });
  }
};

exports.getDashboard = async (req, res) => {
  try {
    const teacher = await Teacher.findOne({ userId: req.user.id });
    return res.json({ success: true, data: { teacher } });
  } catch (error) {
    return res.status(500).json({ success: false, message: "Server error" });
  }
};

exports.loginTeacher = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Email and password are required",
      });
    }

    const user = await User.findOne({
      email: email.toLowerCase().trim(),
      role: "teacher",
    });

    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({
        success: false,
        message: "Invalid teacher credentials",
      });
    }

    if (!user.isActive) {
      return res.status(403).json({
        success: false,
        message: "Teacher account is inactive",
      });
    }

    return res.json({
      success: true,
      message: "Teacher login successful",
      token: createToken(user),
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
      },
    });
  } catch (error) {
    console.error("Teacher login error:", error);
    return res.status(500).json({
      success: false,
      message: "Server error",
    });
  }
};

exports.getTeacherProfile = exports.getProfile;