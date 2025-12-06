CREATE DATABASE IF NOT EXISTS taller_tienda_ropa;
use taller_tienda_ropa;
CREATE TABLE empleados (
    id_empleado INT PRIMARY KEY AUTO_INCREMENT,
    codigo_empleado VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150),
    dni VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(150) UNIQUE,
    telefono VARCHAR(20),
    direccion TEXT,
    fecha_contratacion DATE NOT NULL,
    fecha_nacimiento DATE,
    puesto ENUM('vendedor', 'costurero', 'diseñador', 'sublimador', 'estampero', 'gerente', 'administrativo', 'almacenista') NOT NULL,
    salario_base DECIMAL(10,2) NOT NULL,
    id_taller INT NULL, -- Si es trabajador de taller
    estado ENUM('activo', 'inactivo', 'vacaciones', 'baja') DEFAULT 'activo',
    usuario_sistema VARCHAR(50) UNIQUE,
    contrasena_hash VARCHAR(255),
    nivel_acceso ENUM('admin', 'gerente', 'empleado', 'taller') DEFAULT 'empleado',
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE talleres (
    id_taller INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    tipo ENUM('confeccion', 'sublimacion', 'estampado') NOT NULL,
    ubicacion VARCHAR(200),
    encargado_id INT NULL,
    capacidad_diaria INT, -- Unidades que puede producir por día
    estado ENUM('activo', 'inactivo', 'mantenimiento') DEFAULT 'activo',
    descripcion TEXT,
    telefono VARCHAR(20),
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (encargado_id) REFERENCES empleados(id_empleado) ON DELETE SET NULL
);

CREATE TABLE productos (
    id_producto INT PRIMARY KEY AUTO_INCREMENT,
    codigo_producto VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    categoria ENUM('ropa', 'accesorio', 'material', 'insumo') NOT NULL,
    subcategoria VARCHAR(100), -- Ej: 'camiseta', 'hoodie', 'gorra', 'tinta', 'tela'
    marca VARCHAR(100),
    talla VARCHAR(10),
    color VARCHAR(50),
    precio_venta DECIMAL(10,2) NOT NULL,
    precio_costo DECIMAL(10,2) NOT NULL,
    iva DECIMAL(5,2) DEFAULT 16.00, -- Porcentaje de IVA
    requiere_produccion BOOLEAN DEFAULT FALSE, -- Si necesita pasar por algún taller
    tipo_produccion ENUM('ninguna', 'confeccion', 'sublimacion', 'estampado', 'mixto') DEFAULT 'ninguna',
    imagen_url VARCHAR(500),
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE stock (
    id_stock INT PRIMARY KEY AUTO_INCREMENT,
    id_producto INT NOT NULL,
    id_taller INT NULL, -- Si el stock está en un taller específico
    cantidad_disponible INT DEFAULT 0,
    cantidad_reservada INT DEFAULT 0, -- Para pedidos en proceso
    cantidad_minima INT DEFAULT 5, -- Punto de reorden
    ubicacion VARCHAR(100), -- 'almacen_principal', 'tienda', 'taller_confeccion', etc.
    lote VARCHAR(50),
    fecha_entrada DATE,
    fecha_vencimiento DATE, -- Para materiales e insumos
    notas TEXT,
    
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_taller) REFERENCES talleres(id_taller) ON DELETE SET NULL,
    
    INDEX idx_producto (id_producto),
    INDEX idx_taller (id_taller)
);

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    codigo_cliente VARCHAR(20) UNIQUE NOT NULL,
    tipo ENUM('persona', 'empresa') DEFAULT 'persona',
    nombre VARCHAR(200) NOT NULL,
    razon_social VARCHAR(200), -- Para empresas
    rfc VARCHAR(20),
    email VARCHAR(150) UNIQUE,
    telefono VARCHAR(20),
    direccion TEXT,
    ciudad VARCHAR(100),
    estado_cliente VARCHAR(50),
    codigo_postal VARCHAR(10),
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    categoria ENUM('normal', 'frecuente', 'mayorista', 'especial') DEFAULT 'normal',
    descuento_autorizado DECIMAL(5,2) DEFAULT 0.00,
    notas TEXT,
    estado ENUM('activo', 'inactivo') DEFAULT 'activo'
);

CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    codigo_pedido VARCHAR(30) UNIQUE NOT NULL,
    id_cliente INT,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega_estimada DATE,
    fecha_entrega_real DATE,
    prioridad ENUM('normal', 'urgente', 'express') DEFAULT 'normal',
    estado ENUM('pendiente', 'en_proceso', 'completado', 'cancelado') DEFAULT 'pendiente',
    tipo_pedido ENUM('venta_directa', 'produccion', 'personalizado') NOT NULL,
    total_productos DECIMAL(12,2) DEFAULT 0.00,
    total_servicios DECIMAL(12,2) DEFAULT 0.00,
    descuento DECIMAL(10,2) DEFAULT 0.00,
    iva DECIMAL(12,2) DEFAULT 0.00,
    total_general DECIMAL(12,2) DEFAULT 0.00,
    anticipo DECIMAL(12,2) DEFAULT 0.00,
    saldo_pendiente DECIMAL(12,2) DEFAULT 0.00,
    metodo_pago ENUM('efectivo', 'tarjeta', 'transferencia', 'mixto', 'credito') DEFAULT 'efectivo',
    id_empleado INT, -- Empleado que tomó el pedido
    notas TEXT,
    
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE SET NULL,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado) ON DELETE SET NULL,
    
    INDEX idx_cliente (id_cliente),
    INDEX idx_estado (estado),
    INDEX idx_fecha (fecha_pedido)
);

CREATE TABLE detalle_pedido (
    id_detalle INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    tipo_item ENUM('producto', 'servicio') DEFAULT 'producto',
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    descripcion_personalizada TEXT, -- Para pedidos personalizados
    id_taller_asignado INT, -- Taller asignado para la producción
    estado_produccion ENUM('pendiente', 'en_proceso', 'completado', 'cancelado') DEFAULT 'pendiente',
    notas TEXT,
    
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE RESTRICT,
    FOREIGN KEY (id_taller_asignado) REFERENCES talleres(id_taller) ON DELETE SET NULL,
    
    INDEX idx_pedido (id_pedido),
    INDEX idx_produccion (estado_produccion)
);

CREATE TABLE ventas (
    id_venta INT PRIMARY KEY AUTO_INCREMENT,
    codigo_venta VARCHAR(30) UNIQUE NOT NULL,
    id_cliente INT NULL, -- Puede ser venta anónima
    id_empleado INT NOT NULL, -- Vendedor
    fecha_venta DATETIME DEFAULT CURRENT_TIMESTAMP,
    tipo_venta ENUM('contado', 'credito') DEFAULT 'contado',
    subtotal DECIMAL(12,2) NOT NULL,
    descuento DECIMAL(10,2) DEFAULT 0.00,
    iva DECIMAL(12,2) NOT NULL,
    total DECIMAL(12,2) NOT NULL,
    pago_recibido DECIMAL(12,2) NOT NULL,
    cambio DECIMAL(12,2) DEFAULT 0.00,
    metodo_pago ENUM('efectivo', 'tarjeta_credito', 'tarjeta_debito', 'transferencia', 'mixto') NOT NULL,
    estado ENUM('completada', 'cancelada', 'devuelta') DEFAULT 'completada',
    notas TEXT,
    
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente) ON DELETE SET NULL,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado) ON DELETE RESTRICT,
    
    INDEX idx_fecha (fecha_venta),
    INDEX idx_empleado (id_empleado)
);

CREATE TABLE detalle_venta (
    id_detalle_venta INT PRIMARY KEY AUTO_INCREMENT,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    descuento_unitario DECIMAL(10,2) DEFAULT 0.00,
    subtotal DECIMAL(12,2) NOT NULL,
    
    FOREIGN KEY (id_venta) REFERENCES ventas(id_venta) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE RESTRICT,
    
    INDEX idx_venta (id_venta)
);

CREATE TABLE produccion (
    id_produccion INT PRIMARY KEY AUTO_INCREMENT,
    codigo_produccion VARCHAR(30) UNIQUE NOT NULL,
    id_pedido INT NULL,
    id_detalle_pedido INT NULL,
    id_taller INT NOT NULL,
    id_empleado INT NOT NULL, -- Empleado que realiza el trabajo
    fecha_inicio DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_fin_estimada DATETIME,
    fecha_fin_real DATETIME,
    cantidad INT NOT NULL,
    estado ENUM('pendiente', 'en_proceso', 'pausada', 'completada', 'cancelada', 'calidad') DEFAULT 'pendiente',
    tipo_trabajo ENUM('confeccion', 'sublimacion', 'estampado', 'reparacion', 'personalizado') NOT NULL,
    materiales_utilizados TEXT,
    costo_materiales DECIMAL(10,2) DEFAULT 0.00,
    horas_trabajo DECIMAL(5,2) DEFAULT 0.00,
    calidad ENUM('aprobado', 'rechazado', 'revision') DEFAULT 'revision',
    observaciones TEXT,
    
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE SET NULL,
    FOREIGN KEY (id_detalle_pedido) REFERENCES detalle_pedido(id_detalle) ON DELETE SET NULL,
    FOREIGN KEY (id_taller) REFERENCES talleres(id_taller) ON DELETE RESTRICT,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado) ON DELETE RESTRICT,
    
    INDEX idx_taller (id_taller),
    INDEX idx_estado (estado)
);

