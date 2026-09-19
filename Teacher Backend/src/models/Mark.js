const mongoose = require('mongoose');
module.exports = mongoose.model('Mark', new mongoose.Schema({ exam: mongoose.Schema.Types.ObjectId, student: mongoose.Schema.Types.ObjectId, score: Number }));
