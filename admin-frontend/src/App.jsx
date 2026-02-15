import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import Sidebar from './components/Sidebar';
import Dashboard from './pages/Dashboard';
import Riders from './pages/Riders';
import Captains from './pages/Captains';
import Rides from './pages/Rides';
import Bookings from './pages/Bookings';

function App() {
  return (
    <Router>
      <div className="app-container">
        <Sidebar />
        <main className="main-content">
          <Routes>
            <Route path="/" element={<Dashboard />} />
            <Route path="/bookings" element={<Bookings />} />
            <Route path="/riders" element={<Riders />} />
            <Route path="/captains" element={<Captains />} />
            <Route path="/rides" element={<Rides />} />
            <Route path="/verification" element={<div className="animate-fade"><h1>Verification Center</h1><p>Coming soon...</p></div>} />
          </Routes>
        </main>
      </div>
    </Router>
  );
}

export default App;
