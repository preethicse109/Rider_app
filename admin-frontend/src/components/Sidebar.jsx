import React, { useState } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import {
    LayoutDashboard,
    Users,
    Car,
    MapPin,
    ShieldCheck,
    Settings,
    LogOut,
    CalendarCheck,
    ChevronDown,
    ChevronRight,
    Briefcase,
    Clock,
    User
} from 'lucide-react';

const Sidebar = ({ onLogout }) => {
    const [isBookingsOpen, setIsBookingsOpen] = useState(true);
    const location = useLocation();

    // Check if current path is a booking path
    const isBookingPath = location.pathname.includes('/bookings');

    return (
        <div className="sidebar">
            <div className="logo">RIDER ADMIN</div>

            <nav className="nav-links">

                <NavLink to="/" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <LayoutDashboard />
                    <span>Dashboard</span>
                </NavLink>

                {/* Bookings Dropdown */}
                <div className="nav-group">
                    <div
                        className={`nav-item ${isBookingPath ? 'active' : ''}`}
                        onClick={() => setIsBookingsOpen(!isBookingsOpen)}
                        style={{ cursor: 'pointer', justifyContent: 'space-between' }}
                    >
                        <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem' }}>
                            <CalendarCheck />
                            <span>Bookings</span>
                        </div>
                        {isBookingsOpen ? <ChevronDown size={16} /> : <ChevronRight size={16} />}
                    </div>

                    {isBookingsOpen && (
                        <div className="submenu" style={{
                            marginLeft: '1rem',
                            paddingLeft: '1rem',
                            borderLeft: '2px solid rgba(255,255,255,0.1)',
                            display: 'flex',
                            flexDirection: 'column',
                            gap: '0.5rem',
                            marginTop: '0.5rem',
                            marginBottom: '0.5rem'
                        }}>
                            <NavLink to="/bookings/acting-drivers"
                                className={({ isActive }) => `nav-item-sub ${isActive ? 'active-sub' : ''}`}
                                style={({ isActive }) => ({
                                    padding: '0.5rem',
                                    fontSize: '0.9rem',
                                    color: isActive ? 'white' : 'var(--text-muted)',
                                    textDecoration: 'none',
                                    borderRadius: '8px',
                                    display: 'flex',
                                    alignItems: 'center',
                                    gap: '0.5rem',
                                    background: isActive ? 'var(--primary)' : 'transparent',
                                    fontWeight: isActive ? 'bold' : 'normal'
                                })}>
                                <User size={14} /> Acting Drivers
                            </NavLink>
                            <NavLink to="/bookings/rentals"
                                className={({ isActive }) => `nav-item-sub ${isActive ? 'active-sub' : ''}`}
                                style={({ isActive }) => ({
                                    padding: '0.5rem',
                                    fontSize: '0.9rem',
                                    color: isActive ? 'white' : 'var(--text-muted)',
                                    textDecoration: 'none',
                                    borderRadius: '8px',
                                    display: 'flex',
                                    alignItems: 'center',
                                    gap: '0.5rem',
                                    background: isActive ? 'var(--primary)' : 'transparent',
                                    fontWeight: isActive ? 'bold' : 'normal'
                                })}>
                                <Clock size={14} /> Rentals
                            </NavLink>
                        </div>
                    )}
                </div>

                <NavLink to="/riders" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <Users />
                    <span>Riders</span>
                </NavLink>

                <NavLink to="/captains" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <Car />
                    <span>Captains</span>
                </NavLink>

                <NavLink to="/rides" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <MapPin />
                    <span>Rides</span>
                </NavLink>


            </nav>

            <div style={{ marginTop: 'auto' }}>
                <div className="nav-item">
                    <Settings />
                    <span>Settings</span>
                </div>
                <div
                    className="nav-item"
                    style={{ color: 'var(--danger)', cursor: 'pointer' }}
                    onClick={onLogout}
                >
                    <LogOut />
                    <span>Logout</span>
                </div>
            </div>
        </div>
    );
};

export default Sidebar;
