const mongoose = require('mongoose');
module.exports = mongoose.model('Notification', new mongoose.Schema({ title: String, message: String, read: Boolean }));
