const express = require('express');
const router = express.Router();
const orderController = require('../controllers/order.controller');
const { authenticate, checkLicense } = require('../middleware/auth');

router.use(authenticate);
router.use(checkLicense);

router.post('/', orderController.createOrder);
router.get('/', orderController.getOrders);
router.get('/summary', orderController.getTodaySummary);
router.get('/:id', orderController.getOrderById);

module.exports = router;