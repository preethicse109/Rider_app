const mongoose = require('mongoose');
const fs = require('fs');
const dotenv = require('dotenv');
const dns = require('dns');

dotenv.config();
dns.setServers(['8.8.8.8', '8.8.4.4']);

const Rider = require('./models/Rider');
const Captain = require('./models/Captain');
const Ride = require('./models/Ride');

async function checkData() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);

        const riderCount = await Rider.countDocuments();
        const captainCount = await Captain.countDocuments();
        const rideCount = await Ride.countDocuments();
        const rides = await Ride.find().limit(10).lean();

        const data = {
            riderCount,
            captainCount,
            rideCount,
            rides: rides.map(r => ({ status: r.status, fare: r.fare, id: r._id, createdAt: r.createdAt }))
        };

        fs.writeFileSync('db_status.json', JSON.stringify(data, null, 2));
        console.log('Stats written to db_status.json');
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkData();
