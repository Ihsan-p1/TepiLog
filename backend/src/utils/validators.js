// Reusable input validators for auth-related endpoints.

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/** Text PostgreSQL can store: it refuses a NUL byte. */
const isText = (value, max) =>
  typeof value === 'string' && value.length <= max && !value.includes('\0');

/**
 * Validate an email address.
 * @returns {string|null} error message, or null if valid
 */
const validateEmail = (email) => {
  if (!isText(email, 255) || !EMAIL_REGEX.test(email)) {
    return 'Format email tidak valid';
  }
  return null;
};

/** One spelling per address: an email is the same in any letter case. */
const normalizeEmail = (email) => (typeof email === 'string' ? email.trim().toLowerCase() : email);

/**
 * Validate a username (already trimmed).
 * @returns {string|null} error message, or null if valid
 */
const validateUsername = (username) =>
  isText(username, 50) && username.length >= 3 ? null : 'Nama pengguna 3 sampai 50 karakter';

/**
 * Validate password strength.
 * Policy: minimal 8 karakter, mengandung minimal 1 huruf dan 1 angka.
 * @returns {string|null} error message, or null if valid
 */
const validatePassword = (password) => {
  if (typeof password !== 'string' || password.length < 8) {
    return 'Kata sandi minimal 8 karakter';
  }
  // bcrypt ignores everything after byte 72.
  if (Buffer.byteLength(password) > 72) {
    return 'Kata sandi maksimal 72 karakter';
  }
  if (!/[A-Za-z]/.test(password) || !/[0-9]/.test(password)) {
    return 'Kata sandi harus mengandung minimal 1 huruf dan 1 angka';
  }
  return null;
};

/**
 * Coordinates from query string or form fields. parseFloat alone would take
 * '12abc'.
 * @returns {{lat: number, lng: number}|null} null if missing, not a number, or off the globe
 */
const parseCoordinates = (lat, lng) => {
  if (![lat, lng].every((v) => typeof v === 'string' && v.trim() !== '')) return null;
  const point = { lat: Number(lat), lng: Number(lng) };
  // NaN fails both comparisons.
  return Math.abs(point.lat) <= 90 && Math.abs(point.lng) <= 180 ? point : null;
};

const UUID_REGEX = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const isUuid = (value) => typeof value === 'string' && UUID_REGEX.test(value);

module.exports = {
  isText,
  isUuid,
  normalizeEmail,
  parseCoordinates,
  validateEmail,
  validatePassword,
  validateUsername,
};
