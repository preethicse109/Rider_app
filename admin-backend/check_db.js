const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');

dotenv.config();
dns.setServers(['8.8.8.8', '8.8.4.4']);

const Rider = require('./models/Rider');
const Captain = require('./models/Captain');
const Ride = require('./models/Ride');
const Booking = require('./models/Booking');

async function checkData() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        console.log('Connected to MongoDB');

        const riderCount = await Rider.countDocuments();
        const captainCount = await Captain.countDocuments();
        const rideCount = await Ride.countDocuments();
        const bookingCount = await Booking.countDocuments();

        console.log('Riders:', riderCount);
        console.log('Captains:', captainCount);
        console.log('Rides:', rideCount);
        console.log('Bookings:', bookingCount);

        const latestRides = await Ride.find().limit(5).sort({ createdAt: -1 });
        console.log('Latest Rides Sample:', JSON.stringify(latestRides, null, 2));

        const captains = await Captain.find({}, 'totalTrips totalEarnings walletBalance status');
        console.log('Captains Data Sample:', JSON.stringify(captains.slice(0, 5), null, 2));

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkData();
