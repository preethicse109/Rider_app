const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');

dotenv.config();
dns.setServers(['8.8.8.8', '8.8.4.4']);

const Captain = require('./models/Captain');

async function checkCaptains() {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        const captains = await Captain.find({}, 'name status');
        console.log('Captains Statuses:', captains.map(c => `${c.name}: ${c.status}`));
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

checkCaptains();
