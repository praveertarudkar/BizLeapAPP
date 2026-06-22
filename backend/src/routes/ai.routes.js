const express = require('express');
const { synthesizeAsset, getAssetVault } = require('../controllers/ai.controller');
const { protect } = require('../middleware/auth.middleware');

const router = express.Router();

router.use(protect); // All AI routes are protected

router.post('/synthesize', synthesizeAsset);
router.get('/vault', getAssetVault);

module.exports = router;
