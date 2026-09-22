const success = (res, data = {}, status = 200) =>
	res.status(status).json({ success: true, ...data });

const failure = (res, message, status = 500) =>
	res.status(status).json({ success: false, message });

module.exports = { success, failure };