CREATE TABLE movimientos_stock (
    id_movimiento INT PRIMARY KEY AUTO_INCREMENT,
    id_producto INT NOT NULL,
    id_taller_origen INT NULL,
    id_taller_destino INT NULL,
    tipo_movimiento ENUM('entrada', 'salida', 'transferencia', 'ajuste', 'venta', 'produccion') NOT NULL,
    cantidad INT NOT NULL,
    cantidad_anterior INT NOT NULL,
    cantidad_nueva INT NOT NULL,
    id_referencia INT NULL, -- id_venta, id_pedido, id_produccion, etc.
    tipo_referencia ENUM('venta', 'pedido', 'produccion', 'compra', 'ajuste') NULL,
    id_empleado INT NOT NULL, -- Empleado que realiza el movimiento
    fecha_movimiento DATETIME DEFAULT CURRENT_TIMESTAMP,
    motivo TEXT,
    notas TEXT,
    
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_taller_origen) REFERENCES talleres(id_taller) ON DELETE SET NULL,
    FOREIGN KEY (id_taller_destino) REFERENCES talleres(id_taller) ON DELETE SET NULL,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado) ON DELETE RESTRICT,
    
    INDEX idx_producto (id_producto),
    INDEX idx_fecha (fecha_movimiento)
);

CREATE TABLE proveedores (
    id_proveedor INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    contacto VARCHAR(200),
    telefono VARCHAR(20),
    email VARCHAR(150),
    direccion TEXT,
    productos_suministrados TEXT,
    plazo_entrega VARCHAR(50),
    estado ENUM('activo', 'inactivo') DEFAULT 'activo',
    notas TEXT
);

CREATE TABLE compras (
    id_compra INT PRIMARY KEY AUTO_INCREMENT,
    id_proveedor INT NOT NULL,
    fecha_compra DATE NOT NULL,
    fecha_entrega_esperada DATE,
    total DECIMAL(12,2) NOT NULL,
    estado ENUM('pendiente', 'parcial', 'completada', 'cancelada') DEFAULT 'pendiente',
    id_empleado INT NOT NULL,
    notas TEXT,
    
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor) ON DELETE RESTRICT,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado) ON DELETE RESTRICT
);

-- scripts con datos
INSERT INTO talleres (nombre, tipo, ubicacion, capacidad_diaria) VALUES
('Taller Confección Principal', 'confeccion', 'Zona A', 50),
('Taller Sublimación', 'sublimacion', 'Zona B', 100),
('Taller Estampado', 'estampado', 'Zona C', 80);
INSERT INTO empleados (
    codigo_empleado, 
    nombre, 
    apellidos, 
    dni, 
    email, 
    puesto, 
    salario_base, 
    estado, 
    nivel_acceso,
    fecha_contratacion,
    usuario_sistema,
    contrasena_hash
) VALUES
('EMP-001', 'Admin', 'Sistema', '00000000A', 'admin@tienda.com', 'gerente', 3000.00, 'activo', 'admin', CURDATE(), 'admin', '$2b$10$TuHx7zE5QH7yQ6b5V8nYZuN9ZJkK1Y2W3X4Y5Z6A7B8C9D0E1F2G3H4'),
('EMP-002', 'Maria', 'Lopez', '11111111B', 'ventas@tienda.com', 'vendedor', 1500.00, 'activo', 'empleado', CURDATE(), 'maria.lopez', '$2b$10$TuHx7zE5QH7yQ6b5V8nYZuN9ZJkK1Y2W3X4Y5Z6A7B8C9D0E1F2G3H4');



-- Insertar clientes de prueba
INSERT INTO clientes (codigo_cliente, nombre, tipo, email, telefono, direccion, ciudad) VALUES
('CLI-001', 'Juan Pérez', 'persona', 'juan@email.com', '555-1234', 'Calle Principal 123', 'Ciudad de México'),
('CLI-002', 'María García', 'persona', 'maria@email.com', '555-5678', 'Avenida Central 456', 'Guadalajara'),
('CLI-003', 'Empresa Textil SA', 'empresa', 'ventas@empresatextil.com', '555-9012', 'Boulevard Industrial 789', 'Monterrey');
-- Ver clientes insertados
SELECT id_cliente, codigo_cliente, nombre FROM clientes;
-- Usa un ID de cliente que exista (probablemente 1, 2 o 3)
INSERT INTO ventas (id_cliente, id_empleado, subtotal, iva, total, pago_recibido, metodo_pago) 
VALUES (1, 1, 0, 0, 0, 100.00, 'efectivo');

-- 4. Insertar algunos productos
INSERT INTO productos (
    codigo_producto, 
    nombre, 
    categoria, 
    subcategoria, 
    precio_venta, 
    precio_costo,
    requiere_produccion
) VALUES
('PROD-001', 'Camiseta Básica Algodón', 'ropa', 'camiseta', 250.00, 100.00, TRUE),
('PROD-002', 'Hoodie con Capucha', 'ropa', 'hoodie', 450.00, 200.00, TRUE),
('PROD-003', 'Gorra Ajustable', 'accesorio', 'gorra', 180.00, 80.00, FALSE),
('PROD-004', 'Tinta para Sublimación', 'material', 'tinta', 120.00, 60.00, FALSE);

-- 5. Insertar stock inicial
INSERT INTO stock (id_producto, cantidad_disponible, cantidad_minima, ubicacion) VALUES
(1, 100, 20, 'almacen_principal'),
(2, 50, 10, 'almacen_principal'),
(3, 200, 30, 'tienda'),
(4, 50, 10, 'taller_sublimacion');


-- 6. Ahora sí, insertar una venta (debe funcionar)
INSERT INTO ventas (
    id_cliente, 
    id_empleado, 
    subtotal, 
    iva, 
    total, 
    pago_recibido, 
    metodo_pago,
    codigo_venta  -- El trigger generará automático si es NULL
) VALUES 
(1, 2, 0, 0, 0, 500.00, 'efectivo', NULL);  -- NULL para que el trigger genere código

-- 7. Verificar que la venta se insertó con código automático
SELECT * FROM ventas WHERE id_venta = 1;

-- 8. Insertar detalle de venta (activará el trigger de stock)
INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 2, 250.00, 500.00);

-- 9. Verificar que se actualizaron los totales y el stock
SELECT * FROM ventas WHERE id_venta = 1;
SELECT * FROM stock WHERE id_producto = 1;
-- ============================================
-- 1. TRIGGER PARA ACTUALIZAR STOCK AL VENDER
-- ============================================
DELIMITER $$

CREATE TRIGGER trg_after_insert_detalle_venta
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    -- Disminuir stock del producto
    UPDATE stock 
    SET cantidad_disponible = cantidad_disponible - NEW.cantidad
    WHERE id_producto = NEW.id_producto 
    AND ubicacion = 'tienda';
    
    -- Registrar movimiento de stock
    INSERT INTO movimientos_stock (
        id_producto,
        tipo_movimiento,
        cantidad,
        cantidad_anterior,
        cantidad_nueva,
        id_referencia,
        tipo_referencia,
        id_empleado,
        motivo
    )
    SELECT 
        NEW.id_producto,
        'venta',
        NEW.cantidad,
        s.cantidad_disponible + NEW.cantidad,
        s.cantidad_disponible,
        NEW.id_venta,
        'venta',
        v.id_empleado,
        CONCAT('Venta #', v.codigo_venta)
    FROM ventas v
    JOIN stock s ON s.id_producto = NEW.id_producto AND s.ubicacion = 'tienda'
    WHERE v.id_venta = NEW.id_venta;
END$$

