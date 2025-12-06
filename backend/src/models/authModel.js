const db = require('./conexion');
const bcrypt = require('bcryptjs');

class AuthModel{
    //buscar usuario por email  o usuario
    async buscarUsuario(usuario){
        const sql = `
            SELECT id_empleado, usuario_sistema, contrasena_hash, nivel_acceso, 
                   nombre, apellidos, puesto, estado
            FROM empleados 
            WHERE (usuario_sistema = ? OR email = ?) AND estado = 'activo'
        `;
        return await db.query(sql, [usuario, usuario]);
    }

    //verificar contraseña 
    async verificarPassword(password, hash){
        return await bcrypt.compare(password, hash);
    }

    //registrar nuevo acceso
    async registrarAcceso(idEmpleado){
         const sql = `
            UPDATE empleados 
            SET fecha_ultimo_acceso = NOW() 
            WHERE id_empleado = ?
        `;
        await db.execute(sql, [idEmpleado]);
    }

    async cambiarPassword(idEmpleado, nuevaPassword){
        const hashedPassword = await bcrypt.hash(nuevaPassword, 10);
        const sql = `
            UPDATE empleados 
            SET contrasena_hash = ?, fecha_actualizacion = NOW()
            WHERE id_empleado = ?
        `;
        return await db.execute(sql, [hashedPassword, idEmpleado]);
    }
}

module.exports = new AuthModel();