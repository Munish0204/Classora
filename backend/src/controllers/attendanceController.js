const Attendance = require("../models/Attendance");
const User = require("../models/User");

const classFilters = (standard, section) => {
  const classValue = String(standard).trim();
  const sectionValue = String(section).trim().toUpperCase();

  return [
    {
      className: classValue,
      section: sectionValue,
    },
    {
      className: `${classValue} - ${sectionValue}`,
    },
    {
      className: `Class ${classValue} - ${sectionValue}`,
    },
    {
      className: `${classValue}-${sectionValue}`,
    },
  ];
};

// ============================================================
// SAVE / UPDATE ATTENDANCE
// ============================================================

exports.saveAttendance = async (req, res) => {
  try {
    if (!["teacher", "admin"].includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: "Only staff can save attendance",
      });
    }

    const {
      standard,
      section,
      date,
      students,
    } = req.body;

    if (
      !standard ||
      !section ||
      !date ||
      !students ||
      !students.length
    ) {
      return res.status(400).json({
        success: false,
        message: "All attendance fields are required",
      });
    }

    const normalizedStudents = students.map((student) => ({
      studentId: student.studentId,
      status: ["present", "absent", "leave"].includes(student.status)
        ? student.status
        : "present",
    }));

    // Verify students belong to selected class
    const studentIds = normalizedStudents.map(
      (student) => student.studentId
    );

    const validStudents = await User.find({
      _id: { $in: studentIds },
      role: "student",
      $or: classFilters(standard, section),
    }).select("_id");

    const validStudentIds = validStudents.map(
      (student) => student._id.toString()
    );

    const invalidStudent = studentIds.find(
      (id) =>
        !validStudentIds.includes(id.toString())
    );

    if (invalidStudent) {
      return res.status(400).json({
        success: false,
        message:
          "One or more students do not belong to this class",
      });
    }

    const attendance = await Attendance.findOneAndUpdate(
      {
        standard,
        section,
        date,
      },
      {
        standard,
        section,
        date,
        teacherId: req.user.id,
        students: normalizedStudents,
      },
      {
        new: true,
        upsert: true,
        runValidators: true,
      }
    );

    return res.status(200).json({
      success: true,
      message: "Attendance saved successfully",
      attendance,
    });
  } catch (error) {
    console.error(
      "Save attendance error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Failed to save attendance",
    });
  }
};

// ============================================================
// GET ATTENDANCE FOR DATE
// ============================================================

exports.getAttendance = async (req, res) => {
  try {
    const {
      standard,
      section,
      date,
    } = req.query;

    const attendance =
      await Attendance.findOne({
        standard,
        section,
        date,
      }).populate(
        "students.studentId",
        "name parentName parentPhone"
      );

    if (!attendance) {
      return res.status(200).json({
        success: true,
        attendance: null,
      });
    }

    return res.status(200).json({
      success: true,
      attendance,
    });
  } catch (error) {
    console.error(
      "Get attendance error:",
      error
    );

    return res.status(500).json({
      success: false,
      message: "Failed to get attendance",
    });
  }
};


// ============================================================
// ATTENDANCE REPORT
// ============================================================

