const mongoose = require('mongoose');
const dotenv = require('dotenv');

dotenv.config();

async function checkAllDatabases() {
    try {
        const uri = "mongodb+srv://ride_app:Rideapp@cluster0.qiqjlfl.mongodb.net/?appName=Cluster0";
        await mongoose.connect(uri);
        const admin = mongoose.connection.db.admin();
        const dbs = await admin.listDatabases();
        console.log('Databases:', dbs.databases.map(db => db.name));

        for (const dbInfo of dbs.databases) {
            const db = mongoose.connection.client.db(dbInfo.name);
            const collections = await db.listCollections().toArray();
            if (collections.some(c => c.name === 'captains')) {
                const count = await db.collection('captains').countDocuments();
                console.log(`Database "${dbInfo.name}" has ${count} captains.`);
                if (count > 0) {
                    const sample = await db.collection('captains').findOne();
                    console.log(`  Sample: ${sample.name} (${sample.email})`);
                }
            }
        }
    } catch (err) {
        console.error('Error:', err);
    } finally {
        await mongoose.disconnect();
    }
}

checkAllDatabases();
