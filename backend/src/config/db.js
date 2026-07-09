'use strict';

require('dotenv').config();

const knex = require('knex');
const logger = require('../utils/logger');

const db = knex({
  client: 'pg',
  connection: {
    host:     process.env.DB_HOST     || 'localhost',
    port:     parseInt(process.env.DB_PORT) || 5432,
    database: process.env.DB_NAME     || 'sfds_db',
    user:     process.env.DB_USER     || 'postgres',
    password: process.env.DB_PASSWORD || '',
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
  },
  pool: {
    min: 2,
    max: 10,
    afterCreate: (conn, done) => {
      conn.query('SET timezone="UTC";', (err) => done(err, conn));
    },
  },
  acquireConnectionTimeout: 10000,
});

// Log slow queries in development
if (process.env.NODE_ENV === 'development') {
  db.on('query', (queryData) => {
    logger.debug(`SQL: ${queryData.sql}`);
  });
}

module.exports = db;
