const jwt = require('jsonwebtoken');

const DEV_USER_ID = 'dev-user-001';

const devAuth = (req, res, next) => {
  if (process.env.NODE_ENV === 'production') {
    try {
      const token = req.header('Authorization')?.replace('Bearer ', '');

      if (!token) {
        return res.status(401).json({ message: 'No token, authorization denied' });
      }

      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key');
      req.userId = decoded.userId;
      next();
    } catch (error) {
      res.status(401).json({ message: 'Token is not valid' });
    }
  } else {
    req.userId = DEV_USER_ID;
    next();
  }
};

module.exports = devAuth;
