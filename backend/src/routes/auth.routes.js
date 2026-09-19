const express = require("express");
const {
    login,
    register,
    getMe,
    updateMe,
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

module.exports = router;