exports.getAttendanceReport = async (
  req,
  res
) => {
  try {
    const {
      standard,
      section,
      date,
    } = req.query;

    const attendance =
      await Attendance.findOne({
        standard,
        section,
        date,
      }).populate(
        "students.studentId",
        "name rollNumber parentName parentPhone"
      );

    if (!attendance) {
      return res.status(200).json({
        success: true,
        report: {
          standard,
          section,
          date,
          totalStudents: 0,
          present: 0,
          absent: 0,
          leave: 0,
          attendancePercentage: 0,
          absentStudents: [],
        },
        message: "Attendance not found for this date",
      });
    }

    const total =
      attendance.students.length;

    const present =
      attendance.students.filter(
        (student) =>
          student.status === "present"
      ).length;

    const absent =
      attendance.students.filter(
        (student) =>
          student.status === "absent"
      ).length;

    const leave =
      attendance.students.filter(
        (student) =>
          student.status === "leave"
      ).length;

    const percentage =
      total === 0
        ? 0
        : ((present / total) * 100).toFixed(2);

    const absentStudents =
      attendance.students
        .filter(
          (student) =>
            student.status === "absent"
        )
        .map((student) => ({
          studentId:
            student.studentId?._id,
          name:
            student.studentId?.name,
          rollNumber:
            student.studentId?.rollNumber,
          parentName:
            student.studentId?.parentName,
          parentPhone:
            student.studentId?.parentPhone,
        }));

    return res.status(200).json({
      success: true,

      report: {
        standard,
        section,
        date,

        totalStudents: total,
        present,
        absent,
        leave,

        attendancePercentage:
          Number(percentage),

        absentStudents,
      },
    });
  } catch (error) {
    console.error(
      "Attendance report error:",
      error
    );

    return res.status(500).json({
      success: false,
      message:
        "Failed to generate attendance report",
    });
  }
};

// ============================================================
// ATTENDANCE FOR LOGGED-IN STUDENT
// ============================================================

exports.getStudentAttendance = async (req, res) => {
  try {
    const student = await User.findOne({
      _id: req.user.id,
      role: "student",
    }).select("_id");

    if (!student) {
      return res.status(404).json({
        success: false,
        message: "Student not found",
      });
    }

    const today = new Date();
    const date = [
      today.getFullYear(),
      String(today.getMonth() + 1).padStart(2, "0"),
      String(today.getDate()).padStart(2, "0"),
    ].join("-");

    // Attendance is stored once per class and date, so the student must be
    // matched inside the embedded students list rather than by class alone.
    const attendance = await Attendance.find({
      "students.studentId": student._id,
    })
      .select("date standard section students")
      .sort({ date: -1 });

    const records = attendance.flatMap((record) => {
      const entry = record.students.find(
        (item) => item.studentId.toString() === student._id.toString()
      );

      return entry
        ? [{
            attendanceId: record._id,
            date: record.date,
            standard: record.standard,
            section: record.section,
            status: entry.status,
          }]
        : [];
    });

    const presentCount = records.filter(
      (record) => record.status === "present"
    ).length;
    const absentCount = records.filter(
      (record) => record.status === "absent"
    ).length;
    const leaveCount = records.filter(
      (record) => record.status === "leave"
    ).length;

    const todayRecord = records.find((record) => record.date === date);

    return res.status(200).json({
      success: true,
      today: {
        isAbsent: todayRecord?.status === "absent",
        isPresent: todayRecord?.status === "present",
        isLeave: todayRecord?.status === "leave",
      },
      summary: {
        present: presentCount,
        absent: absentCount,
        leave: leaveCount,
        total: records.length,
      },
      attendance: records,
    });
  } catch (error) {
    console.error("Student attendance error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to load student attendance",
    });
  }
};

exports.getAbsentDays = async (req, res) => {
  try {
    if (!['teacher', 'admin'].includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: "Only teachers and admins can view attendance totals",
      });
    }

    const standard = String(req.query.standard || "").trim();
    const section = String(req.query.section || "").trim().toUpperCase();
    if (!standard || !section) {
      return res.status(400).json({
        success: false,
        message: "Standard and section are required",
      });
    }

    const counts = await Attendance.aggregate([
      { $match: { standard, section } },
      { $unwind: "$students" },
      { $match: { "students.status": "absent" } },
      {
        $group: {
          _id: "$students.studentId",
          daysAbsent: { $sum: 1 },
        },
      },
    ]);

    return res.json({
      success: true,
      absentDays: counts.map((item) => ({
        studentId: item._id,
        daysAbsent: item.daysAbsent,
      })),
    });
  } catch (error) {
    console.error("Get absent days error:", error);
    return res.status(500).json({ success: false, message: "Failed to load absent-day counts" });
  }
};