-- ============================================
-- 2. TRIGGER PARA ACTUALIZAR STOCK EN PRODUCCIÓN
-- ============================================
CREATE TRIGGER trg_after_update_produccion
AFTER UPDATE ON produccion
FOR EACH ROW
BEGIN
    -- Cuando una producción se completa
    IF NEW.estado = 'completada' AND OLD.estado != 'completada' THEN
        -- Aumentar stock en el taller correspondiente
        UPDATE stock 
        SET cantidad_disponible = cantidad_disponible + NEW.cantidad
        WHERE id_producto = (
            SELECT id_producto FROM detalle_pedido 
            WHERE id_detalle = NEW.id_detalle_pedido
        )
        AND id_taller = NEW.id_taller;
        
        -- Registrar movimiento
        INSERT INTO movimientos_stock (
            id_producto,
            id_taller_destino,
            tipo_movimiento,
            cantidad,
            cantidad_anterior,
            cantidad_nueva,
            id_referencia,
            tipo_referencia,
            id_empleado,
            motivo
        )
        SELECT 
            dp.id_producto,
            NEW.id_taller,
            'produccion',
            NEW.cantidad,
            s.cantidad_disponible - NEW.cantidad,
            s.cantidad_disponible,
            NEW.id_produccion,
            'produccion',
            NEW.id_empleado,
            CONCAT('Producción completada #', NEW.codigo_produccion)
        FROM detalle_pedido dp
        LEFT JOIN stock s ON s.id_producto = dp.id_producto AND s.id_taller = NEW.id_taller
        WHERE dp.id_detalle = NEW.id_detalle_pedido;
    END IF;
END$$

-- ============================================
-- 3. TRIGGER PARA CALCULAR TOTAL DE VENTA
-- ============================================
CREATE TRIGGER trg_after_insert_detalle_venta_total
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_total_iva DECIMAL(12,2);
    DECLARE v_total_general DECIMAL(12,2);
    DECLARE v_descuento_venta DECIMAL(10,2);
    
    -- Calcular subtotal de la venta
    SELECT COALESCE(SUM(subtotal), 0) INTO v_subtotal
    FROM detalle_venta
    WHERE id_venta = NEW.id_venta;
    
    -- Obtener descuento de la venta
    SELECT COALESCE(descuento, 0) INTO v_descuento_venta
    FROM ventas
    WHERE id_venta = NEW.id_venta;
    
    -- Calcular IVA (16%)
    SET v_total_iva = (v_subtotal - v_descuento_venta) * 0.16;
    
    -- Calcular total general
    SET v_total_general = (v_subtotal - v_descuento_venta) + v_total_iva;
    
    -- Actualizar venta
    UPDATE ventas
    SET subtotal = v_subtotal,
        iva = v_total_iva,
        total = v_total_general
    WHERE id_venta = NEW.id_venta;
END$$

-- ============================================
-- 4. TRIGGER PARA ACTUALIZAR TOTAL DEL PEDIDO
-- ============================================
CREATE TRIGGER trg_after_insert_detalle_pedido
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
    DECLARE v_total_productos DECIMAL(12,2);
    DECLARE v_total_iva DECIMAL(12,2);
    DECLARE v_total_general DECIMAL(12,2);
    
    -- Calcular total de productos
    SELECT COALESCE(SUM(subtotal), 0) INTO v_total_productos
    FROM detalle_pedido
    WHERE id_pedido = NEW.id_pedido
    AND tipo_item = 'producto';
    
    -- Calcular IVA (16% sobre productos)
    SET v_total_iva = v_total_productos * 0.16;
    
    -- Calcular total general (productos + servicios + IVA - descuento)
    SELECT 
        v_total_productos + COALESCE(SUM(CASE WHEN tipo_item = 'servicio' THEN subtotal ELSE 0 END), 0)
    INTO v_total_general
    FROM detalle_pedido
    WHERE id_pedido = NEW.id_pedido;
    
    SET v_total_general = v_total_general + v_total_iva;
    
    -- Actualizar pedido
    UPDATE pedidos
    SET total_productos = v_total_productos,
        total_servicios = v_total_general - v_total_productos - v_total_iva,
        iva = v_total_iva,
        total_general = v_total_general,
        saldo_pendiente = v_total_general - COALESCE(anticipo, 0)
    WHERE id_pedido = NEW.id_pedido;
END$$

-- ============================================
-- 5. TRIGGER PARA VERIFICAR STOCK MÍNIMO
-- ============================================
CREATE TRIGGER trg_after_update_stock_minimo
AFTER UPDATE ON stock
FOR EACH ROW
BEGIN
    -- Si el stock disponible cae por debajo del mínimo
    IF NEW.cantidad_disponible <= NEW.cantidad_minima AND OLD.cantidad_disponible > NEW.cantidad_minima THEN
        -- Aquí podrías: enviar alerta, crear orden de compra, etc.
        -- Por ahora solo registramos en notas
        UPDATE stock 
        SET notas = CONCAT(
            COALESCE(notas, ''), 
            '\n[ALERTA] Stock bajo (', 
            NEW.cantidad_disponible, 
            ' unidades) - ', 
            NOW()
        )
        WHERE id_stock = NEW.id_stock;
    END IF;
END$$

-- ============================================
-- 6. TRIGGER PARA GENERAR CÓDIGOS AUTOMÁTICOS
-- ============================================
CREATE TRIGGER trg_before_insert_ventas_codigo
BEFORE INSERT ON ventas
FOR EACH ROW
BEGIN
    DECLARE next_num INT;
    DECLARE year_code VARCHAR(4);
    
    -- Si no tiene código asignado
    IF NEW.codigo_venta IS NULL THEN
        SET year_code = YEAR(CURDATE());
        
        -- Obtener siguiente número para este año
        SELECT COALESCE(MAX(CAST(SUBSTRING(codigo_venta, 9) AS UNSIGNED)), 0) + 1
        INTO next_num
        FROM ventas
        WHERE codigo_venta LIKE CONCAT('VENT-', year_code, '%');
        
        -- Generar código: VENT-YYYY-001
        SET NEW.codigo_venta = CONCAT('VENT-', year_code, '-', LPAD(next_num, 3, '0'));
    END IF;
END$$

-- ============================================
-- 7. TRIGGER PARA PEDIDOS (similar al de ventas)
-- ============================================
CREATE TRIGGER trg_before_insert_pedidos_codigo
BEFORE INSERT ON pedidos
FOR EACH ROW
BEGIN
    DECLARE next_num INT;
    DECLARE year_code VARCHAR(4);
    
    IF NEW.codigo_pedido IS NULL THEN
        SET year_code = YEAR(CURDATE());
        
        SELECT COALESCE(MAX(CAST(SUBSTRING(codigo_pedido, 9) AS UNSIGNED)), 0) + 1
        INTO next_num
        FROM pedidos
        WHERE codigo_pedido LIKE CONCAT('PED-', year_code, '%');
        
        SET NEW.codigo_pedido = CONCAT('PED-', year_code, '-', LPAD(next_num, 4, '0'));
    END IF;
END$$

-- ============================================
-- 8. TRIGGER PARA PRODUCCIÓN
-- ============================================
CREATE TRIGGER trg_before_insert_produccion_codigo
BEFORE INSERT ON produccion
FOR EACH ROW
BEGIN
    DECLARE next_num INT;
    DECLARE year_code VARCHAR(4);
    
    IF NEW.codigo_produccion IS NULL THEN
        SET year_code = YEAR(CURDATE());
        
        SELECT COALESCE(MAX(CAST(SUBSTRING(codigo_produccion, 11) AS UNSIGNED)), 0) + 1
        INTO next_num
        FROM produccion
        WHERE codigo_produccion LIKE CONCAT('PROD-', year_code, '%');
        
        SET NEW.codigo_produccion = CONCAT('PROD-', year_code, '-', LPAD(next_num, 4, '0'));
    END IF;
END$$

-- ============================================
-- 9. TRIGGER PARA BORRADO EN CASCADA LÓGICO
-- ============================================
CREATE TRIGGER trg_before_delete_clientes
BEFORE DELETE ON clientes
FOR EACH ROW
BEGIN
    -- En lugar de borrar, marcar como inactivo
    -- Esto previene pérdida de datos históricos
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No se permiten borrados físicos. Use UPDATE para cambiar estado a "inactivo".';
END$$

-- ============================================
-- 10. TRIGGER PARA AUDITORÍA EN EMPLEADOS
-- ============================================
CREATE TRIGGER trg_before_update_empleados
BEFORE UPDATE ON empleados
FOR EACH ROW
BEGIN
    -- Registrar quién modificó y cuándo
    SET NEW.fecha_actualizacion = NOW();
    
    -- Prevenir reducción de salario (ejemplo de regla de negocio)
    IF NEW.salario_base < OLD.salario_base THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se permite reducir el salario base.';
    END IF;
END$$

DELIMITER ;

-- ============================================
-- TRIGGER PARA ACTUALIZAR PRECIO DE VENTA AL COSTO
-- ============================================
DELIMITER $$

CREATE TRIGGER trg_before_insert_productos_precio
BEFORE INSERT ON productos
FOR EACH ROW
BEGIN
    -- Asegurar que precio_venta sea al menos 30% mayor que precio_costo
    IF NEW.precio_venta < (NEW.precio_costo * 1.3) THEN
        SET NEW.precio_venta = NEW.precio_costo * 1.3;
    END IF;
