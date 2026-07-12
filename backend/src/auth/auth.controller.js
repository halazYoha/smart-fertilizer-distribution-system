'use strict';

const AuthService = require('./auth.service');

/**
 * POST /api/v1/auth/login
 */
exports.login = async (req, res) => {
  const { username, password } = req.body;

  const ipAddress = req.ip || req.headers['x-forwarded-for'] || 'unknown';
  const device    = req.headers['user-agent'] || 'unknown';

  const data = await AuthService.login({ username, password, ipAddress, device });

  res.status(200).json({
    success:      true,
    message:      'Login successful.',
    accessToken:  data.accessToken,
    refreshToken: data.refreshToken,
    user:         data.user,
  });
};

/**
 * POST /api/v1/auth/logout
 */
exports.logout = async (req, res) => {
  const { refreshToken } = req.body;
  await AuthService.logout(refreshToken);

  res.status(200).json({
    success: true,
    message: 'Logged out successfully.',
  });
};

/**
 * POST /api/v1/auth/refresh
 */
exports.refresh = async (req, res) => {
  const { refreshToken } = req.body;
  const data = await AuthService.refreshAccessToken(refreshToken);

  res.status(200).json({
    success:     true,
    accessToken: data.accessToken,
  });
};

/**
 * GET /api/v1/auth/me  (requires protect middleware)
 */
exports.getMe = async (req, res) => {
  const user = await AuthService.getMe(req.user.id);

  res.status(200).json({
    success: true,
    user,
  });
};
