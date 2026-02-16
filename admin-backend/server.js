const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const dns = require('dns');

dotenv.config();

// Explicitly set DNS servers to Google Public DNS to resolve SRV record issues
dns.setServers(['8.8.8.8', '8.8.4.4']);

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use((req, res, next) => {
    if (req.method === 'PATCH' || req.method === 'POST') {
        const size = parseInt(req.headers['content-length'] || 0);
        console.log(`[${new Date().toISOString()}] Incoming ${req.method} to ${req.url} - Size: ${(size / (1024 * 1024)).toFixed(2)} MB`);
    }
    next();
});
app.use(express.json({ limit: '500mb' }));
app.use(express.urlencoded({ limit: '500mb', extended: true, parameterLimit: 1000000 }));

// Main Root Route
app.get('/', (req, res) => {
    res.send('Admin API is running...');
});

// Import Routes
const riderRoutes = require('./routes/riders');
const captainRoutes = require('./routes/captains');
const rideRoutes = require('./routes/rides');
const bookingRoutes = require('./routes/bookings');
const authRoutes = require('./routes/auth');

// Use Routes
app.use('/api/riders', riderRoutes);
app.use('/api/captains', captainRoutes);
app.use('/api/rides', rideRoutes);
app.use('/api/bookings', bookingRoutes);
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