END$$

-- ============================================
-- TRIGGER PARA ACTUALIZAR ESTADO DE PEDIDO
-- ============================================
CREATE TRIGGER trg_after_update_detalle_pedido_estado
AFTER UPDATE ON detalle_pedido
FOR EACH ROW
BEGIN
    DECLARE total_items INT;
    DECLARE items_completados INT;
    
    -- Si cambia el estado de producción
    IF NEW.estado_produccion != OLD.estado_produccion THEN
        -- Contar items del pedido
        SELECT COUNT(*) INTO total_items
        FROM detalle_pedido
        WHERE id_pedido = NEW.id_pedido;
        
        -- Contar items completados
        SELECT COUNT(*) INTO items_completados
        FROM detalle_pedido
        WHERE id_pedido = NEW.id_pedido
        AND estado_produccion = 'completado';
        
        -- Si todos los items están completados
        IF items_completados = total_items AND total_items > 0 THEN
            UPDATE pedidos
            SET estado = 'completado'
            WHERE id_pedido = NEW.id_pedido;
        -- Si al menos uno está en proceso
        ELSEIF NEW.estado_produccion = 'en_proceso' THEN
            UPDATE pedidos
            SET estado = 'en_proceso'
            WHERE id_pedido = NEW.id_pedido AND estado != 'completado';
        END IF;
    END IF;
END$$

DELIMITER ;

-- Ver todos los triggers creados
SHOW TRIGGERS FROM taller_tienda_ropa;

-- Ver definición de un trigger específico
SHOW CREATE TRIGGER trg_after_insert_detalle_venta;



-- Eliminar un trigger si es necesario
-- DROP TRIGGER IF EXISTS trg_after_insert_detalle_venta;



-- Insertar datos de prueba para verificar triggers
INSERT INTO ventas (id_cliente, id_empleado, subtotal, iva, total, pago_recibido, metodo_pago) 
VALUES (1, 1, 0, 0, 0, 100.00, 'efectivo');

-- Verificar que se generó código automático
SELECT codigo_venta FROM ventas WHERE id_venta = 1;
-- Debería mostrar algo como: VENT-2024-001




-- -------------------------------------------------------------
-- Verificar todas las ventas existentes
SELECT * FROM ventas;

-- Verificar todos los productos existentes  
SELECT id_producto, codigo_producto, nombre FROM productos;

-- Verificar empleados
SELECT id_empleado, codigo_empleado, nombre FROM empleados;

-- Verificar clientes
SELECT id_cliente, codigo_cliente, nombre FROM clientes;

-- ============================================
-- SCRIPT COMPLETO Y CORREGIDO
-- ============================================

USE taller_tienda_ropa;

-- 1. LIMPIAR DATOS EXISTENTES (OPCIONAL - SOLO PARA PRUEBAS)
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE detalle_venta;
TRUNCATE TABLE ventas;
TRUNCATE TABLE stock;
TRUNCATE TABLE productos;
TRUNCATE TABLE clientes;
TRUNCATE TABLE empleados;
TRUNCATE TABLE talleres;

SET FOREIGN_KEY_CHECKS = 1;

-- 2. INSERTAR TALLERES
INSERT INTO talleres (nombre, tipo, ubicacion, capacidad_diaria) VALUES
('Taller Confección', 'confeccion', 'Área A', 50),
('Taller Sublimación', 'sublimacion', 'Área B', 100),
('Taller Estampado', 'estampado', 'Área C', 80);

-- 3. INSERTAR EMPLEADOS (con fechas explícitas)
INSERT INTO empleados (
    codigo_empleado, 
    nombre, 
    apellidos, 
    dni, 
    email, 
    puesto, 
    salario_base, 
    estado, 
    nivel_acceso,
    fecha_contratacion,
    usuario_sistema
) VALUES
('EMP-001', 'Admin', 'Sistema', '00000000A', 'admin@tienda.com', 'gerente', 3000.00, 'activo', 'admin', '2024-01-01', 'admin'),
('EMP-002', 'María', 'López Vázquez', '11111111B', 'maria@tienda.com', 'vendedor', 1500.00, 'activo', 'empleado', '2024-01-15', 'maria.lopez');

-- 4. INSERTAR CLIENTES
INSERT INTO clientes (codigo_cliente, nombre, tipo, email, telefono, direccion) VALUES
('CLI-001', 'Juan Pérez García', 'persona', 'juan@email.com', '555-1234', 'Calle Principal 123'),
('CLI-002', 'Empresa Moda SA', 'empresa', 'ventas@empresamoda.com', '555-5678', 'Av. Industrial 456');

-- 5. INSERTAR PRODUCTOS
INSERT INTO productos (
    codigo_producto, 
    nombre, 
    categoria, 
    subcategoria, 
    precio_venta, 
    precio_costo,
    iva,
    requiere_produccion
) VALUES
('PROD-001', 'Camiseta de Algodón', 'ropa', 'camiseta', 250.00, 100.00, 16.00, TRUE),
('PROD-002', 'Gorra Trucker', 'accesorio', 'gorra', 180.00, 80.00, 16.00, FALSE),
('PROD-003', 'Hoodie con Capucha', 'ropa', 'hoodie', 450.00, 200.00, 16.00, TRUE);

-- 6. INSERTAR STOCK
INSERT INTO stock (id_producto, cantidad_disponible, cantidad_minima, ubicacion) VALUES
(1, 100, 20, 'tienda'),
(2, 50, 10, 'tienda'),
(3, 30, 5, 'almacen');

-- 7. INSERTAR VENTA (DEJA QUE EL TRIGGER GENERE EL CÓDIGO)
INSERT INTO ventas (
    id_cliente, 
    id_empleado, 
    subtotal, 
    iva, 
    total, 
    pago_recibido, 
    metodo_pago,
    codigo_venta  -- Poner NULL para que el trigger funcione
) VALUES 
(1, 2, 0, 0, 0, 600.00, 'efectivo', NULL);

-- 8. VERIFICAR LA VENTA INSERTADA
SELECT id_venta, codigo_venta, total FROM ventas;

-- 9. INSERTAR DETALLE DE VENTA (usar el id_venta correcto)
-- El id_venta debería ser 1 si es la primera inserción
INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario, descuento_unitario, subtotal) VALUES
(1, 1, 1, 250.00, 0, 250.00),
(1, 2, 2, 180.00, 0, 360.00);

-- 10. VERIFICAR QUE LOS TRIGGERS FUNCIONARON
SELECT * FROM ventas WHERE id_venta = 1;  -- Debería tener totales calculados
SELECT * FROM stock WHERE id_producto IN (1, 2);  -- Stock debería disminuir
SELECT * FROM movimientos_stock;  -- Debería haber registros

show tables;
SELECT * FROM VENTAS;
SELECT * FROM PRODUCTOS;
SELECT * FROM EMPLEADOS;



-- ============================================
-- 1. VISTA: DASHBOARD DE VENTAS DIARIAS
-- ============================================
CREATE OR REPLACE VIEW vw_dashboard_ventas AS
SELECT 
    DATE(v.fecha_venta) AS fecha,
    COUNT(DISTINCT v.id_venta) AS total_ventas,
    COUNT(dv.id_detalle_venta) AS total_items_vendidos,
    SUM(v.total) AS ingresos_totales,
    AVG(v.total) AS promedio_venta,
    SUM(v.pago_recibido - v.total) AS cambio_total,
    GROUP_CONCAT(DISTINCT v.metodo_pago) AS metodos_pago_utilizados
FROM ventas v
LEFT JOIN detalle_venta dv ON v.id_venta = dv.id_venta
WHERE v.estado = 'completada'
GROUP BY DATE(v.fecha_venta)
ORDER BY fecha DESC;

-- ============================================
-- 2. VISTA: ESTADO DE PRODUCCIÓN POR TALLER
-- ============================================
CREATE OR REPLACE VIEW vw_produccion_talleres AS
SELECT 
    t.nombre AS taller,
    t.tipo,
    COUNT(p.id_produccion) AS total_trabajos,
    SUM(CASE WHEN p.estado = 'pendiente' THEN 1 ELSE 0 END) AS pendientes,
    SUM(CASE WHEN p.estado = 'en_proceso' THEN 1 ELSE 0 END) AS en_proceso,
    SUM(CASE WHEN p.estado = 'completada' THEN 1 ELSE 0 END) AS completados,
    SUM(p.cantidad) AS unidades_totales,
    AVG(TIMESTAMPDIFF(HOUR, p.fecha_inicio, p.fecha_fin_real)) AS horas_promedio,
    MAX(p.fecha_fin_estimada) AS proxima_entrega
