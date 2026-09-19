const mongoose = require('mongoose');
module.exports = mongoose.model('Homework', new mongoose.Schema({ title: String, description: String, dueDate: Date }));
