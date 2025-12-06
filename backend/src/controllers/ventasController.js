const ventasModel = require('../models/ventasModel');

class VentasController {
    async obtenerVentas(req, res) {
        try {
            const filtros = {
                fechaInicio: req.query.fecha_inicio,
                fechaFin: req.query.fecha_fin,
                idEmpleado: req.query.id_empleado,
                estado: req.query.estado
            };

            const ventas = await ventasModel.obtenerVentas(filtros);
            res.json(ventas);

        } catch (error) {
            console.error('Error al obtener ventas:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }

    async obtenerVenta(req, res) {
        try {
            const { id } = req.params;
            const venta = await ventasModel.obtenerVentaPorId(id);
            
            if (venta.length === 0) {
                return res.status(404).json({
                    error: 'Venta no encontrada'
                });
            }

            const detalle = await ventasModel.obtenerDetalleVenta(id);
            
            res.json({
                venta: venta[0],
                detalle
            });

        } catch (error) {
            console.error('Error al obtener venta:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }

    async crearVenta(req, res) {
        try {
            const ventaData = req.body;

            // Validaciones básicas
            if (!ventaData.id_empleado || !ventaData.metodo_pago) {
                return res.status(400).json({
                    error: 'Datos incompletos'
                });
            }

            if (!ventaData.detalles || ventaData.detalles.length === 0) {
                return res.status(400).json({
                    error: 'La venta debe tener al menos un producto'
                });
            }

            const idVenta = await ventasModel.crearVenta(ventaData);
            
            res.status(201).json({
                mensaje: 'Venta creada exitosamente',
                id_venta: idVenta
            });

        } catch (error) {
            console.error('Error al crear venta:', error);
            
            if (error.code === 'ER_NO_REFERENCED_ROW_2') {
                return res.status(400).json({
                    error: 'Datos inválidos (cliente, empleado o producto no existe)'
                });
            }

            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }

    async anularVenta(req, res) {
        try {
            const { id } = req.params;
            const { motivo } = req.body;

            if (!motivo) {
                return res.status(400).json({
                    error: 'Motivo de anulación requerido'
                });
            }

            const resultado = await ventasModel.anularVenta(id, motivo);
            
            if (resultado.affectedRows === 0) {
                return res.status(404).json({
                    error: 'Venta no encontrada o ya anulada'
                });
            }

            res.json({
                mensaje: 'Venta anulada exitosamente'
            });

        } catch (error) {
            console.error('Error al anular venta:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }

    async obtenerEstadisticas(req, res) {
        try {
            const { fecha_inicio, fecha_fin } = req.query;
            
            if (!fecha_inicio || !fecha_fin) {
                return res.status(400).json({
                    error: 'Fecha inicio y fecha fin son requeridas'
                });
            }

            const estadisticas = await ventasModel.obtenerEstadisticas(
                fecha_inicio, 
                fecha_fin
            );
            
            res.json(estadisticas);

        } catch (error) {
            console.error('Error al obtener estadísticas:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }
}

module.exports = new VentasController();