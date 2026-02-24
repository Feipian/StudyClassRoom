'use strict';

const express = require('express');
const usersRouter = require('./routes/users');
const roomsRouter = require('./routes/rooms');

const app = express();
app.use(express.json());

app.use('/users', usersRouter);
app.use('/rooms', roomsRouter);

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

const PORT = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
}

module.exports = app;
