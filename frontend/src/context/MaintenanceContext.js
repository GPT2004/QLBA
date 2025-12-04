import React, { createContext, useState, useEffect } from 'react';

export const MaintenanceContext = createContext();

export const MaintenanceProvider = ({ children }) => {
  const [isMaintenanceMode, setIsMaintenanceMode] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    checkMaintenanceMode();
    // Check every 10 seconds
    const interval = setInterval(checkMaintenanceMode, 10000);
    return () => clearInterval(interval);
  }, []);

  const checkMaintenanceMode = async () => {
    try {
      const response = await fetch('http://localhost:5000/api/auth/maintenance-status');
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

  return (
    <MaintenanceContext.Provider value={{ isMaintenanceMode, loading, checkMaintenanceMode }}>
      {children}
    </MaintenanceContext.Provider>
  );
};
