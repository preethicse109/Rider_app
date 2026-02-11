import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MoreVertical, CheckCircle2, XCircle, Eye, ShieldCheck, Landmark, FileText, User } from 'lucide-react';

const Captains = () => {
    const [captains, setCaptains] = useState([]);
    const [loading, setLoading] = useState(true);
    const [selectedCaptain, setSelectedCaptain] = useState(null);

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
            setLoading(false);
        }
    };

    const handleUpdateStatus = async (id, status) => {
        try {
            await axios.patch(`http://localhost:5000/api/captains/${id}`, { status });
            fetchCaptains();
            if (selectedCaptain && selectedCaptain._id === id) {
                setSelectedCaptain({ ...selectedCaptain, status });
            }
        } catch (err) {
            console.error('Error updating status:', err);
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
                </div>
            </div>

            <div className="table-container" style={{ display: 'flex', gap: '1.5rem' }}>
                <div style={{ flex: selectedCaptain ? 1.5 : 1 }}>
                    <table>
                        <thead>
                            <tr>
                                <th>Captain</th>
                                <th>Vehicle</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            {captains.map((captain) => (
                                <tr key={captain._id}
                                    onClick={() => setSelectedCaptain(captain)}
                                    style={{ cursor: 'pointer', background: selectedCaptain?._id === captain._id ? 'var(--bg-hover)' : 'transparent' }}>
                                    <td>
                                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem' }}>
                                            <div style={{ width: '32px', height: '32px', background: 'var(--accent)', borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '12px', fontWeight: 'bold', color: 'black' }}>
                                                {captain.name.charAt(0)}
                                            </div>
                                            <div>
                                                <div>{captain.name}</div>
                                                <div style={{ fontSize: '10px', color: 'var(--text-muted)' }}>{captain.phone}</div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div>{captain.vehicleInfo?.model || 'N/A'}</div>
                                        <div style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>{captain.vehicleInfo?.plateNumber}</div>
                                    </td>
                                    <td>
                                        <span className={`status-badge status-${captain.status}`}>
                                            {captain.status.toUpperCase()}
                                        </span>
                                    </td>
                                    <td>
                                        <div style={{ display: 'flex', gap: '0.5rem' }}>
                                            <button onClick={(e) => { e.stopPropagation(); handleUpdateStatus(captain._id, 'active'); }} className="btn" style={{ background: 'transparent', padding: '0.25rem' }} title="Approve"><CheckCircle2 size={18} color="var(--success)" /></button>
                                            <button onClick={(e) => { e.stopPropagation(); handleUpdateStatus(captain._id, 'rejected'); }} className="btn" style={{ background: 'transparent', padding: '0.25rem' }} title="Reject"><XCircle size={18} color="var(--danger)" /></button>
                                            <button onClick={(e) => { e.stopPropagation(); setSelectedCaptain(captain); }} className="btn" style={{ background: 'var(--accent)', padding: '0.4rem', borderRadius: '0.5rem', display: 'flex', alignItems: 'center', justifyContent: 'center' }} title="View Details"><Eye size={18} color="white" /></button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>

                {selectedCaptain && (
                    <div className="detail-panel" style={{ flex: 1, background: 'var(--bg-card)', padding: '1.5rem', borderRadius: '1rem', border: '1px solid var(--border)', position: 'sticky', top: '1rem', alignSelf: 'flex-start' }}>
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '1.5rem' }}>
                            <h2 style={{ fontSize: '1.25rem', fontWeight: 'bold' }}>Captain Details</h2>
                            <button onClick={() => setSelectedCaptain(null)} style={{ background: 'transparent', border: 'none', color: 'var(--text-muted)', cursor: 'pointer' }}><XCircle size={20} /></button>
                        </div>

                        <div style={{ display: 'flex', flexDirection: 'column', gap: '1.5rem' }}>
                            {/* Profile Header */}
                            <div style={{ textAlign: 'center' }}>
                                <div style={{ width: '80px', height: '80px', background: 'var(--accent)', borderRadius: '50%', margin: '0 auto 1rem', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '2rem', fontWeight: 'bold' }}>
                                    {selectedCaptain.name.charAt(0)}
                                </div>
                                <h3 style={{ fontSize: '1.1rem', fontWeight: 'bold' }}>{selectedCaptain.name}</h3>
                                <p style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>Registered on {new Date(selectedCaptain.createdAt).toLocaleDateString()}</p>
                                <div style={{ marginTop: '0.5rem' }}>
                                    <span className={`status-badge status-${selectedCaptain.status}`} style={{ fontSize: '0.75rem', padding: '0.2rem 0.6rem' }}>
                                        {selectedCaptain.status.toUpperCase()}
                                    </span>
                                </div>
                            </div>

                            {/* Section: Documents */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <FileText size={16} /> Verification Documents
                                </h4>
                                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.75rem' }}>
                                    <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>License Number</div>
                                        <div style={{ fontSize: '0.9rem' }}>{selectedCaptain.licenseNumber || 'N/A'}</div>
                                    </div>
                                    <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Experience</div>
                                        <div style={{ fontSize: '0.9rem' }}>{selectedCaptain.experience || '0'} Years</div>
                                    </div>
                                </div>
                            </div>

                            {/* Section: Bank Details */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <Landmark size={16} /> Bank Information
                                </h4>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '0.5rem' }}>
                                        <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Bank Name:</span>
                                        <span style={{ fontSize: '0.8rem', fontWeight: 'bold' }}>{selectedCaptain.bankDetails?.bankName || 'N/A'}</span>
                                    </div>
                                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '0.5rem' }}>
                                        <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Acc Holder:</span>
                                        <span style={{ fontSize: '0.8rem' }}>{selectedCaptain.bankDetails?.accountHolderName || 'N/A'}</span>
                                    </div>
                                    <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '0.5rem' }}>
                                        <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Acc Number:</span>
                                        <span style={{ fontSize: '0.8rem', letterSpacing: '1px' }}>{selectedCaptain.bankDetails?.accountNumber || 'N/A'}</span>
                                    </div>
                                    <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                                        <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>IFSC:</span>
                                        <span style={{ fontSize: '0.8rem' }}>{selectedCaptain.bankDetails?.ifscCode || 'N/A'}</span>
                                    </div>
                                </div>
                            </div>

                            {/* Section: Uploaded Documents Images */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <Eye size={16} /> Document Photos
                                </h4>
                                <div style={{ display: 'grid', gridTemplateColumns: '1fr', gap: '1rem' }}>
                                    {['licenseImage', 'idProofImage', 'vehicleRCImage'].map((imgKey) => (
                                        <div key={imgKey} style={{ border: '1px solid var(--border)', borderRadius: '0.5rem', overflow: 'hidden' }}>
                                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', padding: '0.4rem', background: 'var(--bg-body)' }}>{imgKey.replace('Image', '').toUpperCase()} PHOTO</div>
                                            {selectedCaptain[imgKey] ? (
                                                <img src={selectedCaptain[imgKey]} alt={imgKey} style={{ width: '100%', height: 'auto', display: 'block' }} />
                                            ) : (
                                                <div style={{ padding: '1rem', textAlign: 'center', fontSize: '0.8rem', color: 'var(--text-muted)' }}>No Image Uploaded</div>
                                            )}
                                        </div>
                                    ))}
                                </div>
                            </div>

                            {/* Actions - Only show if Pending */}
                            {selectedCaptain.status === 'pending' ? (
                                <div style={{ display: 'flex', gap: '1rem', marginTop: '1rem' }}>
                                    <button
                                        onClick={() => handleUpdateStatus(selectedCaptain._id, 'active')}
                                        className="btn btn-primary"
                                        style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.5rem', background: 'var(--success)', border: 'none', color: 'white' }}>
                                        <ShieldCheck size={18} /> Approve
                                    </button>
                                    <button
                                        onClick={() => handleUpdateStatus(selectedCaptain._id, 'rejected')}
                                        className="btn"
                                        style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.5rem', background: 'var(--danger)', border: 'none', color: 'white' }}>
                                        <XCircle size={18} /> Reject
                                    </button>
                                </div>
                            ) : (
                                <div style={{
                                    marginTop: '1rem',
                                    padding: '1rem',
                                    borderRadius: '0.75rem',
                                    textAlign: 'center',
                                    background: selectedCaptain.status === 'active' ? 'rgba(46, 125, 50, 0.1)' : 'rgba(198, 40, 40, 0.1)',
                                    border: `1px solid ${selectedCaptain.status === 'active' ? 'var(--success)' : 'var(--danger)'}`,
                                    color: selectedCaptain.status === 'active' ? 'var(--success)' : 'var(--danger)',
                                    fontWeight: 'bold'
                                }}>
                                    {selectedCaptain.status === 'active' ? 'Verification Complete - Captain is Active' : 'Account Rejected'}
                                </div>
                            )}
                        </div>
                    </div>
                )}
            </div>
        </div>
    );
};

export default Captains;
