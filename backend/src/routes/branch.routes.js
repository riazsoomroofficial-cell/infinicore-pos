const express = require('express');
const router = express.Router();
const branchController = require('../controllers/branch.controller');
const { authenticate, checkLicense } = require('../middleware/auth');

router.use(authenticate);
router.use(checkLicense);
router.post('/', branchController.createBranch);
router.get('/', branchController.getBranches);

module.exports = router;