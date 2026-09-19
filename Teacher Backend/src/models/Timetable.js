const mongoose = require('mongoose');
module.exports = mongoose.model('Timetable', new mongoose.Schema({ day: String, startTime: String, endTime: String, subject: String }));
