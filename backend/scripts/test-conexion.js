require('dotenv').config();
const db = require('../src/models/conexion.js');

async function testConexion() {
    try {
        console.log('🔌 Probando conexión a la base de datos...');
        
        const result = await db.query('SELECT 1 + 1 AS resultado');
        console.log('✅ Conexión exitosa:', result);
        
        // Probar algunas consultas
        const tablas = await db.query('SHOW TABLES');
        console.log('📊 Tablas encontradas:', tablas.length);
        
        await db.close();
        console.log('✅ Conexión cerrada correctamente');
        
    } catch (error) {
        console.error('❌ Error de conexión:', error.message);
    }
}

testConexion();