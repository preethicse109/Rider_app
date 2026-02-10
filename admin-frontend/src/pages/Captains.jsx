import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MoreVertical, CheckCircle2, XCircle } from 'lucide-react';

const Captains = () => {
    const [captains, setCaptains] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchCaptains();
    }, []);

    const fetchCaptains = async () => {
        try {
            const response = await axios.get('http://localhost:5000/api/captains');
            setCaptains(response.data);
            setLoading(false);
        } catch (err) {
            console.error('Error fetching captains:', err);
            // Fallback dummy data
            setCaptains([
                { _id: '1', name: 'Robert Fox', vehicle: 'Tesla Model 3', plate: 'TS-LA-01', status: 'active', rating: 4.9 },
                { _id: '2', name: 'Esther Howard', vehicle: 'Toyota Camry', plate: 'TY-CM-88', status: 'pending', rating: 5.0 },
                { _id: '3', name: 'Jenny Wilson', vehicle: 'Honda Civic', plate: 'HN-CV-55', status: 'suspended', rating: 4.2 },
            ]);
            setLoading(false);
        }
    };

    return (
        <div className="animate-fade">
            <div className="header">
                <h1>Captain Management</h1>
                <div style={{ display: 'flex', gap: '1rem' }}>
                    <div style={{ position: 'relative' }}>
                        <Search style={{ position: 'absolute', left: '10px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} size={18} />
                        <input
                            type="text"
                            placeholder="Search captains..."
                            style={{ padding: '0.6rem 1rem 0.6rem 2.5rem', borderRadius: '0.5rem', border: '1px solid var(--border)', background: 'var(--bg-card)', color: 'white' }}
                        />
                    </div>
                    <button className="btn btn-primary">New Captain</button>
                </div>
            </div>

            <div className="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Captain</th>
                            <th>Vehicle Information</th>
                            <th>Rating</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {captains.map((captain) => (
                            <tr key={captain._id}>
                                <td>
                                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem' }}>
                                        <div style={{ width: '32px', height: '32px', background: 'var(--accent)', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '12px', fontWeight: 'bold', color: 'black' }}>
                                            {captain.name.charAt(0)}
                                        </div>
                                        <div>
                                            <div>{captain.name}</div>
                                            <div style={{ fontSize: '10px', color: 'var(--text-muted)' }}>ID: {captain._id.substring(0, 8)}</div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div>{captain.vehicle || captain.vehicleInfo?.model}</div>
                                    <div style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>{captain.plate || captain.vehicleInfo?.plateNumber}</div>
                                </td>
                                <td>⭐ {captain.rating}</td>
                                <td>
                                    <span className={`status-badge status-${captain.status}`}>
                                        {captain.status.toUpperCase()}
                                    </span>
                                </td>
                                <td>
                                    <div style={{ display: 'flex', gap: '0.5rem' }}>
                                        <button className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><CheckCircle2 size={18} color="var(--success)" /></button>
                                        <button className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><XCircle size={18} color="var(--danger)" /></button>
                                        <button className="btn" style={{ background: 'transparent', padding: '0.25rem' }}><MoreVertical size={18} /></button>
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

export default Captains;
