const express = require('express');
const router = express.Router();
const riderController = require('../controllers/riderController');

router.get('/', riderController.getAllRiders);
router.post('/', riderController.createRider);
router.patch('/:id', riderController.updateRider);
router.delete('/:id', riderController.deleteRider);

module.exports = router;
