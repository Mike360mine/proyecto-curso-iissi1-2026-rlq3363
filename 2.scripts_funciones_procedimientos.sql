DELIMITER //

CREATE OR REPLACE FUNCTION fEdad(p_fechaNacimiento DATE, p_fecha DATE)
RETURNS INT DETERMINISTIC
BEGIN
	RETURN TIMESTAMPDIFF(YEAR, p_fechaNacimiento, p_fecha);
END //

CREATE OR REPLACE FUNCTION fDescuentoTarifa(p_tarifa VARCHAR(20))
RETURNS DECIMAL(3,2) DETERMINISTIC
BEGIN
	RETURN CASE p_tarifa
		WHEN 'ESTUDIANTE' THEN 0.20
		WHEN 'JUBILADO' THEN 0.30
		WHEN 'INFANTIL' THEN 0.50
		ELSE 0.00
	END;
END //

CREATE OR REPLACE FUNCTION fPrecioBillete(p_viajeId INT, p_origenId INT, p_destinoId INT, p_tarifa VARCHAR(20))
RETURNS DECIMAL(7,2) READS SQL DATA
BEGIN
	DECLARE v_precioKm DECIMAL(6,3);
	DECLARE v_kmOrigen DECIMAL(10,2);
	DECLARE v_kmDestino DECIMAL(10,2);

	SELECT l.precioPorKm INTO v_precioKm
	FROM Viajes v
	JOIN Lineas l ON l.id = v.lineaId
	WHERE v.id = p_viajeId;

	SELECT kmDesdeOrigen INTO v_kmOrigen FROM Paradas WHERE id = p_origenId;
	SELECT kmDesdeOrigen INTO v_kmDestino FROM Paradas WHERE id = p_destinoId;

	RETURN ROUND(v_precioKm * (v_kmDestino - v_kmOrigen) * (1 - fDescuentoTarifa(p_tarifa)), 2);
END //

CREATE OR REPLACE FUNCTION fHoraPrevistaPaso(p_viajeId INT, p_estacionId INT)
RETURNS DATETIME READS SQL DATA
BEGIN
	DECLARE v_prevista DATETIME;
	SELECT v.fechaHoraSalida + INTERVAL p.minutosDesdeOrigen MINUTE INTO v_prevista
	FROM Viajes v
	JOIN Paradas p ON p.lineaId = v.lineaId AND p.estacionId = p_estacionId
	WHERE v.id = p_viajeId;
	RETURN v_prevista;
END //

CREATE OR REPLACE FUNCTION fRetrasoPaso(p_pasoId INT)
RETURNS INT READS SQL DATA
BEGIN
	DECLARE v_real DATETIME;
	DECLARE v_viajeId INT;
	DECLARE v_estacionId INT;
	SELECT fechaHoraReal, viajeId, estacionId INTO v_real, v_viajeId, v_estacionId
	FROM PasosEstacion WHERE id = p_pasoId;
	IF v_real IS NULL THEN
		RETURN NULL;
	END IF;
	RETURN TIMESTAMPDIFF(MINUTE, fHoraPrevistaPaso(v_viajeId, v_estacionId), v_real);
END //

CREATE OR REPLACE FUNCTION fPlazasLibres(p_viajeId INT)
RETURNS INT READS SQL DATA
BEGIN
	DECLARE v_capacidad INT;
	DECLARE v_vendidos INT;
	SELECT ve.capacidad INTO v_capacidad
	FROM Viajes v
	JOIN Vehiculos ve ON ve.id = v.vehiculoId
	WHERE v.id = p_viajeId;
	SELECT COUNT(*) INTO v_vendidos
	FROM Billetes WHERE viajeId = p_viajeId AND estado = 'VALIDO';
	RETURN v_capacidad - v_vendidos;
END //

CREATE OR REPLACE FUNCTION fViajePasaPorCentral(p_viajeId INT, p_centralId INT)
RETURNS BOOLEAN READS SQL DATA
BEGIN
	RETURN EXISTS (
		SELECT 1
		FROM Viajes v
		JOIN Paradas p ON p.lineaId = v.lineaId
		JOIN Estaciones e ON e.id = p.estacionId
		WHERE v.id = p_viajeId AND e.centralId = p_centralId);
END //

CREATE OR REPLACE FUNCTION fViajePasaPorEstacion(p_viajeId INT, p_estacionId INT)
RETURNS BOOLEAN READS SQL DATA
BEGIN
	RETURN EXISTS (
		SELECT 1
		FROM Viajes v
		JOIN Paradas p ON p.lineaId = v.lineaId
		WHERE v.id = p_viajeId AND p.estacionId = p_estacionId);
END //

