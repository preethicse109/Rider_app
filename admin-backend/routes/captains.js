const express = require('express');
const router = express.Router();
const captainController = require('../controllers/captainController');

router.get('/', captainController.getAllCaptains);
router.get('/:id', captainController.getCaptainById);
router.post('/', captainController.createCaptain);
router.patch('/:id', captainController.updateCaptain);
router.delete('/:id', captainController.deleteCaptain);

// Phase 2: Driver Management Routes
router.patch('/:id/availability', captainController.updateAvailability);
router.patch('/:id/location', captainController.updateLocation);
router.get('/nearby/search', captainController.getNearbyDrivers);

// Admin Management
router.get('/admin/stats', captainController.getAdminStats);
router.patch('/:id/recharge', captainController.rechargeWallet);

module.exports = router;
