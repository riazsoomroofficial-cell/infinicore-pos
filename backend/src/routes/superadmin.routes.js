const express = require('express');
const router = express.Router();
const saController = require('../controllers/superadmin.controller');

router.post('/login', saController.login);
router.get('/businesses', saController.getBusinesses);
router.post('/license', saController.createLicense);
router.put('/business/:businessId/toggle', saController.toggleBusiness);
router.get('/dashboard', saController.getDashboard);

module.exports = router;