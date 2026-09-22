const express = require("express");

const router = express.Router();

const User = require("../models/User");

const authMiddleware =
  require("../middleware/auth.middleware");

const classNameVariants = (standard, section) => {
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
  ];
};

router.get(
  "/debug",
  authMiddleware,
  async (_req, res) => {
    try {
      const allStudents = await User.find({
        role: "student",
      });

      console.log("ALL STUDENTS:", allStudents.length);

      const classStudents = await User.find({
        role: "student",
        className: "10",
        section: "A",
      });

      console.log("10-A STUDENTS:", classStudents.length);
      console.log(classStudents);

      return res.status(200).json({
        success: true,
        allStudentsCount: allStudents.length,
        classStudentsCount: classStudents.length,
        classStudents,
      });
    } catch (error) {
      console.error("Student debug query failed:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to query students",
      });
    }
  }
);

router.get(
  "/class",
  authMiddleware,
  async (req, res) => {
    try {
      const { standard, section } = req.query;

      console.log("STANDARD RECEIVED:", standard);
      console.log("SECTION RECEIVED:", section);

      if (!standard || !section) {
        return res.status(400).json({
          success: false,
          message:
            "Standard and section are required",
        });
      }

      const allStudents = await User.find({
        role: "student",
      }).select(
        "_id name email role className section rollNumber parentName parentPhone"
      );

      console.log("TOTAL STUDENTS:", allStudents.length);
      console.log("ALL STUDENTS:", allStudents);

      const students = await User.find({
        role: "student",
        $or: classNameVariants(standard, section),
      })
        .select(
          "_id name email role className section rollNumber parentName parentPhone"
        )
        .sort({
          rollNumber: 1,
        });

      console.log("MATCHED STUDENTS:", students.length);

      return res.status(200).json({
        success: true,
        count: students.length,
        students,
      });
    } catch (error) {
      console.error("STUDENT API ERROR:", error);

      return res.status(500).json({
        success: false,
        message: error.message,
      });
    }
  }
);

router.put(
  "/:studentId/parent",
  authMiddleware,
  async (req, res) => {
    try {
      if (!['teacher', 'admin'].includes(req.user.role)) {
        return res.status(403).json({
          success: false,
          message: "Only teachers and admins can update parent details",
        });
      }

      const { parentName, parentPhone } = req.body;

      const student = await User.findOneAndUpdate(
        {
          _id: req.params.studentId,
          role: "student",
        },
        {
          parentName: parentName || "",
          parentPhone: parentPhone || "",
        },
        { new: true, runValidators: true }
      ).select(
        "_id name email className section parentName parentPhone"
      );

      if (!student) {
        return res.status(404).json({
          success: false,
          message: "Student not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Parent details updated successfully",
        student,
      });
    } catch (error) {
      console.error("Parent details update failed:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to update parent details",
      });
    }
  }
);

module.exports = router;