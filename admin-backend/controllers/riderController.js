const Rider = require('../models/Rider');

exports.getAllRiders = async (req, res) => {
    try {
        const riders = await Rider.find().sort({ createdAt: -1 }).limit(50);
        res.json(riders);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};

exports.createRider = async (req, res) => {
    const rider = new Rider(req.body);
    try {
        const newRider = await rider.save();
        res.status(201).json(newRider);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.updateRider = async (req, res) => {
    try {
        const updatedRider = await Rider.findByIdAndUpdate(req.params.id, req.body, { returnDocument: 'after' });
        res.json(updatedRider);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
};

exports.deleteRider = async (req, res) => {
    try {
        await Rider.findByIdAndDelete(req.params.id);
        res.json({ message: 'Rider deleted' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
};
