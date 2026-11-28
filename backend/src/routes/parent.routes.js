const express = require("express");
const authMiddleware = require("../middleware/auth.middleware");
const allowRoles = require("../middleware/role.middleware");
const controller = require("../controllers/parent.controller");

const router = express.Router();

router.post("/create", controller.createParent);

router.use(authMiddleware, allowRoles("parent"));
router.get("/profile", controller.getProfile);
router.get("/child", controller.getMyChild);
router.get("/dashboard", controller.getDashboard);

module.exports = router;
