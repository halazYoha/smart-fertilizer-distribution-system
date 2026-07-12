'use strict';

const db = require('../config/db');

/**
 * Auth Repository — raw DB queries for authentication.
 */
const AuthRepository = {
  // ── Users ──────────────────────────────────────────────────

  /**
   * Find a user by username (for login).
   * Joins roles table to get role name.
   */
  async findByUsername(username) {
    return db('users as u')
      .join('roles as r', 'u.role_id', 'r.id')
      .where('u.username', username)
      .where('u.is_active', true)
      .select(
        'u.id',
        'u.first_name',
        'u.last_name',
        'u.username',
        'u.email',
        'u.phone',
        'u.password_hash',
        'u.profile_image',
        'u.last_login',
        'r.id as role_id',
        'r.name as role',
      )
      .first();
  },

  /**
   * Find user by ID (used in /me and token refresh).
   */
  async findById(id) {
    return db('users as u')
      .join('roles as r', 'u.role_id', 'r.id')
      .where('u.id', id)
      .where('u.is_active', true)
      .select(
        'u.id',
        'u.first_name',
        'u.last_name',
        'u.username',
        'u.email',
        'u.phone',
        'u.profile_image',
        'u.last_login',
        'r.id as role_id',
        'r.name as role',
      )
      .first();
  },

  /**
   * Update last_login timestamp.
   */
  async updateLastLogin(userId) {
    return db('users').where({ id: userId }).update({ last_login: db.fn.now() });
  },

  // ── Refresh Tokens ──────────────────────────────────────────

  /**
   * Save a new refresh token for a user.
   */
  async saveRefreshToken({ userId, token, expiresAt }) {
    const [row] = await db('refresh_tokens')
      .insert({ user_id: userId, token, expires_at: expiresAt })
      .returning('id');
    return row;
  },

  /**
   * Find a refresh token record by token string.
   */
  async findRefreshToken(token) {
    return db('refresh_tokens')
      .where({ token, revoked: false })
      .where('expires_at', '>', db.fn.now())
      .first();
  },

  /**
   * Revoke a specific refresh token.
   */
  async revokeRefreshToken(token) {
    return db('refresh_tokens').where({ token }).update({ revoked: true });
  },

  /**
   * Revoke all refresh tokens for a user (logout all devices).
   */
  async revokeAllUserTokens(userId) {
    return db('refresh_tokens').where({ user_id: userId, revoked: false }).update({ revoked: true });
  },

  // ── Login Logs ──────────────────────────────────────────────

  /**
   * Write a login attempt log entry.
   */
  async logLoginAttempt({ userId, ipAddress, device, success }) {
    return db('login_logs').insert({
      user_id:    userId   || null,
      ip_address: ipAddress,
      device:     device   || null,
      success,
    });
  },
};

module.exports = AuthRepository;
