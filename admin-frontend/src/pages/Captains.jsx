import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { Search, MoreVertical, CheckCircle2, XCircle, Eye, ShieldCheck, Landmark, FileText, User, Trash2 } from 'lucide-react';
import LoadingSpinner from '../components/LoadingSpinner';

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

    const handleRecharge = async (id) => {
        const amount = prompt("Enter amount to recharge (e.g. 500):");
        if (!amount || isNaN(amount)) return;

        try {
            const res = await axios.patch(`http://localhost:5000/api/captains/${id}/recharge`, { amount });
            alert(`Recharged successfully! New balance: ${res.data.walletBalance}`);
            fetchCaptains();
            if (selectedCaptain && selectedCaptain._id === id) {
                setSelectedCaptain({ ...selectedCaptain, walletBalance: res.data.walletBalance });
            }
        } catch (err) {
            console.error('Error recharging:', err);
        }
    };

    const handleDelete = async (id) => {
        if (!window.confirm("Are you sure you want to delete this captain?")) return;
        try {
            await axios.delete(`http://localhost:5000/api/captains/${id}`);
            fetchCaptains();
            if (selectedCaptain && selectedCaptain._id === id) {
                setSelectedCaptain(null);
            }
        } catch (err) {
            console.error('Error deleting captain:', err);
            alert("Error deleting captain");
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
                            {loading ? (
                                <tr>
                                    <td colSpan="4" style={{ padding: '2rem', textAlign: 'center' }}>
                                        <LoadingSpinner />
                                    </td>
                                </tr>
                            ) : (
                                captains.map((captain) => (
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
                                            <div>{captain.vehicles?.[0]?.model || 'N/A'}</div>
                                            <div style={{ color: 'var(--text-muted)', fontSize: '0.75rem' }}>{captain.vehicles?.[0]?.plateNumber}</div>
                                            {captain.vehicles?.length > 1 && (
                                                <div style={{ fontSize: '0.65rem', color: 'var(--accent)' }}>+{captain.vehicles.length - 1} more</div>
                                            )}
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
                                                <button onClick={(e) => { e.stopPropagation(); handleDelete(captain._id); }} className="btn" style={{ background: 'transparent', padding: '0.25rem' }} title="Delete"><Trash2 size={18} color="var(--danger)" /></button>
                                            </div>
                                        </td>
                                    </tr>
                                ))
                            )}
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
                                <div style={{ width: '80px', height: '80px', background: 'var(--accent)', borderRadius: '50%', margin: '0 auto 1rem', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '2rem', fontWeight: 'bold', overflow: 'hidden' }}>
                                    {selectedCaptain.profileImage ? (
                                        <img src={selectedCaptain.profileImage} alt="profile" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
                                    ) : selectedCaptain.name.charAt(0)}
                                </div>
                                <h3 style={{ fontSize: '1.1rem', fontWeight: 'bold' }}>{selectedCaptain.name}</h3>
                                <div style={{ display: 'flex', gap: '0.4rem', justifyContent: 'center', margin: '0.5rem 0', flexWrap: 'wrap' }}>
                                    {selectedCaptain.captainTypes?.map(type => (
                                        <span key={type} style={{ fontSize: '0.65rem', padding: '0.1rem 0.5rem', background: 'var(--bg-body)', border: '1px solid var(--accent)', borderRadius: '1rem', color: 'var(--accent)' }}>
                                            {type.replace(/_/g, ' ').toUpperCase()}
                                        </span>
                                    ))}
                                </div>
                                <p style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>Registered on {new Date(selectedCaptain.createdAt).toLocaleDateString()}</p>
                                <div style={{ marginTop: '0.5rem', display: 'flex', gap: '0.5rem', justifyContent: 'center' }}>
                                    <span className={`status-badge status-${selectedCaptain.status}`} style={{ fontSize: '0.75rem', padding: '0.2rem 0.6rem' }}>
                                        {selectedCaptain.status.toUpperCase()}
                                    </span>
                                    {selectedCaptain.status === 'active' && (
                                        <span style={{ fontSize: '0.75rem', padding: '0.2rem 0.6rem', background: 'var(--bg-body)', color: 'var(--success)', borderRadius: '1rem', border: '1px solid var(--success)' }}>
                                            ONLINE
                                        </span>
                                    )}
                                </div>
                            </div>

                            {/* Section: Financial Stats */}
                            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.75rem' }}>
                                <div style={{ padding: '1rem', background: 'linear-gradient(135deg, #1B3A57 0%, #2D5A88 100%)', borderRadius: '1rem', color: 'white' }}>
                                    <div style={{ fontSize: '0.65rem', color: 'rgba(255,255,255,0.7)', fontWeight: 'bold' }}>WALLET BALANCE</div>
                                    <div style={{ fontSize: '1.2rem', fontWeight: 'bold', margin: '0.25rem 0' }}>₹{selectedCaptain.walletBalance?.toFixed(2) || '0.00'}</div>
                                    <button
                                        onClick={() => handleRecharge(selectedCaptain._id)}
                                        style={{ fontSize: '0.65rem', background: 'rgba(255,255,255,0.2)', border: 'none', color: 'white', padding: '0.25rem 0.5rem', borderRadius: '0.25rem', cursor: 'pointer' }}>
                                        Recharge
                                    </button>
                                </div>
                                <div style={{ padding: '1rem', background: 'var(--bg-body)', borderRadius: '1rem', border: '1px solid var(--border)' }}>
                                    <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)', fontWeight: 'bold' }}>TOTAL EARNINGS</div>
                                    <div style={{ fontSize: '1.2rem', fontWeight: 'bold', margin: '0.25rem 0', color: 'var(--success)' }}>₹{selectedCaptain.totalEarnings?.toFixed(0) || '0'}</div>
                                    <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)' }}>{selectedCaptain.totalTrips || 0} Trips Completed</div>
                                </div>
                            </div>

                            {/* Section: Personal Info */}
                            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.75rem' }}>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>DOB</div>
                                    <div style={{ fontSize: '0.9rem' }}>{selectedCaptain.dob ? new Date(selectedCaptain.dob).toLocaleDateString() : 'N/A'}</div>
                                </div>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Gender</div>
                                    <div style={{ fontSize: '0.9rem', textTransform: 'capitalize' }}>{selectedCaptain.gender || 'N/A'}</div>
                                </div>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Blood Group</div>
                                    <div style={{ fontSize: '0.9rem' }}>{selectedCaptain.bloodGroup || 'N/A'}</div>
                                </div>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>License Number</div>
                                    <div style={{ fontSize: '0.9rem' }}>{selectedCaptain.licenseNumber || 'N/A'}</div>
                                </div>
                            </div>

                            {/* Section: Address */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <User size={16} /> Address Details
                                </h4>
                                <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                                    <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>CURRENT ADDRESS</div>
                                        <div style={{ fontSize: '0.85rem' }}>{selectedCaptain.address?.current || 'N/A'}</div>
                                    </div>
                                    <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>PERMANENT ADDRESS (HOME)</div>
                                        <div style={{ fontSize: '0.85rem' }}>{selectedCaptain.address?.permanent || 'N/A'}</div>
                                    </div>
                                    {selectedCaptain.location?.coordinates && (
                                        <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>GPS COORDINATES (LIVE)</div>
                                            <div style={{ fontSize: '0.8rem', color: 'var(--accent)' }}>{selectedCaptain.location.coordinates[1].toFixed(4)}, {selectedCaptain.location.coordinates[0].toFixed(4)}</div>
                                        </div>
                                    )}
                                </div>
                            </div>

                            {/* Section: Contacts & References */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <ShieldCheck size={16} /> Emergency & References
                                </h4>
                                <div style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)', marginBottom: '0.75rem' }}>
                                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginBottom: '0.4rem' }}>EMERGENCY CONTACT</div>
                                    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem' }}>
                                        <span>{selectedCaptain.emergencyContact?.name || 'N/A'} ({selectedCaptain.emergencyContact?.relationship})</span>
                                        <span style={{ fontWeight: 'bold' }}>{selectedCaptain.emergencyContact?.phone}</span>
                                    </div>
                                </div>
                                {selectedCaptain.references?.length > 0 && (
                                    <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
                                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>WORK REFERENCES</div>
                                        {selectedCaptain.references.map((ref, i) => (
                                            <div key={i} style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.85rem' }}>
                                                    <span>{ref.name || `Reference ${i + 1}`}</span>
                                                    <span>{ref.phone}</span>
                                                </div>
                                            </div>
                                        ))}
                                    </div>
                                )}
                            </div>

                            {/* Section: Fleet Information */}
                            {selectedCaptain.vehicles?.length > 0 && (
                                <div>
                                    <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                        <MoreVertical size={16} /> Fleet Management ({selectedCaptain.vehicles.length})
                                    </h4>
                                    <div style={{ display: 'flex', flexDirection: 'column', gap: '0.75rem' }}>
                                        {selectedCaptain.vehicles.map((v, idx) => (
                                            <div key={idx} style={{ padding: '0.75rem', background: 'var(--bg-body)', borderRadius: '0.5rem', border: '1px solid var(--border)' }}>
                                                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                                                    <span style={{ fontWeight: 'bold' }}>{v.model}</span>
                                                    <span style={{ fontSize: '0.75rem', background: 'var(--accent)', color: 'black', padding: '0.1rem 0.4rem', borderRadius: '0.25rem' }}>{v.plateNumber}</span>
                                                </div>
                                                <div style={{ display: 'flex', gap: '0.5rem', marginTop: '0.5rem' }}>
                                                    {['rcImage', 'insuranceImage', 'permitImage', 'vehicleFrontImage'].map(img => (
                                                        v[img] && <div key={img} style={{ width: '40px', height: '40px', background: 'var(--border)', borderRadius: '0.25rem', display: 'flex', alignItems: 'center', justifyContent: 'center', overflow: 'hidden' }}>
                                                            <img src={v[img]} alt={img} style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
                                                        </div>
                                                    ))}
                                                </div>
                                            </div>
                                        ))}
                                    </div>
                                </div>
                            )}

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
                                    {selectedCaptain.bankDetails?.passbookImage && (
                                        <div style={{ marginTop: '0.75rem', borderTop: '1px solid var(--border)', paddingTop: '0.75rem' }}>
                                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginBottom: '0.4rem' }}>BANK PROOF / PASSBOOK</div>
                                            <img src={selectedCaptain.bankDetails.passbookImage} alt="passbook" style={{ width: '100%', borderRadius: '0.4rem' }} />
                                        </div>
                                    )}
                                </div>
                            </div>

                            {/* Section: Uploaded Documents Images */}
                            <div>
                                <h4 style={{ fontSize: '0.9rem', color: 'var(--accent)', fontWeight: 'bold', display: 'flex', alignItems: 'center', gap: '0.5rem', marginBottom: '0.75rem' }}>
                                    <Eye size={16} /> Identification Documents
                                </h4>
                                <div style={{ display: 'grid', gridTemplateColumns: '1fr', gap: '1rem' }}>
                                    {[
                                        { key: 'profileImage', label: 'PROFILE PHOTO' },
                                        { key: 'licenseImage', label: 'DRIVING LICENSE' },
                                        { key: 'idProofImage', label: 'AADHAR / ID PROOF' },
                                        { key: 'panCardImage', label: 'PAN CARD' }
                                    ].map((doc) => (
                                        <div key={doc.key} style={{ border: '1px solid var(--border)', borderRadius: '0.5rem', overflow: 'hidden' }}>
                                            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', padding: '0.4rem', background: 'var(--bg-body)' }}>{doc.label}</div>
                                            {selectedCaptain[doc.key] ? (
                                                <img src={selectedCaptain[doc.key]} alt={doc.key} style={{ width: '100%', height: 'auto', display: 'block' }} />
                                            ) : (
                                                <div style={{ padding: '1rem', textAlign: 'center', fontSize: '0.8rem', color: 'var(--text-muted)' }}>Not Provided</div>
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
