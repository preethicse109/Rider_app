const express = require('express');
const router = express.Router();
const captainController = require('../controllers/captainController');

router.get('/', captainController.getAllCaptains);
router.get('/:id', captainController.getCaptainById);
router.post('/', captainController.createCaptain);
router.patch('/:id', captainController.updateCaptain);
router.delete('/:id', captainController.deleteCaptain);

module.exports = router;
