const express = require('express');
const router = express.Router();

const DEV_USER_ID = 'dev-user-001';

const wardrobeStore = new Map();

wardrobeStore.set(DEV_USER_ID, []);

router.get('/', (req, res) => {
  const userId = DEV_USER_ID;
  const items = wardrobeStore.get(userId) || [];
  const { category, style, search } = req.query;

  let filtered = items;

  if (category) {
    filtered = filtered.filter(i => i.category === category);
  }
  if (style) {
    filtered = filtered.filter(i => i.style === style);
  }
  if (search) {
    const q = search.toLowerCase();
    filtered = filtered.filter(i =>
      i.name.toLowerCase().includes(q) ||
      (i.brand && i.brand.toLowerCase().includes(q))
    );
  }

  res.json({ items: filtered });
});

router.get('/stats/summary', (req, res) => {
  const items = wardrobeStore.get(DEV_USER_ID) || [];
  const stats = {};
  items.forEach(item => {
    if (!stats[item.category]) stats[item.category] = { count: 0 };
    stats[item.category].count++;
  });
  res.json({ stats, totalItems: items.length });
});

router.get('/:id', (req, res) => {
  const items = wardrobeStore.get(DEV_USER_ID) || [];
  const item = items.find(i => i.id === req.params.id);
  if (!item) return res.status(404).json({ message: 'Item not found' });
  res.json(item);
});

router.post('/', (req, res) => {
  const userId = DEV_USER_ID;
  if (!wardrobeStore.has(userId)) wardrobeStore.set(userId, []);

  const item = {
    id: req.body.id || Date.now().toString(),
    ...req.body,
    createdAt: new Date().toISOString(),
  };

  wardrobeStore.get(userId).push(item);
  res.status(201).json(item);
});

router.put('/:id', (req, res) => {
  const items = wardrobeStore.get(DEV_USER_ID) || [];
  const index = items.findIndex(i => i.id === req.params.id);
  if (index === -1) return res.status(404).json({ message: 'Item not found' });

  items[index] = { ...items[index], ...req.body };
  res.json(items[index]);
});

router.delete('/:id', (req, res) => {
  const items = wardrobeStore.get(DEV_USER_ID) || [];
  const index = items.findIndex(i => i.id === req.params.id);
  if (index === -1) return res.status(404).json({ message: 'Item not found' });

  items.splice(index, 1);
  res.json({ message: 'Item deleted' });
});

module.exports = router;
