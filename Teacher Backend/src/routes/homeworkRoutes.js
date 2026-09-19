const express = require('express');
const controller = require('../controllers/homeworkController');
const router = express.Router();
router.get('/', controller.list);
module.exports = router;
