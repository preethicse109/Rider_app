const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Captain = require('./models/Captain');

dotenv.config();

async function checkDatabase() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        console.log('Using URI:', process.env.MONGODB_URI);
        console.log('Database Name:', mongoose.connection.db.databaseName);

        const collections = await mongoose.connection.db.listCollections().toArray();
        console.log('Collections:', collections.map(c => c.name));

        const count = await Captain.countDocuments();
        console.log('Total Captains in "captains" collection:', count);

        if (count > 0) {
            const captains = await Captain.find().limit(5);
            captains.forEach(c => console.log(`- ${c.name} (${c.email}) status: ${c.status}`));
        }

    } catch (err) {
        console.error('Error:', err);
    } finally {
        await mongoose.disconnect();
    }
}

checkDatabase();
