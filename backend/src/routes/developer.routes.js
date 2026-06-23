const express = require('express');
const router = express.Router();
const devController = require('../controllers/developer.controller');

router.post('/login', devController.login);
router.get('/businesses', devController.getAllBusinesses);
router.put('/business/plan', devController.updateBusinessPlan);
router.put('/business/feature', devController.toggleFeature);
router.post('/reset-password', devController.resetUserPassword);
router.get('/plans', devController.getPlans);
router.get('/database-stats', devController.getDatabaseStats);
router.post('/login-as-business', devController.loginAsBusiness);

module.exports = router;