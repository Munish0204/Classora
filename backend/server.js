const dotenv = require("dotenv");

dotenv.config();

const app = require("./app");

const connectDB = require("./src/config/database");

const PORT = process.env.PORT || 8000;

const startServer = async () => {
    try {
        await connectDB();

        app.listen(PORT, "0.0.0.0", () => {
            console.log("=================================");
            console.log("Backend Started");
            console.log(`Server: http://localhost:${PORT}`);
            console.log("=================================");
        });
    } catch (error) {
        console.error("❌ Server startup failed:");
        console.error(error);
        process.exit(1);
    }
};

startServer();


