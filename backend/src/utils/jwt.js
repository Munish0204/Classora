const jwt = require("jsonwebtoken");

const secret = () => {
	if (!process.env.JWT_SECRET) throw new Error("JWT_SECRET is not configured");
	return process.env.JWT_SECRET;
};

const sign = (payload, options = {}) => jwt.sign(payload, secret(), { expiresIn: "7d", ...options });
const verify = (token) => jwt.verify(token, secret());

module.exports = { sign, verify };
