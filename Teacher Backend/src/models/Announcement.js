const mongoose = require('mongoose');
module.exports = mongoose.model('Announcement', new mongoose.Schema({ title: String, body: String, createdBy: mongoose.Schema.Types.ObjectId }));
