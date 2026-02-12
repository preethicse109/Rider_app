const express = require('express');
const router = express.Router();
const rideController = require('../controllers/rideController');

router.get('/', rideController.getAllRides);
router.post('/', rideController.createRide);
router.get('/rider/:riderId', rideController.getRiderRides); // Specific route first
router.get('/captain/:captainId', rideController.getCaptainRides);
router.get('/:id', rideController.getRideById); // Generic later
router.get('/captain-reviews/:captainId', rideController.getCaptainReviews);
router.patch('/:id', rideController.updateRideStatus);

module.exports = router;
