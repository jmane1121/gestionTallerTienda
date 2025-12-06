const express = require('express');
const router = express.Router();
const ventasController = require('../controllers/ventasController');
const authMiddleware = require('../middleware/authMiddleware');

// Aplicar autenticación a todas las rutas de ventas
router.use(authMiddleware.verificarToken);

// Obtener ventas
router.get('/', ventasController.obtenerVentas);

// Obtener venta específica
router.get('/:id', ventasController.obtenerVenta);

// Crear nueva venta
router.post('/', 
    authMiddleware.verificarNivel('admin', 'gerente', 'empleado'),
    ventasController.crearVenta
);

// Anular venta
router.put('/:id/anular',
    authMiddleware.verificarNivel('admin', 'gerente'),
    ventasController.anularVenta
);

// Estadísticas de ventas
router.get('/estadisticas/diarias', ventasController.obtenerEstadisticas);

module.exports = router;