const Booking = require('../models/Booking');

// Create a new booking
exports.createBooking = async (req, res) => {
    try {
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

        const savedBooking = await newBooking.save();
        res.status(201).json(savedBooking);

    } catch (error) {
        console.error("Error creating booking:", error);
        res.status(500).json({ message: 'Server error creating booking', error: error.message });
    }
};

// Get all bookings (for Admin Panel)
exports.getAllBookings = async (req, res) => {
    try {
        const bookings = await Booking.find()
            .populate('rider', 'name phone profileImage')
            .populate('captain', 'name phone vehicles profileImage')
            .sort({ createdAt: -1 });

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
        const { status } = req.body;

        const updatedBooking = await Booking.findByIdAndUpdate(
            id,
            { status },
            { new: true }
        );

        if (!updatedBooking) {
            return res.status(404).json({ message: 'Booking not found' });
        }

        res.status(200).json(updatedBooking);
    } catch (error) {
        console.error("Error updating booking status:", error);
        res.status(500).json({ message: 'Server error updating booking status', error: error.message });
    }
};
