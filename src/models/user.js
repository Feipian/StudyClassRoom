'use strict';

const { v4: uuidv4 } = require('../utils/uuid');
const db = require('../database');

const STORE = 'users';

function getAll() {
  return Object.values(db.load(STORE));
}

function getById(id) {
  const store = db.load(STORE);
  return store[id] || null;
}

function getByUsername(username) {
  return getAll().find((u) => u.username === username) || null;
}

function create({ username, score = 0, level = 1 }) {
  if (!username || typeof username !== 'string' || username.trim() === '') {
    throw new Error('username is required');
  }
  if (getByUsername(username)) {
    throw new Error(`username "${username}" already exists`);
  }
  const store = db.load(STORE);
  const user = {
    id: uuidv4(),
    username: username.trim(),
    score,
    level,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  };
  store[user.id] = user;
  db.save(STORE, store);
  return user;
}

function update(id, fields) {
  const store = db.load(STORE);
  const user = store[id];
  if (!user) return null;
  const allowed = ['score', 'level'];
  for (const key of allowed) {
    if (fields[key] !== undefined) {
      user[key] = fields[key];
    }
  }
  user.updatedAt = new Date().toISOString();
  store[id] = user;
  db.save(STORE, store);
  return user;
}

function remove(id) {
  const store = db.load(STORE);
  if (!store[id]) return false;
  delete store[id];
  db.save(STORE, store);
  return true;
}

module.exports = { getAll, getById, getByUsername, create, update, remove };
