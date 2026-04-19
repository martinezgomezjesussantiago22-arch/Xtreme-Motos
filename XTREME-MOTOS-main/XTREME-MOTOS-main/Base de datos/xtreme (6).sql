-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 04-03-2026 a las 22:08:00
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `xtreme`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ActualizarPrecioProducto` (IN `p_id_producto` INT, IN `p_nuevo_precio` DECIMAL(12,2))   BEGIN
    -- Actualizamos el precio solo si el producto existe
    UPDATE Producto 
    SET precio_unitario = p_nuevo_precio
    WHERE id_producto = p_id_producto;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_EliminarDescuentoVencido` (IN `p_id_descuento` INT)   BEGIN
    DELETE FROM Descuento 
    WHERE id_descuento = p_id_descuento AND estado = 'Vencido';
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ObtenerHistorialCliente` (IN `p_cliente_id` INT)   BEGIN
    SELECT 
        v.codigo_venta,
        v.fecha_venta,
        v.estado,
        v.total_venta,
        CONCAT(c.nombreCli, ' ', c.apellidoCli) AS nombre_cliente
    FROM Venta v
    INNER JOIN Cliente c ON v.cliente_id = c.id_cliente
    WHERE v.cliente_id = p_cliente_id
    ORDER BY v.fecha_venta DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_RegistrarEntradaMercancia` (IN `p_producto_id` INT, IN `p_proveedor_id` INT, IN `p_cantidad` INT, IN `p_numero_lote` VARCHAR(50), IN `p_costo_compra_unitario` DECIMAL(10,2), IN `p_observaciones` VARCHAR(255))   BEGIN
    SET @fecha_actual = CURDATE();
 
    INSERT INTO Entrada_Mercancia (
        fecha_entrada, 
        cantidad, 
        numero_lote, 
        costo_compra_unitario, 
        observaciones, 
        producto_id, 
        proveedor_id
    )
    VALUES (
        @fecha_actual, 
        p_cantidad, 
        p_numero_lote, 
        p_costo_compra_unitario, 
        p_observaciones, 
        p_producto_id, 
        p_proveedor_id
    );

END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_VerDetalleVenta` (IN `p_venta_id` INT)   BEGIN
    SELECT 
        p.nombrePro AS nombre_producto,
        p.url_imagenPro,
        dv.cantidad,
        dv.precio_venta_historico AS precio_unitario,
        dv.subtotal
    FROM Detalle_Venta dv
    INNER JOIN Producto p ON dv.producto_id = p.id_producto
    INNER JOIN Venta v ON dv.venta_id = v.id_venta
    WHERE dv.venta_id = p_venta_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `administrador`
--

CREATE TABLE `administrador` (
  `id_administrador` int(11) NOT NULL,
  `nombreAdm` varchar(50) NOT NULL,
  `codigo_acceso_interno` varchar(50) DEFAULT NULL,
  `usuario_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `administrador`
--

