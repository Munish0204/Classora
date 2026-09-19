const bcrypt = require('bcryptjs');
const User = require('../models/User');
const generateToken = require('../utils/generateToken');

exports.register = async (req, res, next) => {
  try {
    const { name, email, employeeId, password } = req.body;
    if (!name || !email || !employeeId || !password) {
      return res.status(400).json({ success: false, message: 'Name, email, employee ID and password are required' });
    }
    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Password must be at least 6 characters' });
    }
    const normalizedEmail = email.toLowerCase().trim();
    const existingUser = await User.findOne({ email: normalizedEmail });
    if (existingUser) return res.status(409).json({ success: false, message: 'Email already registered' });

    const user = await User.create({
      name: name.trim(),
      email: normalizedEmail,
      password: await bcrypt.hash(password, 12),
      role: 'teacher',
      employeeId: employeeId.trim(),
    });
    return res.status(201).json({ success: true, message: 'Staff account created successfully', user: { id: user._id, name: user.name, email: user.email, role: user.role } });
  } catch (error) {
    return next(error);
  }
};

exports.forgotPassword = async (req, res, next) => {
  try {
    const email = req.body.email?.toLowerCase().trim();
    if (!email) return res.status(400).json({ success: false, message: 'Email is required' });
    return res.json({ success: true, message: 'If the account exists, a password reset link has been sent.' });
  } catch (error) {
    return next(error);
  }
};

exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) return res.status(400).json({ success: false, message: 'Email and password are required' });

    const user = await User.findOne({ email: email.toLowerCase().trim(), role: 'teacher' });
    if (!user || !user.isActive || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ success: false, message: 'Invalid teacher credentials' });
    }

    return res.json({
      success: true,
      message: 'Login successful',
      token: generateToken(user),
      user: { id: user._id, name: user.name, email: user.email, role: user.role, phone: user.phone, profileImage: user.profileImage },
    });
  } catch (error) {
    return next(error);
  }
};
