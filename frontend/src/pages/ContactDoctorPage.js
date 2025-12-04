import React from 'react';
import Sidebar from '../components/Sidebar';
import Header from '../components/Header';
import ContactDoctor from '../components/ContactDoctor';
import '../styles/dashboard.css';

const ContactDoctorPage = () => {
  return (
    <div className="dashboard-container">
      <Sidebar />
      <div className="main-content">
        <Header />
        <div style={{ padding: '2rem', backgroundColor: 'var(--bg-primary)', color: 'var(--text-primary)', minHeight: 'calc(100vh - 80px)' }}>
          <ContactDoctor />
        </div>
      </div>
    </div>
  );
};

export default ContactDoctorPage;
