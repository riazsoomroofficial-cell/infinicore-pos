const express = require('express');
const router = express.Router();
const shiftController = require('../controllers/shift.controller');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);
router.get('/summary', shiftController.getShiftSummary);

module.exports = router;