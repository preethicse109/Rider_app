const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');
dns.setServers(['8.8.8.8', '8.8.4.4']);
const Ride = require('./models/Ride');
const Rider = require('./models/Rider');

dotenv.config();

async function checkRides() {
    try {
        await mongoose.connect(process.env.MONGODB_URI, {
            serverSelectionTimeoutMS: 5000
        });

        console.log('--- Requested Rides (Pending) ---');
        const rides = await Ride.find({ status: 'requested' }).populate('rider');
        console.log(`Total Pending Rides: ${rides.length}`);

        rides.forEach(r => {
            console.log(`ID: ${r._id}`);
            console.log(`Created: ${r.createdAt}`);
            console.log(`Rider: ${r.rider ? r.rider.name : 'Unknown'}`);
            console.log(`Fare: ${r.fare}`);
            console.log(`Pickup: ${r.pickupLocation.address}`);
            console.log('---');
        });

    } catch (err) {
        console.error('Error:', err);
    } finally {
        await mongoose.disconnect();
    }
}

checkRides();
