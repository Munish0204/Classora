const express = require("express");

const app = express();

app.use(express.json());

app.get("/health", (_request, response) => {
	response.json({ status: "ok" });
});

module.exports = app;
