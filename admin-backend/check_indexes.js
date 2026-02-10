const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Ride = require('./models/Ride');

dotenv.config();

mongoose.connect(process.env.MONGODB_URI)
    .then(async () => {
        const indexes = await Ride.collection.getIndexes();
        console.log('Indexes for rides collection:', JSON.stringify(indexes, null, 2));
        mongoose.disconnect();
    })
    .catch(err => {
        console.error(err);
        mongoose.disconnect();
    });
