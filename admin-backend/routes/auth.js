const express = require('express');
const router = express.Router();
const Rider = require('../models/Rider');
const Captain = require('../models/Captain');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

// --- Rider Phone Auth ---
router.post('/rider/phone-login', async (req, res) => {
    const { phone } = req.body;
    try {
        // Simulating OTP sending
        res.json({ message: 'OTP sent to ' + phone, phone });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

router.post('/rider/verify-otp', async (req, res) => {
    const { phone, otp } = req.body;
    try {
        // Demo OTP: 123456
        if (otp !== '123456') {
            return res.status(400).json({ message: 'Invalid OTP' });
        }

        let rider = await Rider.findOne({ phone });

        if (!rider) {
            // "No need register page" - Create basic profile if new
            rider = new Rider({
                phone,
                name: 'Rider ' + phone.slice(-4),
                email: `rider_${phone}@example.com`,
                password: await bcrypt.hash('default_password', 10) // Just to satisfy schema if required
            });
            await rider.save();
        }

        const token = jwt.sign({ id: rider._id, role: 'rider' }, process.env.JWT_SECRET, { expiresIn: '7d' });
        res.json({ token, user: rider });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

// Original Login Methods (kept for admin/reference or if needed)
router.post('/rider/login', async (req, res) => {
    const { email, password } = req.body;
    try {
        const rider = await Rider.findOne({ email });
        if (!rider) return res.status(404).json({ message: 'Rider not found' });
        const isMatch = await bcrypt.compare(password, rider.password);
        if (!isMatch) return res.status(400).json({ message: 'Invalid credentials' });
        const token = jwt.sign({ id: rider._id, role: 'rider' }, process.env.JWT_SECRET, { expiresIn: '1d' });
        res.json({ token, user: rider });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

router.post('/captain/login', async (req, res) => {
    let { phone, password } = req.body;
    try {
        const captain = await Captain.findOne({ phone });
        if (!captain) return res.status(404).json({ message: 'Captain not found' });

        const isMatch = await bcrypt.compare(password, captain.password);
        if (!isMatch) return res.status(400).json({ message: 'Invalid credentials' });

        // We allow login regardless of status so they can see their verification progress in the app
        const token = jwt.sign({ id: captain._id, role: 'captain' }, process.env.JWT_SECRET, { expiresIn: '7d' });
        res.json({ token, user: captain });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

router.post('/captain/register', async (req, res) => {
    let {
        name, email, phone, password,
        vehicleType, vehicleModel, plateNumber, vehicleColor,
        licenseNumber, licenseImage, idProofImage, vehicleRCImage,
        experience, bankDetails, serviceFares
    } = req.body;

    console.log('Incoming Captain Registration:', { email, bankDetails });

    try {
        email = email.toLowerCase().trim();
        let captain = await Captain.findOne({ email });
        if (captain) return res.status(400).json({ message: 'Captain already exists' });

        const hashedPassword = await bcrypt.hash(password, 10);

        captain = new Captain({
            name, email, phone, password: hashedPassword,
            licenseNumber, licenseImage, idProofImage, vehicleRCImage,
            experience: experience || 0,
            vehicleInfo: {
                model: vehicleModel,
                plateNumber,
                color: vehicleColor || 'Default',
                type: vehicleType
            },
            serviceFares: serviceFares || [],
            bankDetails: bankDetails || {}
        });

        await captain.save();

        const token = jwt.sign({ id: captain._id, role: 'captain' }, process.env.JWT_SECRET, { expiresIn: '1d' });
        res.status(201).json({ token, user: captain });
    } catch (err) {
        console.error('Registration Error:', err);
        res.status(500).json({ message: err.message });
    }
});

router.post('/captain/phone-login', async (req, res) => {
    const { phone } = req.body;
    try {
        // Simulating OTP sending
        res.json({ message: 'OTP sent to ' + phone, phone });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

router.post('/captain/verify-otp', async (req, res) => {
    const { phone, otp, captainTypes } = req.body;
    console.log('Verify OTP Request:', { phone, otp, captainTypes });
    try {
        // Demo OTP: 123456
        if (otp !== '123456') {
            console.log('Invalid OTP provided:', otp);
            return res.status(400).json({ message: 'Invalid OTP' });
        }

        let captain = await Captain.findOne({ phone });
        console.log('Captain search result:', captain ? 'Found' : 'Not Found');

        if (!captain) {
            if (!captainTypes || !Array.isArray(captainTypes) || captainTypes.length === 0) {
                console.log('Registration failed: Missing captainTypes');
                return res.status(400).json({ message: 'At least one Captain type is required for registration' });
            }
            // Registration flow
            console.log('Registering new captain with types:', captainTypes);
            captain = new Captain({
                phone,
                captainTypes,
                name: 'Captain ' + phone.slice(-4),
                status: 'pending' // Default status
            });
            await captain.save();
            console.log('New captain saved successfully');
        }

        const token = jwt.sign({ id: captain._id, role: 'captain' }, process.env.JWT_SECRET, { expiresIn: '7d' });
        res.json({ token, user: captain });
    } catch (err) {
        console.error('Verify OTP Error:', err);
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;
