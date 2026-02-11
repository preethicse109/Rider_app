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