FROM produccion p
JOIN talleres t ON p.id_taller = t.id_taller
GROUP BY t.id_taller, t.nombre, t.tipo
ORDER BY t.tipo;

-- ============================================
-- 3. VISTA: REPORTE DE INVENTARIO (STOCK BAJO)
-- ============================================
CREATE OR REPLACE VIEW vw_inventario_alerta AS
SELECT 
    p.codigo_producto,
    p.nombre AS producto,
    p.categoria,
    p.subcategoria,
    s.cantidad_disponible,
    s.cantidad_minima,
    s.cantidad_reservada,
    (s.cantidad_disponible - s.cantidad_reservada) AS disponible_real,
    s.ubicacion,
    t.nombre AS taller,
    CASE 
        WHEN s.cantidad_disponible <= s.cantidad_minima THEN 'CRÍTICO'
        WHEN s.cantidad_disponible <= (s.cantidad_minima * 2) THEN 'BAJO'
        ELSE 'NORMAL'
    END AS nivel_stock,
    DATEDIFF(s.fecha_vencimiento, CURDATE()) AS dias_para_vencer
FROM stock s
JOIN productos p ON s.id_producto = p.id_producto
LEFT JOIN talleres t ON s.id_taller = t.id_taller
WHERE s.cantidad_disponible <= (s.cantidad_minima * 2) 
   OR (s.fecha_vencimiento IS NOT NULL AND DATEDIFF(s.fecha_vencimiento, CURDATE()) <= 30)
ORDER BY nivel_stock, s.cantidad_disponible ASC;

-- ============================================
-- 4. VISTA: ANÁLISIS DE CLIENTES
-- ============================================
CREATE OR REPLACE VIEW vw_analisis_clientes AS
SELECT 
    c.id_cliente,
    c.codigo_cliente,
    c.nombre,
    c.tipo,
    c.categoria,
    COUNT(DISTINCT v.id_venta) AS total_compras,
    COUNT(DISTINCT pe.id_pedido) AS total_pedidos,
    COALESCE(SUM(v.total), 0) AS total_gastado,
    COALESCE(AVG(v.total), 0) AS promedio_compra,
    MAX(v.fecha_venta) AS ultima_compra,
    DATEDIFF(CURDATE(), MAX(v.fecha_venta)) AS dias_desde_ultima_compra,
    c.fecha_registro,
    CASE 
        WHEN COUNT(DISTINCT v.id_venta) >= 10 THEN 'VIP'
        WHEN COUNT(DISTINCT v.id_venta) >= 5 THEN 'FRECUENTE'
        WHEN COUNT(DISTINCT v.id_venta) >= 1 THEN 'OCASIONAL'
        ELSE 'NUEVO'
    END AS segmento
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente AND v.estado = 'completada'
LEFT JOIN pedidos pe ON c.id_cliente = pe.id_cliente
GROUP BY c.id_cliente, c.codigo_cliente, c.nombre, c.tipo, c.categoria, c.fecha_registro
ORDER BY total_gastado DESC;

-- ============================================
-- 5. VISTA: VENTAS POR EMPLEADO/VENDEDOR
-- ============================================
CREATE OR REPLACE VIEW vw_ventas_por_empleado AS
SELECT 
    e.id_empleado,
    e.codigo_empleado,
    CONCAT(e.nombre, ' ', e.apellidos) AS empleado,
    e.puesto,
    COUNT(v.id_venta) AS total_ventas,
    COALESCE(SUM(v.total), 0) AS total_vendido,
    COALESCE(AVG(v.total), 0) AS promedio_venta,
    MIN(v.fecha_venta) AS primera_venta,
    MAX(v.fecha_venta) AS ultima_venta,
    COALESCE(SUM(v.pago_recibido - v.total), 0) AS total_cambio,
    GROUP_CONCAT(DISTINCT v.metodo_pago) AS metodos_utilizados
FROM empleados e
LEFT JOIN ventas v ON e.id_empleado = v.id_empleado 
    AND v.estado = 'completada'
    AND v.fecha_venta >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
WHERE e.puesto IN ('vendedor', 'gerente')
GROUP BY e.id_empleado, e.codigo_empleado, e.nombre, e.apellidos, e.puesto
ORDER BY total_vendido DESC;

-- ============================================
-- 6. VISTA: PEDIDOS PENDIENTES Y ESTADO
-- ============================================
CREATE OR REPLACE VIEW vw_pedidos_pendientes AS
SELECT 
    p.codigo_pedido,
    c.nombre AS cliente,
    p.fecha_pedido,
    p.fecha_entrega_estimada,
    p.estado AS estado_pedido,
    p.tipo_pedido,
    p.total_general,
    p.anticipo,
    p.saldo_pendiente,
    COUNT(dp.id_detalle) AS total_items,
    SUM(CASE WHEN dp.estado_produccion = 'pendiente' THEN 1 ELSE 0 END) AS items_pendientes,
    SUM(CASE WHEN dp.estado_produccion = 'en_proceso' THEN 1 ELSE 0 END) AS items_en_proceso,
    SUM(CASE WHEN dp.estado_produccion = 'completado' THEN 1 ELSE 0 END) AS items_completados,
    GROUP_CONCAT(DISTINCT t.nombre SEPARATOR ', ') AS talleres_involucrados
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
LEFT JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
LEFT JOIN talleres t ON dp.id_taller_asignado = t.id_taller
WHERE p.estado IN ('pendiente', 'en_proceso')
GROUP BY p.id_pedido, p.codigo_pedido, c.nombre, p.fecha_pedido, 
         p.fecha_entrega_estimada, p.estado, p.tipo_pedido,
         p.total_general, p.anticipo, p.saldo_pendiente
ORDER BY p.fecha_entrega_estimada ASC;

-- ============================================
-- 7. VISTA: PRODUCTOS MÁS VENDIDOS
-- ============================================
CREATE OR REPLACE VIEW vw_productos_mas_vendidos AS
SELECT 
    p.id_producto,
    p.codigo_producto,
    p.nombre AS producto,
    p.categoria,
    p.subcategoria,
    p.precio_venta,
    SUM(dv.cantidad) AS total_vendido,
    COUNT(DISTINCT dv.id_venta) AS veces_vendido,
    SUM(dv.subtotal) AS ingresos_generados,
    s.cantidad_disponible AS stock_actual,
    ROUND((SUM(dv.cantidad) / NULLIF(s.cantidad_disponible + SUM(dv.cantidad), 0)) * 100, 2) AS porcentaje_rotacion
FROM productos p
JOIN detalle_venta dv ON p.id_producto = dv.id_producto
JOIN stock s ON p.id_producto = s.id_producto AND s.ubicacion = 'tienda'
GROUP BY p.id_producto, p.codigo_producto, p.nombre, p.categoria, 
         p.subcategoria, p.precio_venta, s.cantidad_disponible
ORDER BY total_vendido DESC, ingresos_generados DESC;


-- ============================================
-- 8. VISTA: EFICIENCIA DE TALLERES
-- ============================================
CREATE OR REPLACE VIEW vw_eficiencia_talleres AS
SELECT 
    t.nombre AS taller,
    t.tipo,
    COUNT(pr.id_produccion) AS trabajos_completados,
    SUM(pr.cantidad) AS unidades_producidas,
    AVG(TIMESTAMPDIFF(HOUR, pr.fecha_inicio, pr.fecha_fin_real)) AS horas_promedio,
    SUM(pr.horas_trabajo) AS horas_totales,
    ROUND(SUM(pr.cantidad) / NULLIF(SUM(pr.horas_trabajo), 0), 2) AS unidades_por_hora,
    SUM(CASE WHEN pr.calidad = 'aprobado' THEN 1 ELSE 0 END) AS aprobados,
    SUM(CASE WHEN pr.calidad = 'rechazado' THEN 1 ELSE 0 END) AS rechazados,
    ROUND((SUM(CASE WHEN pr.calidad = 'aprobado' THEN 1 ELSE 0 END) / 
           NULLIF(COUNT(pr.id_produccion), 0)) * 100, 2) AS tasa_aprobacion
FROM talleres t
LEFT JOIN produccion pr ON t.id_taller = pr.id_taller 
    AND pr.estado = 'completada'
    AND pr.fecha_inicio >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY t.id_taller, t.nombre, t.tipo
ORDER BY unidades_por_hora DESC;

