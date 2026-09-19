const mongoose = require('mongoose');
module.exports = mongoose.model('Exam', new mongoose.Schema({ title: String, date: Date, classId: mongoose.Schema.Types.ObjectId }));
