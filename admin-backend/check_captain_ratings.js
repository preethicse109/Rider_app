const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Captain = require('./models/Captain');

dotenv.config();

async function checkCaptainRatings() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        console.log('Connected to database:', mongoose.connection.db.databaseName);

        const captains = await Captain.find({}).select('name phone numberOfReviews rating totalTrips');

        console.log('\n=== CAPTAIN RATINGS DATA ===\n');
        captains.forEach(captain => {
            console.log(`Captain: ${captain.name}`);
            console.log(`  Phone: ${captain.phone}`);
            console.log(`  Total Trips: ${captain.totalTrips}`);
            console.log(`  Number of Reviews: ${captain.numberOfReviews} (type: ${typeof captain.numberOfReviews})`);
            console.log(`  Rating: ${captain.rating} (type: ${typeof captain.rating})`);
            console.log('---');
        });

    } catch (err) {
        console.error('Error:', err);
    } finally {
        await mongoose.disconnect();
    }
}

checkCaptainRatings();
