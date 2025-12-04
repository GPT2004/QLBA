import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import axios from 'axios';
import './Register.css';

const Register = () => {
  const [form, setForm] = useState({
    firstName: '',
    lastName: '',
    email: '',
    password: '',
    phone: '',
    address: '',
    dateOfBirth: '',
    gender: '',
    bloodType: ''
  });
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const navigate = useNavigate();

  const handleChange = (e) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSuccess('');
    try {
      const res = await axios.post('http://localhost:5000/api/auth/register', {
        ...form,
        role: 'patient'
      });
      setSuccess('Đăng ký thành công!');
      setTimeout(() => {
        navigate('/login');
      }, 1200);
      setForm({
        firstName: '',
        lastName: '',
        email: '',
        password: '',
        phone: '',
        address: '',
        dateOfBirth: '',
        gender: '',
        bloodType: ''
      });
    } catch (err) {
      const errorMessage = err.response?.data?.message || 'Đăng ký thất bại!';
      const errorCode = err.response?.data?.code;
      
      // Check for maintenance mode error
      if (errorCode === 'MAINTENANCE_MODE' || err.response?.status === 503) {
        setError('🔧 Server bảo trì - Vui lòng thử lại sau');
      } else {
        setError(errorMessage);
      }
    }
  };

  return (
    <div className="register-container">
      <div className="register-box">
        <h2>Đăng ký tài khoản bệnh nhân</h2>
        <form onSubmit={handleSubmit}>
          <div className="form-group">
            <input name="firstName" value={form.firstName} onChange={handleChange} placeholder="Họ" required />
            <input name="lastName" value={form.lastName} onChange={handleChange} placeholder="Tên" required />
          </div>
          <div className="form-group">
            <input name="email" value={form.email} onChange={handleChange} placeholder="Email" type="email" required />
          </div>
          <div className="form-group">
            <input name="password" value={form.password} onChange={handleChange} placeholder="Mật khẩu" type="password" required />
          </div>
          <div className="form-group">
            <input name="phone" value={form.phone} onChange={handleChange} placeholder="Số điện thoại" />
          </div>
          <div className="form-group">
            <input name="address" value={form.address} onChange={handleChange} placeholder="Địa chỉ" />
          </div>
          <div className="form-group">
            <input name="dateOfBirth" value={form.dateOfBirth} onChange={handleChange} placeholder="Ngày sinh" type="date" />
          </div>
          <div className="form-group">
            <select name="gender" value={form.gender} onChange={handleChange}>
              <option value="">Giới tính</option>
              <option value="male">Nam</option>
              <option value="female">Nữ</option>
              <option value="other">Khác</option>
            </select>
          </div>
          <div className="form-group">
            <input name="bloodType" value={form.bloodType} onChange={handleChange} placeholder="Nhóm máu" />
          </div>
          {error && <div className="error-message">{error}</div>}
          {success && <div className="success-message">{success}</div>}
          <button className="register-btn" type="submit">Đăng ký</button>
        </form>
      </div>
    </div>
  );
};

export default Register;