CREATE OR REPLACE FUNCTION fErrorViaje(p_viajeId INT, p_lineaId INT, p_vehiculoId INT, p_conductorId INT,
	p_salida DATETIME, p_llegada DATETIME, p_comprobarEstadoVehiculo BOOLEAN)
RETURNS VARCHAR(200) READS SQL DATA
BEGIN
	DECLARE v_tipoLinea VARCHAR(10);
	DECLARE v_activa BOOLEAN;
	DECLARE v_tipoVehiculo VARCHAR(10);
	DECLARE v_estadoVehiculo VARCHAR(20);
	DECLARE v_habilitacion VARCHAR(10);
	DECLARE v_caducidad DATE;
	DECLARE v_nacimiento DATE;

	SELECT tipo, activa INTO v_tipoLinea, v_activa FROM Lineas WHERE id = p_lineaId;
	SELECT tipo, estado INTO v_tipoVehiculo, v_estadoVehiculo FROM Vehiculos WHERE id = p_vehiculoId;
	SELECT c.habilitacion, c.fechaCaducidadLicencia, u.fechaNacimiento
		INTO v_habilitacion, v_caducidad, v_nacimiento
	FROM Conductores c
	JOIN Empleados e ON e.id = c.empleadoId
	JOIN Usuarios u ON u.id = e.usuarioId
	WHERE c.id = p_conductorId;

	IF NOT v_activa THEN
		RETURN 'RN.14: no se pueden programar viajes en una línea inactiva';
	END IF;
	IF v_tipoVehiculo <> v_tipoLinea THEN
		RETURN 'RN.02: el vehículo no es del mismo tipo que la línea';
	END IF;
	IF p_comprobarEstadoVehiculo AND v_estadoVehiculo <> 'OPERATIVO' THEN
		RETURN 'RN.02: el vehículo no está OPERATIVO';
	END IF;
	IF v_habilitacion <> v_tipoLinea THEN
		RETURN 'RN.01: la habilitación del conductor no coincide con el tipo de la línea';
	END IF;
	IF NOT EXISTS (SELECT 1 FROM ConductoresLineas WHERE conductorId = p_conductorId AND lineaId = p_lineaId) THEN
		RETURN 'RN.01: el conductor no está asignado a la línea del viaje';
	END IF;
	IF v_caducidad < DATE(p_salida) THEN
		RETURN 'RN.01: la licencia del conductor no está en vigor en la fecha del viaje';
	END IF;
	IF fEdad(v_nacimiento, DATE(p_salida)) < 21 THEN
		RETURN 'RN.01: el conductor debe tener al menos 21 años';
	END IF;
	IF EXISTS (SELECT 1 FROM Viajes
		WHERE (p_viajeId IS NULL OR id <> p_viajeId)
			AND estado <> 'CANCELADO'
			AND conductorId = p_conductorId
			AND fechaHoraSalida < p_llegada AND fechaHoraLlegadaPrevista > p_salida) THEN
		RETURN 'RN.03: el conductor ya tiene un viaje que se solapa';
	END IF;
	IF EXISTS (SELECT 1 FROM Viajes
		WHERE (p_viajeId IS NULL OR id <> p_viajeId)
			AND estado <> 'CANCELADO'
			AND vehiculoId = p_vehiculoId
			AND fechaHoraSalida < p_llegada AND fechaHoraLlegadaPrevista > p_salida) THEN
		RETURN 'RN.03: el vehículo ya tiene un viaje que se solapa';
	END IF;
	RETURN NULL;
END //

CREATE OR REPLACE PROCEDURE pInsertarCliente(
	IN p_dni VARCHAR(9), IN p_nombre VARCHAR(64), IN p_apellido1 VARCHAR(64), IN p_apellido2 VARCHAR(64),
	IN p_fechaNacimiento DATE, IN p_telefono VARCHAR(15), IN p_email VARCHAR(128),
	IN p_contraseña VARCHAR(255), IN p_nombreUsuario VARCHAR(32),
	IN p_fechaRegistro DATE, IN p_tarifa VARCHAR(20), OUT p_clienteId INT)
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
	INSERT INTO Usuarios (dni, nombre, apellido1, apellido2, fechaNacimiento, telefono, email, contraseña, nombreUsuario)
	VALUES (p_dni, p_nombre, p_apellido1, p_apellido2, p_fechaNacimiento, p_telefono, p_email, p_contraseña, p_nombreUsuario);
	INSERT INTO Clientes (usuarioId, fechaRegistro, tarifa)
	VALUES (LAST_INSERT_ID(), p_fechaRegistro, p_tarifa);
	SET p_clienteId = LAST_INSERT_ID();
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pInsertarEmpleadoBase(
	IN p_dni VARCHAR(9), IN p_nombre VARCHAR(64), IN p_apellido1 VARCHAR(64), IN p_apellido2 VARCHAR(64),
	IN p_fechaNacimiento DATE, IN p_telefono VARCHAR(15), IN p_email VARCHAR(128),
	IN p_contraseña VARCHAR(255), IN p_nombreUsuario VARCHAR(32),
	IN p_numeroEmpleado VARCHAR(10), IN p_fechaIngreso DATE, IN p_salario DECIMAL(10,2),
	OUT p_empleadoId INT)
