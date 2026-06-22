const express = require('express');
const router = express.Router();

router.post('/', (req, res) => {
  res.status(201).json({
    imageUrl: '/uploads/placeholder.jpg',
    thumbnailUrl: '/uploads/thumb-placeholder.jpg',
    originalName: 'uploaded-image.jpg',
    size: 0,
    message: 'Upload simulated (in-memory mode)',
  });
});

router.post('/multiple', (req, res) => {
  res.json({
    images: [{
      imageUrl: '/uploads/placeholder.jpg',
      originalName: 'uploaded-image.jpg',
      size: 0,
    }],
    message: 'Upload simulated (in-memory mode)',
  });
});

module.exports = router;
