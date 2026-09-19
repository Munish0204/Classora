const mongoose = require('mongoose');
module.exports = mongoose.model('StudyMaterial', new mongoose.Schema({ title: String, url: String, subject: String }));
