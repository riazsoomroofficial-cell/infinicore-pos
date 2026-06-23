const express = require('express');
const router = express.Router();
const userController = require('../controllers/user.controller');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);
router.post('/', userController.createUser);
router.get('/', userController.getUsers);
router.put('/:userId/toggle', userController.toggleUser);
router.post('/reset-password', userController.resetPassword);

module.exports = router;