-- ============================================
-- 9. VISTA: RESUMEN FINANCIERO MENSUAL
-- ============================================
CREATE OR REPLACE VIEW vw_resumen_financiero_mensual AS
SELECT 
    DATE_FORMAT(v.fecha_venta, '%Y-%m') AS mes,
    COUNT(v.id_venta) AS total_ventas,
    SUM(v.subtotal) AS subtotal_ventas,
    SUM(v.iva) AS iva_recaudado,
    SUM(v.total) AS ingresos_totales,
    SUM(p.total_productos) AS costo_productos_vendidos,
    (SUM(v.total) - SUM(p.total_productos)) AS margen_bruto,
    ROUND(((SUM(v.total) - SUM(p.total_productos)) / NULLIF(SUM(v.total), 0)) * 100, 2) AS porcentaje_margen,
    SUM(v.descuento) AS descuentos_otorgados
FROM ventas v
LEFT JOIN (
    SELECT 
        dv.id_venta,
        SUM(dp.precio_costo * dv.cantidad) AS total_productos
    FROM detalle_venta dv
    JOIN productos dp ON dv.id_producto = dp.id_producto
    GROUP BY dv.id_venta
) p ON v.id_venta = p.id_venta
WHERE v.estado = 'completada'
GROUP BY DATE_FORMAT(v.fecha_venta, '%Y-%m')
ORDER BY mes DESC;

-- ============================================
-- 10. VISTA: MOVIMIENTOS DE STOCK RECIENTES
-- ============================================
CREATE OR REPLACE VIEW vw_movimientos_stock_recientes AS
SELECT 
    ms.fecha_movimiento,
    p.codigo_producto,
    p.nombre AS producto,
    ms.tipo_movimiento,
    ms.cantidad,
    ms.cantidad_anterior,
    ms.cantidad_nueva,
    e.nombre AS empleado,
    ms.motivo,
    ms.notas,
    CASE 
        WHEN ms.tipo_referencia = 'venta' THEN CONCAT('Venta #', ms.id_referencia)
        WHEN ms.tipo_referencia = 'pedido' THEN CONCAT('Pedido #', ms.id_referencia)
        WHEN ms.tipo_referencia = 'produccion' THEN CONCAT('Producción #', ms.id_referencia)
        ELSE ms.tipo_referencia
    END AS referencia
FROM movimientos_stock ms
JOIN productos p ON ms.id_producto = p.id_producto
JOIN empleados e ON ms.id_empleado = e.id_empleado
WHERE ms.fecha_movimiento >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
ORDER BY ms.fecha_movimiento DESC;


-- STORE PROCEDURES
-- ============================================
-- 1. SP: CREAR VENTA COMPLETA
-- ============================================
DELIMITER $$

CREATE PROCEDURE sp_crear_venta_completa(
    IN p_id_cliente INT,
    IN p_id_empleado INT,
    IN p_metodo_pago VARCHAR(50),
    IN p_detalles JSON,
    OUT p_id_venta INT,
    OUT p_codigo_venta VARCHAR(30),
    OUT p_total DECIMAL(12,2)
)
BEGIN
    DECLARE v_detalle_count INT;
    DECLARE v_index INT DEFAULT 0;
    DECLARE v_id_producto INT;
    DECLARE v_cantidad INT;
    DECLARE v_precio_unitario DECIMAL(10,2);
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_stock_disponible INT;
    DECLARE v_error_message VARCHAR(255);
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Crear la venta principal
    INSERT INTO ventas (
        id_cliente,
        id_empleado,
        metodo_pago,
        subtotal,
        iva,
        total,
        pago_recibido
    ) VALUES (
        p_id_cliente,
        p_id_empleado,
        p_metodo_pago,
        0,
        0,
        0,
        0  -- Se actualizará después
    );
    
    -- Obtener ID de la venta creada
    SET p_id_venta = LAST_INSERT_ID();
    
    -- Obtener código generado por trigger
    SELECT codigo_venta INTO p_codigo_venta FROM ventas WHERE id_venta = p_id_venta;
    
    -- Procesar cada detalle del JSON
    SET v_detalle_count = JSON_LENGTH(p_detalles);
    
    WHILE v_index < v_detalle_count DO
        SET v_id_producto = JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].id_producto'));
        SET v_cantidad = JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].cantidad'));
        
        -- Verificar stock disponible
        SELECT cantidad_disponible INTO v_stock_disponible
        FROM stock 
        WHERE id_producto = v_id_producto 
        AND ubicacion = 'tienda';
        
        IF v_stock_disponible < v_cantidad THEN
            SET v_error_message = CONCAT('Stock insuficiente para producto ID: ', v_id_producto, 
                                       '. Disponible: ', v_stock_disponible, ', Solicitado: ', v_cantidad);
            ROLLBACK;
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error_message;
        END IF;
        
        -- Obtener precio del producto
        SELECT precio_venta INTO v_precio_unitario
        FROM productos 
        WHERE id_producto = v_id_producto;
        
        SET v_subtotal = v_precio_unitario * v_cantidad;
        
        -- Insertar detalle de venta
        INSERT INTO detalle_venta (
            id_venta,
            id_producto,
            cantidad,
            precio_unitario,
            subtotal
        ) VALUES (
            p_id_venta,
            v_id_producto,
            v_cantidad,
            v_precio_unitario,
            v_subtotal
        );
        
        SET v_index = v_index + 1;
    END WHILE;
    
    -- Obtener total calculado por triggers
    SELECT total INTO p_total FROM ventas WHERE id_venta = p_id_venta;
    
    -- Actualizar pago recibido (igual al total para este ejemplo)
    UPDATE ventas 
    SET pago_recibido = p_total,
        cambio = 0
    WHERE id_venta = p_id_venta;
    
    -- Confirmar transacción
    COMMIT;
    
    SELECT 'Venta creada exitosamente' AS mensaje;
END$$


-- ============================================
-- 2. SP: CREAR PEDIDO DE PRODUCCIÓN
-- ============================================
CREATE PROCEDURE sp_crear_pedido_produccion(
    IN p_id_cliente INT,
    IN p_tipo_pedido VARCHAR(50),
    IN p_detalles JSON,
    IN p_anticipo DECIMAL(12,2),
    OUT p_id_pedido INT,
    OUT p_codigo_pedido VARCHAR(30)
)
BEGIN
    DECLARE v_detalle_count INT;
    DECLARE v_index INT DEFAULT 0;
    DECLARE v_id_producto INT;
    DECLARE v_cantidad INT;
    DECLARE v_id_taller INT;
    DECLARE v_descripcion TEXT;
    
    START TRANSACTION;
    
    -- Crear pedido principal
    INSERT INTO pedidos (
        id_cliente,
        tipo_pedido,
        anticipo,
        estado
    ) VALUES (
        p_id_cliente,
        p_tipo_pedido,
        p_anticipo,
        'pendiente'
    );
    
    SET p_id_pedido = LAST_INSERT_ID();
    SELECT codigo_pedido INTO p_codigo_pedido FROM pedidos WHERE id_pedido = p_id_pedido;
    
    -- Procesar detalles
    SET v_detalle_count = JSON_LENGTH(p_detalles);
    
    WHILE v_index < v_detalle_count DO
        SET v_id_producto = JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].id_producto'));
        SET v_cantidad = JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].cantidad'));
        SET v_id_taller = JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].id_taller'));
        SET v_descripcion = JSON_UNQUOTE(JSON_EXTRACT(p_detalles, CONCAT('$[', v_index, '].descripcion')));
        
        -- Obtener precio del producto
        INSERT INTO detalle_pedido (
            id_pedido,
            id_producto,
            cantidad,
            precio_unitario,
            descripcion_personalizada,
            id_taller_asignado
        )
        SELECT 
            p_id_pedido,
            v_id_producto,
            v_cantidad,
            precio_venta,
            v_descripcion,
            v_id_taller
        FROM productos 
        WHERE id_producto = v_id_producto;
        
        SET v_index = v_index + 1;
    END WHILE;
    
    COMMIT;
    
    SELECT 'Pedido de producción creado exitosamente' AS mensaje;
END$$

