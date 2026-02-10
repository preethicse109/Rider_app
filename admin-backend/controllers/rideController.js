const Ride = require('../models/Ride');

exports.getAllRides = async (req, res) => {
    try {
        const rides = await Ride.find()
            .populate('rider')
            .populate('captain')
            .sort({ createdAt: -1 });
        res.json(rides);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.createRide = async (req, res) => {
    const ride = new Ride(req.body);
    try {
        const newRide = await ride.save();
        res.status(201).json(newRide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.updateRideStatus = async (req, res) => {
    try {
        const updatedRide = await Ride.findByIdAndUpdate(req.params.id, req.body, { new: true });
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
