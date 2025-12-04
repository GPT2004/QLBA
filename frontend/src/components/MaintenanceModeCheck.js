import React, { useEffect, useState, useContext } from 'react';
import { AuthContext } from '../context/AuthContext';

export const useMaintenanceMode = () => {
  const [isMaintenanceMode, setIsMaintenanceMode] = useState(false);
  const [loading, setLoading] = useState(true);
  const { user } = useContext(AuthContext);

  useEffect(() => {
    checkMaintenanceMode();
    // Check every 30 seconds
    const interval = setInterval(checkMaintenanceMode, 30000);
    return () => clearInterval(interval);
  }, []);

  const checkMaintenanceMode = async () => {
    try {
      const response = await fetch('http://localhost:5000/api/admin/settings', {
        headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` }
      });
      const data = await response.json();
      if (data.success && data.data) {
        setIsMaintenanceMode(data.data.maintenanceMode || false);
      }
    } catch (error) {
      console.error('Error checking maintenance mode:', error);
    } finally {
      setLoading(false);
    }
  };

  // Admin can always access
  if (user?.role === 'admin') {
    return { isMaintenanceMode: false, loading: false };
  }

  return { isMaintenanceMode, loading };
};

const MaintenanceModePage = () => (
  <div style={{
    display: 'flex',
    justifyContent: 'center',
    alignItems: 'center',
    minHeight: '100vh',
    backgroundColor: '#f5f5f5'
  }}>
    <div style={{
      textAlign: 'center',
      padding: '40px',
      backgroundColor: 'white',
      borderRadius: '8px',
      boxShadow: '0 2px 8px rgba(0,0,0,0.1)',
      maxWidth: '500px'
    }}>
      <h1 style={{ fontSize: '32px', marginBottom: '20px' }}>🔧 Hệ thống đang bảo trì</h1>
      <p style={{ fontSize: '18px', color: '#666', marginBottom: '10px' }}>
        Hệ thống đang được bảo trì và nâng cấp.
      </p>
      <p style={{ fontSize: '16px', color: '#999' }}>
        Vui lòng quay lại sau ít phút.
      </p>
    </div>
  </div>
);

export default MaintenanceModePage;
