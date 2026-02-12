const mongoose = require('mongoose');

const captainSchema = new mongoose.Schema({
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    phone: { type: String, required: true },
    password: { type: String, required: true },
    profileImage: { type: String },
    licenseNumber: { type: String },
    licenseImage: { type: String },
    idProofImage: { type: String },
    vehicleRCImage: { type: String },
    experience: { type: Number, default: 0 },
    vehicleInfo: {
        model: { type: String },
        plateNumber: { type: String },
        color: { type: String },
        type: { type: String },
    },
    bankDetails: {
        accountHolderName: { type: String },
        accountNumber: { type: String },
        ifscCode: { type: String },
        bankName: { type: String },
        upiId: { type: String }
    },
    location: {
        type: { type: String, enum: ['Point'], default: 'Point' },
        coordinates: { type: [Number], default: [0, 0] } // [longitude, latitude]
    },
    lastLocationUpdate: { type: Date },
    rating: { type: Number, default: 5.0 },
    totalTrips: { type: Number, default: 0 },
    totalEarnings: { type: Number, default: 0.0 },
    walletBalance: { type: Number, default: 50.0 }, // Prepaid balance for commissions
    numberOfReviews: { type: Number, default: 0 },

    // Phase 2: Driver Management
    availability: {
        type: String,
        enum: ['available', 'busy', 'offline'],
        default: 'offline'
    },
    specializations: [{
        type: String,
        enum: ['city_expert', 'highway_specialist', 'luxury_service', 'budget_friendly', 'long_distance']
    }],

    isOnline: { type: Boolean, default: false },
    status: { type: String, enum: ['active', 'suspended', 'pending', 'rejected'], default: 'pending' },
    createdAt: { type: Date, default: Date.now }
});

captainSchema.index({ location: '2dsphere' });

module.exports = mongoose.model('Captain', captainSchema);
