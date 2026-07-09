'use strict';

// ── User Roles ────────────────────────────────────────────────
const ROLES = Object.freeze({
  FARMER:               'farmer',
  AGRICULTURAL_OFFICER: 'agricultural_officer',
  CASHIER:              'cashier',
  WAREHOUSE_OFFICER:    'warehouse_officer',
  ADMIN:                'admin',
});

// ── Estimation Status ─────────────────────────────────────────
const ESTIMATION_STATUS = Object.freeze({
  DRAFT:    'draft',       // Farmer submitted
  PENDING:  'pending',     // Fee paid, awaiting officer review
  APPROVED: 'approved',    // Officer approved
  REJECTED: 'rejected',    // Officer rejected
});

// ── Season Status ─────────────────────────────────────────────
const SEASON_STATUS = Object.freeze({
  UPCOMING: 'upcoming',
  ACTIVE:   'active',
  CLOSED:   'closed',
});

// ── Payment Types ─────────────────────────────────────────────
const PAYMENT_TYPE = Object.freeze({
  ESTIMATION_FEE:          'estimation_fee',
  INFRASTRUCTURE_FEE:      'infrastructure_fee',
  FERTILIZER_PAYMENT:      'fertilizer_payment',
});

// ── Payment Status ────────────────────────────────────────────
const PAYMENT_STATUS = Object.freeze({
  PENDING:   'pending',
  COMPLETED: 'completed',
  REFUNDED:  'refunded',
});

// ── Fertilizer Types ──────────────────────────────────────────
const FERTILIZER_TYPE = Object.freeze({
  DAP:  'dap',
  UREA: 'urea',
});

// ── Collection Status ─────────────────────────────────────────
const COLLECTION_STATUS = Object.freeze({
  PENDING:  'pending',
  PARTIAL:  'partial',
  COMPLETE: 'complete',
});

// ── National ID Status ────────────────────────────────────────
const ID_VERIFICATION_STATUS = Object.freeze({
  PENDING:  'pending',
  VERIFIED: 'verified',
  REJECTED: 'rejected',
});

// ── Land Certificate Status ───────────────────────────────────
const LAND_CERT_STATUS = Object.freeze({
  PENDING:  'pending',
  VERIFIED: 'verified',
  REJECTED: 'rejected',
});

// ── Notification Types ────────────────────────────────────────
const NOTIFICATION_TYPE = Object.freeze({
  SEASON_OPENED:          'season_opened',
  ESTIMATION_SUBMITTED:   'estimation_submitted',
  ESTIMATION_APPROVED:    'estimation_approved',
  ESTIMATION_REJECTED:    'estimation_rejected',
  PAYMENT_RECEIVED:       'payment_received',
  ALLOCATION_READY:       'allocation_ready',
  COLLECTION_CONFIRMED:   'collection_confirmed',
  SEASON_CLOSED:          'season_closed',
  GENERAL:                'general',
});

// ── Pagination Defaults ───────────────────────────────────────
const PAGINATION = Object.freeze({
  DEFAULT_PAGE:  1,
  DEFAULT_LIMIT: 20,
  MAX_LIMIT:     100,
});

// ── File Upload Limits ────────────────────────────────────────
const FILE_UPLOAD = Object.freeze({
  MAX_SIZE_MB:    10,
  ALLOWED_TYPES:  ['image/jpeg', 'image/png', 'image/webp', 'application/pdf'],
  CLOUDINARY_FOLDER: 'sfds',
});

module.exports = {
  ROLES,
  ESTIMATION_STATUS,
  SEASON_STATUS,
  PAYMENT_TYPE,
  PAYMENT_STATUS,
  FERTILIZER_TYPE,
  COLLECTION_STATUS,
  ID_VERIFICATION_STATUS,
  LAND_CERT_STATUS,
  NOTIFICATION_TYPE,
  PAGINATION,
  FILE_UPLOAD,
};
