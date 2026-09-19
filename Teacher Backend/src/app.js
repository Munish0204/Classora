const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const authRoutes = require('./routes/auth.routes');
const teacherRoutes = require('./routes/teacherRoutes');
const errorMiddleware = require('./middleware/errorMiddleware');

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json());
app.use(morgan('dev'));

app.get('/health', (_req, res) => res.json({ success: true, service: 'teacher-backend' }));
app.use('/api/auth', authRoutes);
app.use('/api/teachers', teacherRoutes);
app.use(errorMiddleware);

module.exports = app;
