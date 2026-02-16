const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookingController');

// Define routes
router.post('/', bookingController.createBooking);
router.get('/', bookingController.getAllBookings);
router.get('/rider/:riderId', bookingController.getBookingsByRider);
router.get('/captain/:captainId', bookingController.getBookingsByCaptain);
router.patch('/:id/status', bookingController.updateBookingStatus);
router.delete('/:id', bookingController.deleteBooking);

module.exports = router;
