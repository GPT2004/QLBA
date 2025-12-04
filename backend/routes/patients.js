const express = require('express');
const router = express.Router();
const { 
  getAllPatients, 
  getPatientById, 
  createPatient, 
  updatePatient 
} = require('../controllers/patientController');
const { auth, authorize } = require('../middleware/auth');
const { Patient, User } = require('../models');

// Get current patient info
router.get('/me', auth, async (req, res) => {
  try {
    const patient = await Patient.findOne({
      where: { userId: req.user.id },
      include: [{
        model: User,
        as: 'user',
        attributes: ['firstName', 'lastName', 'email', 'phone']
      }]
    });

    if (!patient) {
      return res.status(404).json({
        success: false,
        message: 'Patient not found'
      });
    }

    res.json({
      success: true,
      data: patient
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
});

router.get('/', auth, getAllPatients);
router.get('/:id', auth, getPatientById);
router.post('/', auth, authorize('doctor', 'admin'), createPatient);
router.put('/:id', auth, authorize('doctor', 'admin'), updatePatient);

module.exports = router;
