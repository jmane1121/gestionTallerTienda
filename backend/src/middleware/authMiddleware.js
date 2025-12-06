const jwt = require('jsonwebtoken');

const authMiddleware = {
    // Verificar token
    verificarToken: (req, res, next) => {
        try {
            const token = req.headers.authorization?.split(' ')[1];
            
            if (!token) {
                return res.status(401).json({
                    error: 'Acceso no autorizado. Token requerido.'
                });
            }

            const decoded = jwt.verify(token, process.env.JWT_SECRET);
            req.usuario = decoded;
            next();

        } catch (error) {
            return res.status(401).json({
                error: 'Token inválido o expirado'
            });
        }
    },

    // Verificar nivel de acceso
    verificarNivel: (...nivelesPermitidos) => {
        return (req, res, next) => {
            if (!req.usuario) {
                return res.status(401).json({
                    error: 'Usuario no autenticado'
                });
            }

            if (!nivelesPermitidos.includes(req.usuario.nivel)) {
                return res.status(403).json({
                    error: 'No tiene permisos para esta acción'
                });
            }

            next();
        };
    },

    // Verificar si es administrador
    esAdmin: (req, res, next) => {
        if (!req.usuario || req.usuario.nivel !== 'admin') {
            return res.status(403).json({
                error: 'Se requieren permisos de administrador'
            });
        }
        next();
    }
};

module.exports = authMiddleware;