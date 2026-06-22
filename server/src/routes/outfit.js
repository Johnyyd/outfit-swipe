const express = require('express');
const router = express.Router();

const DEV_USER_ID = 'dev-user-001';

const outfitStore = new Map();
outfitStore.set(DEV_USER_ID, { liked: [], favorites: [] });

function generateOutfitRecommendations(wardrobe, occasion, season, limit) {
  const tops = wardrobe.filter(i => i.category === 'top');
  const bottoms = wardrobe.filter(i => i.category === 'bottom');
  const shoes = wardrobe.filter(i => i.category === 'shoes');
  const accessories = wardrobe.filter(i =>
    ['accessory', 'jewelry', 'hat', 'bag'].includes(i.category)
  );

  const outfits = [];

  for (const top of tops) {
    for (const bottom of bottoms) {
      const matchScore = calculateMatchScore(top, bottom);

      if (matchScore > 0.5) {
        const items = [top, bottom];

        if (shoes.length > 0) {
          items.push(shoes[Math.floor(Math.random() * shoes.length)]);
        }
        if (accessories.length > 0) {
          items.push(accessories[Math.floor(Math.random() * accessories.length)]);
        }

        outfits.push({
          id: `outfit_${top.id}_${bottom.id}`,
          name: `${top.name} + ${bottom.name}`,
          items,
          occasion: occasion || 'casual',
          season: season || 'allSeason',
          matchScore,
          tags: [top.style, `${top.category}-${bottom.category}`, `${Math.round(matchScore * 100)}% match`],
          isFavorite: false,
          createdAt: new Date().toISOString(),
        });
      }
    }
  }

  if (outfits.length === 0 && tops.length > 0 && bottoms.length === 0) {
    for (const top of tops) {
      outfits.push({
        id: `outfit_${top.id}_solo`,
        name: top.name,
        items: [top],
        occasion: occasion || 'casual',
        season: season || 'allSeason',
        matchScore: 0.7,
        tags: [top.style, 'solo'],
        isFavorite: false,
        createdAt: new Date().toISOString(),
      });
    }
  }

  outfits.sort((a, b) => b.matchScore - a.matchScore);
  return outfits.slice(0, limit);
}

function calculateMatchScore(item1, item2) {
  let score = 0;

  if (item1.style === item2.style) {
    score += 0.4;
  } else if (areStylesCompatible(item1.style, item2.style)) {
    score += 0.2;
  }

  const colors1 = item1.colors || [];
  const colors2 = item2.colors || [];
  if (areColorsCompatible(colors1, colors2)) {
    score += 0.4;
  } else {
    score += 0.1;
  }

  score += 0.2;
  return Math.min(score, 1.0);
}

function areStylesCompatible(s1, s2) {
  const map = {
    casual: ['streetwear', 'minimalist'],
    formal: ['elegant'],
    sporty: ['casual', 'streetwear'],
    elegant: ['formal', 'minimalist'],
    streetwear: ['casual', 'sporty'],
    bohemian: ['casual'],
    minimalist: ['casual', 'elegant'],
  };
  return map[s1]?.includes(s2) || false;
}

function areColorsCompatible(c1, c2) {
  const neutral = ['black', 'white', 'gray', 'beige', 'brown'];
  if (c1.some(c => neutral.includes(c)) || c2.some(c => neutral.includes(c))) return true;
  return c1.some(c1 => c2.some(c2 => c1 === c2));
}

router.post('/recommend', (req, res) => {
  const { wardrobe = [], occasion, season, limit = 10 } = req.body;
  const outfits = generateOutfitRecommendations(wardrobe, occasion, season, limit);
  res.json({ outfits });
});

router.get('/', (req, res) => {
  const store = outfitStore.get(DEV_USER_ID) || { liked: [], favorites: [] };
  const { occasion, favorite } = req.query;

  let outfits = store.liked;

  if (occasion) outfits = outfits.filter(o => o.occasion === occasion);
  if (favorite === 'true') outfits = outfits.filter(o => o.isFavorite);

  res.json({ outfits });
});

router.post('/:id/like', (req, res) => {
  const store = outfitStore.get(DEV_USER_ID) || { liked: [], favorites: [] };
  const outfit = req.body;

  if (!store.liked.find(o => o.id === outfit.id)) {
    store.liked.unshift(outfit);
  }

  outfitStore.set(DEV_USER_ID, store);
  res.json({ message: 'Outfit liked' });
});

router.post('/:id/favorite', (req, res) => {
  const store = outfitStore.get(DEV_USER_ID) || { liked: [], favorites: [] };
  const outfitIndex = store.liked.findIndex(o => o.id === req.params.id);

  if (outfitIndex !== -1) {
    store.liked[outfitIndex].isFavorite = !store.liked[outfitIndex].isFavorite;
    outfitStore.set(DEV_USER_ID, store);
    res.json({ isFavorite: store.liked[outfitIndex].isFavorite });
  } else {
    res.status(404).json({ message: 'Outfit not found' });
  }
});

router.post('/', (req, res) => {
  const store = outfitStore.get(DEV_USER_ID) || { liked: [], favorites: [] };
  const outfit = {
    id: req.body.id || `outfit_${Date.now()}`,
    ...req.body,
    createdAt: new Date().toISOString(),
  };
  store.liked.unshift(outfit);
  outfitStore.set(DEV_USER_ID, store);
  res.status(201).json(outfit);
});

router.delete('/:id', (req, res) => {
  const store = outfitStore.get(DEV_USER_ID) || { liked: [], favorites: [] };
  store.liked = store.liked.filter(o => o.id !== req.params.id);
  outfitStore.set(DEV_USER_ID, store);
  res.json({ message: 'Outfit deleted' });
});

module.exports = router;
