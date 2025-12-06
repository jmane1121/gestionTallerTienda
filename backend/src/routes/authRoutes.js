const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const authMiddleware = require('../middleware/authMiddleware');

// Login
router.post('/login', authController.login);

// Verificar token
router.get('/verificar', authController.verificarToken);

// Cambiar contraseña (requiere autenticación)
router.post('/cambiar-password', 
    authMiddleware.verificarToken, 
    authController.cambiarPassword
);

module.exports = router;