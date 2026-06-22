const express = require('express');
const {
  register,
  login,
  googleLogin,
  guestLogin,
  requestOtp,
  verifyOtp,
  getMe
} = require('../controllers/auth.controller');
const { protect } = require('../middleware/auth.middleware');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.post('/google', googleLogin);
router.post('/guest', guestLogin);
router.post('/otp/request', requestOtp);
router.post('/otp/verify', verifyOtp);
router.get('/me', protect, getMe);

module.exports = router;
