const express = require('express');
const router = express.Router();
const { register, login, getCurrentUser, changePassword, checkMaintenanceStatus } = require('../controllers/authController');
const { updateProfile } = require('../controllers/authController');
const { auth } = require('../middleware/auth');


router.post('/register', register);
router.post('/login', login);
router.get('/maintenance-status', checkMaintenanceStatus);
router.get('/me', auth, getCurrentUser);
router.put('/me', auth, updateProfile);
// Đổi mật khẩu
router.post('/change-password', auth, changePassword);

module.exports = router;
