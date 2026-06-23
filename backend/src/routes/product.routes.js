const express = require('express');
const router = express.Router();
const productController = require('../controllers/product.controller');
const { authenticate, checkLicense } = require('../middleware/auth');

router.use(authenticate);
router.use(checkLicense);

router.post('/', productController.createProduct);
router.get('/', productController.getProducts);
router.get('/search', productController.quickSearch);
router.get('/barcode/:barcode', productController.getByBarcode);
router.get('/:id', productController.getProductById);
router.put('/:id', productController.updateProduct);
router.delete('/:id', productController.deleteProduct);

module.exports = router;