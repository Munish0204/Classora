const mongoose = require("mongoose");

const attendanceStudentSchema = new mongoose.Schema(
  {
    studentId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    status: {
      type: String,
      enum: ["present", "absent", "leave"],
      default: "present",
    },
  },
  { _id: false }
);

const attendanceSchema = new mongoose.Schema(
  {
    standard: {
      type: String,
      required: true,
    },

    section: {
      type: String,
      required: true,
    },

    date: {
      type: String,
      required: true,
    },

    teacherId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    students: {
      type: [attendanceStudentSchema],
      required: true,
    },
  },
  {
    timestamps: true,
  }
);

// One attendance record per class + section + date
attendanceSchema.index(
  {
    standard: 1,
    section: 1,
    date: 1,
  },
  {
    unique: true,
  }
);

module.exports = mongoose.model(
  "Attendance",
  attendanceSchema
);