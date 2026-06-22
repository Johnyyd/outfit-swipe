const mongoose = require('mongoose');

const clothingItemSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  name: {
    type: String,
    required: true,
    trim: true,
  },
  imageUrl: {
    type: String,
    required: true,
  },
  category: {
    type: String,
    enum: ['top', 'bottom', 'dress', 'outerwear', 'shoes', 'accessory', 'bag', 'hat', 'jewelry'],
    required: true,
  },
  colors: [{
    type: String,
    enum: ['red', 'orange', 'yellow', 'green', 'blue', 'purple', 'pink', 'brown', 'black', 'white', 'gray', 'beige'],
  }],
  style: {
    type: String,
    enum: ['casual', 'formal', 'sporty', 'elegant', 'streetwear', 'bohemian', 'minimalist'],
    required: true,
  },
  brand: {
    type: String,
    trim: true,
    default: null,
  },
  confidence: {
    type: Number,
    min: 0,
    max: 1,
  },
  metadata: {
    type: Map,
    of: mongoose.Schema.Types.Mixed,
    default: {},
  },
  isAvailable: {
    type: Boolean,
    default: true,
  },
}, {
  timestamps: true,
});

clothingItemSchema.index({ user: 1, category: 1 });
clothingItemSchema.index({ user: 1, style: 1 });

module.exports = mongoose.model('ClothingItem', clothingItemSchema);
