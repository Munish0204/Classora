const Notification = require("../models/Notification");

const createNotification = (payload) => Notification.create(payload);

const listNotifications = (recipient, options = {}) => {
	const query = Notification.find({ recipient }).sort({ createdAt: -1 });
	if (options.limit) query.limit(Math.min(Number(options.limit), 100));
	return query;
};

const markAsRead = (id, recipient) => Notification.findOneAndUpdate(
	{ _id: id, recipient },
	{ readAt: new Date() },
	{ new: true }
);

module.exports = { createNotification, listNotifications, markAsRead };
