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
        enum: ['acting_driver', 'rental', 'normal', 'shared', 'temp'] // Add others as needed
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
        type: Map,
        of: String, // Store simple key-value pairs for specific vehicle details if selected from rental
        default: {}
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('Booking', bookingSchema);
