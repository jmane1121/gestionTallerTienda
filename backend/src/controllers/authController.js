const jwt = require('jsonwebtoken');
const authModel = require('../models/authModel');

class AuthController {
    async login(req, res) {
        try {
            const { usuario, password } = req.body;

            // Validar datos
            if (!usuario || !password) {
                return res.status(400).json({
                    error: 'Usuario y contraseña son requeridos'
                });
            }

            // Buscar usuario
            const usuarios = await authModel.buscarUsuario(usuario);
            if (usuarios.length === 0) {
                return res.status(401).json({
                    error: 'Usuario o contraseña incorrectos'
                });
            }

            const usuarioData = usuarios[0];

            // Verificar contraseña
            const passwordValido = await authModel.verificarPassword(
                password, 
                usuarioData.contrasena_hash
            );

            if (!passwordValido) {
                return res.status(401).json({
                    error: 'Usuario o contraseña incorrectos'
                });
            }

            // Verificar que el empleado esté activo
            if (usuarioData.estado !== 'activo') {
                return res.status(403).json({
                    error: 'Usuario inactivo'
                });
            }

            // Crear token JWT
            const token = jwt.sign(
                {
                    id: usuarioData.id_empleado,
                    usuario: usuarioData.usuario_sistema,
                    nivel: usuarioData.nivel_acceso,
                    nombre: usuarioData.nombre
                },
                process.env.JWT_SECRET,
                { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
            );

            // Registrar acceso
            await authModel.registrarAcceso(usuarioData.id_empleado);

            res.json({
                mensaje: 'Login exitoso',
                token,
                usuario: {
                    id: usuarioData.id_empleado,
                    nombre: usuarioData.nombre,
                    apellidos: usuarioData.apellidos,
                    usuario: usuarioData.usuario_sistema,
                    nivel: usuarioData.nivel_acceso,
                    puesto: usuarioData.puesto
                }
            });

        } catch (error) {
            console.error('Error en login:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }

    async verificarToken(req, res) {
        try {
            const token = req.headers.authorization?.split(' ')[1];
            
            if (!token) {
                return res.status(401).json({
                    error: 'Token no proporcionado'
                });
            }

            const decoded = jwt.verify(token, process.env.JWT_SECRET);
            res.json({
                valido: true,
                usuario: decoded
            });

        } catch (error) {
            res.status(401).json({
                error: 'Token inválido o expirado'
            });
        }
    }

    async cambiarPassword(req, res) {
        try {
            const { id } = req.usuario; // Del middleware auth
            const { passwordActual, nuevaPassword } = req.body;

            // Validaciones
            if (!passwordActual || !nuevaPassword) {
                return res.status(400).json({
                    error: 'Ambas contraseñas son requeridas'
                });
            }

            if (nuevaPassword.length < 6) {
                return res.status(400).json({
                    error: 'La nueva contraseña debe tener al menos 6 caracteres'
                });
            }

            // Verificar contraseña actual
            const [usuario] = await authModel.buscarUsuario(req.usuario.usuario);
            if (!usuario) {
                return res.status(404).json({
                    error: 'Usuario no encontrado'
                });
            }

            const passwordValido = await authModel.verificarPassword(
                passwordActual, 
                usuario.contrasena_hash
            );

            if (!passwordValido) {
                return res.status(401).json({
                    error: 'Contraseña actual incorrecta'
                });
            }

            // Cambiar contraseña
            await authModel.cambiarPassword(id, nuevaPassword);

            res.json({
                mensaje: 'Contraseña cambiada exitosamente'
            });

        } catch (error) {
            console.error('Error al cambiar contraseña:', error);
            res.status(500).json({
                error: 'Error interno del servidor'
            });
        }
    }
}

module.exports = new AuthController();