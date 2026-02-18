const Booking = require('../models/Booking');

// Create a new booking
exports.createBooking = async (req, res) => {
    try {
        console.log("Incoming Booking Data:", req.body);
        const {
            rider,
            captain,
            serviceType,
            vehicleType,
            pickupLocation,
            dropoffLocation,
            scheduledDate,
            scheduledTime,
            fare,
            distance,
            duration,
            durationDays,
            vehicleDetails
        } = req.body;

        const newBooking = new Booking({
            rider,
            captain,
            serviceType,
            vehicleType,
            pickupLocation,
            dropoffLocation,
            scheduledDate,
            scheduledTime,
            fare,
            distance,
            duration,
            durationDays,
            vehicleDetails
        });

        console.log("Saving new booking...");
        const savedBooking = await newBooking.save();
        console.log("Booking saved successfully:", savedBooking._id);
        res.status(201).json(savedBooking);

    } catch (error) {
        console.error("DETAILED Error creating booking:", error);
        res.status(500).json({
            message: 'Server error creating booking',
            error: error.message,
            stack: error.stack,
            fullError: error
        });
    }
};

// Get all bookings (for Admin Panel)
exports.getAllBookings = async (req, res) => {
    try {
        const { serviceType } = req.query;
        let query = {};

        if (serviceType && serviceType !== 'all') {
            query.serviceType = serviceType;
        }

        const bookings = await Booking.find(query)
            .populate('rider', 'name phone profileImage')
            .populate('captain', 'name phone vehicles profileImage')
            .sort({ createdAt: -1 })
            .limit(50); // Limit to latest 50 for performance

        res.status(200).json(bookings);
    } catch (error) {
        console.error("Error fetching bookings:", error);
        res.status(500).json({ message: 'Server error fetching bookings', error: error.message });
    }
};

// Get bookings by Rider ID
exports.getBookingsByRider = async (req, res) => {
    try {
        const { riderId } = req.params;
        const bookings = await Booking.find({ rider: riderId })
            .populate('captain', 'name phone vehicles profileImage')
            .sort({ scheduledDate: 1 }); // Sort by upcoming date

        res.status(200).json(bookings);
    } catch (error) {
        console.error("Error fetching rider bookings:", error);
        res.status(500).json({ message: 'Server error fetching rider bookings', error: error.message });
    }
};

// Get bookings by Captain ID
exports.getBookingsByCaptain = async (req, res) => {
    try {
        const { captainId } = req.params;
        const bookings = await Booking.find({ captain: captainId })
            .populate('rider', 'name phone profileImage')
            .sort({ scheduledDate: 1 });

        res.status(200).json(bookings);
    } catch (error) {
        console.error("Error fetching captain bookings:", error);
        res.status(500).json({ message: 'Server error fetching captain bookings', error: error.message });
    }
};

// Update Booking Status
exports.updateBookingStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status, captain } = req.body;
        const updateData = {};

        if (status) updateData.status = status;
        if (captain) updateData.captain = captain;

        const updatedBooking = await Booking.findByIdAndUpdate(
            id,
            updateData,
            { new: true }
        ).populate('rider').populate('captain');

        if (!updatedBooking) {
            return res.status(404).json({ message: 'Booking not found' });
        }

        res.status(200).json(updatedBooking);
    } catch (error) {
        console.error("Error updating booking status:", error);
        res.status(500).json({ message: 'Server error updating booking status', error: error.message });
    }
};// Delete Booking
exports.deleteBooking = async (req, res) => {
    try {
        const { id } = req.params;
        const deletedBooking = await Booking.findByIdAndDelete(id);

        if (!deletedBooking) {
            return res.status(404).json({ message: 'Booking not found' });
        }

        res.status(200).json({ message: 'Booking deleted successfully' });
    } catch (error) {
        console.error("Error deleting booking:", error);
        res.status(500).json({ message: 'Server error deleting booking', error: error.message });
    }
};
