const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Booking = require('./models/Booking');
const dns = require('dns');
const fs = require('fs');

dotenv.config();

// Fix DNS for SRV records
dns.setServers(['8.8.8.8', '8.8.4.4']);

const uri = process.env.MONGODB_URI;

mongoose.connect(uri)
    .then(async () => {
        let output = '';
        const log = (msg) => {
            const str = (typeof msg === 'object' ? JSON.stringify(msg, null, 2) : msg);
            console.log(str);
            output += str + '\n';
        };

        log('Connected to MongoDB');

        try {
            // Count total bookings
            const total = await Booking.countDocuments();
            log(`Total Bookings: ${total}`);

            // Aggregate counts by serviceType
            const counts = await Booking.aggregate([
                { $group: { _id: "$serviceType", count: { $sum: 1 } } }
            ]);

            log('Bookings by ServiceType:');
            log(counts);

            // Check a sample rental
            const rental = await Booking.findOne({ serviceType: { $regex: /rental/i } });
            log('\nSample Rental Booking:');
            log(rental ? rental : 'None found');

            // Check a sample acting driver
            const acting = await Booking.findOne({ serviceType: { $regex: /acting/i } });
            log('\nSample Acting Driver Booking:');
            log(acting ? acting : 'None found');
        } catch (err) {
            log('Error: ' + err.message);
        }

        fs.writeFileSync('bookings_check_output.txt', output);
        await mongoose.disconnect();
    })
    .catch(err => {
        console.error(err);
        process.exit(1);
    });
