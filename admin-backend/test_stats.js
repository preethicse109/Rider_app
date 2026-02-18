const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');

dotenv.config();
dns.setServers(['8.8.8.8', '8.8.4.4']);

const Rider = require('./models/Rider');
const Captain = require('./models/Captain');
const Ride = require('./models/Ride');

async function testStats() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);

        const last7Days = new Date();
        last7Days.setDate(last7Days.getDate() - 7);

        const [
            totalCaptains,
            totalRiders,
            rideStats,
            dailyStats,
            walletAgg
        ] = await Promise.all([
            Captain.countDocuments(),
            Rider.countDocuments(),
            Ride.aggregate([
                {
                    $group: {
                        _id: null,
                        totalPlatformTrips: { $sum: 1 },
                        totalRevenue: { $sum: "$fare" }
                    }
                }
            ]),
            Ride.aggregate([
                {
                    $match: {
                        createdAt: { $gte: last7Days }
                    }
                },
                {
                    $group: {
                        _id: { $dateToString: { format: "%Y-%m-%d", date: "$createdAt" } },
                        rides: { $sum: 1 },
                        revenue: { $sum: "$fare" }
                    }
                },
                { $sort: { "_id": 1 } }
            ]),
            Captain.aggregate([
                {
                    $group: {
                        _id: null,
                        totalWalletBalance: { $sum: "$walletBalance" }
                    }
                }
            ])
        ]);

        console.log('Result:', {
            totalCaptains,
            totalRiders,
            rideStats,
            dailyStats,
            walletAgg
        });

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

testStats();
