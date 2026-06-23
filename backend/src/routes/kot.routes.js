const express = require('express');
const router = express.Router();
const kotController = require('../controllers/kot.controller');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.post('/', kotController.createKOT);
router.get('/pending', kotController.getPendingKOT);
router.put('/:kotId', kotController.updateKOTStatus);

module.exports = router;