BEGIN
	INSERT INTO Usuarios (dni, nombre, apellido1, apellido2, fechaNacimiento, telefono, email, contraseña, nombreUsuario)
	VALUES (p_dni, p_nombre, p_apellido1, p_apellido2, p_fechaNacimiento, p_telefono, p_email, p_contraseña, p_nombreUsuario);
	INSERT INTO Empleados (usuarioId, numeroEmpleado, fechaIngreso, salario)
	VALUES (LAST_INSERT_ID(), p_numeroEmpleado, p_fechaIngreso, p_salario);
	SET p_empleadoId = LAST_INSERT_ID();
END //

CREATE OR REPLACE PROCEDURE pInsertarControlador(
	IN p_dni VARCHAR(9), IN p_nombre VARCHAR(64), IN p_apellido1 VARCHAR(64), IN p_apellido2 VARCHAR(64),
	IN p_fechaNacimiento DATE, IN p_telefono VARCHAR(15), IN p_email VARCHAR(128),
	IN p_contraseña VARCHAR(255), IN p_nombreUsuario VARCHAR(32),
	IN p_numeroEmpleado VARCHAR(10), IN p_fechaIngreso DATE, IN p_salario DECIMAL(10,2),
	IN p_turno VARCHAR(10), IN p_centralId INT, OUT p_controladorId INT)
BEGIN
	DECLARE v_empleadoId INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
	CALL pInsertarEmpleadoBase(p_dni, p_nombre, p_apellido1, p_apellido2, p_fechaNacimiento, p_telefono,
		p_email, p_contraseña, p_nombreUsuario, p_numeroEmpleado, p_fechaIngreso, p_salario, v_empleadoId);
	INSERT INTO Controladores (empleadoId, turno, centralId) VALUES (v_empleadoId, p_turno, p_centralId);
	SET p_controladorId = LAST_INSERT_ID();
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pInsertarConductor(
	IN p_dni VARCHAR(9), IN p_nombre VARCHAR(64), IN p_apellido1 VARCHAR(64), IN p_apellido2 VARCHAR(64),
	IN p_fechaNacimiento DATE, IN p_telefono VARCHAR(15), IN p_email VARCHAR(128),
	IN p_contraseña VARCHAR(255), IN p_nombreUsuario VARCHAR(32),
	IN p_numeroEmpleado VARCHAR(10), IN p_fechaIngreso DATE, IN p_salario DECIMAL(10,2),
	IN p_numeroLicencia VARCHAR(15), IN p_habilitacion VARCHAR(10), IN p_fechaCaducidadLicencia DATE,
	OUT p_conductorId INT)
BEGIN
	DECLARE v_empleadoId INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
	CALL pInsertarEmpleadoBase(p_dni, p_nombre, p_apellido1, p_apellido2, p_fechaNacimiento, p_telefono,
		p_email, p_contraseña, p_nombreUsuario, p_numeroEmpleado, p_fechaIngreso, p_salario, v_empleadoId);
	INSERT INTO Conductores (empleadoId, numeroLicencia, habilitacion, fechaCaducidadLicencia)
	VALUES (v_empleadoId, p_numeroLicencia, p_habilitacion, p_fechaCaducidadLicencia);
	SET p_conductorId = LAST_INSERT_ID();
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pInsertarAdministrador(
	IN p_dni VARCHAR(9), IN p_nombre VARCHAR(64), IN p_apellido1 VARCHAR(64), IN p_apellido2 VARCHAR(64),
	IN p_fechaNacimiento DATE, IN p_telefono VARCHAR(15), IN p_email VARCHAR(128),
	IN p_contraseña VARCHAR(255), IN p_nombreUsuario VARCHAR(32),
	IN p_numeroEmpleado VARCHAR(10), IN p_fechaIngreso DATE, IN p_salario DECIMAL(10,2),
	IN p_departamento VARCHAR(64), OUT p_administradorId INT)
