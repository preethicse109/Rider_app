const express = require('express');
const router = express.Router();
const rideController = require('../controllers/rideController');

router.get('/', rideController.getAllRides);
router.get('/estimate', rideController.getEstimate);
router.post('/', rideController.createRide);
router.get('/rider/:riderId', rideController.getRiderRides); // Specific route first
router.get('/captain/:captainId', rideController.getCaptainRides);
router.get('/:id', rideController.getRideById); // Generic later
router.get('/captain-reviews/:captainId', rideController.getCaptainReviews);
router.patch('/:id', rideController.updateRideStatus);
router.delete('/clear/all', rideController.deleteAllRides); // Specific route before generic ':id'
router.delete('/:id', rideController.deleteRide);
router.delete('/rider/:riderId/clear', rideController.deleteRiderHistory);

module.exports = router;
