const express = require("express");
const {
    login,
    register,
    getMe,
    updateMe,
    changePassword,
} = require("../controllers/auth.controller");
const authMiddleware = require("../middleware/auth.middleware");

const router = express.Router();

router.get("/test", (req, res) => {
    res.json({
        success: true,
        message: "AUTH ROUTES ARE WORKING"
    });
});

router.post("/register", register);
router.post("/login", login);
router.get("/me", authMiddleware, getMe);
router.put("/me", authMiddleware, updateMe);
router.put("/change-password", authMiddleware, changePassword);

module.exports = router;