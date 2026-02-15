import React from 'react';
import { NavLink } from 'react-router-dom';
import {
    LayoutDashboard,
    Users,
    Car,
    MapPin,
    ShieldCheck,
    Settings,
    LogOut,
    CalendarCheck
} from 'lucide-react';

const Sidebar = () => {
    return (
        <div className="sidebar">
            <div className="logo">RIDER ADMIN</div>

            <nav className="nav-links">
                <NavLink to="/" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <LayoutDashboard />
                    <span>Dashboard</span>
                </NavLink>

                <NavLink to="/bookings" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <CalendarCheck />
                    <span>Bookings</span>
                </NavLink>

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

                <NavLink to="/verification" className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}>
                    <ShieldCheck />
                    <span>Verification</span>
                </NavLink>
            </nav>

            <div style={{ marginTop: 'auto' }}>
                <div className="nav-item">
                    <Settings />
                    <span>Settings</span>
                </div>
                <div className="nav-item" style={{ color: 'var(--danger)' }}>
                    <LogOut />
                    <span>Logout</span>
                </div>
            </div>
        </div>
    );
};

export default Sidebar;
