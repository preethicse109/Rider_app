const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');
dns.setServers(['8.8.8.8', '8.8.4.4']);
const Ride = require('./models/Ride');

dotenv.config();

async function clearRides() {
    try {
        await mongoose.connect(process.env.MONGODB_URI, {
            serverSelectionTimeoutMS: 5000
        });

        console.log('Clearing all rides...');
        const result = await Ride.deleteMany({});
        console.log(`Successfully cleared ${result.deletedCount} rides.`);

    } catch (err) {
        console.error('Error:', err);
    } finally {
        await mongoose.disconnect();
    }
}

clearRides();
