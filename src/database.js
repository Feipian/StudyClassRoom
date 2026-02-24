'use strict';

const fs = require('fs');
const path = require('path');

const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, '..', 'data');

function getFilePath(name) {
  return path.join(DATA_DIR, `${name}.json`);
}

function load(name) {
  const file = getFilePath(name);
  if (!fs.existsSync(file)) {
    return {};
  }
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch {
    return {};
  }
}

function save(name, data) {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
  fs.writeFileSync(getFilePath(name), JSON.stringify(data, null, 2), 'utf8');
}

module.exports = { load, save };
