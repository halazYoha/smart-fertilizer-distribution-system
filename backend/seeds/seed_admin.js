/**
 * Seed: Default Admin User
 *
 * Run: node seeds/seed_admin.js
 *
 * Creates the default admin account with bcrypt-hashed password.
 * Change the password immediately after first login in production!
 */
'use strict';

require('dotenv').config({ path: '../.env' });

const bcrypt = require('bcryptjs');
const db     = require('../src/config/db');

async function seedAdmin() {
  try {
    // Get admin role id
    const adminRole = await db('roles').where({ name: 'admin' }).first();
    if (!adminRole) {
      console.error('❌ "admin" role not found. Run migration first.');
      process.exit(1);
    }

    const username  = 'admin';
    const password  = 'Admin@1234';           // ← change after first login
    const saltRounds = parseInt(process.env.BCRYPT_SALT_ROUNDS) || 12;
    const hash      = await bcrypt.hash(password, saltRounds);

    const existing = await db('users').where({ username }).first();
    if (existing) {
      console.log('⚠️  Admin user already exists. Skipping.');
      return;
    }

    await db('users').insert({
      role_id:       adminRole.id,
      first_name:    'System',
      last_name:     'Administrator',
      username,
      email:         'admin@sfds.gov.et',
      phone:         '+251911000000',
      password_hash: hash,
      is_active:     true,
    });

    console.log('✅ Admin user seeded successfully.');
    console.log('   Username:', username);
    console.log('   Password:', password);
    console.log('   ⚠️  Change the password immediately after first login!');
  } catch (err) {
    console.error('❌ Seed failed:', err.message);
    process.exit(1);
  } finally {
    await db.destroy();
  }
}

seedAdmin();
