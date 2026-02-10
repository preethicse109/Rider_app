const mongoose = require('mongoose');

const riderSchema = new mongoose.Schema({
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    phone: { type: String, required: true },
    password: { type: String, required: true },
    profileImage: { type: String },
    rating: { type: Number, default: 5.0 },
    totalTrips: { type: Number, default: 0 },
    status: { type: String, enum: ['active', 'suspended', 'pending'], default: 'active' },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('Rider', riderSchema);
