const mongoose = require("mongoose");

const isObjectId = (value) => mongoose.Types.ObjectId.isValid(value);

const isEmail = (value) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(value || ""));

const requiredFields = (body, fields) =>
    fields.filter((field) => body[field] === undefined || body[field] === null || body[field] === "");

const pagination = (query) => ({
    page: Math.max(Number.parseInt(query.page, 10) || 1, 1),
    limit: Math.min(Math.max(Number.parseInt(query.limit, 10) || 20, 1), 100),
});

module.exports = { isObjectId, isEmail, requiredFields, pagination };