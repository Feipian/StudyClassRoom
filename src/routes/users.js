'use strict';

const express = require('express');
const User = require('../models/user');

const router = express.Router();

router.get('/', (_req, res) => {
  res.json(User.getAll());
});

router.get('/:id', (req, res) => {
  const user = User.getById(req.params.id);
  if (!user) return res.status(404).json({ error: 'User not found' });
  res.json(user);
});

router.post('/', (req, res) => {
  try {
    const user = User.create(req.body);
    res.status(201).json(user);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.patch('/:id', (req, res) => {
  const user = User.update(req.params.id, req.body);
  if (!user) return res.status(404).json({ error: 'User not found' });
  res.json(user);
});

router.delete('/:id', (req, res) => {
  const removed = User.remove(req.params.id);
  if (!removed) return res.status(404).json({ error: 'User not found' });
  res.status(204).end();
});

module.exports = router;
