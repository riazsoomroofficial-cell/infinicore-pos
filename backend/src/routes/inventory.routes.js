const express = require('express');
const router = express.Router();
const inventoryController = require('../controllers/inventory.controller');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.post('/add', inventoryController.addStock);
router.post('/remove', inventoryController.removeStock);
router.post('/adjust', inventoryController.adjustStock);
router.get('/low-stock', inventoryController.getLowStock);
router.get('/:productId/history', inventoryController.getStockHistory);

module.exports = router;