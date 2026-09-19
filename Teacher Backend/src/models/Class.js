const mongoose = require('mongoose');
module.exports = mongoose.model('Class', new mongoose.Schema({ name: String, teacher: mongoose.Schema.Types.ObjectId }));
