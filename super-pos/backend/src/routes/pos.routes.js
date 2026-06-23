const express = require('express');
const router = express.Router();
const posController = require('../controllers/pos.controller');
const { authenticate } = require('../middleware/auth');
const { checkPermission } = require('../middleware/permissions');

// All routes require authentication
router.use(authenticate);

// Session management
router.post('/session/open', posController.openSession);
router.put('/session/:sessionId/close', posController.closeSession);

// Quick product search (for fast billing)
router.get('/search', posController.quickSearch);
router.get('/barcode/:barcode', posController.getByBarcode);

// Sales
router.post('/sale', checkPermission('can_create_sale'), posController.createSale);

// Hold/Park orders
router.post('/hold', posController.holdOrder);
router.get('/parked', posController.getParkedOrders);
router.get('/parked/:parkId/resume', posController.resumeParkedOrder);

// Returns
router.post('/return', checkPermission('can_process_return'), posController.processReturn);

// Split bill (advanced - later)
// router.post('/split/:orderId', posController.splitBill);

// Merge bill (advanced - later)
// router.post('/merge', posController.mergeBills);

module.exports = router;