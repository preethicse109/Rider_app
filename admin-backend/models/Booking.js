const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema({
    rider: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Rider',
        required: true
    },
    captain: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Captain',
        default: null
    },
    serviceType: {
        type: String,
        required: true,
        enum: ['acting_driver', 'rental', 'normal', 'shared', 'temp', 'intercity'] // Add others as needed
    },
    vehicleType: {
        type: String,
        required: true
    },
    pickupLocation: {
        address: String,
        latitude: Number,
        longitude: Number
    },
    dropoffLocation: {
        address: String,
        latitude: Number,
        longitude: Number
    },
    scheduledDate: {
        type: Date,
        required: true
    },
    scheduledTime: {
        type: String,
        required: true
    },
    fare: {
        type: Number,
        default: 0
    },
    distance: {
        type: String, // stored as string with unit e.g. "12 km"
        default: "0 km"
    },
    duration: {
        type: String, // stored as string e.g. "25 min"
        default: "0 min"
    },
    durationDays: {
        type: Number,
        default: 1
    },
    status: {
        type: String,
        enum: ['pending', 'confirmed', 'completed', 'cancelled', 'rejected'],
        default: 'pending'
    },
    vehicleDetails: {
        type: mongoose.Schema.Types.Mixed,
        default: {}
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

// Add indexes for performance
bookingSchema.index({ serviceType: 1, createdAt: -1 }); // for filtered lists
bookingSchema.index({ rider: 1 }); // for fetching by rider
bookingSchema.index({ captain: 1 }); // for fetching by captain
bookingSchema.index({ status: 1 }); // for filtering by status

module.exports = mongoose.model('Booking', bookingSchema);
