const bcrypt = require("bcryptjs");
const jwt = require("../utils/jwt");

const hashPassword = (password) => bcrypt.hash(password, 12);
const comparePassword = (password, hash) => bcrypt.compare(password, hash);
const createToken = (user) => jwt.sign({ id: user._id, role: user.role });

module.exports = { hashPassword, comparePassword, createToken };
