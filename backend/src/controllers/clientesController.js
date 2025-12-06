const db = require("../models/conexion.js");

class ClientesController {
  //obtener todos los clientes
  async obtenerClientes(req, res) {
    try {
      const { busqueda, tipo, categoria, estado } = req.query;
      let sql = `
                SELECT * , 
                (SELECT COUNT(*) FROM ventas v WHERE v.id_cliente = c.id_cliente AND
                v.estado = 'completada') as total_compras,
                (SELECT SUM(total) FROM ventas v WHERE v.id_cliente = c.id_cliente AND
                v.estado = 'completada') as total_gastado
                FROM clientes c
                WHERE 1=1
            `;
      const params = [];
      if (busqueda) {
        sql += ` AND (c.nombre LIKE ? OR c.codigo_cliente LIKE ? OR c.email
                LIKE ? OR c.telefono LIKE ?)`;
        const likeBusqueda = `%${busqueda}%`;
        params.push(likeBusqueda, likeBusqueda, likeBusqueda, likeBusqueda);
      }
      if (tipo) {
        sql += ` AND c.tipo = ?`;
        params.push(tipo);
      }
      if (categoria) {
        sql += ` AND c.categoria = ?`;
        params.push(categoria);
      }
      if (estado) {
        sql += ` AND c.estado = ?`;
        params.push(estado);
      }
      sql += ` ORDER BY c.fecha_registro DESC`;

      const clientes = await db.query(sql, params);
      res.json(clientes);
    } catch (error) {
      console.error("Error al obtener clientes: ", error);
      res.status(500).json({ error: "Error interno del servidor" });
    }
  }

  //Obtener clientes por ID
  async obtenerClientePorId(req, res) {
    try {
      const { id } = req.params;

      const sql = `
                SELECT c.*,
                (SELECT COUNT(*) FROM ventas v WHERE v.id_cliente = c.id_cliente AND v.estado = 'completada') as total_compras,
                (SELECT SUM(total) FROM ventas v WHERE v.id_cliente = c.id_cliente AND v.estado = 'completada') as total_gastado,
                (SELECT MAX(fecha_venta) FROM ventas v WHERE v.id_cliente = c.id_cliente AND v.estado = 'completada') as ultima_compra
                FROM clientes c
                WHERE c.id_cliente = ?
            `;

      const clientes = await db.query(sql, [id]);
      if (clientes.length === 0) {
        return res.status(404).json({ error: "cliente no encontrado" });
      }

      //Obtener historial de compras
      const historialSql = `
                SELECT v.*, 
                CONCAT(e.nombre, ' ', e.apellidos) as vendedor
                FROM ventas v
                LEFT JOIN empleados e ON v.id_empleado = e.id_empleado
                WHERE v.id_cliente = ? AND v.estado = 'completada'
                ORDER BY v.fecha_venta DESC
                LIMIT 10
            `;

      const historial = await db.query(historialSql, [id]);

      res.json({
        cliente: clientes[0],
        historial,
      });
    } catch (error) {
      console.error("Error al obtener cliente:", error);
      res.status(500).json({ error: "Error interno del servidor" });
    }
  }
  catch(error) {}
}
