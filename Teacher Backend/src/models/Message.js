const mongoose = require('mongoose');
module.exports = mongoose.model('Message', new mongoose.Schema({ sender: mongoose.Schema.Types.ObjectId, receiver: mongoose.Schema.Types.ObjectId, body: String }));
