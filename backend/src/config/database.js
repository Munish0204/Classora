const mongoose = require("mongoose");

const connectDB = async () => {
    try {
        if (!process.env.MONGODB_URI) {
            throw new Error(
                "MONGODB_URI is missing. Add it to backend/.env."
            );
        }

        const connection = await mongoose.connect(
            process.env.MONGODB_URI
        );

        console.log(
            `MongoDB Connected: ${connection.connection.host}`
        );
    } catch (error) {
        console.error("❌ MongoDB Connection Error:");
        console.error(error.message);

        if (
            error.name === "MongooseServerSelectionError" ||
            error.name === "MongoServerSelectionError"
        ) {
            console.error(
                "Check that this machine's public IP is allowed in MongoDB Atlas Network Access and that the cluster is running."
            );
        }

        process.exit(1);
    }
};

module.exports = connectDB;