const mongoose = require("mongoose");

const schoolSchema = new mongoose.Schema(
    {
        name: { type: String, required: true, trim: true },
        code: { type: String, required: true, unique: true, uppercase: true, trim: true },
        address: { type: String, default: "", trim: true },
        phone: { type: String, default: "" },
        email: { type: String, default: "", lowercase: true, trim: true },
        isActive: { type: Boolean, default: true },
    },
    { timestamps: true }
);

module.exports = mongoose.model("School", schoolSchema);