const mongoose = require('mongoose');

const rideSchema = new mongoose.Schema({
    rider: { type: mongoose.Schema.Types.ObjectId, ref: 'Rider', required: true },
    captain: { type: mongoose.Schema.Types.ObjectId, ref: 'Captain' },
    pickupLocation: {
        type: { type: String, enum: ['Point'], default: 'Point' },
        coordinates: { type: [Number], required: true }, // [longitude, latitude]
        address: { type: String, required: true }
    },
    destinationLocation: {
        type: { type: String, enum: ['Point'], default: 'Point' },
        coordinates: { type: [Number], required: true }, // [longitude, latitude]
        address: { type: String, required: true }
    },
    fare: { type: Number, required: true },
    distance: { type: String },
    duration: { type: String },
    paymentMethod: { type: String, default: 'Cash' },
    status: {
        type: String,
        enum: ['requested', 'accepted', 'arrived', 'on_trip', 'completed', 'cancelled'],
        default: 'requested'
    },
    vehicleType: { type: String, required: true },
    serviceType: { type: String }, // 'acting_driver', 'rental', 'normal'
    otp: { type: String },
    rating: { type: Number },
    review: { type: String },
    createdAt: { type: Date, default: Date.now }
});

rideSchema.index({ pickupLocation: '2dsphere' });
rideSchema.index({ destinationLocation: '2dsphere' });
rideSchema.index({ createdAt: -1 });
rideSchema.index({ status: 1 });
rideSchema.index({ rider: 1 });
rideSchema.index({ captain: 1 });

module.exports = mongoose.model('Ride', rideSchema);
