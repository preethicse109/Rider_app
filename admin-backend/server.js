const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const dotenv = require('dotenv');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());

// Main Root Route
app.get('/', (req, res) => {
    res.send('Admin API is running...');
});

// Import Routes
const riderRoutes = require('./routes/riders');
const captainRoutes = require('./routes/captains');
const rideRoutes = require('./routes/rides');
const authRoutes = require('./routes/auth');

// Use Routes
app.use('/api/riders', riderRoutes);
app.use('/api/captains', captainRoutes);
app.use('/api/rides', rideRoutes);
app.use('/api/auth', authRoutes);

// Database Connection
mongoose.connect(process.env.MONGODB_URI)
    .then(() => {
        console.log('Connected to MongoDB');
        console.log('Database Name:', mongoose.connection.db.databaseName);
        app.listen(PORT, () => {
            console.log(`Server is running on port ${PORT}`);
        });
    })
    .catch((err) => {
        console.error('Database connection error:', err);
    });