-- ============================================
-- 3. SP: ACTUALIZAR STOCK (ENTRADA/SALIDA/TRANSFERENCIA)
-- ============================================
CREATE PROCEDURE sp_actualizar_stock(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_tipo_movimiento VARCHAR(20),
    IN p_id_taller_origen INT,
    IN p_id_taller_destino INT,
    IN p_id_empleado INT,
    IN p_motivo TEXT,
    IN p_id_referencia INT,
    IN p_tipo_referencia VARCHAR(20)
)
BEGIN
    DECLARE v_cantidad_actual INT;
    DECLARE v_nueva_cantidad INT;
    DECLARE v_ubicacion VARCHAR(100);
    
    START TRANSACTION;
    
    -- Obtener cantidad actual
    IF p_tipo_movimiento = 'transferencia' THEN
        -- Para transferencia, verificar stock en origen
        SELECT cantidad_disponible INTO v_cantidad_actual
        FROM stock 
        WHERE id_producto = p_id_producto 
        AND id_taller = p_id_taller_origen;
        
        SET v_ubicacion = 'taller';
    ELSE
        -- Para otros movimientos
        SELECT cantidad_disponible INTO v_cantidad_actual
        FROM stock 
        WHERE id_producto = p_id_producto 
        AND (id_taller = p_id_taller_origen OR id_taller IS NULL);
        
        SET v_ubicacion = 'tienda';
    END IF;
    
    -- Validar stock suficiente para salidas
    IF p_tipo_movimiento IN ('salida', 'transferencia') AND v_cantidad_actual < p_cantidad THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = CONCAT('Stock insuficiente. Disponible: ', v_cantidad_actual, ', Solicitado: ', p_cantidad);
    END IF;
    
    -- Calcular nueva cantidad según tipo de movimiento
    CASE p_tipo_movimiento
        WHEN 'entrada' THEN
            SET v_nueva_cantidad = COALESCE(v_cantidad_actual, 0) + p_cantidad;
            UPDATE stock 
            SET cantidad_disponible = v_nueva_cantidad
            WHERE id_producto = p_id_producto 
            AND (id_taller = p_id_taller_destino OR id_taller IS NULL);
            
        WHEN 'salida' THEN
            SET v_nueva_cantidad = v_cantidad_actual - p_cantidad;
            UPDATE stock 
            SET cantidad_disponible = v_nueva_cantidad
            WHERE id_producto = p_id_producto 
            AND (id_taller = p_id_taller_origen OR id_taller IS NULL);
            
        WHEN 'transferencia' THEN
            -- Disminuir en origen
            SET v_nueva_cantidad = v_cantidad_actual - p_cantidad;
            UPDATE stock 
            SET cantidad_disponible = v_nueva_cantidad
            WHERE id_producto = p_id_producto 
            AND id_taller = p_id_taller_origen;
            
            -- Aumentar en destino (o crear registro si no existe)
            INSERT INTO stock (id_producto, id_taller, cantidad_disponible, ubicacion)
            VALUES (p_id_producto, p_id_taller_destino, p_cantidad, 'taller')
            ON DUPLICATE KEY UPDATE 
                cantidad_disponible = cantidad_disponible + p_cantidad;
    END CASE;
    
    -- Registrar movimiento
    INSERT INTO movimientos_stock (
        id_producto,
        id_taller_origen,
        id_taller_destino,
        tipo_movimiento,
        cantidad,
        cantidad_anterior,
        cantidad_nueva,
        id_referencia,
        tipo_referencia,
        id_empleado,
        motivo
    ) VALUES (
        p_id_producto,
        p_id_taller_origen,
        p_id_taller_destino,
        p_tipo_movimiento,
        p_cantidad,
        v_cantidad_actual,
        v_nueva_cantidad,
        p_id_referencia,
        p_tipo_referencia,
        p_id_empleado,
        p_motivo
    );
    
    COMMIT;
    
    SELECT CONCAT('Stock actualizado exitosamente. Nueva cantidad: ', v_nueva_cantidad) AS mensaje;
END$$

-- ============================================
-- 4. SP: GENERAR REPORTE DE VENTAS POR RANGO DE FECHAS
-- ============================================
describe clientes;

-- MySQL 8.0+ soporta CREATE OR REPLACE
DELIMITER $$

CREATE PROCEDURE sp_generar_reporte_ventas(
    IN p_fecha_inicio DATE,
    IN p_fecha_fin DATE,
    IN p_id_empleado INT
)
BEGIN
    SELECT 
        v.codigo_venta,
        DATE(v.fecha_venta) AS fecha,
        c.nombre AS cliente,
        CONCAT(e.nombre, ' ', COALESCE(e.apellidos, '')) AS vendedor,
        v.metodo_pago,
        v.subtotal,
        v.descuento,
        v.iva,
        v.total,
        v.pago_recibido,
        v.cambio,
        COUNT(dv.id_detalle_venta) AS total_items,
        GROUP_CONCAT(DISTINCT CONCAT(p.nombre, ' (x', dv.cantidad, ')') SEPARATOR ', ') AS productos
    FROM ventas v
    LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
    LEFT JOIN empleados e ON v.id_empleado = e.id_empleado
    LEFT JOIN detalle_venta dv ON v.id_venta = dv.id_venta
    LEFT JOIN productos p ON dv.id_producto = p.id_producto
    WHERE DATE(v.fecha_venta) BETWEEN p_fecha_inicio AND p_fecha_fin
      AND (p_id_empleado IS NULL OR v.id_empleado = p_id_empleado)
      AND v.estado = 'completada'
    GROUP BY v.id_venta, v.codigo_venta, v.fecha_venta, c.nombre, 
             e.nombre, e.apellidos, v.metodo_pago, v.subtotal, v.descuento,
             v.iva, v.total, v.pago_recibido, v.cambio
    ORDER BY v.fecha_venta DESC, v.total DESC;
END$$

DELIMITER ;
-- DROP PROCEDURE IF EXISTS sp_generar_reporte_ventas;
-- ============================================
-- 5. SP: ASIGNAR TRABAJO A TALLER
-- ============================================
DELIMITER $$

CREATE PROCEDURE sp_asignar_taller_produccion_v2(
    IN p_id_detalle_pedido INT,
    IN p_id_taller INT,
    IN p_id_empleado_asignado INT,
    IN p_cantidad INT,
    IN p_fecha_fin_estimada DATETIME,
    OUT p_id_produccion INT,
    OUT p_mensaje VARCHAR(500)
)
BEGIN
    DECLARE v_id_pedido INT;
    DECLARE v_id_producto INT;
    DECLARE v_cantidad_pedido INT;
    DECLARE v_error VARCHAR(500) DEFAULT '';
    
    -- Inicializar salida
    SET p_mensaje = '';
    
    -- Verificar que el detalle del pedido existe y está pendiente
    SELECT id_pedido, id_producto, cantidad
    INTO v_id_pedido, v_id_producto, v_cantidad_pedido
    FROM detalle_pedido
    WHERE id_detalle = p_id_detalle_pedido
      AND estado_produccion = 'pendiente';
    
    IF v_id_pedido IS NULL THEN
        SET v_error = 'Detalle de pedido no encontrado o ya en producción';
    END IF;
    
    -- Verificar cantidad válida
    IF v_error = '' AND p_cantidad > v_cantidad_pedido THEN
        SET v_error = CONCAT('Cantidad excede lo pedido. Pedido: ', v_cantidad_pedido, ', Asignado: ', p_cantidad);
    END IF;
    
    -- Verificar que el empleado existe y está activo
    IF v_error = '' AND NOT EXISTS (SELECT 1 FROM empleados WHERE id_empleado = p_id_empleado_asignado AND estado = 'activo') THEN
        SET v_error = 'Empleado no existe o no está activo';
    END IF;
    
    -- Verificar que el taller existe y está activo
    IF v_error = '' AND NOT EXISTS (SELECT 1 FROM talleres WHERE id_taller = p_id_taller AND estado = 'activo') THEN
        SET v_error = 'Taller no existe o no está activo';
    END IF;
    
    -- Si hay error, devolver sin hacer cambios
    IF v_error != '' THEN
        SET p_mensaje = v_error;
        SET p_id_produccion = 0;
        SELECT p_mensaje AS error;
    ELSE
        -- Iniciar transacción si todo está bien
        START TRANSACTION;
        
        -- Crear registro de producción
        INSERT INTO produccion (
            codigo_produccion,
            id_pedido,
            id_detalle_pedido,
            id_taller,
            id_empleado,
            cantidad,
            fecha_fin_estimada,
            estado,
            tipo_trabajo
        ) VALUES (
            NULL,
            v_id_pedido,
            p_id_detalle_pedido,
            p_id_taller,
            p_id_empleado_asignado,
            p_cantidad,
            p_fecha_fin_estimada,
            'en_proceso',
            (SELECT tipo FROM talleres WHERE id_taller = p_id_taller)
        );
        
        SET p_id_produccion = LAST_INSERT_ID();
        
        -- Actualizar estado del detalle del pedido
        UPDATE detalle_pedido 
        SET estado_produccion = 'en_proceso',
            id_taller_asignado = p_id_taller
        WHERE id_detalle = p_id_detalle_pedido;
        
        -- Actualizar estado del pedido si es necesario
        UPDATE pedidos 
        SET estado = 'en_proceso'
        WHERE id_pedido = v_id_pedido 
          AND estado = 'pendiente';
        
        COMMIT;
        
        SET p_mensaje = CONCAT('Trabajo asignado al taller. ID Producción: ', p_id_produccion);
        SELECT p_mensaje AS mensaje;
    END IF;
    
END$$

DELIMITER ;

