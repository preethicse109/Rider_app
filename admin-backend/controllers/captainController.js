const Captain = require('../models/Captain');
const bcrypt = require('bcryptjs');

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
        // Fetch captain first to get roles and current state
        const captain = await Captain.findById(req.params.id);
        if (!captain) return res.status(404).json({ message: 'Captain not found' });

        const updateData = { ...req.body };

        // Hash password if it's being updated/set
        if (updateData.password && updateData.password.trim() !== '') {
            const salt = await bcrypt.genSalt(10);
            updateData.password = await bcrypt.hash(updateData.password, salt);
        } else {
            delete updateData.password;
        }

        // --- Prevent overwriting with placeholders from mobile app ---
        const stripPlaceholders = (obj) => {
            if (Array.isArray(obj)) {
                obj.forEach(item => stripPlaceholders(item));
            } else if (obj && typeof obj === 'object') {
                Object.keys(obj).forEach(key => {
                    if (obj[key] === '[IMAGE]') {
                        delete obj[key];
                    } else {
                        stripPlaceholders(obj[key]);
                    }
                });
            }
        };
        stripPlaceholders(updateData);

        // Automatically sync availability when isOnline is toggled
        if (updateData.isOnline !== undefined) {
            updateData.availability = updateData.isOnline ? 'available' : 'offline';
        }

        // Prevent overwriting with null/empty values (except for service type clearing)
        Object.keys(updateData).forEach(key => {
            if (key !== 'serviceType' && key !== 'activeRoleMode' && (updateData[key] === null || updateData[key] === '')) {
                delete updateData[key];
            }
        });

        // --- Sync Professional Expertise (Acting Driver Roles) ---
        const expertiseSet = new Set(updateData.registeredServiceTypes || captain.registeredServiceTypes || []);
        const roles = updateData.captainTypes || captain.captainTypes || [];
        const hasActingRole = roles.includes('acting_driver') || roles.includes('acting_driver_self_vehicle');

        if (hasActingRole) {
            const sType = updateData.serviceType || captain.serviceType;
            if (sType) {
                let norm = sType.charAt(0).toUpperCase() + sType.slice(1).toLowerCase();
                if (norm === 'Cab') norm = 'Car';
                expertiseSet.add(norm);
            }
        }

        // We store the union of requested and existing expertise
        updateData.registeredServiceTypes = Array.from(expertiseSet);

        // --- Role-Based Validation ---
        if (updateData.status === 'pending') {
            const roles = captain.captainTypes; // Roles are usually set during initial OTP/Register phase
            const isDriver = roles.includes('acting_driver') || roles.includes('acting_driver_self_vehicle');
            const isRental = roles.includes('rental_only') || roles.includes('acting_driver_self_vehicle');

            if (isDriver) {
                if (!updateData.licenseNumber && !captain.licenseNumber) {
                    return res.status(400).json({ message: 'License number is required for drivers.' });
                }
                if (!updateData.licenseImage && !captain.licenseImage) {
                    return res.status(400).json({ message: 'License image is required for drivers.' });
                }
                // Ensure serviceType is present (Acting Driver selects it, Owner Driver derives it)
                if (!updateData.serviceType && !captain.serviceType) {
                    return res.status(400).json({ message: 'Service/Vehicle type is required for drivers.' });
                }
            }

            if (isRental) {
                // Check if vehicles are being added or already exist
                const vehicles = updateData.vehicles || captain.vehicles;
                if (!vehicles || vehicles.length === 0) {
                    return res.status(400).json({ message: 'At least one vehicle is required for rentals.' });
                }
            }

            // Common requirements
            if (!updateData.idProofImage && !captain.idProofImage) {
                return res.status(400).json({ message: 'ID Proof is required.' });
            }
        }

        // --- Sync activeRentalTypes ---
        if (updateData.vehicles) {
            const activeTypes = new Set();
            updateData.vehicles.forEach(v => {
                if (v.status === 'available') {
                    let type = v.type;
                    if (type === 'Cab') type = 'Car';
                    activeTypes.add(type);
                }
            });
            updateData.activeRentalTypes = Array.from(activeTypes);
        }

        const updatedCaptain = await Captain.findByIdAndUpdate(
            req.params.id,
            updateData,
            { new: true, runValidators: true }
        );

        res.json(updatedCaptain);
    } catch (err) {
        console.error('Update Captain error:', err);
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
        const { longitude, latitude, radius = 10000, vehicleType, serviceType, captainType } = req.query;

        if (!longitude || !latitude) {
            return res.status(400).json({ message: 'Longitude and latitude required' });
        }

        const conditions = [
            {
                location: {
                    $near: {
                        $geometry: {
                            type: 'Point',
                            coordinates: [parseFloat(longitude), parseFloat(latitude)]
                        },
                        $maxDistance: parseInt(radius)
                    }
                }
            },
            { status: { $in: ['active', 'pending'] } }
        ];

        // --- Availability Filter ---
        // For acting drivers, they MUST be online/available.
        // For rentals, we only care if they have an 'available' vehicle (checked later).
        if (serviceType === 'acting_driver') {
            conditions.push({
                $or: [
                    { availability: 'available' },
                    { isOnline: true }
                ]
            });
        }

        if (serviceType) {
            if (serviceType === 'acting_driver') {
                conditions.push({ captainTypes: { $in: ['acting_driver', 'acting_driver_self_vehicle'] } });
            } else if (serviceType === 'rental') {
                conditions.push({ captainTypes: { $in: ['rental_only', 'acting_driver_self_vehicle'] } });
            }
        } else if (captainType) {
            conditions.push({ captainTypes: Array.isArray(captainType) ? { $in: captainType } : captainType });
        }

        if (vehicleType) {
            const typeRegex = new RegExp(`^${vehicleType}$`, 'i');
            if (serviceType === 'acting_driver') {
                // VERY STRICT: Match only against their active service role
                // registeredServiceTypes is now secondary/legacy for pure acting drivers
                conditions.push({ serviceType: typeRegex });
            } else if (serviceType === 'rental') {
                conditions.push({ activeRentalTypes: typeRegex });
                conditions.push({ vehicles: { $elemMatch: { type: typeRegex, status: 'available' } } });
            } else {
                conditions.push({
                    $or: [
                        { 'vehicles.type': typeRegex },
                        { 'serviceType': typeRegex },
                        { registeredServiceTypes: typeRegex }
                    ]
                });
            }
        }

        const query = { $and: conditions };
        console.log(`[NearSearch] Lat: ${latitude}, Lon: ${longitude}, Rad: ${radius}, Srv: ${serviceType}, Veh: ${vehicleType}`);

        let drivers = await Captain.find(query)
            .select('name phone profileImage location vehicles rating totalTrips specializations captainTypes serviceType registeredServiceTypes status isOnline availability serviceFares')
            .limit(30);

        // --- Data Integrity Repair (Self-Healing) ---
        // For each driver found, ensure their registeredServiceTypes is in sync
        for (let driver of drivers) {
            const roles = driver.captainTypes || [];
            const hasActing = roles.includes('acting_driver') || roles.includes('acting_driver_self_vehicle');

            if (hasActing && driver.serviceType) {
                // Just ensure their active category is in their registration list
                if (!driver.registeredServiceTypes.includes(driver.serviceType)) {
                    driver.registeredServiceTypes.push(driver.serviceType);
                    await driver.save().catch(e => console.error("Repair error:", e));
                }
            }
        }

        console.log(`[NearSearch] Found ${drivers.length} drivers`);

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

// Phase 2: Recharge Captain Wallet (Admin Only)
exports.rechargeWallet = async (req, res) => {
    try {
        const { amount } = req.body;
        if (!amount || isNaN(amount)) {
            return res.status(400).json({ message: 'Valid amount required' });
        }

        const captain = await Captain.findByIdAndUpdate(
            req.params.id,
            { $inc: { walletBalance: parseFloat(amount) } },
            { new: true }
        );

        if (!captain) return res.status(404).json({ message: 'Captain not found' });
        res.json({ message: 'Wallet recharged', walletBalance: captain.walletBalance });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

// Phase 2: Get Global Dashboard Stats for Admin
exports.getAdminStats = async (req, res) => {
    try {
        const totalCaptains = await Captain.countDocuments();
        const activeCaptains = await Captain.countDocuments({ status: 'active' });
        const pendingCaptains = await Captain.countDocuments({ status: 'pending' });

        // Sum of all wallet balances (Company's future revenue potential or liability check)
        const captains = await Captain.find({}, 'walletBalance totalEarnings totalTrips');
        const totalWalletBalance = captains.reduce((sum, c) => sum + (c.walletBalance || 0), 0);
        const totalCompanyEarnings = captains.reduce((sum, c) => sum + ((c.totalEarnings || 0) * 0.1), 0);
        const totalPlatformTrips = captains.reduce((sum, c) => sum + (c.totalTrips || 0), 0);

        res.json({
            captains: {
                total: totalCaptains,
                active: activeCaptains,
                pending: pendingCaptains
            },
            stats: {
                totalPlatformTrips,
                totalCompanyEarnings: Number(totalCompanyEarnings.toFixed(2)),
                totalWalletBalance: Number(totalWalletBalance.toFixed(2))
            }
        });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

function toRad(degrees) {
    return degrees * (Math.PI / 180);
}
