import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MoreVertical, ShieldAlert, Trash2 } from 'lucide-react';
import LoadingSpinner from '../components/LoadingSpinner';

const Riders = () => {
    const [riders, setRiders] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchRiders();
    }, []);

    const fetchRiders = async () => {
        try {
            const response = await axios.get('http://localhost:5000/api/riders');
            setRiders(response.data);
            setLoading(false);
        } catch (err) {
            console.error('Error fetching riders:', err);
            // Fallback dummy data for demo
            setRiders([
                { _id: '1', name: 'John Doe', email: 'john@example.com', phone: '+1234567890', status: 'active', rating: 4.8 },
                { _id: '2', name: 'Jane Smith', email: 'jane@example.com', phone: '+0987654321', status: 'pending', rating: 5.0 },
                { _id: '3', name: 'Mike Ross', email: 'mike@example.com', phone: '+1122334455', status: 'suspended', rating: 3.2 },
            ]);
            setLoading(false);
        }
    };

    const handleDelete = async (id) => {
        if (!window.confirm("Are you sure you want to delete this rider?")) return;
        try {
            await axios.delete(`http://localhost:5000/api/riders/${id}`);
            fetchRiders();
        } catch (err) {
            console.error('Error deleting rider:', err);
            alert("Error deleting rider");
        }
    };

    return (
        <div className="animate-fade">
            <div className="header">
                <h1>Rider Management</h1>
                <div style={{ display: 'flex', gap: '1rem' }}>
                    <div style={{ position: 'relative' }}>
                        <Search style={{ position: 'absolute', left: '10px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} size={18} />
                        <input
                            type="text"
                            placeholder="Search riders..."
                            style={{ padding: '0.6rem 1rem 0.6rem 2.5rem', borderRadius: '0.5rem', border: '1px solid var(--border)', background: 'var(--bg-card)', color: 'white' }}
                        />
                    </div>
                    <button className="btn btn-primary">Add Rider</button>
                </div>
            </div>

            <div className="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Contact Info</th>
                            <th>Rating</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {loading ? (
                            <tr>
                                <td colSpan="5" style={{ padding: '2rem', textAlign: 'center' }}>
                                    <LoadingSpinner />
                                </td>
                            </tr>
                        ) : (
                            riders.map((rider) => (
                                <tr key={rider._id}>
                                    <td>
                                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem' }}>
                                            <div style={{ width: '32px', height: '32px', background: 'var(--primary)', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '12px', fontWeight: 'bold' }}>
                                                {rider.name.charAt(0)}
                                            </div>
                                            {rider.name}
                                        </div>
                                    </td>
                                    <td>
                                        <div style={{ fontSize: '0.8rem' }}>{rider.email}</div>
                                        <div style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>{rider.phone}</div>
                                    </td>
                                    <td>⭐ {rider.rating}</td>
                                    <td>
                                        <span className={`status-badge status-${rider.status}`}>
                                            {rider.status.toUpperCase()}
                                        </span>
                                    </td>
                                    <td>
                                        <div style={{ display: 'flex', gap: '0.5rem' }}>
                                            <button className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><ShieldAlert size={18} color="var(--danger)" /></button>
                                            <button onClick={() => handleDelete(rider._id)} className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><Trash2 size={18} color="var(--danger)" /></button>
                                            <button className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><MoreVertical size={18} /></button>
                                        </div>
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

export default Riders;