-- ============================================
-- 6. SP: PROCESAR PAGO DE PEDIDO
-- ============================================
CREATE PROCEDURE sp_procesar_pago_pedido(
    IN p_id_pedido INT,
    IN p_monto_pagado DECIMAL(12,2),
    IN p_metodo_pago VARCHAR(50),
    OUT p_saldo_pendiente DECIMAL(12,2),
    OUT p_estado_pedido VARCHAR(50)
)
BEGIN
    DECLARE v_total_pedido DECIMAL(12,2);
    DECLARE v_anticipo_actual DECIMAL(12,2);
    DECLARE v_anticipo_nuevo DECIMAL(12,2);
    
    START TRANSACTION;
    
    -- Obtener total y anticipo actual
    SELECT total_general, anticipo
    INTO v_total_pedido, v_anticipo_actual
    FROM pedidos
    WHERE id_pedido = p_id_pedido;
    
    IF v_total_pedido IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido no encontrado';
    END IF;
    
    -- Calcular nuevo anticipo
    SET v_anticipo_nuevo = v_anticipo_actual + p_monto_pagado;
    
    -- Actualizar pedido
    UPDATE pedidos 
    SET anticipo = v_anticipo_nuevo,
        saldo_pendiente = v_total_pedido - v_anticipo_nuevo,
        metodo_pago = p_metodo_pago
    WHERE id_pedido = p_id_pedido;
    
    -- Si se paga completo, cambiar estado
    IF v_anticipo_nuevo >= v_total_pedido THEN
        UPDATE pedidos 
        SET estado = 'completado',
            fecha_entrega_real = CURDATE()
        WHERE id_pedido = p_id_pedido;
        
        SET p_estado_pedido = 'completado';
    ELSE
        SET p_estado_pedido = 'en_proceso';
    END IF;
    
    -- Obtener saldo pendiente actualizado
    SET p_saldo_pendiente = v_total_pedido - v_anticipo_nuevo;
    
    -- Registrar movimiento (podría ser una tabla de pagos)
    INSERT INTO movimientos_stock (
        id_producto,
        tipo_movimiento,
        cantidad,
        cantidad_anterior,
        cantidad_nueva,
        id_referencia,
        tipo_referencia,
        id_empleado,
        motivo
    ) VALUES (
        0,  -- Producto genérico para pagos
        'entrada',
        1,  -- 1 pago
        v_anticipo_actual,
        v_anticipo_nuevo,
        p_id_pedido,
        'pedido',
        1,  -- Empleado sistema
        CONCAT('Pago procesado. Método: ', p_metodo_pago)
    );
    
    COMMIT;
    
    SELECT CONCAT('Pago procesado exitosamente. Saldo pendiente: ', p_saldo_pendiente) AS mensaje;
END$$

-- ============================================
-- 7. SP: OBTENER ESTADÍSTICAS DEL DÍA
-- ============================================
CREATE PROCEDURE sp_obtener_estadisticas_dia(
    IN p_fecha DATE
)
BEGIN
    DECLARE v_total_ventas DECIMAL(12,2);
    DECLARE v_total_pedidos INT;
    DECLARE v_total_produccion INT;
    
    -- Ventas del día
    SELECT COALESCE(SUM(total), 0) INTO v_total_ventas
    FROM ventas
    WHERE DATE(fecha_venta) = p_fecha
      AND estado = 'completada';
    
    -- Pedidos nuevos
    SELECT COUNT(*) INTO v_total_pedidos
    FROM pedidos
    WHERE DATE(fecha_pedido) = p_fecha;
    
    -- Producción completada
    SELECT COUNT(*) INTO v_total_produccion
    FROM produccion
    WHERE DATE(fecha_fin_real) = p_fecha
      AND estado = 'completada';
    
    -- Devolver resultados
    SELECT 
        p_fecha AS fecha,
        v_total_ventas AS ventas_totales,
        v_total_pedidos AS pedidos_nuevos,
        v_total_produccion AS produccion_completada,
        (SELECT COUNT(*) FROM ventas WHERE DATE(fecha_venta) = p_fecha AND estado = 'completada') AS cantidad_ventas,
        (SELECT AVG(total) FROM ventas WHERE DATE(fecha_venta) = p_fecha AND estado = 'completada') AS promedio_venta,
        (SELECT COUNT(*) FROM clientes WHERE DATE(fecha_registro) = p_fecha) AS clientes_nuevos
    FROM DUAL;
END$$


-- ============================================
-- 8. SP: BUSCAR PRODUCTO POR CRITERIOS
-- ============================================
CREATE PROCEDURE sp_buscar_producto(
    IN p_busqueda VARCHAR(200),
    IN p_categoria VARCHAR(50),
    IN p_talla VARCHAR(10),
    IN p_color VARCHAR(50),
    IN p_min_precio DECIMAL(10,2),
    IN p_max_precio DECIMAL(10,2),
    IN p_con_stock BOOLEAN
)
BEGIN
    SELECT 
        p.id_producto,
        p.codigo_producto,
        p.nombre,
        p.descripcion,
        p.categoria,
        p.subcategoria,
        p.talla,
        p.color,
        p.precio_venta,
        p.precio_costo,
        s.cantidad_disponible,
        s.cantidad_reservada,
        (s.cantidad_disponible - s.cantidad_reservada) AS disponible_real,
        s.ubicacion,
        p.imagen_url,
        CASE 
            WHEN s.cantidad_disponible <= s.cantidad_minima THEN 'BAJO'
            WHEN s.cantidad_disponible <= (s.cantidad_minima * 2) THEN 'MEDIO'
            ELSE 'SUFICIENTE'
        END AS estado_stock
    FROM productos p
    JOIN stock s ON p.id_producto = s.id_producto
    WHERE (p_busqueda IS NULL OR 
           p.nombre LIKE CONCAT('%', p_busqueda, '%') OR
           p.descripcion LIKE CONCAT('%', p_busqueda, '%') OR
           p.codigo_producto LIKE CONCAT('%', p_busqueda, '%'))
      AND (p_categoria IS NULL OR p.categoria = p_categoria)
      AND (p_talla IS NULL OR p.talla = p_talla)
      AND (p_color IS NULL OR p.color LIKE CONCAT('%', p_color, '%'))
      AND (p_min_precio IS NULL OR p.precio_venta >= p_min_precio)
      AND (p_max_precio IS NULL OR p.precio_venta <= p_max_precio)
      AND (NOT p_con_stock OR s.cantidad_disponible > 0)
    ORDER BY p.nombre;
END$$

DELIMITER ;

-- ============================================
-- FUNCIONES
-- ============================================
DELIMITER $$

-- 1. Función para calcular edad a partir de fecha
CREATE FUNCTION fn_calcular_edad(fecha_nacimiento DATE) 
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE());
END$$

-- 2. Función para formatear moneda
CREATE FUNCTION fn_formatear_moneda(monto DECIMAL(12,2)) 
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    RETURN CONCAT('$', FORMAT(monto, 2));
END$$

-- 3. Función para calcular días hábiles entre fechas
CREATE FUNCTION fn_dias_habiles(fecha_inicio DATE, fecha_fin DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE dias_totales INT;
    DECLARE dias_fin_semana INT;
    
    SET dias_totales = DATEDIFF(fecha_fin, fecha_inicio) + 1;
    SET dias_fin_semana = ((DATEDIFF(fecha_fin, fecha_inicio) DIV 7) * 2)
                        + IF(WEEKDAY(fecha_fin) < WEEKDAY(fecha_inicio), 2, 0)
                        + IF(WEEKDAY(fecha_inicio) = 6, -1, 0)
                        + IF(WEEKDAY(fecha_fin) = 5, -1, 0);
    
    RETURN dias_totales - dias_fin_semana;
END$$

DELIMITER ;


-- Ver dashboard de ventas
SELECT * FROM vw_dashboard_ventas LIMIT 7;

-- Ver productos con stock bajo
SELECT * FROM vw_inventario_alerta WHERE nivel_stock = 'CRÍTICO';

-- Ver eficiencia de talleres
SELECT * FROM vw_eficiencia_talleres;

-- Ver clientes VIP
SELECT * FROM vw_analisis_clientes WHERE segmento = 'VIP';


-- 1. Crear venta completa
CALL sp_crear_venta_completa(
    1,  -- id_cliente
    2,  -- id_empleado
    'efectivo',  -- metodo_pago
    '[{"id_producto": 1, "cantidad": 2}, {"id_producto": 2, "cantidad": 1}]',  -- detalles
    @id_venta, @codigo_venta, @total
);
SELECT @id_venta, @codigo_venta, @total;

-- 2. Generar reporte de ventas
CALL sp_generar_reporte_ventas('2024-01-01', '2024-01-31', NULL);

-- 3. Buscar productos
CALL sp_buscar_producto('camiseta', 'ropa', 'M', NULL, 100, 500, TRUE);

-- 4. Obtener estadísticas del día
CALL sp_obtener_estadisticas_dia(CURDATE());