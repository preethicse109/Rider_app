const Ride = require('../models/Ride');

exports.getAllRides = async (req, res) => {
    try {
        const { lat, lon, radius } = req.query;

        if (lat && lon) {
            const rides = await Ride.find({
                pickupLocation: {
                    $near: {
                        $geometry: {
                            type: 'Point',
                            coordinates: [parseFloat(lon), parseFloat(lat)]
                        },
                        $maxDistance: parseInt(radius) || 5000
                    }
                },
                status: 'requested',
                captain: null
            }).populate('rider').limit(10);

            return res.json(rides);
        }

        // Admin or fallback: Return all (or paginated)
        const rides = await Ride.find()
            .populate('rider')
            .populate('captain')
            .sort({ createdAt: -1 })
            .limit(50);

        res.json(rides);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.createRide = async (req, res) => {
    try {
        const { pickupLocation, destinationLocation, ...rest } = req.body;

        // Generate 4-digit OTP
        const otp = Math.floor(1000 + Math.random() * 9000).toString();

        const rideData = {
            ...rest,
            otp,
            pickupLocation: {
                type: 'Point',
                coordinates: [pickupLocation.longitude, pickupLocation.latitude],
                address: pickupLocation.address
            },
            destinationLocation: {
                type: 'Point',
                coordinates: [destinationLocation.longitude, destinationLocation.latitude],
                address: destinationLocation.address
            }
        };

        const ride = new Ride(rideData);
        const newRide = await ride.save();
        res.status(201).json(newRide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.updateRideStatus = async (req, res) => {
    try {
        const { status, captain, otp, rating, review } = req.body;
        const updateData = {};

        if (status) updateData.status = status;
        if (captain) updateData.captain = captain;
        if (rating) updateData.rating = rating;
        if (review) updateData.review = review;

        // Fetch current ride to check OTP if starting trip
        const ride = await Ride.findById(req.params.id);
        if (!ride) return res.status(404).json({ message: 'Ride not found' });

        // OTP Verification Logic
        if (status === 'on_trip') {
            if (!otp || ride.otp !== otp) {
                return res.status(400).json({ message: 'Invalid OTP' });
            }
        }

        const updatedRide = await Ride.findByIdAndUpdate(
            req.params.id,
            updateData,
            { returnDocument: 'after' }
        ).populate('rider').populate('captain');

        res.json(updatedRide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.getRiderRides = async (req, res) => {
    try {
        const rides = await Ride.find({ rider: req.params.riderId })
            .populate('captain')
            .sort({ createdAt: -1 });
        res.json(rides);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.getRideById = async (req, res) => {
    try {
        const ride = await Ride.findById(req.params.id)
            .populate('rider')
            .populate('captain');

        if (!ride) {
            return res.status(404).json({ message: 'Ride not found' });
        }
        res.json(ride);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};
