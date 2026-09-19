const mongoose = require('mongoose');
module.exports = mongoose.model('Attendance', new mongoose.Schema({ student: mongoose.Schema.Types.ObjectId, date: Date, present: Boolean }));