BEGIN
	DECLARE v_empleadoId INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
	CALL pInsertarEmpleadoBase(p_dni, p_nombre, p_apellido1, p_apellido2, p_fechaNacimiento, p_telefono,
		p_email, p_contraseña, p_nombreUsuario, p_numeroEmpleado, p_fechaIngreso, p_salario, v_empleadoId);
	INSERT INTO Administradores (empleadoId, departamento) VALUES (v_empleadoId, p_departamento);
	SET p_administradorId = LAST_INSERT_ID();
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pProgramarViaje(
	IN p_codigo VARCHAR(10), IN p_fechaHoraSalida DATETIME, IN p_fechaHoraLlegadaPrevista DATETIME,
	IN p_lineaId INT, IN p_vehiculoId INT, IN p_conductorId INT, OUT p_viajeId INT)
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
	INSERT INTO Viajes (codigo, fechaHoraSalida, fechaHoraLlegadaPrevista, estado, lineaId, vehiculoId, conductorId)
	VALUES (p_codigo, p_fechaHoraSalida, p_fechaHoraLlegadaPrevista, 'PROGRAMADO', p_lineaId, p_vehiculoId, p_conductorId);
	SET p_viajeId = LAST_INSERT_ID();
	INSERT INTO PasosEstacion (fechaHoraReal, anden, viajeId, estacionId, controladorId)
	SELECT NULL, 1, p_viajeId, p.estacionId, NULL
	FROM Paradas p
	WHERE p.lineaId = p_lineaId
	ORDER BY p.orden;
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pComprarBillete(
	IN p_clienteId INT, IN p_viajeId INT, IN p_origenId INT, IN p_destinoId INT,
	IN p_metodoPago VARCHAR(10), IN p_asiento INT, IN p_fechaHoraCompra DATETIME)
BEGIN
	DECLARE v_siguiente INT;
	SELECT COALESCE(MAX(id), 0) + 1 INTO v_siguiente FROM Billetes;
	INSERT INTO Billetes (codigo, fechaHoraCompra, asiento, metodoPago, tarifa, precio, estado,
		clienteId, viajeId, paradaOrigenId, paradaDestinoId)
	VALUES (CONCAT('B-', LPAD(v_siguiente, 6, '0')), p_fechaHoraCompra, p_asiento, p_metodoPago,
		'GENERAL', 0, 'VALIDO', p_clienteId, p_viajeId, p_origenId, p_destinoId);
END //

CREATE OR REPLACE PROCEDURE pRegistrarPaso(
	IN p_viajeId INT, IN p_estacionId INT, IN p_fechaHoraReal DATETIME, IN p_anden INT, IN p_controladorId INT)
BEGIN
	IF NOT EXISTS (SELECT 1 FROM PasosEstacion WHERE viajeId = p_viajeId AND estacionId = p_estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.15: la estación no es una parada de la línea del viaje';
	END IF;
	UPDATE PasosEstacion
	SET fechaHoraReal = p_fechaHoraReal, anden = p_anden, controladorId = p_controladorId
	WHERE viajeId = p_viajeId AND estacionId = p_estacionId;
END //

CREATE OR REPLACE PROCEDURE pRegistrarIncidencia(
	IN p_fechaHora DATETIME, IN p_tipo VARCHAR(15), IN p_gravedad VARCHAR(10), IN p_descripcion VARCHAR(500),
	IN p_controladorId INT, IN p_estacionId INT, IN p_viajeId INT, IN p_vehiculoId INT, OUT p_incidenciaId INT)
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	IF p_viajeId IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.16: una incidencia debe afectar al menos a un viaje';
	END IF;
	START TRANSACTION;
	INSERT INTO Incidencias (fechaHora, tipo, gravedad, descripcion, resuelta, controladorId, estacionId)
	VALUES (p_fechaHora, p_tipo, p_gravedad, p_descripcion, FALSE, p_controladorId, p_estacionId);
	SET p_incidenciaId = LAST_INSERT_ID();
	INSERT INTO IncidenciasViajes (incidenciaId, viajeId) VALUES (p_incidenciaId, p_viajeId);
	IF p_vehiculoId IS NOT NULL THEN
		INSERT INTO IncidenciasVehiculos (incidenciaId, vehiculoId) VALUES (p_incidenciaId, p_vehiculoId);
	END IF;
	COMMIT;
END //

CREATE OR REPLACE PROCEDURE pResolverIncidencia(IN p_incidenciaId INT)
BEGIN
	UPDATE Incidencias SET resuelta = TRUE WHERE id = p_incidenciaId;
END //

CREATE OR REPLACE PROCEDURE pCancelarViaje(IN p_viajeId INT)
BEGIN
	UPDATE Viajes SET estado = 'CANCELADO' WHERE id = p_viajeId;
END //

DELIMITER ;
