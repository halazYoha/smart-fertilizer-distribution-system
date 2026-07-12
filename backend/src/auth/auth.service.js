'use strict';

const bcrypt    = require('bcryptjs');
const jwt       = require('jsonwebtoken');
const AuthRepository = require('./auth.repository');

// ── Token helpers ──────────────────────────────────────────────

/**
 * Sign a short-lived access token (e.g. 15m).
 */
const signAccessToken = (payload) =>
  jwt.sign(payload, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '15m',
  });

/**
 * Sign a long-lived refresh token (e.g. 30d).
 */
const signRefreshToken = (payload) =>
  jwt.sign(payload, process.env.JWT_REFRESH_SECRET, {
    expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '30d',
  });

/**
 * Compute expiry Date object for refresh token.
 */
const refreshExpiresAt = () => {
  const ms = parseDuration(process.env.JWT_REFRESH_EXPIRES_IN || '30d');
  return new Date(Date.now() + ms);
};

/** Simple duration parser: "30d" → ms */
function parseDuration(str) {
  const unit = str.slice(-1);
  const val  = parseInt(str.slice(0, -1), 10);
  const map  = { s: 1000, m: 60_000, h: 3_600_000, d: 86_400_000 };
  return val * (map[unit] || 1000);
}

// ── Auth Service ───────────────────────────────────────────────

const AuthService = {

  /**
   * LOGIN
   * - Validate credentials
   * - Issue access + refresh tokens
   * - Log attempt
   */
  async login({ username, password, ipAddress, device }) {
    const user = await AuthRepository.findByUsername(username);

    if (!user) {
      await AuthRepository.logLoginAttempt({ userId: null, ipAddress, device, success: false });
      const err = new Error('Invalid username or password.');
      err.statusCode = 401;
      throw err;
    }

    const passwordMatch = await bcrypt.compare(password, user.password_hash);
    if (!passwordMatch) {
      await AuthRepository.logLoginAttempt({ userId: user.id, ipAddress, device, success: false });
      const err = new Error('Invalid username or password.');
      err.statusCode = 401;
      throw err;
    }

    // Build token payload
    const payload = { id: user.id, role: user.role };

    const accessToken  = signAccessToken(payload);
    const refreshToken = signRefreshToken(payload);

    // Persist refresh token
    await AuthRepository.saveRefreshToken({
      userId:    user.id,
      token:     refreshToken,
      expiresAt: refreshExpiresAt(),
    });

    // Update last login
    await AuthRepository.updateLastLogin(user.id);

    // Log success
    await AuthRepository.logLoginAttempt({ userId: user.id, ipAddress, device, success: true });

    return {
      accessToken,
      refreshToken,
      user: {
        id:           user.id,
        name:         `${user.first_name} ${user.last_name}`,
        username:     user.username,
        email:        user.email,
        phone:        user.phone,
        role:         user.role,
        profileImage: user.profile_image,
        lastLogin:    user.last_login,
      },
    };
  },

  /**
   * LOGOUT
   * - Revoke the provided refresh token.
   */
  async logout(refreshToken) {
    if (!refreshToken) {
      const err = new Error('Refresh token is required for logout.');
      err.statusCode = 400;
      throw err;
    }
    await AuthRepository.revokeRefreshToken(refreshToken);
  },

  /**
   * REFRESH ACCESS TOKEN
   * - Validate refresh token signature + DB record
   * - Issue new access token
   */
  async refreshAccessToken(refreshToken) {
    if (!refreshToken) {
      const err = new Error('Refresh token is required.');
      err.statusCode = 401;
      throw err;
    }

    // Verify signature
    let decoded;
    try {
      decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);
    } catch {
      const err = new Error('Invalid or expired refresh token.');
      err.statusCode = 401;
      throw err;
    }

    // Check DB record is not revoked / expired
    const tokenRecord = await AuthRepository.findRefreshToken(refreshToken);
    if (!tokenRecord) {
      const err = new Error('Refresh token has been revoked or does not exist.');
      err.statusCode = 401;
      throw err;
    }

    // Fetch fresh user data
    const user = await AuthRepository.findById(decoded.id);
    if (!user) {
      const err = new Error('User no longer exists or is inactive.');
      err.statusCode = 401;
      throw err;
    }

    const newAccessToken = signAccessToken({ id: user.id, role: user.role });

    return { accessToken: newAccessToken };
  },

  /**
   * CURRENT USER (me)
   * - Called after protect middleware attaches req.user
   */
  async getMe(userId) {
    const user = await AuthRepository.findById(userId);
    if (!user) {
      const err = new Error('User not found.');
      err.statusCode = 404;
      throw err;
    }
    return {
      id:           user.id,
      name:         `${user.first_name} ${user.last_name}`,
      username:     user.username,
      email:        user.email,
      phone:        user.phone,
      role:         user.role,
      profileImage: user.profile_image,
      lastLogin:    user.last_login,
    };
  },
};

module.exports = AuthService;
