const express = require('express');
const router = express.Router();
const menuController = require('../controllers/menu.controller');

router.get('/categories', menuController.getCategories);
router.get('/products', menuController.getMenuProducts);
router.post('/order', menuController.placeOnlineOrder);

module.exports = router;