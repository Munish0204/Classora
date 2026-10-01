const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const User = require("../models/User");
const Teacher = require("../models/Teacher");
const Homework = require("../models/Homework");
const StudyMaterial = require("../models/StudyMaterial");
const Announcement = require("../models/Announcement");
const Attendance = require("../models/Attendance");
const ExamMark = require("../models/ExamMark");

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

exports.getRecentActivity = async (req, res) => {
  try {
    if (!['teacher', 'admin'].includes(req.user.role)) {
      return res.status(403).json({ success: false, message: "Staff only" });
    }

    const teacherId = req.user.id;
    const [homework, materials, announcements, attendance, marks] = await Promise.all([
      Homework.find({ teacherId }).select("title className subject updatedAt createdAt").sort({ updatedAt: -1 }).limit(5).lean(),
      StudyMaterial.find({ uploadedBy: teacherId }).select("title className section subjectName updatedAt createdAt").sort({ updatedAt: -1 }).limit(5).lean(),
      Announcement.find({ createdBy: teacherId }).select("title sendToAll targetClasses updatedAt createdAt").sort({ updatedAt: -1 }).limit(5).lean(),
      Attendance.find({ teacherId }).select("standard section date updatedAt createdAt").sort({ updatedAt: -1 }).limit(5).lean(),
      ExamMark.find({ updatedBy: teacherId }).select("className subject examName updatedAt createdAt").sort({ updatedAt: -1 }).limit(10).lean(),
    ]);

    const activities = [
      ...homework.map((item) => ({
        type: "homework",
        title: item.title,
        detail: `${item.className} · ${item.subject}`,
        updatedAt: item.updatedAt || item.createdAt,
      })),
      ...materials.map((item) => ({
        type: "material",
        title: item.title,
        detail: `${item.className}-${item.section} · ${item.subjectName}`,
        updatedAt: item.updatedAt || item.createdAt,
      })),
      ...announcements.map((item) => ({
        type: "announcement",
        title: item.title,
        detail: item.sendToAll ? "All Students" : (item.targetClasses || [])
          .map((target) => `${target.className}-${target.section}`).join(", "),
        updatedAt: item.updatedAt || item.createdAt,
      })),
      ...attendance.map((item) => ({
        type: "attendance",
        title: "Attendance saved",
        detail: `Class ${item.standard}-${item.section} · ${item.date}`,
        updatedAt: item.updatedAt || item.createdAt,
      })),
      ...marks.map((item) => ({
        type: "exam",
        title: `${item.examName} marks updated`,
        detail: `${item.className} · ${item.subject}`,
        updatedAt: item.updatedAt || item.createdAt,
      })),
    ].sort((first, second) => new Date(second.updatedAt) - new Date(first.updatedAt));

    return res.json({ success: true, activities: activities.slice(0, 12) });
  } catch (error) {
    console.error("Load teacher activity error:", error);
    return res.status(500).json({ success: false, message: "Failed to load recent activity" });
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