'use strict';

const { test, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');
const os = require('os');

// Point the database at a temp directory for tests BEFORE any module is loaded
const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'study-classroom-test-'));
process.env.DATA_DIR = tmpDir;

function freshModules() {
  [
    require.resolve('../src/database'),
    require.resolve('../src/models/user'),
    require.resolve('../src/models/room'),
    require.resolve('../src/utils/uuid'),
  ].forEach((m) => delete require.cache[m]);
  return {
    User: require('../src/models/user'),
    Room: require('../src/models/room'),
  };
}

function cleanData() {
  for (const f of fs.readdirSync(tmpDir)) {
    if (f.endsWith('.json')) fs.unlinkSync(path.join(tmpDir, f));
  }
}

// ── User model tests ─────────────────────────────────────────────────────────

test('User.create - creates a user with defaults', () => {
  cleanData();
  const { User } = freshModules();
  const user = User.create({ username: 'alice' });
  assert.equal(user.username, 'alice');
  assert.equal(user.score, 0);
  assert.equal(user.level, 1);
  assert.ok(user.id);
  assert.ok(user.createdAt);
});

test('User.create - rejects duplicate username', () => {
  cleanData();
  const { User } = freshModules();
  User.create({ username: 'bob' });
  assert.throws(() => User.create({ username: 'bob' }), /already exists/);
});

test('User.create - rejects empty username', () => {
  cleanData();
  const { User } = freshModules();
  assert.throws(() => User.create({ username: '' }), /required/);
});

test('User.getById - returns user by id', () => {
  cleanData();
  const { User } = freshModules();
  const created = User.create({ username: 'carol' });
  const found = User.getById(created.id);
  assert.deepEqual(found, created);
});

test('User.getById - returns null for unknown id', () => {
  cleanData();
  const { User } = freshModules();
  assert.equal(User.getById('no-such-id'), null);
});

test('User.getByUsername - finds user by username', () => {
  cleanData();
  const { User } = freshModules();
  const created = User.create({ username: 'dave' });
  assert.equal(User.getByUsername('dave').id, created.id);
});

test('User.update - updates score and level', () => {
  cleanData();
  const { User } = freshModules();
  const user = User.create({ username: 'eve' });
  const updated = User.update(user.id, { score: 100, level: 5 });
  assert.equal(updated.score, 100);
  assert.equal(updated.level, 5);
});

test('User.update - returns null for unknown id', () => {
  cleanData();
  const { User } = freshModules();
  assert.equal(User.update('no-such-id', { score: 1 }), null);
});

test('User.remove - deletes a user', () => {
  cleanData();
  const { User } = freshModules();
  const user = User.create({ username: 'frank' });
  assert.equal(User.remove(user.id), true);
  assert.equal(User.getById(user.id), null);
});

test('User.remove - returns false for unknown id', () => {
  cleanData();
  const { User } = freshModules();
  assert.equal(User.remove('no-such-id'), false);
});

test('User.getAll - returns all users', () => {
  cleanData();
  const { User } = freshModules();
  User.create({ username: 'g1' });
  User.create({ username: 'g2' });
  assert.equal(User.getAll().length, 2);
});

// ── Room model tests ──────────────────────────────────────────────────────────

test('Room.create - creates a room', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'room1' });
  assert.equal(room.name, 'room1');
  assert.equal(room.status, 'waiting');
  assert.deepEqual(room.players, []);
  assert.equal(room.maxPlayers, 4);
});

test('Room.create - rejects empty name', () => {
  cleanData();
  const { Room } = freshModules();
  assert.throws(() => Room.create({ name: '' }), /required/);
});

test('Room.join - adds player to room', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r2' });
  const updated = Room.join(room.id, 'user-1');
  assert.ok(updated.players.includes('user-1'));
});

test('Room.join - changes status to playing when full', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r3', maxPlayers: 2 });
  Room.join(room.id, 'u1');
  const updated = Room.join(room.id, 'u2');
  assert.equal(updated.status, 'playing');
});

test('Room.join - rejects duplicate player', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r4' });
  Room.join(room.id, 'u1');
  assert.throws(() => Room.join(room.id, 'u1'), /already in room/);
});

test('Room.join - rejects join when room is full', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r5', maxPlayers: 1 });
  Room.join(room.id, 'u1');
  assert.throws(() => Room.join(room.id, 'u2'), /full/);
});

test('Room.leave - removes player from room', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r6' });
  Room.join(room.id, 'u1');
  const updated = Room.leave(room.id, 'u1');
  assert.equal(updated, null); // room deleted when empty
});

test('Room.leave - room still exists with remaining players', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r7' });
  Room.join(room.id, 'u1');
  Room.join(room.id, 'u2');
  const updated = Room.leave(room.id, 'u1');
  assert.ok(updated);
  assert.ok(!updated.players.includes('u1'));
});

test('Room.leave - resets status to waiting after player leaves', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r8', maxPlayers: 2 });
  Room.join(room.id, 'u1');
  Room.join(room.id, 'u2'); // room is now 'playing'
  const updated = Room.leave(room.id, 'u1');
  assert.equal(updated.status, 'waiting');
});

test('Room.remove - deletes a room', () => {
  cleanData();
  const { Room } = freshModules();
  const room = Room.create({ name: 'r9' });
  assert.equal(Room.remove(room.id), true);
  assert.equal(Room.getById(room.id), null);
});

after(() => {
  fs.rmSync(tmpDir, { recursive: true, force: true });
});
