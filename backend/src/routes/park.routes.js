const express = require('express');
const router = express.Router();
const parkController = require('../controllers/park.controller');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.post('/', parkController.parkOrder);
router.get('/', parkController.getParkedOrders);
router.get('/:parkId/resume', parkController.resumeParkedOrder);
router.delete('/:parkId', parkController.deleteParkedOrder);

module.exports = router;