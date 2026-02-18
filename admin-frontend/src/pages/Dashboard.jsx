import React, { useState, useEffect } from 'react';
import axios from 'axios';
import {
    Users,
    Car,
    MapPin,
    TrendingUp,
    DollarSign,
    RefreshCw
} from 'lucide-react';
import LoadingSpinner from '../components/LoadingSpinner';
import {
    BarChart,
    Bar,
    XAxis,
    YAxis,
    CartesianGrid,
    Tooltip,
    ResponsiveContainer,
    AreaChart,
    Area
} from 'recharts';

const StatCard = ({ title, value, icon: Icon, trend }) => (
    <div className="stat-card">
        <div className="stat-header">
            <span>{title}</span>
            <div style={{ padding: '0.5rem', background: 'rgba(37, 99, 235, 0.1)', borderRadius: '0.5rem', color: 'var(--primary)' }}>
                <Icon size={20} />
            </div>
        </div>
        <div className="stat-value">{value}</div>
        <div style={{ marginTop: '0.5rem', fontSize: '0.875rem', color: trend >= 0 ? 'var(--success)' : 'var(--danger)' }}>
            {trend >= 0 ? '↑' : '↓'} {Math.abs(trend)}% from last week
        </div>
    </div>
);

const Dashboard = () => {
    const [stats, setStats] = useState({
        riders: 0,
        captains: 0,
        rides: 0,
        revenue: 0,
        pendingCaptains: 0,
        totalWalletBalance: 0
    });
    const [chartData, setChartData] = useState([]);
    const [recentRides, setRecentRides] = useState([]);
    const [loading, setLoading] = useState(true);

    const fetchStats = async () => {
        setLoading(true);
        try {
            const response = await axios.get(`http://localhost:5000/api/captains/admin/stats?t=${Date.now()}`);
            const { captains, stats: businessStats, riders, chartData: backendChartData, recentRides: backendRides } = response.data;

            console.log('Dashboard Data Received:', response.data);
            setStats({
                riders: riders.total,
                captains: captains.active,
                pendingCaptains: captains.pending,
                rides: businessStats.totalPlatformTrips,
                revenue: businessStats.totalCompanyEarnings,
                totalWalletBalance: businessStats.totalWalletBalance
            });
            setChartData(backendChartData);
            setRecentRides(backendRides);
        } catch (err) {
            console.error('Error fetching dashboard stats:', err);
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchStats();
    }, []);

    if (loading && chartData.length === 0) {
        return <LoadingSpinner fullScreen />;
    }

    return (
        <div className="animate-fade">
            <div className="header">
                <h1>Dashboard Overview</h1>
                <button
                    className="btn btn-primary"
                    disabled={loading}
                    onClick={fetchStats}
                    style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}
                >
                    <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
                    {loading ? 'Refreshing...' : 'Refresh'}
                </button>
            </div>

            <div className="stats-grid" style={{ gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))' }}>
                <StatCard title="Total Riders" value={stats.riders.toLocaleString()} icon={Users} trend={12} />
                <StatCard title="Active Captains" value={stats.captains.toLocaleString()} icon={Car} trend={5} />
                <StatCard title="Platform Trips" value={stats.rides.toLocaleString()} icon={TrendingUp} trend={10} />
                <StatCard title="Revenue (10%)" value={`₹${stats.revenue.toLocaleString()}`} icon={DollarSign} trend={8} />
                <StatCard title="Wallet Balances" value={`₹${stats.totalWalletBalance?.toLocaleString() || 0}`} icon={DollarSign} trend={0} />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1.5fr 1fr', gap: '1.5rem', marginBottom: '2rem' }}>
                <div className="stat-card" style={{ height: '400px', position: 'relative' }}>
                    {loading && <div style={{ position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.1)', display: 'flex', alignItems: 'center', justifyContent: 'center', borderRadius: '1rem', zIndex: 10 }}><LoadingSpinner /></div>}
                    <h3>Weekly Ride Performance</h3>
                    <ResponsiveContainer width="100%" height="90%">
                        <AreaChart data={chartData}>
                            <defs>
                                <linearGradient id="colorRides" x1="0" y1="0" x2="0" y2="1">
                                    <stop offset="5%" stopColor="var(--primary)" stopOpacity={0.3} />
                                    <stop offset="95%" stopColor="var(--primary)" stopOpacity={0} />
                                </linearGradient>
                            </defs>
                            <XAxis dataKey="name" stroke="var(--text-muted)" />
                            <YAxis stroke="var(--text-muted)" />
                            <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" />
                            <Tooltip
                                contentStyle={{ background: 'var(--bg-card)', border: '1px solid var(--border)', borderRadius: '8px' }}
                                itemStyle={{ color: 'var(--text-main)' }}
                            />
                            <Area type="monotone" dataKey="rides" stroke="var(--primary)" fillOpacity={1} fill="url(#colorRides)" />
                        </AreaChart>
                    </ResponsiveContainer>
                </div>

                <div className="stat-card" style={{ height: '400px', position: 'relative' }}>
                    {loading && <div style={{ position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.1)', display: 'flex', alignItems: 'center', justifyContent: 'center', borderRadius: '1rem', zIndex: 10 }}><LoadingSpinner /></div>}
                    <h3>Revenue Growth (Daily)</h3>
                    <ResponsiveContainer width="100%" height="90%">
                        <BarChart data={chartData}>
                            <XAxis dataKey="name" stroke="var(--text-muted)" />
                            <YAxis stroke="var(--text-muted)" />
                            <Tooltip
                                contentStyle={{ background: 'var(--bg-card)', border: '1px solid var(--border)', borderRadius: '8px' }}
                            />
                            <Bar dataKey="revenue" fill="var(--accent)" radius={[4, 4, 0, 0]} />
                        </BarChart>
                    </ResponsiveContainer>
                </div>
            </div>

            <div className="stat-card" style={{ marginBottom: '2rem' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '1.5rem' }}>
                    <h3>Recent Ride Activity</h3>
                    <button className="btn" style={{ fontSize: '0.8rem', color: 'var(--primary)', background: 'transparent' }}>View All Rides</button>
                </div>
                <div className="table-container" style={{ border: 'none' }}>
                    <table>
                        <thead>
                            <tr>
                                <th>Rider</th>
                                <th>Captain</th>
                                <th>Route</th>
                                <th>Fare</th>
                                <th>Status</th>
                                <th>Date</th>
                            </tr>
                        </thead>
                        <tbody>
                            {recentRides.length === 0 ? (
                                <tr>
                                    <td colSpan="6" style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-muted)' }}>No recent activity found</td>
                                </tr>
                            ) : (
                                recentRides.map((ride) => (
                                    <tr key={ride._id}>
                                        <td>
                                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                                                <div style={{ width: '24px', height: '24px', background: 'var(--primary)', borderRadius: '50%', fontSize: '10px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{ride.rider?.name?.charAt(0)}</div>
                                                {ride.rider?.name || 'Unknown'}
                                            </div>
                                        </td>
                                        <td>{ride.captain?.name || 'N/A'}</td>
                                        <td style={{ fontSize: '0.8rem', maxWidth: '200px', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                                            {ride.pickupLocation?.address || 'N/A'}
                                        </td>
                                        <td style={{ fontWeight: 'bold', color: 'var(--success)' }}>₹{ride.fare}</td>
                                        <td>
                                            <span className={`status-badge status-${ride.status === 'completed' ? 'active' : ride.status === 'cancelled' ? 'suspended' : 'pending'}`}>
                                                {ride.status?.toUpperCase()}
                                            </span>
                                        </td>
                                        <td style={{ color: 'var(--text-muted)', fontSize: '0.8rem' }}>
                                            {new Date(ride.createdAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                                        </td>
                                    </tr>
                                ))
                            )}
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    );
};

export default Dashboard;
