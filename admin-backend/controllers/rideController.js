const Ride = require('../models/Ride');
const Captain = require('../models/Captain');
const pricingService = require('../services/pricingService');

exports.getAllRides = async (req, res) => {
    try {
        const { lat, lon, radius, vehicleType, serviceType } = req.query;

        // Base query: requested rides with no captain, created within last 15 mins
        let baseQuery = {
            status: 'requested',
            captain: null,
            createdAt: { $gt: new Date(Date.now() - 15 * 60 * 1000) }
        };

        // Geo-spatial constraint (Must be top-level or used carefully)
        if (lat && lon) {
            baseQuery.pickupLocation = {
                $near: {
                    $geometry: {
                        type: 'Point',
                        coordinates: [parseFloat(lon), parseFloat(lat)]
                    },
                    $maxDistance: parseInt(radius) || 5000
                }
            };
        }

        // Build capability criteria
        const capabilityConditions = [];

        if (vehicleType) {
            if (vehicleType === 'Car' || vehicleType === 'Cab') {
                capabilityConditions.push({ vehicleType: { $in: ['Car', 'Cab'] } });
            } else {
                capabilityConditions.push({ vehicleType: vehicleType });
            }
        }

        if (serviceType) {
            capabilityConditions.push({ serviceType: serviceType });
        }

        // Combine logic: Geo AND (Vehicle OR Service)
        let finalQuery = baseQuery;

        if (capabilityConditions.length > 0) {
            // If both present, user wants to see matches for ANY of their roles
            if (capabilityConditions.length > 1) {
                finalQuery.$or = capabilityConditions;
            } else {
                // Single condition, just merge it
                finalQuery = { ...baseQuery, ...capabilityConditions[0] };
            }
        }

        const rides = await Ride.find(finalQuery).populate('rider').limit(20);
        res.json(rides);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.getEstimate = async (req, res) => {
    try {
        const { distance, duration } = req.query;

        if (!distance || !duration) {
            return res.status(400).json({ message: 'Distance and duration are required' });
        }

        // Helper to parse "5.2 km" -> 5.2
        const parseNum = (str) => {
            if (typeof str === 'number') return str;
            return parseFloat(str.replace(/[^\d.]/g, '')) || 0;
        };

        const distKm = parseNum(distance);
        const durationMin = parseNum(duration);

        const estimates = {};
        const vehicleTypes = ['Bike', 'Auto', 'Cab Mini', 'Cab Sedan'];

        vehicleTypes.forEach(type => {
            estimates[type] = pricingService.calculateFare(type, distKm, durationMin);
        });

        res.json({
            distance: distKm,
            duration: durationMin,
            estimates
        });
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
        if (rating) updateData.rating = parseFloat(rating);
        if (review) updateData.review = review;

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
            { new: true }
        ).populate('rider').populate('captain');

        // Logic for totalTrips and earnings increment on completion
        if (status === 'completed' && ride.status !== 'completed') {
            const currentCaptainId = updatedRide.captain?._id || ride.captain;
            if (currentCaptainId) {
                const fareAmount = updatedRide.fare || ride.fare || 0;
                const platformCommission = 0.10; // 10% platform fee
                const commissionAmount = fareAmount * platformCommission;
                const captainEarnings = fareAmount; // Captain gets full cash, commission is deducted from wallet

                await Captain.findByIdAndUpdate(currentCaptainId, {
                    $inc: {
                        totalTrips: 1,
                        totalEarnings: Number(captainEarnings.toFixed(2)),
                        walletBalance: -Number(commissionAmount.toFixed(2)) // Deduct commission
                    }
                });
            }
        }

        // Recalculate Captain's average rating if a rating was provided
        if (rating) {
            const currentCaptainId = updatedRide.captain?._id || ride.captain;
            if (currentCaptainId) {
                const captainRides = await Ride.find({
                    captain: currentCaptainId,
                    rating: { $exists: true, $ne: null }
                });
                const ratings = captainRides.map(r => r.rating);
                if (ratings.length > 0) {
                    const avg = ratings.reduce((a, b) => a + b, 0) / ratings.length;
                    await Captain.findByIdAndUpdate(currentCaptainId, {
                        rating: Number(avg.toFixed(1)),
                        $inc: { numberOfReviews: 1 }
                    });
                }
            }
        }

        res.json(updatedRide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.getCaptainReviews = async (req, res) => {
    try {
        const reviews = await Ride.find({
            captain: req.params.captainId,
            review: { $exists: true, $ne: "" }
        })
            .populate('rider', 'name profileImage')
            .sort({ createdAt: -1 })
            .limit(10);

        res.json(reviews);
    } catch (err) {
        res.status(500).json({ message: err.message });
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

exports.getCaptainRides = async (req, res) => {
    try {
        const rides = await Ride.find({ captain: req.params.captainId })
            .populate('rider')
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

exports.deleteRide = async (req, res) => {
    try {
        const ride = await Ride.findByIdAndDelete(req.params.id);
        if (!ride) return res.status(404).json({ message: 'Ride not found' });
        res.json({ message: 'Ride deleted successfully' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.deleteRiderHistory = async (req, res) => {
    try {
        await Ride.deleteMany({ rider: req.params.riderId });
        res.json({ message: 'All ride history cleared' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.deleteAllRides = async (req, res) => {
    try {
        await Ride.deleteMany({});
        res.json({ message: 'All rides cleared successfully' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};
