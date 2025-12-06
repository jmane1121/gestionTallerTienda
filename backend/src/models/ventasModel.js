const db = require('./conexion');

class VentasModel{
    //obtener todas las ventas
    async obtenerVentas(filtros = {}){
         let sql = `
            SELECT v.*, 
                   c.nombre as cliente_nombre,
                   CONCAT(e.nombre, ' ', e.apellidos) as vendedor_nombre
            FROM ventas v
            LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
            LEFT JOIN empleados e ON v.id_empleado = e.id_empleado
            WHERE 1=1
        `;
        const params = [];

        if(filtros.fechaInicio){
            sql += ' AND DATE(v.fecha_venta) >= ?';
            params.push(filtros.fechaInicio);
        }
        if(filtros.fechaFin){
            sql += ' AND DATE(v.fecha_venta) <= ?';
            params.push(filtros.fechaFin)
        }
        if(filtros.idEmpleado){
            sql += ' AND v.id_empleado = ?';
            params.push(filtros.idEmpleado);
        }
        if(filtros.estado){
            sql += ' AND v.estado = ?';
            params.push(filtros.estado);
        }

        sql+= ' ORDER BY v.fecha_venta DESC';

        return await db.query(sql, params);
    }

    // Obtener venta por ID
    async obtenerVentaPorId(idVenta) {
        const sql = `
            SELECT v.*, 
                   c.nombre as cliente_nombre,
                   c.email as cliente_email,
                   c.telefono as cliente_telefono,
                   CONCAT(e.nombre, ' ', e.apellidos) as vendedor_nombre
            FROM ventas v
            LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
            LEFT JOIN empleados e ON v.id_empleado = e.id_empleado
            WHERE v.id_venta = ?
        `;
        return await db.query(sql, [idVenta]);
    }

     // Obtener detalle de venta
    async obtenerDetalleVenta(idVenta) {
        const sql = `
            SELECT dv.*, 
                   p.codigo_producto,
                   p.nombre as producto_nombre,
                   p.precio_costo
            FROM detalle_venta dv
            JOIN productos p ON dv.id_producto = p.id_producto
            WHERE dv.id_venta = ?
        `;
        return await db.query(sql, [idVenta]);
    }


    // Crear nueva venta
    async crearVenta(ventaData) {
        const connection = await db.getConnection();
        
        try {
            await connection.beginTransaction();

            // Insertar venta principal
            const sqlVenta = `
                INSERT INTO ventas (
                    id_cliente, id_empleado, metodo_pago, 
                    subtotal, iva, total, pago_recibido, cambio
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            `;
            
            const [resultVenta] = await connection.execute(sqlVenta, [
                ventaData.id_cliente,
                ventaData.id_empleado,
                ventaData.metodo_pago,
                0, 0, 0, // Los triggers calcularán estos valores
                ventaData.pago_recibido,
                ventaData.cambio || 0
            ]);

            const idVenta = resultVenta.insertId;

            // Insertar detalles de venta
            for (const detalle of ventaData.detalles) {
                const sqlDetalle = `
                    INSERT INTO detalle_venta (
                        id_venta, id_producto, cantidad, 
                        precio_unitario, subtotal
                    ) VALUES (?, ?, ?, ?, ?)
                `;
                
                await connection.execute(sqlDetalle, [
                    idVenta,
                    detalle.id_producto,
                    detalle.cantidad,
                    detalle.precio_unitario,
                    detalle.cantidad * detalle.precio_unitario
                ]);
            }

            await connection.commit();
            return idVenta;

        } catch (error) {
            await connection.rollback();
            throw error;
        } finally {
            connection.release();
        }
    }


    // Anular venta
    async anularVenta(idVenta, motivo) {
        const sql = `
            UPDATE ventas 
            SET estado = 'cancelada', notas = CONCAT(COALESCE(notas, ''), ' | Anulada: ', ?)
            WHERE id_venta = ? AND estado = 'completada'
        `;
        return await db.execute(sql, [motivo, idVenta]);
    }

    // Obtener estadísticas de ventas
    async obtenerEstadisticas(fechaInicio, fechaFin) {
        const sql = `
            SELECT 
                DATE(fecha_venta) as fecha,
                COUNT(*) as total_ventas,
                SUM(total) as ingresos_totales,
                AVG(total) as promedio_venta,
                SUM(CASE WHEN metodo_pago = 'efectivo' THEN total ELSE 0 END) as efectivo,
                SUM(CASE WHEN metodo_pago = 'tarjeta' THEN total ELSE 0 END) as tarjeta,
                SUM(CASE WHEN metodo_pago = 'transferencia' THEN total ELSE 0 END) as transferencia
            FROM ventas
            WHERE estado = 'completada'
              AND DATE(fecha_venta) BETWEEN ? AND ?
            GROUP BY DATE(fecha_venta)
            ORDER BY fecha DESC
        `;
        return await db.query(sql, [fechaInicio, fechaFin]);
    }
}
module.exports = new VentasModel();
