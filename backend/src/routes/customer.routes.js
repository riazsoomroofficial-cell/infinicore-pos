const express = require('express');
const router = express.Router();
const customerController = require('../controllers/customer.controller');
const { authenticate, checkLicense } = require('../middleware/auth');

router.use(authenticate);
router.use(checkLicense);

router.post('/', customerController.createCustomer);
router.get('/', customerController.getCustomers);
router.get('/:id', customerController.getCustomerById);
router.put('/:id', customerController.updateCustomer);
router.post('/:id/loyalty', customerController.addLoyaltyPoints);

module.exports = router;