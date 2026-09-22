const sendEmail = async ({ to, subject, text, html }) => {
	if (!to || !subject) throw new Error("Email recipient and subject are required");

	if (process.env.NODE_ENV !== "production") {
		console.log(`[email] ${to}: ${subject}`);
	}

	return { accepted: [to], subject, text, html };
};

module.exports = { sendEmail };
