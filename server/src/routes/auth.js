const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');

const DEV_USER = {
  id: 'dev-user-001',
  email: 'dev@outfitmatch.com',
  name: 'Developer',
};

router.post('/register', (req, res) => {
  const token = jwt.sign(
    { userId: DEV_USER.id },
    process.env.JWT_SECRET || 'dev-secret',
    { expiresIn: '30d' }
  );

  res.status(201).json({
    token,
    user: DEV_USER,
  });
});

router.post('/login', (req, res) => {
  const token = jwt.sign(
    { userId: DEV_USER.id },
    process.env.JWT_SECRET || 'dev-secret',
    { expiresIn: '30d' }
  );

  res.json({
    token,
    user: DEV_USER,
  });
});

router.get('/me', (req, res) => {
  res.json(DEV_USER);
});

router.put('/preferences', (req, res) => {
  res.json({ ...DEV_USER, preferences: req.body });
});

module.exports = router;
