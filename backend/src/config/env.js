const dotenv = require("dotenv");

dotenv.config();

module.exports = {
    port: Number(process.env.PORT || 8000),
    mongoUri: process.env.MONGODB_URI || "",
    jwtSecret: process.env.JWT_SECRET || "",
    nodeEnv: process.env.NODE_ENV || "development",
};