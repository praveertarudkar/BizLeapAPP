const express = require('express');
const { getLeads, addLead } = require('../controllers/crm.controller');
const { protect } = require('../middleware/auth.middleware');

const router = express.Router();

router.use(protect);

router.get('/leads', getLeads);
router.post('/leads', addLead);

module.exports = router;
