import React, { useContext } from 'react';
import { ThemeContext } from '../context/ThemeContext';
import '../styles/theme-toggle.css';

const ThemeToggle = () => {
  const { isDarkMode, toggleTheme } = useContext(ThemeContext);

  return (
    <button
      className="theme-toggle"
      onClick={toggleTheme}
      title={isDarkMode ? 'Chế độ sáng' : 'Chế độ tối'}
      aria-label="Toggle theme"
    >
      {isDarkMode ? (
        <span className="theme-icon">☀️</span>
      ) : (
        <span className="theme-icon">🌙</span>
      )}
    </button>
  );
};

export default ThemeToggle;
