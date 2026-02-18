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

        const riderCount = await Rider.countDocuments();
        const captainCount = await Captain.countDocuments();
        const rideCount = await Ride.countDocuments();
        const completedRideCount = await Ride.countDocuments({ status: 'completed' });
        const bookingCount = await Booking.countDocuments();

        console.log('--- DB COUNTS ---');
        console.log('Riders:', riderCount);
        console.log('Captains:', captainCount);
        console.log('Total Rides:', rideCount);
        console.log('Completed Rides:', completedRideCount);
        console.log('Bookings:', bookingCount);

        const rides = await Ride.find().limit(2);
        console.log('Rides Sample Statuses:', rides.map(r => r.status));

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkData();
