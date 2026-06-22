const mongoose = require('mongoose');

const outfitSchema = new mongoose.Schema({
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
  items: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'ClothingItem',
  }],
  occasion: {
    type: String,
    enum: ['work', 'date', 'casual', 'party', 'gym', 'travel', 'wedding', 'interview'],
    required: true,
  },
  season: {
    type: String,
    enum: ['spring', 'summer', 'fall', 'winter', 'allSeason'],
    default: 'allSeason',
  },
  matchScore: {
    type: Number,
    min: 0,
    max: 1,
    default: 0,
  },
  tags: [String],
  isFavorite: {
    type: Boolean,
    default: false,
  },
  isPublic: {
    type: Boolean,
    default: false,
  },
  likes: {
    type: Number,
    default: 0,
  },
}, {
  timestamps: true,
});

outfitSchema.index({ user: 1, occasion: 1 });
outfitSchema.index({ user: 1, isFavorite: 1 });

module.exports = mongoose.model('Outfit', outfitSchema);
