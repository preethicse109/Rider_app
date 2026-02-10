const express = require('express');
const router = express.Router();
const rideController = require('../controllers/rideController');

router.get('/', rideController.getAllRides);
router.post('/', rideController.createRide);
router.patch('/:id', rideController.updateRideStatus);
router.get('/rider/:riderId', rideController.getRiderRides);

module.exports = router;
