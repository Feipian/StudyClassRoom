'use strict';

const express = require('express');
const Room = require('../models/room');

const router = express.Router();

router.get('/', (_req, res) => {
  res.json(Room.getAll());
});

router.get('/:id', (req, res) => {
  const room = Room.getById(req.params.id);
  if (!room) return res.status(404).json({ error: 'Room not found' });
  res.json(room);
});

router.post('/', (req, res) => {
  try {
    const room = Room.create(req.body);
    res.status(201).json(room);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.post('/:id/join', (req, res) => {
  const { userId } = req.body;
  if (!userId) return res.status(400).json({ error: 'userId is required' });
  try {
    const room = Room.join(req.params.id, userId);
    res.json(room);
  } catch (err) {
    const status = err.message === 'room not found' ? 404 : 400;
    res.status(status).json({ error: err.message });
  }
});

router.post('/:id/leave', (req, res) => {
  const { userId } = req.body;
  if (!userId) return res.status(400).json({ error: 'userId is required' });
  try {
    const room = Room.leave(req.params.id, userId);
    res.json(room || { message: 'room deleted (no players remaining)' });
  } catch (err) {
    const status = err.message === 'room not found' ? 404 : 400;
    res.status(status).json({ error: err.message });
  }
});

router.delete('/:id', (req, res) => {
  const removed = Room.remove(req.params.id);
  if (!removed) return res.status(404).json({ error: 'Room not found' });
  res.status(204).end();
});

module.exports = router;