INSERT INTO `administrador` (`id_administrador`, `nombreAdm`, `codigo_acceso_interno`, `usuario_id`) VALUES
(1, 'Super Admin', 'ADM-001', 1),
(2, 'Carlos Gerente', 'ADM-002', 2),
(3, 'Ana Sistemas', 'IT-001', 3),
(4, 'Pedro Contador', 'FIN-001', 4),
(5, 'Luisa Auditora', 'AUD-001', 5),
(6, 'Mario Socio', 'SOC-001', 6),
(7, 'Elena Socia', 'SOC-002', 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categoria`
--

CREATE TABLE `categoria` (
  `id_categoria` int(11) NOT NULL,
  `nombreCat` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `categoria`
--

INSERT INTO `categoria` (`id_categoria`, `nombreCat`, `descripcion`) VALUES
(1, 'Cascos', 'Protección craneal certificada DOT/ECE'),
(2, 'Guantes', 'Protección de manos para ciudad y pista'),
(3, 'Chaquetas', 'Indumentaria con protecciones y reflectivos'),
(4, 'Impermeables', 'Protección climática'),
(5, 'Baules', 'Maleteros y almacenamiento'),
(6, 'Intercomunicadores', 'Sistemas de comunicación bluetooth'),
(7, 'Botas', 'Calzado especializado con protección de tobillo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cliente`
--

CREATE TABLE `cliente` (
  `id_cliente` int(11) NOT NULL,
  `nombreCli` varchar(50) NOT NULL,
  `apellidoCli` varchar(50) NOT NULL,
  `documento_identidadCli` varchar(20) DEFAULT NULL,
  `telefonoCli` varchar(20) DEFAULT NULL,
  `direccion_facturacion` varchar(100) DEFAULT NULL,
  `fecha_registro` datetime DEFAULT current_timestamp(),
  `usuario_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cliente`
--

INSERT INTO `cliente` (`id_cliente`, `nombreCli`, `apellidoCli`, `documento_identidadCli`, `telefonoCli`, `direccion_facturacion`, `fecha_registro`, `usuario_id`) VALUES
(1, 'Consumidor', 'Final', '222222222222', NULL, 'Local', '2025-12-05 18:55:03', 15),
(2, 'Juan', 'Pérez', '1030555666', NULL, 'Calle 123 # 45-67', '2025-12-05 18:55:03', 16),
(3, 'María', 'López', '1030777888', NULL, 'Carrera 7 # 10-20', '2025-12-05 18:55:03', 17),
(4, 'Carlos', 'Rodríguez', '1030999000', NULL, 'Av. Boyacá # 80-10', '2025-12-05 18:55:03', 18),
(5, 'Laura', 'García', '1040111222', NULL, 'Calle 80 # 20-30', '2025-12-05 18:55:03', 19),
(6, 'Andrés', 'Martínez', '1040333444', NULL, 'Transversal 90 # 5-6', '2025-12-05 18:55:03', 20),
(7, 'Sofía', 'Hernández', '1040555666', NULL, 'Calle 100 # 15-15', '2025-12-05 18:55:03', 21),
(8, 'Cristiano', 'Ronaldo', NULL, NULL, NULL, '2025-12-05 20:14:56', 26),
(9, 'Yeison', 'Cubillos', NULL, NULL, NULL, '2026-01-19 13:08:04', 27),
(10, 'Deivi Alejandro', 'Cubillos', '1106362837', '3194232502', 'Calle 35A sur #26-18', '2026-03-04 11:17:57', 28);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `comentario`
--

CREATE TABLE `comentario` (
  `id_comentario` int(11) NOT NULL,
  `contenido` varchar(255) DEFAULT NULL,
  `fecha_comentario` datetime DEFAULT current_timestamp(),
  `cliente_id` int(11) DEFAULT NULL,
  `publicacion_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `comentario`
--

INSERT INTO `comentario` (`id_comentario`, `contenido`, `fecha_comentario`, `cliente_id`, `publicacion_id`) VALUES
(1, 'Excelente post', '2025-12-05 18:55:03', 2, 1),
(2, 'Muy útil', '2025-12-05 18:55:03', 3, 1),
(3, 'Tengo una duda', '2025-12-05 18:55:03', 4, 2),
(4, 'Gracias por la info', '2025-12-05 18:55:03', 5, 3),
(5, 'Yo uso Motul', '2025-12-05 18:55:03', 2, 4),
(6, 'Buen consejo', '2025-12-05 18:55:03', 6, 5),
(7, '¿Venden el kit?', '2025-12-05 18:55:03', 3, 6);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `descuento`
--

CREATE TABLE `descuento` (
  `id_descuento` int(11) NOT NULL,
  `nombre_campana` varchar(50) DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `porcentaje` decimal(5,2) NOT NULL,
  `fecha_inicio` datetime NOT NULL,
  `fecha_fin` datetime NOT NULL,
  `estado` enum('Activo','Vencido') DEFAULT 'Activo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `descuento`
--

INSERT INTO `descuento` (`id_descuento`, `nombre_campana`, `descripcion`, `porcentaje`, `fecha_inicio`, `fecha_fin`, `estado`) VALUES
(1, 'Sin Descuento', 'Precio regular', 0.00, '2020-01-01 00:00:00', '2030-12-31 00:00:00', 'Activo'),
(3, 'Semana del Casco', 'Promo en seguridad', 15.00, '2025-05-01 00:00:00', '2025-05-07 00:00:00', 'Activo'),
(4, 'Cliente Fiel', 'Para compradores frecuentes', 5.00, '2024-01-01 00:00:00', '2025-12-31 00:00:00', 'Activo'),
(5, 'Liquidación', 'Productos seleccionados', 30.00, '2025-06-01 00:00:00', '2025-06-15 00:00:00', 'Activo'),
(6, 'Navidad Motera', 'Regalos de fin de año', 10.00, '2024-12-01 00:00:00', '2024-12-31 00:00:00', 'Vencido'),
(7, 'Lanzamiento', 'Nuevos productos', 12.00, '2025-01-01 00:00:00', '2025-02-01 00:00:00', 'Vencido');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_publicacion`
--

CREATE TABLE `detalle_publicacion` (
  `id_detalle` int(11) NOT NULL,
  `publicacion_id` int(11) NOT NULL,
  `producto_id` int(11) NOT NULL,
  `razon_experto` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_publicacion`
--

INSERT INTO `detalle_publicacion` (`id_detalle`, `publicacion_id`, `producto_id`, `razon_experto`) VALUES
(1, 1, 1, 'Top de línea seleccionado. En ciudad, necesitas la máxima visión periférica y un sistema de ventilación que funcione incluso a bajas velocidades (semáforos). Este modelo ofrece la mejor protección contra impactos en entornos impredecibles.'),
(2, 1, 3, 'La mejor opción de nuestro catálogo. Para uso deportivo urbano, esta chaqueta ofrece la resistencia a la abrasión de una prenda de pista, pero con la ergonomía necesaria para moverse entre el tráfico.'),
(3, 1, 2, 'Tacto y protección. Seleccionamos estos guantes porque ofrecen la sensibilidad necesaria en el acelerador y freno para maniobras rápidas en ciudad, sin sacrificar la protección de nudillos.');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_venta`
--

CREATE TABLE `detalle_venta` (
  `id_detalle` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `precio_venta_historico` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `venta_id` int(11) DEFAULT NULL,
  `producto_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_venta`
--

INSERT INTO `detalle_venta` (`id_detalle`, `cantidad`, `precio_venta_historico`, `subtotal`, `venta_id`, `producto_id`) VALUES
(1, 1, 4500000.00, 4500000.00, 1, 1),
(2, 2, 120000.00, 240000.00, 2, 2),
(3, 1, 65000.00, 65000.00, 3, 3),
(4, 1, 1200000.00, 1200000.00, 4, 4),
(5, 1, 280000.00, 280000.00, 5, 5),
(6, 1, 1100000.00, 1100000.00, 6, 6),
(7, 1, 250000.00, 250000.00, 7, 7);

--
-- Disparadores `detalle_venta`
--
DELIMITER $$
CREATE TRIGGER `trg_DescontarStock` AFTER INSERT ON `detalle_venta` FOR EACH ROW BEGIN
    UPDATE Producto
    SET stock_actual = stock_actual - NEW.cantidad
    WHERE id_producto = NEW.producto_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_ValidarStockAntesDeVenta` BEFORE INSERT ON `detalle_venta` FOR EACH ROW BEGIN
    DECLARE stock_disponible INT;

    SELECT stock_actual INTO stock_disponible 
    FROM Producto WHERE id_producto = NEW.producto_id;

    IF NEW.cantidad > stock_disponible THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: No hay suficiente stock para realizar esta venta.';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `empleado`
--

CREATE TABLE `empleado` (
  `id_empleado` int(11) NOT NULL,
  `nombreEmp` varchar(50) NOT NULL,
  `apellidoEmp` varchar(50) NOT NULL,
  `documento_identidadEmp` varchar(20) NOT NULL,
  `telefonoEmp` varchar(20) DEFAULT NULL,
  `direccion` varchar(100) DEFAULT NULL,
  `cargo` varchar(50) DEFAULT NULL,
  `estado` enum('Activo','Inactivo') DEFAULT 'Activo',
  `usuario_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `empleado`
--

INSERT INTO `empleado` (`id_empleado`, `nombreEmp`, `apellidoEmp`, `documento_identidadEmp`, `telefonoEmp`, `direccion`, `cargo`, `estado`, `usuario_id`) VALUES
(1, 'Maria', 'Jimenez', '1010101010', '3108970087', 'Kr 4L #52 A 27 Sur', 'Vendedor Senior', 'Activo', 8),
(2, 'Felipe', 'Calderon', '2020202020', '3227689900', 'Kr 4L #45 A 29 Sur', 'Cajera', 'Activo', 9),
(3, 'Brayan', 'Gutierrez', '3030303030', '3145675456', 'Calle 22', 'Auxiliar Bodega', 'Activo', 10),
(4, 'Natalia', 'Capera', '4040404040', '3013655450', 'La calera', 'Asesora Comercial', 'Activo', 11),
(5, 'Miguel', 'Gil', '5050505050', '3114557678', 'Carrera 5L #28 A sur ', 'Logística', 'Activo', 12),
(6, 'Paola', 'Hernández', '6060606060', '3236785217', 'Calle 40 sur', 'Apoyo Ventas', 'Activo', 13),
(7, 'Alejandra', 'Muñoz', '7070707070', '3168703218', 'Trans 29#30 sur', 'Practicante Sena', 'Activo', 14);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `entrada_mercancia`
--

CREATE TABLE `entrada_mercancia` (
  `id_entrada` int(11) NOT NULL,
  `fecha_entrada` datetime DEFAULT current_timestamp(),
  `cantidad` int(11) NOT NULL,
  `numero_lote` varchar(50) DEFAULT NULL,
  `costo_compra_unitario` decimal(12,2) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `proveedor_id` int(11) DEFAULT NULL,
  `producto_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `entrada_mercancia`
--

INSERT INTO `entrada_mercancia` (`id_entrada`, `fecha_entrada`, `cantidad`, `numero_lote`, `costo_compra_unitario`, `observaciones`, `proveedor_id`, `producto_id`) VALUES
(1, '2025-12-05 18:55:03', 10, 'LOTE-001', 3500000.00, NULL, 6, 1),
(2, '2025-12-05 18:55:03', 60, 'LOTE-002', 80000.00, NULL, 5, 2),
(3, '2025-12-05 18:55:03', 150, 'LOTE-003', 45000.00, NULL, 2, 3),
(4, '2025-12-05 18:55:03', 15, 'LOTE-004', 900000.00, NULL, 1, 4),
(5, '2025-12-05 18:55:03', 30, 'LOTE-005', 190000.00, NULL, 3, 5),
(6, '2025-12-05 18:55:03', 20, 'LOTE-006', 850000.00, NULL, 4, 6),
(7, '2025-12-05 18:55:03', 40, 'LOTE-007', 150000.00, NULL, 4, 7),
(8, '2025-12-11 00:00:00', 50, 'LOTE-PRUEBA-1', 350000.00, 'Prueba de ingreso desde SQL', 1, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `factura`
--

CREATE TABLE `factura` (
  `id_factura` int(11) NOT NULL,
  `numero_factura` varchar(20) NOT NULL,
  `fecha_emision` datetime DEFAULT current_timestamp(),
  `nit_emisor` varchar(20) DEFAULT NULL,
  `razon_social_emisor` varchar(100) DEFAULT NULL,
  `resolucion_dian` varchar(50) DEFAULT NULL,
  `nombre_cliente_factura` varchar(100) DEFAULT NULL,
  `doc_cliente_factura` varchar(20) DEFAULT NULL,
  `dir_cliente_factura` varchar(100) DEFAULT NULL,
  `telefono_cliente_factura` varchar(20) DEFAULT NULL,
  `email_cliente_factura` varchar(100) DEFAULT NULL,
  `ciudad_cliente_factura` varchar(50) DEFAULT NULL,
  `subtotal` decimal(12,2) DEFAULT NULL,
  `valor_iva` decimal(12,2) DEFAULT NULL,
  `porcentaje_iva` int(11) DEFAULT 19,
  `descuento_aplicado` decimal(12,2) DEFAULT NULL,
  `importe_total` decimal(12,2) DEFAULT NULL,
  `metodo_pago` varchar(50) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `venta_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `factura`
--

INSERT INTO `factura` (`id_factura`, `numero_factura`, `fecha_emision`, `nit_emisor`, `razon_social_emisor`, `resolucion_dian`, `nombre_cliente_factura`, `doc_cliente_factura`, `dir_cliente_factura`, `telefono_cliente_factura`, `email_cliente_factura`, `ciudad_cliente_factura`, `subtotal`, `valor_iva`, `porcentaje_iva`, `descuento_aplicado`, `importe_total`, `metodo_pago`, `observaciones`, `venta_id`) VALUES
(1, 'FAC-1001', '2025-11-20 10:00:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Juan Pérez', '1030555666', 'Calle 123', '3001234567', 'juan@gmail.com', 'Bogotá', 3781512.00, 718488.00, 19, 0.00, 4500000.00, 'Tarjeta Crédito', 'Garantía 1 año', 1),
(2, 'FAC-1002', '2025-11-20 11:30:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Consumidor', '222222', 'Local', '0000000', 'no-email', 'Bogotá', 201680.00, 38320.00, 19, 0.00, 240000.00, 'Efectivo', 'Salida de mostrador', 2),
(3, 'FAC-1003', '2025-11-21 09:15:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'María López', '1030777', 'Cra 7', '3109876543', 'maria@hotmail.com', 'Bogotá', 54621.00, 10379.00, 19, 0.00, 65000.00, 'Nequi', 'Venta aceites', 3),
(4, 'FAC-1004', '2025-11-21 14:20:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Carlos', '1030999', 'Av Boyaca', '3201112233', 'carlos@yahoo.com', 'Medellín', 907563.00, 172437.00, 19, 100000.00, 1080000.00, 'Tarjeta Débito', 'Descuento temporada', 4),
(5, 'FAC-1005', '2025-11-22 16:45:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Laura', '1040111', 'Calle 80', '3156667788', 'laura@gmail.com', 'Cali', 235294.00, 44706.00, 19, 0.00, 280000.00, 'Efectivo', 'Pendiente instalación', 5),
(6, 'FAC-1006', '2025-11-23 10:00:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Andrés', '1040333', 'Tv 90', '3189990011', 'andres@outlook.com', 'Bogotá', 924369.00, 175631.00, 19, 0.00, 1100000.00, 'Transferencia', 'Envío incluido', 6),
(7, 'FAC-1007', '2025-11-23 12:00:00', '900123456-1', 'XTREME MOTOS', 'RES-001', 'Anulada', '0', 'N/A', '0000000', 'n/a', 'Bogotá', 0.00, 0.00, 19, 0.00, 0.00, 'Cancelado', 'Anulada', 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `marca`
--

CREATE TABLE `marca` (
  `id_marca` int(11) NOT NULL,
  `nombre_marca` varchar(50) NOT NULL,
  `origen` varchar(50) DEFAULT NULL,
  `calidad` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `marca`
--

INSERT INTO `marca` (`id_marca`, `nombre_marca`, `origen`, `calidad`) VALUES
(1, 'AGV', 'Italia', 'Premium'),
(2, 'Fox Racing', 'USA', 'Estándar'),
(3, 'Motowear', 'Colombia', 'Estándar'),
(4, 'Alpinestars', 'Italia', 'Premium'),
(5, 'GIVI', 'Italia', 'Premium'),
(6, 'Cardo', 'USA', 'Premium'),
(7, 'Shaft', 'Colombia', 'Económica');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pago`
--

CREATE TABLE `pago` (
  `id_pago` int(11) NOT NULL,
  `fecha_pago` datetime DEFAULT current_timestamp(),
  `monto` decimal(12,2) NOT NULL,
  `metodo_pago` enum('Efectivo','Tarjeta Crédito','Tarjeta Débito','Transferencia','Nequi/Daviplata') NOT NULL,
  `referencia_transaccion` varchar(50) DEFAULT NULL,
  `venta_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pago`
--

INSERT INTO `pago` (`id_pago`, `fecha_pago`, `monto`, `metodo_pago`, `referencia_transaccion`, `venta_id`) VALUES
(1, '2025-12-05 18:55:03', 4500000.00, 'Tarjeta Crédito', 'TX-12345', 1),
(2, '2025-12-05 18:55:03', 240000.00, 'Efectivo', NULL, 2),
(3, '2025-12-05 18:55:03', 65000.00, 'Nequi/Daviplata', 'NQ-98765', 3),
(4, '2025-12-05 18:55:03', 1080000.00, 'Tarjeta Débito', 'TX-67890', 4),
(5, '2025-12-05 18:55:03', 0.00, 'Efectivo', NULL, 5),
(6, '2025-12-05 18:55:03', 1100000.00, 'Transferencia', 'TR-11223', 6),
(7, '2025-12-05 18:55:03', 0.00, 'Efectivo', NULL, 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `producto`
--

CREATE TABLE `producto` (
  `id_producto` int(11) NOT NULL,
  `nombrePro` varchar(100) NOT NULL,
  `descripcionPro` text DEFAULT NULL,
  `url_imagenPro` varchar(255) DEFAULT NULL,
  `precio_unitario` decimal(12,2) NOT NULL,
  `tiempo_garantia_meses` int(11) DEFAULT 3,
  `stock_actual` int(11) DEFAULT 0,
  `stock_minimo` int(11) DEFAULT 5,
  `stock_maximo` int(11) DEFAULT 200,
  `ubicacion_tienda` varchar(50) DEFAULT NULL,
  `marca_id` int(11) DEFAULT NULL,
  `categoria_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `producto`
--

INSERT INTO `producto` (`id_producto`, `nombrePro`, `descripcionPro`, `url_imagenPro`, `precio_unitario`, `tiempo_garantia_meses`, `stock_actual`, `stock_minimo`, `stock_maximo`, `ubicacion_tienda`, `marca_id`, `categoria_id`) VALUES
(1, 'Casco AGV Pista GP RR', 'Casco fibra de carbono', 'Imagenes/Casco_AGV_Pista GP_RR.png', 4500000.00, 3, 5, 5, 200, NULL, 1, 1),
(2, 'Guantes Fox Dirtpaw', 'Guantes offroad', 'Imagenes/Guantes_Fox_Dirtpaw.png', 120000.00, 3, 50, 5, 200, NULL, 2, 2),
(3, 'Chaqueta A77 Motowea', 'Chaqueta textil tipo Touring', 'Imagenes/Chaqueta_textil tipo_Touring.png', 65000.00, 3, 100, 5, 200, NULL, 3, 3),
(4, 'Chaqueta Alpinestars Andes', 'Impermeable touring', 'Imagenes/ChaquetaAlpinestars.png', 1200000.00, 3, 10, 5, 200, NULL, 4, 3),
(5, 'Baúl GIVI E43 NBR', '43L. Doble Casco. Monolock. Incluye Espaldar y Red.', 'img/pilot_street.jpg', 280000.00, 3, 20, 5, 200, NULL, 5, 5),
(6, 'Intercom Cardo Packtalk', 'Sistema Mesh', 'img/cardo_bold.jpg', 1100000.00, 3, 15, 5, 200, NULL, 6, 6),
(7, 'Casco Shaft 581', 'Integral económico', 'img/shaft_581.jpg', 250000.00, 3, 30, 5, 200, NULL, 7, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proveedor`
--

CREATE TABLE `proveedor` (
  `id_proveedor` int(11) NOT NULL,
  `nombre_empresa` varchar(100) NOT NULL,
  `nombre_contacto` varchar(100) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `nit_rut` varchar(20) NOT NULL,
  `tipo_proveedor` varchar(20) DEFAULT NULL,
  `estado` enum('Activo','Inactivo') DEFAULT 'Activo',
  `pais` varchar(50) DEFAULT NULL,
  `ciudad` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `proveedor`
--

INSERT INTO `proveedor` (`id_proveedor`, `nombre_empresa`, `nombre_contacto`, `telefono`, `email`, `nit_rut`, `tipo_proveedor`, `estado`, `pais`, `ciudad`) VALUES
(1, 'Importadora Rider SAS', 'Carlos Ruiz', '3101234567', 'ventas@rider.com', '900123456-1', NULL, 'Activo', NULL, 'Bogotá'),
(2, 'MotoGear SAS', 'Ana Gomez', '3119876543', 'ana@MotoGear SAS.com', '900654321-2', NULL, 'Activo', NULL, 'Cali'),
(3, 'RutaBike Import', 'Pedro Perez', '3204567890', 'pedro@rutabike.com', '900987654-3', NULL, 'Activo', NULL, 'Medellín'),
(4, 'TecnoMotos', 'Luisa Fernanda', '3001112233', 'contacto@tecnomotos.com', '900333444-5', NULL, 'Activo', NULL, 'Bogotá'),
(5, 'Distribuidora Fox', 'Jorge Diaz', '3156667788', 'jorge@distrifox.com', '900555666-7', NULL, 'Activo', NULL, 'Barranquilla'),
(6, 'Global Helmets', 'Maria Torres', '3189990011', 'maria@ghelmets.com', '900777888-9', NULL, 'Activo', NULL, 'Bogotá'),
(7, 'Accesorios VIP', 'Roberto Leal', '3123334455', 'roberto@accvip.com', '900222111-0', NULL, 'Activo', NULL, 'Cartagena');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `publicacion`
--

CREATE TABLE `publicacion` (
  `id_publicacion` int(11) NOT NULL,
  `titulo` varchar(100) DEFAULT NULL,
  `contenido` text DEFAULT NULL,
  `fecha_publicacion` datetime DEFAULT current_timestamp(),
  `autor` varchar(50) DEFAULT NULL,
  `administrador_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `publicacion`
--

INSERT INTO `publicacion` (`id_publicacion`, `titulo`, `contenido`, `fecha_publicacion`, `autor`, `administrador_id`) VALUES
(1, 'Rinde al Máximo en la Ciudad: Equipamiento Deportivo', 'Conducir una moto deportiva en la ciudad exige el equilibrio perfecto entre protección, comodidad y estilo. El equipamiento adecuado no solo mejora tu seguridad en el tráfico urbano, sino que también te permite moverte con agilidad y confianza en cada trayecto.\r\n\r\nDesde cascos certificados, chaquetas con protecciones, guantes ergonómicos hasta calzado especializado, cada elemento está pensado para responder a las exigencias del entorno urbano sin perder el carácter deportivo. Equípate bien y rinde al máximo en la ciudad, cuidando tu seguridad y tu experiencia sobre la moto.', '2025-12-05 18:55:03', 'Admin', 1),
(2, 'Mantenimiento kit', 'Lubrica cada 500km...', '2025-12-05 18:55:03', 'Admin', 1),
(3, 'Nueva ley cascos', 'Norma 23385...', '2025-12-05 18:55:03', 'Admin', 2),
(4, 'Aceite mineral vs sintético', 'Diferencias clave...', '2025-12-05 18:55:03', 'Admin', 1),
(5, 'Tips de viaje', 'Equipaje ligero...', '2025-12-05 18:55:03', 'Admin', 3),
(6, 'Limpieza visor', 'Usa agua y jabón...', '2025-12-05 18:55:03', 'Admin', 2),
(7, 'Rodaje moto nueva', 'Primeros 1000km...', '2025-12-05 18:55:03', 'Admin', 1),
(8, 'Guías Esenciales para Motociclistas', '\r\n<p style=\"font-size: 1.2rem; color: #a78bfa; margin-bottom: 2rem; font-style: italic;\">Consejos y técnicas para mejorar tu experiencia en dos ruedas</p>\r\n\r\n<h2>Seguridad en la Carretera</h2>\r\n\r\n<h3>Técnicas de Conducción Defensiva</h3>\r\n<p>La conducción defensiva es crucial para mantenerse seguro en la carretera. Aquí te presentamos algunas técnicas esenciales.</p>\r\n<img src=\"Imagenes/Defensiva.jpg\" alt=\"Motociclista practicando conducción defensiva\">\r\n\r\n<ol>\r\n    <li><strong>Mantén una distancia segura:</strong> Deja al menos 2 segundos de distancia con el vehículo de adelante.</li>\r\n    <li><strong>Escanea constantemente:</strong> Observa el camino, los espejos y los puntos ciegos regularmente.</li>\r\n    <li><strong>Anticípate:</strong> Prevé las acciones de otros conductores y prepárate para reaccionar.</li>\r\n    <li><strong>Sé visible:</strong> Usa ropa reflectante y mantén las luces encendidas, incluso durante el día.</li>\r\n    <li><strong>Evita los puntos ciegos:</strong> Posiciónate donde otros conductores puedan verte fácilmente.</li>\r\n</ol>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Practica la técnica S.I.P.D.E. (Escanear, Identificar, Predecir, Decidir, Ejecutar) para mejorar tu awareness en la carretera.\r\n</div>\r\n\r\n<h3>Manejo en Condiciones Adversas</h3>\r\n<p>El clima y las condiciones de la carretera pueden cambiar rápidamente. Aprende a manejar en situaciones difíciles.</p>\r\n<img src=\"Imagenes/Lluvia.webp\" alt=\"Motociclista conduciendo bajo la lluvia\">\r\n\r\n<h4 style=\"color: white; margin-top: 1.5rem;\">Lluvia:</h4>\r\n<ul>\r\n    <li>Reduce la velocidad y aumenta la distancia de frenado.</li>\r\n    <li>Evita las líneas pintadas y tapas de alcantarilla, son más resbaladizas cuando están mojadas.</li>\r\n    <li>Usa los frenos suavemente para evitar deslizamientos.</li>\r\n    <li>Viste ropa impermeable adecuada.</li>\r\n</ul>\r\n\r\n<h4 style=\"color: white; margin-top: 1.5rem;\">Viento Fuerte:</h4>\r\n<ul>\r\n    <li>Agárrate firmemente al manillar.</li>\r\n    <li>Inclínate ligeramente hacia la dirección del viento.</li>\r\n    <li>Anticipa las ráfagas al pasar vehículos grandes o estructuras.</li>\r\n</ul>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Si las condiciones son demasiado peligrosas, no dudes en detenerte y esperar a que mejoren.\r\n</div>\r\n\r\n<h2>Mantenimiento Básico</h2>\r\n\r\n<h3>Revisión Pre-Viaje</h3>\r\n<p>Una revisión rápida antes de cada viaje puede prevenir problemas y mantener tu moto en óptimas condiciones.</p>\r\n<img src=\"Imagenes/_ee1dfc1c-f401-4b28-add0-05388a170050.jfif\" alt=\"Revisión pre-viaje\">\r\n\r\n<ol>\r\n    <li><strong>Neumáticos:</strong> Verifica la presión y el desgaste.</li>\r\n    <li><strong>Luces:</strong> Asegúrate de que todas las luces funcionen correctamente.</li>\r\n    <li><strong>Frenos:</strong> Comprueba el nivel de líquido y el desgaste de las pastillas.</li>\r\n    <li><strong>Aceite:</strong> Revisa el nivel y busca posibles fugas.</li>\r\n    <li><strong>Cadena:</strong> Verifica la tensión y lubricación.</li>\r\n    <li><strong>Combustible:</strong> Asegúrate de tener suficiente para tu viaje.</li>\r\n</ol>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Crea una lista de verificación y úsala antes de cada viaje para no olvidar ningún punto importante.\r\n</div>\r\n\r\n<h3>Cambio de Aceite</h3>\r\n<p>Cambiar el aceite regularmente es crucial para mantener el motor de tu moto en buen estado.</p>\r\n<img src=\"Imagenes/Cambia-Aceite-Motocicleta.jpg\" alt=\"Cambio de aceite\">\r\n\r\n<ol>\r\n    <li>Calienta el motor por unos minutos para que el aceite fluya mejor.</li>\r\n    <li>Coloca un recipiente debajo del tapón de drenaje.</li>\r\n    <li>Retira el tapón de llenado y el tapón de drenaje.</li>\r\n    <li>Deja que el aceite drene completamente.</li>\r\n    <li>Reemplaza el filtro de aceite si es necesario.</li>\r\n    <li>Vuelve a colocar el tapón de drenaje y llena con aceite nuevo.</li>\r\n    <li>Verifica el nivel con la varilla o mirilla.</li>\r\n</ol>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Consulta el manual de tu moto para conocer el tipo y cantidad de aceite recomendados, así como la frecuencia de cambio.\r\n</div>\r\n\r\n<h2>Técnicas de Conducción Avanzada</h2>\r\n\r\n<h3>Curvas en Carretera</h3>\r\n<p>Dominar las curvas es esencial para disfrutar plenamente de la conducción en moto.</p>\r\n<img src=\"Imagenes/Curva.jpg\" alt=\"Curvas en carretera\">\r\n\r\n<ol>\r\n    <li>Reduce la velocidad antes de entrar en la curva.</li>\r\n    <li>Mira hacia donde quieres ir, no hacia el borde de la carretera.</li>\r\n    <li>Inclina tu cuerpo hacia el interior de la curva.</li>\r\n    <li>Mantén una trayectoria suave y constante.</li>\r\n    <li>Acelera suavemente al salir de la curva.</li>\r\n</ol>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Practica la técnica de contramanillar para un control más preciso en las curvas.\r\n</div>\r\n\r\n<h3>Frenado de Emergencia</h3>\r\n<p>Saber frenar correctamente en una emergencia puede salvar tu vida.</p>\r\n<img src=\"Imagenes/Frenado.jpeg\" alt=\"Frenado de emergencia\">\r\n\r\n<ol>\r\n    <li>Aprieta los frenos progresivamente, no de golpe.</li>\r\n    <li>Usa ambos frenos: 70% delantero, 30% trasero aproximadamente.</li>\r\n    <li>Mantén la moto recta y equilibrada.</li>\r\n    <li>Mira hacia donde quieres ir, no hacia el obstáculo.</li>\r\n    <li>Si tienes ABS, mantén la presión en los frenos.</li>\r\n</ol>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>Consejo Pro:</strong> Practica el frenado de emergencia en un lugar seguro y controlado para mejorar tus reflejos y técnica.\r\n</div>\r\n', '2026-02-22 16:06:52', NULL, 1),
(9, 'Rutas Épicas: Descubre los Mejores Caminos y Destinos para tu Moto', '\r\n<p style=\"font-size: 1.2rem; color: #a78bfa; margin-bottom: 2rem; font-style: italic;\">Prepara tu equipaje, llena el tanque y descubre el mundo. Porque la verdadera aventura comienza donde termina el asfalto conocido.</p>\r\n\r\n<h2>Preparación para el Gran Viaje</h2>\r\n<p>Una ruta épica no comienza al encender el motor, sino desde la planificación. Estar preparado marca la diferencia entre una aventura inolvidable y una mala experiencia a mitad de la nada.</p>\r\n<img src=\"Imagenes/PreparacionRuta.jpg\" alt=\"Motociclista preparando su equipaje para viajar\">\r\n\r\n<h4 style=\"color: white; margin-top: 1.5rem;\">Checklist antes de salir:</h4>\r\n<ul>\r\n    <li><strong>Revisa tu máquina:</strong> Llantas, pastillas de freno, niveles de aceite y kit de arrastre deben estar en óptimas condiciones.</li>\r\n    <li><strong>Planifica pero sé flexible:</strong> Ten una ruta y paradas trazadas, pero deja espacio para explorar si encuentras un paisaje que te guste.</li>\r\n    <li><strong>Clima:</strong> Revisa el pronóstico y empaca ropa térmica y un buen traje impermeable (traje para lluvia).</li>\r\n</ul>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>CONSEJO PRO:</strong> Descarga mapas offline en tu GPS o celular (Google Maps permite descargar zonas). En las mejores rutas de montaña, la señal de internet suele desaparecer.\r\n</div>\r\n\r\n<h2>Tipos de Rutas y Caminos Imperdibles</h2>\r\n\r\n<h3>1. Rutas de Montaña y Curvas Infinitas</h3>\r\n<p>Para los amantes de las motos deportivas, naked y touring, no hay nada como subir un puerto de montaña. El aire frío, el paisaje imponente y la sucesión de curvas cerradas exigen concentración máxima pero entregan la mejor satisfacción.</p>\r\n<img src=\"Imagenes/RutaMontana.jpg\" alt=\"Moto tomando curvas en ruta de montaña\">\r\n<ul>\r\n    <li><strong>Tipo de moto ideal:</strong> Sport, Naked, Sport-Touring.</li>\r\n    <li><strong>Lo que necesitas:</strong> Llantas con buen agarre lateral, frenos recién purgados y mucha técnica de mirada en curva.</li>\r\n</ul>\r\n\r\n<h3>2. Rutas Costeras (El Océano a tu lado)</h3>\r\n<p>Rodar con el mar de fondo, sintiendo la brisa y disfrutando de atardeceres increíbles es una experiencia relajante y visualmente espectacular. Las rutas costeras suelen tener curvas amplias y asfalto más caliente.</p>\r\n<img src=\"Imagenes/RutaCosta.jpg\" alt=\"Motociclista viajando por la costa\">\r\n<ul>\r\n    <li><strong>Tipo de moto ideal:</strong> Cruiser, Custom, Touring, Scooter.</li>\r\n    <li><strong>Cuidado especial:</strong> Atención a los fuertes vientos laterales y la arena que puede haber sobre el asfalto.</li>\r\n</ul>\r\n\r\n<h3>3. Rutas Off-Road y Doble Propósito (Aventura Pura)</h3>\r\n<p>Si tu moto es Adventure o Enduro, el asfalto es solo el inicio. Adentrarse en trochas de tierra, cruzar ríos poco profundos y llegar a pueblos remotos es el pico de la libertad en dos ruedas.</p>\r\n<img src=\"Imagenes/RutaOffroad.jpg\" alt=\"Moto adventure en trocha de tierra\">\r\n<ul>\r\n    <li><strong>Tipo de moto ideal:</strong> Adventure, Dual-Sport, Enduro.</li>\r\n    <li><strong>Destinos recomendados:</strong> Desiertos, zonas de páramo, o antiguos caminos de herradura en las cordilleras.</li>\r\n</ul>\r\n\r\n<div class=\"consejo-box\">\r\n    <strong>CONSEJO PRO:</strong> Si vas a hacer off-road o trocha pesada, NUNCA vayas solo. Viaja con al menos un compañero para ayudarse mutuamente en caso de caídas o atascos en el barro.\r\n</div>\r\n\r\n<h2>Tips de Supervivencia en la Vía</h2>\r\n<p>Sin importar el destino que elijas, estas reglas de oro te mantendrán seguro sumando kilómetros:</p>\r\n<ol>\r\n    <li><strong>Hidratación en movimiento:</strong> Usa un Camelbak o mochila de hidratación para beber agua mientras ruedas. La deshidratación causa fatiga y pérdida de reflejos.</li>\r\n    <li><strong>La regla de las 2 horas:</strong> Detente cada 2 horas o 200 km (lo que ocurra primero) para estirar las piernas, hidratarte y descansar la mente.</li>\r\n    <li><strong>Lleva tu propio taller:</strong> Un kit antipinchazos (mechas/tarugos o parches), inflador portátil, cinta americana (duct tape), amarres plásticos (bridas) y un set de llaves Allen te salvarán de casi cualquier apuro menor.</li>\r\n</ol>\r\n', '2026-02-22 16:41:31', NULL, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `reserva`
--

CREATE TABLE `reserva` (
  `id_reserva` int(11) NOT NULL,
  `fecha_reserva` datetime DEFAULT current_timestamp(),
  `fecha_limite_retiro` datetime DEFAULT NULL,
  `estado` enum('Activa','Retirada','Cancelada') DEFAULT NULL,
  `abono` decimal(12,2) DEFAULT NULL,
  `cliente_id` int(11) DEFAULT NULL,
  `empleado_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `reserva`
--

INSERT INTO `reserva` (`id_reserva`, `fecha_reserva`, `fecha_limite_retiro`, `estado`, `abono`, `cliente_id`, `empleado_id`) VALUES
(1, '2025-11-01 00:00:00', '2025-11-05 00:00:00', 'Retirada', 50000.00, 2, 1),
(2, '2025-11-02 00:00:00', '2025-11-06 00:00:00', 'Activa', 20000.00, 3, 1),
(3, '2025-11-03 00:00:00', '2025-11-07 00:00:00', 'Cancelada', 0.00, 4, 2),
(4, '2025-11-04 00:00:00', '2025-11-08 00:00:00', 'Activa', 100000.00, 5, 2),
(5, '2025-11-05 00:00:00', '2025-11-09 00:00:00', 'Retirada', 50000.00, 6, 1),
(6, '2025-11-06 00:00:00', '2025-11-10 00:00:00', 'Activa', 30000.00, 2, 1),
(7, '2025-11-07 00:00:00', '2025-11-11 00:00:00', 'Activa', 50000.00, 3, 2);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `id_usuario` int(11) NOT NULL,
  `email` varchar(100) NOT NULL,
  `contrasena` varchar(255) NOT NULL,
  `rol` enum('Administrador','Vendedor','Cliente') NOT NULL DEFAULT 'Cliente',
  `estado` enum('Activo','Inactivo') DEFAULT 'Activo',
  `reset_token` varchar(64) DEFAULT NULL,
  `reset_expira` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`id_usuario`, `email`, `contrasena`, `rol`, `estado`, `reset_token`, `reset_expira`) VALUES
(1, 'admin@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(2, 'gerente@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(3, 'sistemas@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(4, 'conta@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(5, 'auditor@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(6, 'socio1@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(7, 'socio2@xtreme.com', '$2y$10$hash...', 'Administrador', 'Activo', NULL, NULL),
(8, 'vendedor1@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(9, 'vendedor2@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(10, 'cajero1@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(11, 'logistica@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(12, 'mostrador@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(13, 'apoyo@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Inactivo', NULL, NULL),
(14, 'practicante@xtreme.com', '$2y$10$hash...', 'Vendedor', 'Activo', NULL, NULL),
(15, 'cliente_mostrador@xtreme.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(16, 'juan.perez@gmail.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(17, 'maria.lopez@hotmail.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(18, 'carlos.rodriguez@yahoo.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(19, 'laura.garcia@gmail.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(20, 'andres.martinez@outlook.com', '$2y$10$hash...', 'Cliente', 'Activo', NULL, NULL),
(21, 'sofia.hernandez@gmail.com', '$2y$10$hash...', 'Cliente', 'Inactivo', NULL, NULL),
(26, 'Cr7@gmail.com', '$2y$10$s3cvCwNc4VC.T7SWaKJYo.GIPIJRLBDDvDfbVESGd4sACpaH6tzcK', 'Cliente', 'Activo', NULL, NULL),
(27, 'Yeison23@gmail.com', '$2y$10$qzfQi3HklN/7rsOPNBzaHu8SgX3QZzG/084jcMvfKUgWOB0NLo4iu', 'Cliente', 'Activo', NULL, NULL),
(28, 'cubillosdeivi.30@gmail.com', '$2y$10$i2hFHbGFu07VSXKpZizCPeMRyXzqyqy2xA/ULfqMGApyhfRBYET/a', 'Cliente', 'Activo', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `valoracion`
--

CREATE TABLE `valoracion` (
  `id_valoracion` int(11) NOT NULL,
  `puntuacion` tinyint(3) UNSIGNED DEFAULT NULL CHECK (`puntuacion` <= 5),
  `opinion` varchar(255) DEFAULT NULL,
  `fecha_valoracion` datetime DEFAULT current_timestamp(),
  `producto_id` int(11) DEFAULT NULL,
  `cliente_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `valoracion`
--

INSERT INTO `valoracion` (`id_valoracion`, `puntuacion`, `opinion`, `fecha_valoracion`, `producto_id`, `cliente_id`) VALUES
(1, 5, 'Excelente casco', '2025-12-05 18:55:03', 1, 2),
(2, 4, 'Buenos guantes', '2025-12-05 18:55:03', 2, 3),
(3, 5, 'Calidad total', '2025-12-05 18:55:03', 3, 4),
(4, 5, 'Muy cómoda', '2025-12-05 18:55:03', 4, 2),
(5, 3, 'Dura poco', '2025-12-05 18:55:03', 5, 5),
(6, 5, 'Sonido perfecto', '2025-12-05 18:55:03', 6, 6),
(7, 4, 'Buen precio', '2025-12-05 18:55:03', 7, 3);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta`
--

CREATE TABLE `venta` (
  `id_venta` int(11) NOT NULL,
  `codigo_venta` varchar(20) DEFAULT NULL,
  `fecha_venta` datetime DEFAULT current_timestamp(),
  `estado` enum('Pendiente','Pagada','Entregada','Cancelada') DEFAULT 'Pendiente',
  `total_venta` decimal(12,2) DEFAULT NULL,
  `cliente_id` int(11) DEFAULT NULL,
  `empleado_id` int(11) DEFAULT NULL,
  `descuento_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `venta`
--

INSERT INTO `venta` (`id_venta`, `codigo_venta`, `fecha_venta`, `estado`, `total_venta`, `cliente_id`, `empleado_id`, `descuento_id`) VALUES
(1, 'VEN-001', '2025-12-05 18:55:03', 'Pagada', 4500000.00, 2, 1, 1),
(2, 'VEN-002', '2025-12-05 18:55:03', 'Pagada', 240000.00, 1, 2, 1),
(3, 'VEN-003', '2025-12-05 18:55:03', 'Pagada', 65000.00, 3, 1, 1),
(4, 'VEN-004', '2025-12-05 18:55:03', 'Pagada', 1080000.00, 4, 2, 3),
(5, 'VEN-005', '2025-12-05 18:55:03', 'Pendiente', 280000.00, 5, 1, 1),
(6, 'VEN-006', '2025-12-05 18:55:03', 'Entregada', 1100000.00, 6, 1, 1),
(7, 'VEN-007', '2025-12-05 18:55:03', 'Cancelada', 250000.00, 2, 2, 1);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_alertastock`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_alertastock` (
`id_producto` int(11)
,`nombrePro` varchar(100)
,`stock_actual` int(11)
,`stock_minimo` int(11)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_reporteventasmensual`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_reporteventasmensual` (
`Anio` int(4)
,`Mes` varchar(9)
,`Cantidad_Ventas` bigint(21)
,`Total_Ingresos` decimal(34,2)
);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `web_banner`
--

CREATE TABLE `web_banner` (
  `id_banner` int(11) NOT NULL,
  `texto_pequeno` varchar(100) DEFAULT NULL,
  `titulo_principal` varchar(100) DEFAULT NULL,
  `titulo_morado` varchar(100) DEFAULT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `texto_boton` varchar(50) DEFAULT NULL,
  `enlace_boton` varchar(255) DEFAULT NULL,
  `url_imagen_fondo` varchar(255) DEFAULT NULL,
  `orden` int(11) DEFAULT 1,
  `activo` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `web_banner`
--

INSERT INTO `web_banner` (`id_banner`, `texto_pequeno`, `titulo_principal`, `titulo_morado`, `descripcion`, `texto_boton`, `enlace_boton`, `url_imagen_fondo`, `orden`, `activo`) VALUES
(1, 'Ingeniería de Precisión', 'VELOCIDAD PURA', 'CONTROL TOTAL', 'Tecnología de carreras adaptada para la calle. Siente la adrenalina con nuestro motor V4.', 'VER MOTOS', NULL, 'Imagenes/Moto_BMW_Banner.jpg', 1, 1),
(2, 'ALPINESTARS 2025', 'NUEVA COLECCION', 'La nueva referencia', '¡Llega la Última Evolución en protección! Explora la Nueva Colección Alpinestars y equipa tu pasión con las innovaciones diseñadas para superar cada límite en el asfalto.', 'VER ROPA', NULL, 'Imagenes/Alpinestars.jpg', 2, 1),
(3, 'Equipamiento de confianza', 'Seguridad', 'Garantizada', 'La élite de la protección. Cascos diseñados y certificados para superar todos los estándares de seguridad.', 'COMPRAR', NULL, 'Imagenes/CascosMotosBanner.jpg', 3, 1),
(4, 'Las guías definitivas de cuidado', 'Guías de máximo', 'rendimiento', 'No necesitas ser un experto. Con nuestras guías rápidas, aprende a extender la vida útil de tu vehículo y a proteger tu inversión fácilmente.', 'VER MÁS', NULL, 'Imagenes/MantenientoBanner.png', 4, 1),
(5, '..', '..', '..', 'asd', 'APROVECHAR', NULL, 'Imagenes/imagen123.png', 5, 0),
(6, 'Explora sin límites. Vívelo todo.', 'Equipo de', 'Exploración', 'Diseñado para soportar lo inesperado. Equipamiento ultra resistente que te da la confiabilidad y el espacio que necesitas para cada travesía épica.', 'EXPLORAR', NULL, 'Imagenes/photo-1558980664-2506fca6bfc2.jpg', 6, 1),
(7, 'Xtreme Motos Presenta', 'Diseño radical\r\n', 'Estilo sin límites', 'Eleva tu experiencia de conducción. Contamos con la selección de accesorios de mayor calidad, diseñados para ofrecerte el rendimiento y el estilo que tu motocicleta merece.', 'VER INTERCOMS', NULL, 'Imagenes/20251121_2137_image.png', 7, 1);

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_alertastock`
--
DROP TABLE IF EXISTS `vw_alertastock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_alertastock`  AS SELECT `producto`.`id_producto` AS `id_producto`, `producto`.`nombrePro` AS `nombrePro`, `producto`.`stock_actual` AS `stock_actual`, `producto`.`stock_minimo` AS `stock_minimo` FROM `producto` WHERE `producto`.`stock_actual` <= `producto`.`stock_minimo` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_reporteventasmensual`
--
DROP TABLE IF EXISTS `vw_reporteventasmensual`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_reporteventasmensual`  AS SELECT year(`venta`.`fecha_venta`) AS `Anio`, monthname(`venta`.`fecha_venta`) AS `Mes`, count(`venta`.`id_venta`) AS `Cantidad_Ventas`, sum(`venta`.`total_venta`) AS `Total_Ingresos` FROM `venta` WHERE `venta`.`estado` = 'Pagada' GROUP BY year(`venta`.`fecha_venta`), month(`venta`.`fecha_venta`) ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `administrador`
--
ALTER TABLE `administrador`
  ADD PRIMARY KEY (`id_administrador`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `categoria`
--
ALTER TABLE `categoria`
  ADD PRIMARY KEY (`id_categoria`);

--
-- Indices de la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD PRIMARY KEY (`id_cliente`),
  ADD UNIQUE KEY `documento_identidad` (`documento_identidadCli`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`),
  ADD KEY `idx_cliente_documento` (`documento_identidadCli`);

--
-- Indices de la tabla `comentario`
--
ALTER TABLE `comentario`
  ADD PRIMARY KEY (`id_comentario`),
  ADD KEY `cliente_id` (`cliente_id`),
  ADD KEY `publicacion_id` (`publicacion_id`);

--
-- Indices de la tabla `descuento`
--
ALTER TABLE `descuento`
  ADD PRIMARY KEY (`id_descuento`);

--
-- Indices de la tabla `detalle_publicacion`
--
ALTER TABLE `detalle_publicacion`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `publicacion_id` (`publicacion_id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indices de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `venta_id` (`venta_id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indices de la tabla `empleado`
--
ALTER TABLE `empleado`
  ADD PRIMARY KEY (`id_empleado`),
  ADD UNIQUE KEY `documento_identidad` (`documento_identidadEmp`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `entrada_mercancia`
--
ALTER TABLE `entrada_mercancia`
  ADD PRIMARY KEY (`id_entrada`),
  ADD KEY `proveedor_id` (`proveedor_id`),
  ADD KEY `producto_id` (`producto_id`);

--
-- Indices de la tabla `factura`
--
ALTER TABLE `factura`
  ADD PRIMARY KEY (`id_factura`),
  ADD UNIQUE KEY `numero_factura` (`numero_factura`),
  ADD UNIQUE KEY `venta_id` (`venta_id`);

--
-- Indices de la tabla `marca`
--
ALTER TABLE `marca`
  ADD PRIMARY KEY (`id_marca`);

--
-- Indices de la tabla `pago`
--
ALTER TABLE `pago`
  ADD PRIMARY KEY (`id_pago`),
  ADD KEY `venta_id` (`venta_id`);

--
-- Indices de la tabla `producto`
--
ALTER TABLE `producto`
  ADD PRIMARY KEY (`id_producto`),
  ADD KEY `marca_id` (`marca_id`),
  ADD KEY `categoria_id` (`categoria_id`),
  ADD KEY `idx_producto_nombre` (`nombrePro`);

--
-- Indices de la tabla `proveedor`
--
ALTER TABLE `proveedor`
  ADD PRIMARY KEY (`id_proveedor`),
  ADD UNIQUE KEY `nit_rut` (`nit_rut`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indices de la tabla `publicacion`
--
ALTER TABLE `publicacion`
  ADD PRIMARY KEY (`id_publicacion`),
  ADD KEY `administrador_id` (`administrador_id`);

--
-- Indices de la tabla `reserva`
--
ALTER TABLE `reserva`
  ADD PRIMARY KEY (`id_reserva`),
  ADD KEY `cliente_id` (`cliente_id`),
  ADD KEY `empleado_id` (`empleado_id`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indices de la tabla `valoracion`
--
ALTER TABLE `valoracion`
  ADD PRIMARY KEY (`id_valoracion`),
  ADD KEY `producto_id` (`producto_id`),
  ADD KEY `cliente_id` (`cliente_id`);

--
-- Indices de la tabla `venta`
--
ALTER TABLE `venta`
  ADD PRIMARY KEY (`id_venta`),
  ADD UNIQUE KEY `codigo_venta` (`codigo_venta`),
  ADD KEY `cliente_id` (`cliente_id`),
  ADD KEY `empleado_id` (`empleado_id`),
  ADD KEY `descuento_id` (`descuento_id`);

--
-- Indices de la tabla `web_banner`
--
ALTER TABLE `web_banner`
  ADD PRIMARY KEY (`id_banner`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `administrador`
--
ALTER TABLE `administrador`
  MODIFY `id_administrador` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `categoria`
--
ALTER TABLE `categoria`
  MODIFY `id_categoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `cliente`
--
ALTER TABLE `cliente`
  MODIFY `id_cliente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `comentario`
--
ALTER TABLE `comentario`
  MODIFY `id_comentario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `descuento`
--
ALTER TABLE `descuento`
  MODIFY `id_descuento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `detalle_publicacion`
--
ALTER TABLE `detalle_publicacion`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `empleado`
--
ALTER TABLE `empleado`
  MODIFY `id_empleado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `entrada_mercancia`
--
ALTER TABLE `entrada_mercancia`
  MODIFY `id_entrada` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `factura`
--
ALTER TABLE `factura`
  MODIFY `id_factura` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `marca`
--
ALTER TABLE `marca`
  MODIFY `id_marca` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `pago`
--
ALTER TABLE `pago`
  MODIFY `id_pago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `producto`
--
ALTER TABLE `producto`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `proveedor`
--
ALTER TABLE `proveedor`
  MODIFY `id_proveedor` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `publicacion`
--
ALTER TABLE `publicacion`
  MODIFY `id_publicacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `reserva`
--
ALTER TABLE `reserva`
  MODIFY `id_reserva` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT de la tabla `valoracion`
--
ALTER TABLE `valoracion`
  MODIFY `id_valoracion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `venta`
--
ALTER TABLE `venta`
  MODIFY `id_venta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `web_banner`
--
ALTER TABLE `web_banner`
  MODIFY `id_banner` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `administrador`
--
ALTER TABLE `administrador`
  ADD CONSTRAINT `administrador_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD CONSTRAINT `cliente_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `comentario`
--
ALTER TABLE `comentario`
  ADD CONSTRAINT `comentario_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `cliente` (`id_cliente`),
  ADD CONSTRAINT `comentario_ibfk_2` FOREIGN KEY (`publicacion_id`) REFERENCES `publicacion` (`id_publicacion`);

--
-- Filtros para la tabla `detalle_publicacion`
--
ALTER TABLE `detalle_publicacion`
  ADD CONSTRAINT `detalle_publicacion_ibfk_1` FOREIGN KEY (`publicacion_id`) REFERENCES `publicacion` (`id_publicacion`),
  ADD CONSTRAINT `detalle_publicacion_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`id_producto`);

--
-- Filtros para la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  ADD CONSTRAINT `detalle_venta_ibfk_1` FOREIGN KEY (`venta_id`) REFERENCES `venta` (`id_venta`),
  ADD CONSTRAINT `detalle_venta_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`id_producto`);

--
-- Filtros para la tabla `empleado`
--
ALTER TABLE `empleado`
  ADD CONSTRAINT `empleado_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `entrada_mercancia`
--
ALTER TABLE `entrada_mercancia`
  ADD CONSTRAINT `entrada_mercancia_ibfk_1` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedor` (`id_proveedor`),
  ADD CONSTRAINT `entrada_mercancia_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`id_producto`);

--
-- Filtros para la tabla `factura`
--
ALTER TABLE `factura`
  ADD CONSTRAINT `factura_ibfk_1` FOREIGN KEY (`venta_id`) REFERENCES `venta` (`id_venta`);

--
-- Filtros para la tabla `pago`
--
ALTER TABLE `pago`
  ADD CONSTRAINT `pago_ibfk_1` FOREIGN KEY (`venta_id`) REFERENCES `venta` (`id_venta`);

--
-- Filtros para la tabla `producto`
--
ALTER TABLE `producto`
  ADD CONSTRAINT `producto_ibfk_1` FOREIGN KEY (`marca_id`) REFERENCES `marca` (`id_marca`),
  ADD CONSTRAINT `producto_ibfk_2` FOREIGN KEY (`categoria_id`) REFERENCES `categoria` (`id_categoria`);

--
-- Filtros para la tabla `publicacion`
--
ALTER TABLE `publicacion`
  ADD CONSTRAINT `publicacion_ibfk_1` FOREIGN KEY (`administrador_id`) REFERENCES `administrador` (`id_administrador`);

--
-- Filtros para la tabla `reserva`
--
ALTER TABLE `reserva`
  ADD CONSTRAINT `reserva_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `cliente` (`id_cliente`),
  ADD CONSTRAINT `reserva_ibfk_2` FOREIGN KEY (`empleado_id`) REFERENCES `empleado` (`id_empleado`);

--
-- Filtros para la tabla `valoracion`
--
ALTER TABLE `valoracion`
  ADD CONSTRAINT `valoracion_ibfk_1` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`id_producto`),
  ADD CONSTRAINT `valoracion_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `cliente` (`id_cliente`);

--
-- Filtros para la tabla `venta`
--
ALTER TABLE `venta`
  ADD CONSTRAINT `venta_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `cliente` (`id_cliente`),
  ADD CONSTRAINT `venta_ibfk_2` FOREIGN KEY (`empleado_id`) REFERENCES `empleado` (`id_empleado`),
  ADD CONSTRAINT `venta_ibfk_3` FOREIGN KEY (`descuento_id`) REFERENCES `descuento` (`id_descuento`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
