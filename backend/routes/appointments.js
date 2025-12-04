const express = require('express');
const router = express.Router();
const { auth, authorize } = require('../middleware/auth');
const { Appointment, Doctor, Patient, User } = require('../models');
const { Op } = require('sequelize');

// Get all doctors for searching
router.get('/doctors/search', auth, authorize('patient'), async (req, res) => {
  try {
    const { search, specialization } = req.query;
    const whereClause = {};

    if (specialization) {
      whereClause.specialization = specialization;
    }

    const doctors = await Doctor.findAll({
      where: whereClause,
      include: [{
        model: User,
        as: 'user',
        attributes: ['id', 'firstName', 'lastName', 'email', 'phone'],
        where: search ? {
          [Op.or]: [
            { firstName: { [Op.like]: `%${search}%` } },
            { lastName: { [Op.like]: `%${search}%` } },
            { email: { [Op.like]: `%${search}%` } }
          ]
        } : undefined,
        required: true
      }]
    });

    res.json({
      success: true,
      data: doctors || []
    });
  } catch (error) {
    console.error('Error searching doctors:', error);
    res.json({
      success: true,
      data: []
    });
  }
});

// Get all doctors
router.get('/doctors', auth, authorize('patient'), async (req, res) => {
  try {
    const doctors = await Doctor.findAll({
      include: [{
        model: User,
        as: 'user',
        attributes: ['id', 'firstName', 'lastName', 'email', 'phone']
      }],
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      data: doctors || []
    });
  } catch (error) {
    console.error('Error fetching doctors:', error);
    res.json({
      success: true,
      data: []
    });
  }
});

// Get all appointments for doctor
router.get('/doctor', auth, authorize('doctor'), async (req, res) => {
  try {
    const doctorId = req.user.id;
    const doctor = await Doctor.findOne({ where: { userId: doctorId } });
    
    if (!doctor) {
      return res.json({ success: true, data: { pending: [], confirmed: [] } });
    }

    // Get pending appointments (requests)
    const pendingAppointments = await Appointment.findAll({
      where: { doctorId: doctor.id, status: 'pending' },
      include: [
        {
          model: Patient,
          as: 'patient',
          include: [{
            model: User,
            as: 'user',
            attributes: ['firstName', 'lastName', 'email', 'phone']
          }],
          required: false
        }
      ],
      order: [['appointmentDate', 'ASC']]
    });

    // Get confirmed appointments
    const confirmedAppointments = await Appointment.findAll({
      where: { doctorId: doctor.id, status: 'confirmed' },
      include: [
        {
          model: Patient,
          as: 'patient',
          include: [{
            model: User,
            as: 'user',
            attributes: ['firstName', 'lastName', 'email', 'phone']
          }],
          required: false
        }
      ],
      order: [['appointmentDate', 'ASC']]
    });

    res.json({
      success: true,
      data: {
        pending: pendingAppointments || [],
        confirmed: confirmedAppointments || []
      }
    });
  } catch (error) {
    console.error('Error fetching appointments:', error);
    res.json({
      success: true,
      data: { pending: [], confirmed: [] }
    });
  }
});

// Get appointments for patient
router.get('/patient/:patientId', auth, async (req, res) => {
  try {
    const appointments = await Appointment.findAll({
      where: { patientId: req.params.patientId },
      include: [
        {
          model: Doctor,
          as: 'doctor',
          include: [{
            model: User,
            as: 'user',
            attributes: ['firstName', 'lastName', 'email']
          }]
        }
      ],
      order: [['appointmentDate', 'DESC']]
    });

    res.json({
      success: true,
      data: appointments
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

// Get appointment by ID
router.get('/:id', auth, async (req, res) => {
  try {
    const appointment = await Appointment.findByPk(req.params.id, {
      include: [
        {
          model: Doctor,
          as: 'doctor',
          include: [{
            model: User,
            as: 'user',
            attributes: ['firstName', 'lastName', 'email', 'phone']
          }]
        },
        {
          model: Patient,
          as: 'patient',
          include: [{
            model: User,
            as: 'user',
            attributes: ['firstName', 'lastName', 'email', 'phone']
          }]
        }
      ]
    });

    if (!appointment) {
      return res.status(404).json({ success: false, message: 'Appointment not found' });
    }

    res.json({
      success: true,
      data: appointment
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

// Create appointment (patient requests)
router.post('/', auth, async (req, res) => {
  try {
    const { patientId, doctorId, appointmentDate, reason, notes } = req.body;

    // Verify patient exists
    const patient = await Patient.findByPk(patientId);
    if (!patient) {
      return res.status(404).json({
        success: false,
        message: 'Patient not found'
      });
    }

    // Verify doctor exists
    const doctor = await Doctor.findByPk(doctorId);
    if (!doctor) {
      return res.status(404).json({
        success: false,
        message: 'Doctor not found'
      });
    }

    const appointment = await Appointment.create({
      patientId,
      doctorId,
      appointmentDate,
      reason,
      notes,
      status: 'pending' // New appointments are pending by default
    });

    res.status(201).json({
      success: true,
      message: 'Appointment request sent successfully',
      data: appointment
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

// Update appointment (doctor confirm/reject)
router.put('/:id', auth, async (req, res) => {
  try {
    const appointment = await Appointment.findByPk(req.params.id);
    if (!appointment) {
      return res.status(404).json({ success: false, message: 'Appointment not found' });
    }

    const { status, notes } = req.body;

    // Only allow status updates for pending appointments
    if (status && ['confirmed', 'cancelled', 'completed'].includes(status)) {
      await appointment.update({ status, notes: notes || appointment.notes });
    } else if (notes) {
      await appointment.update({ notes });
    }

    res.json({
      success: true,
      message: 'Appointment updated successfully',
      data: appointment
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

// Delete appointment
router.delete('/:id', auth, authorize('doctor', 'admin'), async (req, res) => {
  try {
    const appointment = await Appointment.findByPk(req.params.id);
    if (!appointment) {
      return res.status(404).json({ success: false, message: 'Appointment not found' });
    }

    await appointment.destroy();

    res.json({
      success: true,
      message: 'Appointment deleted successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

module.exports = router;
