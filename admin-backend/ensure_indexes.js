const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Ride = require('./models/Ride');

dotenv.config();

const uri = process.env.MONGODB_URI;

if (!uri) {
    console.error('MONGODB_URI is not defined in .env');
    process.exit(1);
}

mongoose.connect(uri)
    .then(async () => {
        console.log('Connected to MongoDB:', uri);

        try {
            // 1. Drop the existing collection to clear bad data
            await Ride.collection.drop().catch(e => console.log('Collection might not exist, skipping drop.'));
            console.log('Collection rides dropped/cleaned.');

            // 2. Explicitly create the 2dsphere index on pickupLocation
            // Using native Mongo driver through mongoose for certainty
            await Ride.collection.createIndex({ pickupLocation: "2dsphere" });
            console.log('Successfully created 2dsphere index on pickupLocation');

            // Optional: Create index on captain location too if needed
            // await Captain.collection.createIndex({ location: "2dsphere" });
        } catch (error) {
            console.error('Error creating indexes:', error);
        } finally {
            await mongoose.disconnect();
            console.log('Disconnected from MongoDB');
        }
    })
    .catch((err) => {
        console.error('Database connection error:', err);
    });
