require('dotenv').config();
const bcrypt = require('bcryptjs');
const db = require('../src/models/conexion.js');

async function crearUsuarioAdmin() {
    try {
        const password = 'admin123'; // Cambiar en producción
        const hashedPassword = await bcrypt.hash(password, 10);

        const sql = `
            INSERT INTO empleados (
                codigo_empleado, nombre, apellidos, dni, email,
                puesto, salario_base, estado, nivel_acceso,
                usuario_sistema, contrasena_hash, fecha_contratacion
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                contrasena_hash = VALUES(contrasena_hash),
                nivel_acceso = VALUES(nivel_acceso)
        `;

        await db.execute(sql, [
            'ADM-001',
            'Administrador',
            'Sistema',
            '00000000X',
            'admin@tienda.com',
            'gerente',
            5000.00,
            'activo',
            'admin',
            'admin',
            hashedPassword,
            new Date()
        ]);

        console.log('✅ Usuario administrador creado/actualizado');
        console.log('👤 Usuario: admin');
        console.log('🔑 Contraseña: admin123');
        console.log('⚠️  ¡Cambia esta contraseña inmediatamente!');

    } catch (error) {
        console.error('❌ Error al crear usuario admin:', error);
    }
}

crearUsuarioAdmin();