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

const data = [
    { name: 'Mon', rides: 40, revenue: 2400 },
    { name: 'Tue', rides: 30, revenue: 1398 },
    { name: 'Wed', rides: 20, revenue: 9800 },
    { name: 'Thu', rides: 27, revenue: 3908 },
    { name: 'Fri', rides: 18, revenue: 4800 },
    { name: 'Sat', rides: 23, revenue: 3800 },
    { name: 'Sun', rides: 34, revenue: 4300 },
];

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
        revenue: 0
    });
    const [loading, setLoading] = useState(true);

    const fetchStats = async () => {
        setLoading(true);
        try {
            const [ridersRes, adminStatsRes] = await Promise.all([
                axios.get('http://localhost:5000/api/riders'),
                axios.get('http://localhost:5000/api/captains/admin/stats')
            ]);

            const { captains, stats: businessStats } = adminStatsRes.data;

            setStats({
                riders: ridersRes.data.length,
                captains: captains.active,
                pendingCaptains: captains.pending,
                rides: businessStats.totalPlatformTrips,
                revenue: businessStats.totalCompanyEarnings
            });
        } catch (err) {
            console.error('Error fetching dashboard stats:', err);
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchStats();
    }, []);

    return (
        <div className="animate-fade">
            <div className="header">
                <h1>Dashboard Overview</h1>
                <button
                    className="btn btn-primary"
                    onClick={fetchStats}
                    style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}
                >
                    <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
                    Refresh
                </button>
            </div>

            <div className="stats-grid">
                <StatCard title="Total Riders" value={stats.riders.toLocaleString()} icon={Users} trend={12} />
                <StatCard title="Active Captains" value={stats.captains.toLocaleString()} icon={Car} trend={5} />
                <StatCard title="Pending Approvals" value={stats.pendingCaptains || 0} icon={Users} trend={0} />
                <StatCard title="Platform Revenue" value={`₹${stats.revenue.toLocaleString()}`} icon={DollarSign} trend={8} />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1.5fr 1fr', gap: '1.5rem', marginBottom: '2rem' }}>
                <div className="stat-card" style={{ height: '400px' }}>
                    <h3>Weekly Ride Performance</h3>
                    <ResponsiveContainer width="100%" height="90%">
                        <AreaChart data={data}>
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

                <div className="stat-card" style={{ height: '400px' }}>
                    <h3>Revenue Growth</h3>
                    <ResponsiveContainer width="100%" height="90%">
                        <BarChart data={data}>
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
        </div>
    );
};

export default Dashboard;
