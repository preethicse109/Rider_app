import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MapPin, Calendar, Clock, CreditCard } from 'lucide-react';

const Rides = () => {
    const [rides, setRides] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchRides();
    }, []);

    const fetchRides = async () => {
        try {
            const response = await axios.get('http://localhost:5000/api/rides');
            setRides(response.data);
            setLoading(false);
        } catch (err) {
            console.error('Error fetching rides:', err);
            // Fallback dummy data for demo
            setRides([
                {
                    _id: '1',
                    rider: { name: 'John Doe' },
                    captain: { name: 'Captain Arun' },
                    pickupLocation: { address: 'Indiranagar, Bangalore' },
                    destinationLocation: { address: 'Whitefield, Bangalore' },
                    fare: 450,
                    status: 'completed',
                    createdAt: new Date().toISOString()
                },
                {
                    _id: '2',
                    rider: { name: 'Jane Smith' },
                    captain: null,
                    pickupLocation: { address: 'Koramangala' },
                    destinationLocation: { address: 'HSR Layout' },
                    fare: 120,
                    status: 'requested',
                    createdAt: new Date().toISOString()
                }
            ]);
            setLoading(false);
        }
    };

    const getStatusColor = (status) => {
        switch (status) {
            case 'completed': return 'var(--success)';
            case 'requested': return 'var(--warning)';
            case 'accepted': return 'var(--primary)';
            case 'cancelled': return 'var(--danger)';
            default: return 'var(--text-muted)';
        }
    };

    return (
        <div className="animate-fade">
            <div className="header">
                <h1>Ride Management</h1>
                <div style={{ display: 'flex', gap: '1rem' }}>
                    <div style={{ position: 'relative' }}>
                        <Search style={{ position: 'absolute', left: '10px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} size={18} />
                        <input
                            type="text"
                            placeholder="Search rides..."
                            style={{ padding: '0.6rem 1rem 0.6rem 2.5rem', borderRadius: '0.5rem', border: '1px solid var(--border)', background: 'var(--bg-card)', color: 'white' }}
                        />
                    </div>
                </div>
            </div>

            <div className="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Rider & Captain</th>
                            <th>Route</th>
                            <th>Fare</th>
                            <th>Status</th>
                            <th>Date & Time</th>
                        </tr>
                    </thead>
                    <tbody>
                        {rides.map((ride) => (
                            <tr key={ride._id}>
                                <td>
                                    <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                                        <div style={{ fontWeight: 'bold' }}>👤 {ride.rider?.name || 'Unknown'}</div>
                                        <div style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>🚖 {ride.captain?.name || 'Pending'}</div>
                                    </div>
                                </td>
                                <td>
                                    <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem', fontSize: '0.85rem' }}>
                                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                                            <MapPin size={12} color="var(--success)" /> {ride.pickupLocation?.address}
                                        </div>
                                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                                            <MapPin size={12} color="var(--danger)" /> {ride.destinationLocation?.address}
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style={{ fontWeight: 'bold', color: 'var(--accent)' }}>₹{ride.fare}</div>
                                </td>
                                <td>
                                    <span className="status-badge" style={{ background: `${getStatusColor(ride.status)}20`, color: getStatusColor(ride.status) }}>
                                        {ride.status ? ride.status.toUpperCase() : 'UNKNOWN'}
                                    </span>
                                </td>
                                <td>
                                    <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                                        <div>📅 {new Date(ride.createdAt).toLocaleDateString()}</div>
                                        <div>⏰ {new Date(ride.createdAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</div>
                                    </div>
                                </td>
                            </tr>
                        ))}
                    </tbody>
                </table>
            </div>
        </div>
    );
};

export default Rides;
