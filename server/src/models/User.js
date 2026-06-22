const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true,
  },
  password: {
    type: String,
    required: true,
    minlength: 6,
  },
  name: {
    type: String,
    required: true,
    trim: true,
  },
  avatar: {
    type: String,
    default: null,
  },
  preferences: {
    occasions: [String],
    styles: [String],
    colors: [String],
    budget: {
      type: String,
      enum: ['budget', 'mid-range', 'premium', 'luxury'],
      default: 'mid-range',
    },
  },
  wardrobe: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'ClothingItem',
  }],
  likedOutfits: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Outfit',
  }],
  favoriteOutfits: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Outfit',
  }],
}, {
  timestamps: true,
});

userSchema.pre('save', async function(next) {
  if (!this.isModified('password')) return next();
  
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

userSchema.methods.comparePassword = async function(candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

module.exports = mongoose.model('User', userSchema);
