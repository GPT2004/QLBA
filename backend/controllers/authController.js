// Đổi mật khẩu
exports.changePassword = async (req, res) => {
  try {
    const userId = req.user.id;
    const { oldPassword, newPassword } = req.body;

    if (!oldPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập đủ mật khẩu cũ và mới.'
      });
    }

    const user = await User.findByPk(userId);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy người dùng.'
      });
    }

    const isMatch = await user.comparePassword(oldPassword);
    if (!isMatch) {
      return res.status(400).json({
        success: false,
        message: 'Mật khẩu cũ không đúng.'
      });
    }

    user.password = newPassword;
    await user.save();

    await Activity.create({
      type: 'update',
      description: `User changed password: ${user.email}`,
      user: user.email,
      details: 'Password changed',
      ipAddress: getClientIp(req)
    });

    res.json({
      success: true,
      message: 'Đổi mật khẩu thành công.'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Public endpoint to check maintenance status
exports.checkMaintenanceStatus = async (req, res) => {
  try {
    const settings = await SystemSettings.findOne();
    const isMaintenanceMode = settings ? settings.maintenanceMode : false;
    
    res.json({
      success: true,
      data: {
        maintenanceMode: isMaintenanceMode
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};
const { User, Activity, Patient, SystemSettings } = require('../models');
const jwt = require('jsonwebtoken');

const getClientIp = (req) => {
  return req.headers['x-forwarded-for']?.split(',')[0] || req.socket.remoteAddress;
};

// Helper function to check maintenance mode
const checkMaintenanceMode = async (userRole) => {
  try {
    const settings = await SystemSettings.findOne();
    if (settings && settings.maintenanceMode === true) {
      // Allow admin only, block doctor and patient
      if (userRole !== 'admin') {
        return true; // Maintenance mode is active for this role
      }
    }
  } catch (error) {
    console.error('Error checking maintenance mode:', error);
  }
  return false;
};

exports.register = async (req, res) => {
  try {
    const { email, password, firstName, lastName, role, phone, address, dateOfBirth, gender, bloodType } = req.body;

    // Check if maintenance mode is active for doctor/patient registration
    const userRole = role || 'patient';
    const isMaintenanceActive = await checkMaintenanceMode(userRole);
    if (isMaintenanceActive) {
      return res.status(503).json({
        success: false,
        message: 'Server bảo trì',
        code: 'MAINTENANCE_MODE'
      });
    }

    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'Email already exists'
      });
    }

    const user = await User.create({
      email,
      password,
      firstName,
      lastName,
      phone: phone || null,
      address: address || null,
      role: role || 'patient'
    });

    // Nếu là bệnh nhân thì tạo bản ghi Patient
    let patient = null;
    if ((role || 'patient') === 'patient') {
      // Generate medical record number in format MRN-YYYY-###
      const year = new Date().getFullYear();
      const lastPatient = await Patient.findOne({
        attributes: ['medicalRecordNumber'],
        order: [['id', 'DESC']],
        limit: 1,
        raw: true
      });
      
      let nextNumber = 1;
      if (lastPatient && lastPatient.medicalRecordNumber) {
        const match = lastPatient.medicalRecordNumber.match(/MRN-\d+-(\d+)/);
        if (match) {
          nextNumber = parseInt(match[1]) + 1;
        }
      }
      
      const medicalRecordNumber = `MRN-${year}-${String(nextNumber).padStart(3, '0')}`;
      
      patient = await Patient.create({
        userId: user.id,
        medicalRecordNumber: medicalRecordNumber,
        dateOfBirth: dateOfBirth || null,
        gender: gender || null,
        bloodType: bloodType || null
      });
    }

    // Log activity
    await Activity.create({
      type: 'create',
      description: `New user registered: ${email}`,
      user: email,
      details: `Role: ${user.role}`,
      ipAddress: getClientIp(req)
    });

    res.status(201).json({
      success: true,
      message: 'User registered successfully',
      data: {
        id: user.id,
        email: user.email,
        firstName: user.firstName,
        lastName: user.lastName,
        phone: user.phone,
        address: user.address,
        role: user.role,
        patient: patient
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ where: { email } });
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }

    // Check if maintenance mode is active for doctor/patient
    const isMaintenanceActive = await checkMaintenanceMode(user.role);
    if (isMaintenanceActive) {
      return res.status(503).json({
        success: false,
        message: 'Server bảo trì',
        code: 'MAINTENANCE_MODE'
      });
    }

    const isPasswordValid = await user.comparePassword(password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRE }
    );

    // Log activity
    await Activity.create({
      type: 'login',
      description: `User logged in: ${email}`,
      user: email,
      details: `Role: ${user.role}`,
      ipAddress: getClientIp(req)
    });

    res.json({
      success: true,
      message: 'Login successful',
      data: {
        token,
        user: {
          id: user.id,
          email: user.email,
          firstName: user.firstName,
          lastName: user.lastName,
          role: user.role
        }
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

exports.getCurrentUser = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: { exclude: ['password'] }
    });

    res.json({
      success: true,
      data: user
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Cập nhật thông tin người dùng (profile) và thông tin bệnh nhân liên quan
exports.updateProfile = async (req, res) => {
  try {
    const userId = req.user.id;
    const { firstName, lastName, phone, address, dateOfBirth, gender, bloodType } = req.body;

    const user = await User.findByPk(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    // Update user fields
    await user.update({
      firstName: firstName !== undefined ? firstName : user.firstName,
      lastName: lastName !== undefined ? lastName : user.lastName,
      phone: phone !== undefined ? phone : user.phone,
      address: address !== undefined ? address : user.address
    });

    // Try to update patient record if exists
    const patient = await Patient.findOne({ where: { userId } });
    if (patient) {
      await patient.update({
        dateOfBirth: dateOfBirth !== undefined ? dateOfBirth : patient.dateOfBirth,
        gender: gender !== undefined ? gender : patient.gender,
        bloodType: bloodType !== undefined ? bloodType : patient.bloodType
      });
    }

    await Activity.create({
      type: 'update',
      description: `User updated profile: ${user.email}`,
      user: user.email,
      details: 'Profile updated',
      ipAddress: getClientIp(req)
    });

    // Return updated combined info
    const updatedPatient = patient ? await Patient.findOne({ where: { userId }, include: [{ model: User, as: 'user', attributes: { exclude: ['password'] } }] }) : null;

    res.json({ success: true, message: 'Profile updated', data: { user, patient: updatedPatient } });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
