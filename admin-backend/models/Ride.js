const mongoose = require('mongoose');

const rideSchema = new mongoose.Schema({
    rider: { type: mongoose.Schema.Types.ObjectId, ref: 'Rider', required: true },
    captain: { type: mongoose.Schema.Types.ObjectId, ref: 'Captain' },
    pickupLocation: {
        address: { type: String, required: true },
        latitude: { type: Number },
        longitude: { type: Number },
    },
    destinationLocation: {
        address: { type: String, required: true },
        latitude: { type: Number },
        longitude: { type: Number },
    },
    fare: { type: Number, required: true },
    distance: { type: String },
    duration: { type: String },
    paymentMethod: { type: String, default: 'Cash' },
    status: {
        type: String,
        enum: ['requested', 'accepted', 'ongoing', 'completed', 'cancelled'],
        default: 'requested'
    },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('Ride', rideSchema);
