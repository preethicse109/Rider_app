const Captain = require('../models/Captain');

exports.getAllCaptains = async (req, res) => {
    try {
        const captains = await Captain.find().sort({ createdAt: -1 });
        res.json(captains);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.getCaptainById = async (req, res) => {
    try {
        const captain = await Captain.findById(req.params.id);
        if (!captain) return res.status(404).json({ message: 'Captain not found' });
        res.json(captain);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.createCaptain = async (req, res) => {
    const captain = new Captain(req.body);
    try {
        const newCaptain = await captain.save();
        res.status(201).json(newCaptain);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.updateCaptain = async (req, res) => {
    try {
        const updatedCaptain = await Captain.findByIdAndUpdate(req.params.id, req.body, { returnDocument: 'after' });
        res.json(updatedCaptain);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.deleteCaptain = async (req, res) => {
    try {
        await Captain.findByIdAndDelete(req.params.id);
        res.json({ message: 'Captain deleted' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

// Phase 2: Update Captain Availability
exports.updateAvailability = async (req, res) => {
    try {
        const { availability } = req.body;

        if (!['available', 'busy', 'offline'].includes(availability)) {
            return res.status(400).json({ message: 'Invalid availability status' });
        }

        const captain = await Captain.findByIdAndUpdate(
            req.params.id,
            {
                availability,
                isOnline: availability === 'available'
            },
            { new: true }
        );

        if (!captain) {
            return res.status(404).json({ message: 'Captain not found' });
        }

        res.json({
            message: 'Availability updated successfully',
            availability: captain.availability,
            isOnline: captain.isOnline
        });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

// Phase 2: Update Captain Location (Real-time GPS)
exports.updateLocation = async (req, res) => {
    try {
        const { longitude, latitude } = req.body;

        if (!longitude || !latitude) {
            return res.status(400).json({ message: 'Longitude and latitude required' });
        }

        const captain = await Captain.findByIdAndUpdate(
            req.params.id,
            {
                location: {
                    type: 'Point',
                    coordinates: [parseFloat(longitude), parseFloat(latitude)]
                },
                lastLocationUpdate: new Date()
            },
            { new: true }
        );

        if (!captain) {
            return res.status(404).json({ message: 'Captain not found' });
        }

        res.json({
            message: 'Location updated successfully',
            location: captain.location,
            lastUpdate: captain.lastLocationUpdate
        });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

// Phase 2: Get Nearby Available Drivers
exports.getNearbyDrivers = async (req, res) => {
    try {
        const { longitude, latitude, radius = 5000, vehicleType, serviceType } = req.query;

        if (!longitude || !latitude) {
            return res.status(400).json({ message: 'Longitude and latitude required' });
        }

        const query = {
            availability: 'available',
            status: 'active',
            location: {
                $near: {
                    $geometry: {
                        type: 'Point',
                        coordinates: [parseFloat(longitude), parseFloat(latitude)]
                    },
                    $maxDistance: parseInt(radius) // meters
                }
            }
        };

        // Filter by vehicle type if specified
        if (vehicleType) {
            query['vehicleInfo.type'] = vehicleType;
        }

        const drivers = await Captain.find(query)
            .select('name phone profileImage location vehicleInfo rating totalTrips specializations')
            .limit(20);

        res.json({
            count: drivers.length,
            drivers: drivers.map(driver => ({
                ...driver.toObject(),
                distance: calculateDistance(
                    parseFloat(latitude),
                    parseFloat(longitude),
                    driver.location.coordinates[1],
                    driver.location.coordinates[0]
                )
            }))
        });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

// Helper function to calculate distance (Haversine formula)
function calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371; // Earth's radius in km
    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lon2 - lon1);
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
        Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return (R * c).toFixed(2); // Distance in km
}

function toRad(degrees) {
    return degrees * (Math.PI / 180);
}
