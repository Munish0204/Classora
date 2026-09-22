const express = require("express");
const authMiddleware = require("../middleware/auth.middleware");
const allowRoles = require("../middleware/role.middleware");
const controller = require("../controllers/admin.controller");

const router = express.Router();

router.use(authMiddleware, allowRoles("admin"));
router.get("/dashboard", controller.getDashboard);
router.get("/users", controller.listUsers);

module.exports = router;
