import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MapPin, Calendar, Clock, CreditCard, User, Car, Trash2 } from 'lucide-react';
import LoadingSpinner from '../components/LoadingSpinner';

const Bookings = ({ defaultType }) => {
    const [bookings, setBookings] = useState([]);
    const [loading, setLoading] = useState(true);
    // Filter bookings based on selected type
    const [bookingType, setBookingType] = useState(defaultType || 'acting_driver');

    useEffect(() => {
        if (defaultType) {
            setBookingType(defaultType);
        }
    }, [defaultType]);

    useEffect(() => {
        fetchBookings();
    }, [bookingType]);

    const fetchBookings = async () => {
        try {
            setLoading(true);
            const params = {};
            const typeToFilter = defaultType || bookingType;
            if (typeToFilter !== 'all') {
                params.serviceType = typeToFilter;
            }
            const response = await axios.get('http://localhost:5000/api/bookings', { params });
            setBookings(response.data);
            setLoading(false);
        } catch (err) {
            console.error('Error fetching bookings:', err);
            // Fallback dummy data
            setBookings([
                {
                    _id: '1',
                    rider: { name: 'Demo Rider' },
                    captain: { name: 'Demo Captain' },
                    serviceType: 'rental',
                    vehicleType: 'Car',
                    pickupLocation: { address: 'Airport Road' },
                    dropoffLocation: { address: 'City Centre' },
                    fare: 1500,
                    status: 'confirmed',
                    scheduledDate: new Date().toISOString(),
                    scheduledTime: '10:00 AM'
                }
            ]);
            setLoading(false);
        }
    };

    const handleDelete = async (id) => {
        if (!window.confirm("Are you sure you want to delete this booking?")) return;
        try {
            await axios.delete(`http://localhost:5000/api/bookings/${id}`);
            fetchBookings();
        } catch (err) {
            console.error('Error deleting booking:', err);
            alert("Error deleting booking");
        }
    };

    const getStatusColor = (status) => {
        switch (status) {
            case 'completed': return 'var(--success)';
            case 'confirmed': return 'var(--primary)';
            case 'pending': return 'var(--warning)';
            case 'cancelled': return 'var(--danger)';
            case 'rejected': return 'var(--danger)';
            default: return 'var(--text-muted)';
        }
    };

    // Use bookings directly as it is now filtered from backend
    const filteredBookings = bookings;

    return (
        <div className="animate-fade">
            <div className="header" style={{ marginBottom: '2rem', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <div>
                    <h1 style={{ fontSize: '2rem', fontWeight: 'bold' }}>Booking Management</h1>
                    <p style={{ color: 'var(--text-muted)' }}>Manage all upcoming and past bookings</p>
                </div>

                <div style={{ display: 'flex', gap: '1rem' }}>
                    {/* Booking Type Dropdown - Only show if not on a specific route */}
                    {!defaultType && (
                        <div style={{ position: 'relative' }}>
                            <select
                                value={bookingType}
                                onChange={(e) => setBookingType(e.target.value)}
                                style={{
                                    padding: '0.8rem 1rem',
                                    borderRadius: '12px',
                                    border: '1px solid var(--border)',
                                    background: 'var(--bg-card)',
                                    color: 'white',
                                    outline: 'none',
                                    cursor: 'pointer',
                                    minWidth: '150px'
                                }}
                            >
                                <option value="all">All Bookings</option>
                                <option value="acting_driver">Acting Drivers</option>
                                <option value="rental">Rentals</option>
                            </select>
                        </div>
                    )}

                    <div style={{ position: 'relative' }}>
                        <Search style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} size={18} />
                        <input
                            type="text"
                            placeholder="Search bookings..."
                            style={{
                                padding: '0.8rem 1rem 0.8rem 2.8rem',
                                borderRadius: '12px',
                                border: '1px solid var(--border)',
                                background: 'var(--bg-card)',
                                color: 'white',
                                outline: 'none',
                                minWidth: '300px'
                            }}
                        />
                    </div>
                </div>
            </div>

            <div className="table-container" style={{
                background: 'var(--bg-card)',
                borderRadius: '16px',
                border: '1px solid var(--border)',
                overflow: 'hidden'
            }}>
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                    <thead style={{ background: 'var(--bg-secondary)', borderBottom: '1px solid var(--border)' }}>
                        <tr>
                            <th style={{ padding: '1rem', textAlign: 'left', color: 'var(--text-muted)' }}>SERVICE INFO</th>
                            <th style={{ padding: '1rem', textAlign: 'left', color: 'var(--text-muted)' }}>PARTIES</th>
                            <th style={{ padding: '1rem', textAlign: 'left', color: 'var(--text-muted)' }}>LOCATION</th>
                            <th style={{ padding: '1rem', textAlign: 'left', color: 'var(--text-muted)' }}>SCHEDULE</th>
                            <th style={{ padding: '1rem', textAlign: 'left', color: 'var(--text-muted)' }}>STATUS</th>
                            <th style={{ padding: '1rem', textAlign: 'right', color: 'var(--text-muted)' }}>AMOUNT</th>
                            <th style={{ padding: '1rem', textAlign: 'center', color: 'var(--text-muted)' }}>ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody>
                        {loading ? (
                            <tr>
                                <td colSpan="7">
                                    <LoadingSpinner />
                                </td>
                            </tr>
                        ) : filteredBookings.length === 0 ? (
                            <tr>
                                <td colSpan="7" style={{ padding: '3rem', textAlign: 'center', color: 'var(--text-muted)' }}>
                                    No bookings found for {bookingType === 'all' ? 'any service' : bookingType.replace('_', ' ')}
                                </td>
                            </tr>
                        ) : (
                            filteredBookings.map((booking) => (
                                <tr key={booking._id} style={{ borderBottom: '1px solid var(--border)' }}>
                                    {/* Service Info */}
                                    <td style={{ padding: '1rem' }}>
                                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.8rem' }}>
                                            <div style={{
                                                padding: '0.6rem',
                                                background: 'rgba(255, 255, 255, 0.05)',
                                                borderRadius: '10px',
                                                color: 'var(--accent)'
                                            }}>
                                                <Car size={20} />
                                            </div>
                                            <div>
                                                <div style={{ fontWeight: 'bold', fontSize: '1rem' }}>{booking.vehicleType}</div>
                                                {!defaultType && (
                                                    <div style={{ color: 'var(--text-muted)', fontSize: '0.8rem', textTransform: 'capitalize' }}>
                                                        {booking.serviceType.replace('_', ' ')}
                                                    </div>
                                                )}
                                            </div>
                                        </div>
                                    </td>

                                    {/* Parties */}
                                    <td style={{ padding: '1rem' }}>
                                        <div style={{ display: 'flex', flexDirection: 'column', gap: '0.4rem' }}>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', fontSize: '0.9rem' }}>
                                                <User size={14} color="var(--primary)" />
                                                {booking.rider?.name || 'Unknown Rider'}
                                            </div>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', fontSize: '0.85rem', color: 'var(--text-muted)' }}>
                                                <User size={14} color="var(--warning)" />
                                                {booking.captain?.name || 'Pending Assignment'}
                                            </div>
                                        </div>
                                    </td>

                                    {/* Location */}
                                    <td style={{ padding: '1rem' }}>
                                        <div style={{ display: 'flex', flexDirection: 'column', gap: '0.4rem' }}>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', fontSize: '0.85rem' }}>
                                                <div style={{ width: '8px', height: '8px', background: 'var(--success)', borderRadius: '50%' }}></div>
                                                <span style={{ maxWidth: '200px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                                                    {booking.pickupLocation?.address || 'N/A'}
                                                </span>
                                            </div>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', fontSize: '0.85rem' }}>
                                                <div style={{ width: '8px', height: '8px', background: 'var(--danger)', borderRadius: '50%' }}></div>
                                                <span style={{ maxWidth: '200px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                                                    {booking.dropoffLocation?.address || 'N/A'}
                                                </span>
                                            </div>
                                        </div>
                                    </td>

                                    {/* Schedule */}
                                    <td style={{ padding: '1rem' }}>
                                        <div style={{ display: 'flex', flexDirection: 'column', gap: '0.4rem', fontSize: '0.85rem' }}>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                                                <Calendar size={14} color="var(--text-muted)" />
                                                {new Date(booking.scheduledDate).toLocaleDateString()}
                                            </div>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                                                <Clock size={14} color="var(--text-muted)" />
                                                {booking.scheduledTime}
                                            </div>
                                            {booking.serviceType === 'rental' && (
                                                <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', marginTop: '0.2rem' }}>
                                                    <span style={{ fontSize: '0.7rem', background: 'var(--accent)', padding: '2px 6px', borderRadius: '4px', color: 'black', fontWeight: 'bold' }}>
                                                        {booking.durationDays || 1} DAYS
                                                    </span>
                                                </div>
                                            )}
                                        </div>
                                    </td>

                                    {/* Status */}
                                    <td style={{ padding: '1rem' }}>
                                        <span style={{
                                            padding: '0.4rem 0.8rem',
                                            borderRadius: '20px',
                                            background: `${getStatusColor(booking.status)}15`,
                                            color: getStatusColor(booking.status),
                                            fontSize: '0.75rem',
                                            fontWeight: 'bold',
                                            border: `1px solid ${getStatusColor(booking.status)}30`
                                        }}>
                                            {booking.status.toUpperCase()}
                                        </span>
                                    </td>

                                    {/* Amount */}
                                    <td style={{ padding: '1rem', textAlign: 'right' }}>
                                        <div style={{ fontWeight: 'bold', fontSize: '1rem', color: 'var(--success)' }}>
                                            ₹{booking.fare}
                                        </div>
                                        {booking.paymentStatus && (
                                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: '0.2rem' }}>
                                                PAID
                                            </div>
                                        )}
                                    </td>
                                    <td style={{ padding: '1rem', textAlign: 'center' }}>
                                        <button
                                            onClick={() => handleDelete(booking._id)}
                                            style={{
                                                background: 'transparent',
                                                border: 'none',
                                                color: 'var(--danger)',
                                                cursor: 'pointer',
                                                padding: '0.5rem',
                                                display: 'flex',
                                                alignItems: 'center',
                                                justifyContent: 'center',
                                                margin: '0 auto'
                                            }}
                                            title="Delete Booking"
                                        >
                                            <Trash2 size={18} />
                                        </button>
                                    </td>
                                </tr>
                            ))
                        )}
                    </tbody>
                </table>
            </div>
        </div>
    );
};

export default Bookings;
