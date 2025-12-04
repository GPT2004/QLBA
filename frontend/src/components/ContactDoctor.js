import React, { useState, useContext, useEffect } from 'react';
import { AuthContext } from '../context/AuthContext';
import axios from 'axios';
import '../styles/contact-doctor.css';

const ContactDoctor = () => {
  const { user } = useContext(AuthContext);
  const [searchTerm, setSearchTerm] = useState('');
  const [allDoctors, setAllDoctors] = useState([]);
  const [filteredDoctors, setFilteredDoctors] = useState([]);
  const [selectedDoctor, setSelectedDoctor] = useState(null);
  const [loading, setLoading] = useState(true);
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState('');
  const [formData, setFormData] = useState({
    appointmentDate: '',
    reason: '',
    notes: ''
  });

  // Load all doctors on mount
  useEffect(() => {
    loadAllDoctors();
  }, []);

  // Filter doctors as search term changes
  useEffect(() => {
    filterDoctors(searchTerm);
  }, [searchTerm, allDoctors]);

  const loadAllDoctors = async () => {
    try {
      setLoading(true);
      const response = await axios.get('http://localhost:5000/api/appointments/doctors', {
        headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
      });

      if (response.data.success) {
        setAllDoctors(response.data.data || []);
        setFilteredDoctors(response.data.data || []);
      }
    } catch (err) {
      console.error('Error loading doctors:', err);
      setError('Lỗi khi tải danh sách bác sĩ');
    } finally {
      setLoading(false);
    }
  };

  const filterDoctors = (term) => {
    if (!term.trim()) {
      setFilteredDoctors(allDoctors);
      return;
    }

    const searchLower = term.toLowerCase();
    const filtered = allDoctors.filter(doctor => {
      const firstName = doctor.user?.firstName?.toLowerCase() || '';
      const lastName = doctor.user?.lastName?.toLowerCase() || '';
      const email = doctor.user?.email?.toLowerCase() || '';
      const specialization = doctor.specialization?.toLowerCase() || '';

      return (
        firstName.includes(searchLower) ||
        lastName.includes(searchLower) ||
        email.includes(searchLower) ||
        specialization.includes(searchLower)
      );
    });

    setFilteredDoctors(filtered);
  };

  const handleSelectDoctor = (doctor) => {
    setSelectedDoctor(doctor);
    setFormData({ appointmentDate: '', reason: '', notes: '' });
  };

  const handleFormChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');

    try {
      if (!formData.appointmentDate || !formData.reason) {
        setError('Vui lòng điền đủ thông tin');
        return;
      }

      // Get patient ID
      const patientRes = await axios.get('http://localhost:5000/api/patients/me', {
        headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
      });

      const patientId = patientRes.data.data.id;

      // Create appointment request
      const response = await axios.post('http://localhost:5000/api/appointments', {
        patientId,
        doctorId: selectedDoctor.id,
        appointmentDate: formData.appointmentDate,
        reason: formData.reason,
        notes: formData.notes
      }, {
        headers: { Authorization: `Bearer ${localStorage.getItem('token')}` }
      });

      if (response.data.success) {
        setSubmitted(true);
        setSelectedDoctor(null);
        setSearchTerm('');
        setFormData({ appointmentDate: '', reason: '', notes: '' });

        setTimeout(() => {
          setSubmitted(false);
        }, 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || 'Lỗi khi gửi yêu cầu');
    }
  };

  return (
    <div className="contact-doctor-container">
      <h2>📞 Liên hệ Bác sĩ</h2>

      {submitted && (
        <div className="success-message">
          ✅ Yêu cầu đặt lịch khám đã được gửi thành công! Bác sĩ sẽ xem xét và liên hệ lại với bạn.
        </div>
      )}

      {error && (
        <div className="error-message">
          ❌ {error}
        </div>
      )}

      {!selectedDoctor ? (
        <div className="search-section">
          <h3>Tìm kiếm bác sĩ</h3>
          <div className="search-box">
            <input
              type="text"
              placeholder="Nhập tên bác sĩ hoặc hoặc chuyên khoa..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="search-input"
            />
          </div>

          <div className="doctor-list">
            {filteredDoctors.length > 0 ? (
              filteredDoctors.map(doctor => (
                <div key={doctor.id} className="doctor-card">
                  <div className="doctor-info">
                    <h4>{doctor.user.firstName} {doctor.user.lastName}</h4>
                    <p className="specialization">🏥 {doctor.specialization}</p>
                    <p className="experience">👨‍⚕️ Kinh nghiệm: {doctor.yearsOfExperience} năm</p>
                    {doctor.bio && <p className="bio">{doctor.bio}</p>}
                    {doctor.user.phone && <p className="contact">📱 {doctor.user.phone}</p>}
                  </div>
                  <button
                    onClick={() => handleSelectDoctor(doctor)}
                    className="select-btn"
                  >
                    Đặt lịch khám
                  </button>
                </div>
              ))
            ) : allDoctors.length === 0 && loading ? (
              <div className="placeholder">
                ⏳ Đang tải danh sách bác sĩ...
              </div>
            ) : searchTerm && filteredDoctors.length === 0 ? (
              <div className="no-results">
                Không tìm thấy bác sĩ nào phù hợp với "{searchTerm}"
              </div>
            ) : (
              <div className="placeholder">
                Hãy tìm kiếm tên bác sĩ hoặc chuyên khoa để lọc danh sách
              </div>
            )}
          </div>
        </div>
      ) : (
        <div className="form-section">
          <div className="selected-doctor">
            <h3>Bác sĩ: {selectedDoctor.user.firstName} {selectedDoctor.user.lastName}</h3>
            <p className="specialization">🏥 {selectedDoctor.specialization}</p>
          </div>

          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label>Ngày khám mong muốn *</label>
              <input
                type="datetime-local"
                name="appointmentDate"
                value={formData.appointmentDate}
                onChange={handleFormChange}
                required
                min={new Date().toISOString().slice(0, 16)}
              />
            </div>

            <div className="form-group">
              <label>Lý do khám *</label>
              <textarea
                name="reason"
                value={formData.reason}
                onChange={handleFormChange}
                placeholder="Mô tả tình trạng sức khỏe của bạn"
                required
                rows="3"
              />
            </div>

            <div className="form-group">
              <label>Ghi chú thêm</label>
              <textarea
                name="notes"
                value={formData.notes}
                onChange={handleFormChange}
                placeholder="Thông tin bổ sung (tùy chọn)"
                rows="2"
              />
            </div>

            <div className="form-actions">
              <button
                type="submit"
                className="submit-btn"
              >
                ✉️ Gửi yêu cầu
              </button>
              <button
                type="button"
                className="cancel-btn"
                onClick={() => setSelectedDoctor(null)}
              >
                Quay lại
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};

export default ContactDoctor;
