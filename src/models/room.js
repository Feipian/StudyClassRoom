'use strict';

const { v4: uuidv4 } = require('../utils/uuid');
const db = require('../database');

const STORE = 'rooms';
const MAX_PLAYERS = 4;

function getAll() {
  return Object.values(db.load(STORE));
}

function getById(id) {
  const store = db.load(STORE);
  return store[id] || null;
}

function create({ name, maxPlayers = MAX_PLAYERS } = {}) {
  if (!name || typeof name !== 'string' || name.trim() === '') {
    throw new Error('room name is required');
  }
  const store = db.load(STORE);
  const room = {
    id: uuidv4(),
    name: name.trim(),
    maxPlayers,
    players: [],
    status: 'waiting',
    createdAt: new Date().toISOString(),
  };
  store[room.id] = room;
  db.save(STORE, store);
  return room;
}

function join(roomId, userId) {
  const store = db.load(STORE);
  const room = store[roomId];
  if (!room) throw new Error('room not found');
  if (room.players.includes(userId)) throw new Error('user already in room');
  if (room.players.length >= room.maxPlayers) throw new Error('room is full');
  if (room.status !== 'waiting') throw new Error(`cannot join room (status: ${room.status})`);
  room.players.push(userId);
  if (room.players.length === room.maxPlayers) {
    room.status = 'playing';
  }
  store[roomId] = room;
  db.save(STORE, store);
  return room;
}

function leave(roomId, userId) {
  const store = db.load(STORE);
  const room = store[roomId];
  if (!room) throw new Error('room not found');
  const idx = room.players.indexOf(userId);
  if (idx === -1) throw new Error('user not in room');
  room.players.splice(idx, 1);
  if (room.status === 'playing') {
    room.status = 'waiting';
  }
  if (room.players.length === 0) {
    delete store[roomId];
    db.save(STORE, store);
    return null;
  }
  store[roomId] = room;
  db.save(STORE, store);
  return room;
}

function remove(id) {
  const store = db.load(STORE);
  if (!store[id]) return false;
  delete store[id];
  db.save(STORE, store);
  return true;
}

module.exports = { getAll, getById, create, join, leave, remove };
