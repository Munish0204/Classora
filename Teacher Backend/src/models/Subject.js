const mongoose = require('mongoose');
module.exports = mongoose.model('Subject', new mongoose.Schema({ name: String, classId: mongoose.Schema.Types.ObjectId }));
