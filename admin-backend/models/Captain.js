const mongoose = require('mongoose');

const captainSchema = new mongoose.Schema({
    name: { type: String, default: '' },
    email: { type: String, unique: true, sparse: true },
    phone: { type: String, required: true, unique: true },
    password: { type: String },
    captainTypes: [{
        type: String,
        enum: ['acting_driver', 'rental_only', 'acting_driver_self_vehicle']
    }],
    registeredServiceTypes: [{
        type: String,
        enum: ['Car', 'Auto', 'Bike', 'Truck']
    }],
    serviceType: { type: String, enum: ['Car', 'Auto', 'Bike', 'Truck', ''] },
    activeRoleMode: { type: String, enum: ['pure', 'self', ''] },
    activeRentalTypes: [{
        type: String,
        enum: ['Car', 'Auto', 'Bike', 'Truck']
    }],
    serviceFares: [{
        serviceType: { type: String, enum: ['Car', 'Auto', 'Bike', 'Truck'] },
        fare: { type: Number, default: 0 },
        unit: { type: String, enum: ['hr', 'day'], default: 'hr' }
    }],
    profileImage: { type: String },
    dob: { type: Date },
    gender: { type: String, enum: ['male', 'female', 'other'] },
    bloodGroup: { type: String },

    address: {
        current: { type: String },
        permanent: { type: String }
    },

    emergencyContact: {
        name: { type: String },
        phone: { type: String },
        relationship: { type: String }
    },

    licenseNumber: { type: String },
    licenseImage: { type: String },
    idProofImage: { type: String },
    panCardImage: { type: String },

    references: [{
        name: { type: String },
        phone: { type: String },
        address: { type: String }
    }],

    vehicles: [{
        model: { type: String },
        plateNumber: { type: String },
        color: { type: String },
        type: { type: String },
        rcImage: { type: String },
        insuranceImage: { type: String },
        permitImage: { type: String },
        fitnessImage: { type: String },
        vehicleFrontImage: { type: String },
        status: { type: String, enum: ['available', 'busy', 'rented', 'unavailable'], default: 'available' },
        isPrimary: { type: Boolean, default: false },
        rentalFare: { type: Number, default: 0 },
        rentalUnit: { type: String, enum: ['hr', 'day'], default: 'hr' }
    }],

    bankDetails: {
        accountHolderName: { type: String },
        accountNumber: { type: String },
        ifscCode: { type: String },
        bankName: { type: String },
        upiId: { type: String },
        passbookImage: { type: String }
    },

    location: {
        type: { type: String, enum: ['Point'], default: 'Point' },
        coordinates: { type: [Number], default: [0, 0] }
    },
    lastLocationUpdate: { type: Date },
    rating: { type: Number, default: 5.0 },
    totalTrips: { type: Number, default: 0 },
    totalEarnings: { type: Number, default: 0.0 },
    walletBalance: { type: Number, default: 50.0 },
    numberOfReviews: { type: Number, default: 0 },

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
captainSchema.index({ createdAt: -1 });
captainSchema.index({ status: 1 });

module.exports = mongoose.model('Captain', captainSchema);
