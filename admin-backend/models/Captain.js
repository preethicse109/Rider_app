const mongoose = require('mongoose');

const captainSchema = new mongoose.Schema({
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    phone: { type: String, required: true },
    password: { type: String, required: true },
    profileImage: { type: String },
    vehicleInfo: {
        model: { type: String },
        plateNumber: { type: String },
        color: { type: String },
        type: { type: String },
    },
    location: {
        type: { type: String, enum: ['Point'], default: 'Point' },
        coordinates: { type: [Number], default: [0, 0] } // [longitude, latitude]
    },
    lastLocationUpdate: { type: Date },
    rating: { type: Number, default: 5.0 },
    totalTrips: { type: Number, default: 0 },
    isOnline: { type: Boolean, default: false },
    status: { type: String, enum: ['active', 'suspended', 'pending'], default: 'pending' },
    createdAt: { type: Date, default: Date.now }
});

captainSchema.index({ location: '2dsphere' });

module.exports = mongoose.model('Captain', captainSchema);
