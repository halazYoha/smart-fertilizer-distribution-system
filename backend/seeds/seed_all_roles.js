'use strict';

require('dotenv').config({ path: '../.env' });

const bcrypt = require('bcryptjs');
const db     = require('../src/config/db');

async function seedAll() {
  try {
    const saltRounds = parseInt(process.env.BCRYPT_SALT_ROUNDS) || 12;

    const rolesList = [
      { name: 'admin',                first: 'System',      last: 'Administrator', username: 'admin',     pass: 'Admin@1234',     email: 'admin@sfds.gov.et',     phone: '+251911000000' },
      { name: 'agricultural_officer', first: 'Abebe',       last: 'Bekele',        username: 'officer',   pass: 'Officer@1234',   email: 'officer@sfds.gov.et',   phone: '+251911000001' },
      { name: 'cashier',              first: 'Chala',       last: 'Demissie',      username: 'cashier',   pass: 'Cashier@1234',   email: 'cashier@sfds.gov.et',   phone: '+251911000002' },
      { name: 'warehouse_officer',    first: 'Werku',       last: 'Alemu',         username: 'warehouse', pass: 'Warehouse@1234', email: 'warehouse@sfds.gov.et', phone: '+251911000003' },
      { name: 'farmer',               first: 'Hailemariam', last: 'Desalegn',      username: 'FM-10001',  pass: 'Farmer@1234',    email: 'farmer@sfds.gov.et',    phone: '+251911000004' }
    ];

    for (const r of rolesList) {
      const roleObj = await db('roles').where({ name: r.name }).first();
      if (!roleObj) {
        console.error(`❌ Role "${r.name}" not found.`);
        continue;
      }

      const existing = await db('users').where({ username: r.username }).first();
      if (existing) {
        console.log(`⚠️ User "${r.username}" already exists. Skipping.`);
        continue;
      }

      const hash = await bcrypt.hash(r.pass, saltRounds);

      await db('users').insert({
        role_id:       roleObj.id,
        first_name:    r.first,
        last_name:     r.last,
        username:      r.username,
        email:         r.email,
        phone:         r.phone,
        password_hash: hash,
        is_active:     true,
      });

      console.log(`✅ Seeded user [${r.name.toUpperCase()}]:`);
      console.log(`   Username/ID: ${r.username}`);
      console.log(`   Password:    ${r.pass}\n`);
    }

  } catch (err) {
    console.error('❌ Seeding failed:', err.message);
  } finally {
    await db.destroy();
  }
}

seedAll();
