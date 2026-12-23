const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const { register, login, refresh, logout } = require('../controllers/auth.controller');

router.post('/register', register);
router.post('/login', login);
router.post('/refresh', refresh);
// Mengakhiri satu sesi cukup dengan refresh token-nya; semua sesi butuh access token.
router.post('/logout', (req, res, next) => (req.body?.all ? auth(req, res, next) : next()), logout);

module.exports = router;
