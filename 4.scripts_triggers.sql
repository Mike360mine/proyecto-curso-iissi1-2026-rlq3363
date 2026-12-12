DELIMITER //

CREATE OR REPLACE TRIGGER tClientes_disjunta
BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Empleados WHERE usuarioId = NEW.usuarioId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Herencia disjunta: el usuario ya es un empleado';
	END IF;
END //

CREATE OR REPLACE TRIGGER tEmpleados_disjunta
BEFORE INSERT ON Empleados
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Clientes WHERE usuarioId = NEW.usuarioId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Herencia disjunta: el usuario ya es un cliente';
	END IF;
END //

CREATE OR REPLACE TRIGGER tControladores_disjunta
BEFORE INSERT ON Controladores
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Conductores WHERE empleadoId = NEW.empleadoId)
		OR EXISTS (SELECT 1 FROM Administradores WHERE empleadoId = NEW.empleadoId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Herencia disjunta: el empleado ya es conductor o administrador';
	END IF;
END //

CREATE OR REPLACE TRIGGER tConductores_disjunta
BEFORE INSERT ON Conductores
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Controladores WHERE empleadoId = NEW.empleadoId)
		OR EXISTS (SELECT 1 FROM Administradores WHERE empleadoId = NEW.empleadoId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Herencia disjunta: el empleado ya es controlador o administrador';
	END IF;
END //

CREATE OR REPLACE TRIGGER tAdministradores_disjunta
BEFORE INSERT ON Administradores
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Controladores WHERE empleadoId = NEW.empleadoId)
		OR EXISTS (SELECT 1 FROM Conductores WHERE empleadoId = NEW.empleadoId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Herencia disjunta: el empleado ya es controlador o conductor';
	END IF;
END //

CREATE OR REPLACE TRIGGER tClientes_validar_bi
BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
	DECLARE v_edad INT;
	IF NEW.fechaRegistro > CURDATE() THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.12: la fecha de registro no puede ser posterior a hoy';
	END IF;
	SELECT fEdad(fechaNacimiento, CURDATE()) INTO v_edad FROM Usuarios WHERE id = NEW.usuarioId;
	IF NEW.tarifa = 'JUBILADO' AND v_edad < 65 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.06: la tarifa JUBILADO exige al menos 65 años';
	END IF;
	IF NEW.tarifa = 'INFANTIL' AND v_edad >= 12 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.06: la tarifa INFANTIL exige menos de 12 años';
	END IF;
END //

CREATE OR REPLACE TRIGGER tClientes_validar_bu
BEFORE UPDATE ON Clientes
FOR EACH ROW
BEGIN
	DECLARE v_edad INT;
	IF NEW.fechaRegistro > CURDATE() THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.12: la fecha de registro no puede ser posterior a hoy';
	END IF;
	SELECT fEdad(fechaNacimiento, CURDATE()) INTO v_edad FROM Usuarios WHERE id = NEW.usuarioId;
	IF NEW.tarifa = 'JUBILADO' AND v_edad < 65 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.06: la tarifa JUBILADO exige al menos 65 años';
	END IF;
	IF NEW.tarifa = 'INFANTIL' AND v_edad >= 12 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.06: la tarifa INFANTIL exige menos de 12 años';
	END IF;
END //

CREATE OR REPLACE TRIGGER tConductoresLineas_habilitacion
BEFORE INSERT ON ConductoresLineas
FOR EACH ROW
BEGIN
	IF (SELECT habilitacion FROM Conductores WHERE id = NEW.conductorId)
		<> (SELECT tipo FROM Lineas WHERE id = NEW.lineaId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.01: el conductor no está habilitado para el tipo de la línea';
	END IF;
END //

CREATE OR REPLACE TRIGGER tParadas_validar_bi
BEFORE INSERT ON Paradas
FOR EACH ROW
BEGIN
	DECLARE v_tipoLinea VARCHAR(10);
	DECLARE v_tipoEstacion VARCHAR(10);
	DECLARE v_maxOrden INT;
	DECLARE v_minutosPrev INT;
	DECLARE v_kmPrev DECIMAL(10,2);

	SELECT tipo INTO v_tipoLinea FROM Lineas WHERE id = NEW.lineaId;
	SELECT tipo INTO v_tipoEstacion FROM Estaciones WHERE id = NEW.estacionId;

	IF v_tipoEstacion <> 'INTERMODAL' AND v_tipoEstacion <> v_tipoLinea THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.11: el tipo de la estación no es compatible con el de la línea';
	END IF;

	SELECT COALESCE(MAX(orden), 0) INTO v_maxOrden FROM Paradas WHERE lineaId = NEW.lineaId;
	IF NEW.orden <> v_maxOrden + 1 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.14: el orden de las paradas debe ser consecutivo empezando en 1';
	END IF;

	IF v_maxOrden > 0 THEN
		SELECT minutosDesdeOrigen, kmDesdeOrigen INTO v_minutosPrev, v_kmPrev
		FROM Paradas WHERE lineaId = NEW.lineaId AND orden = v_maxOrden;
		IF NEW.minutosDesdeOrigen <= v_minutosPrev OR NEW.kmDesdeOrigen <= v_kmPrev THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.14: los minutos y los km deben crecer con el orden de las paradas';
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER tViajes_validar_bi
BEFORE INSERT ON Viajes
FOR EACH ROW
BEGIN
	DECLARE v_error VARCHAR(200);
	SET v_error = fErrorViaje(NULL, NEW.lineaId, NEW.vehiculoId, NEW.conductorId,
		NEW.fechaHoraSalida, NEW.fechaHoraLlegadaPrevista, TRUE);
	IF v_error IS NOT NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error;
	END IF;
END //

CREATE OR REPLACE TRIGGER tViajes_validar_bu
BEFORE UPDATE ON Viajes
FOR EACH ROW
BEGIN
	DECLARE v_error VARCHAR(200);
	IF OLD.estado = 'FINALIZADO' AND NEW.estado = 'CANCELADO' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.07: un viaje FINALIZADO no puede cancelarse';
	END IF;
	IF NEW.estado <> 'CANCELADO' AND (
		NEW.lineaId <> OLD.lineaId OR NEW.vehiculoId <> OLD.vehiculoId
		OR NEW.conductorId <> OLD.conductorId
		OR NEW.fechaHoraSalida <> OLD.fechaHoraSalida
		OR NEW.fechaHoraLlegadaPrevista <> OLD.fechaHoraLlegadaPrevista) THEN
		SET v_error = fErrorViaje(NEW.id, NEW.lineaId, NEW.vehiculoId, NEW.conductorId,
			NEW.fechaHoraSalida, NEW.fechaHoraLlegadaPrevista, NEW.vehiculoId <> OLD.vehiculoId);
		IF v_error IS NOT NULL THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_error;
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER tViajes_anularBilletes_au
AFTER UPDATE ON Viajes
FOR EACH ROW
BEGIN
	IF NEW.estado = 'CANCELADO' AND OLD.estado <> 'CANCELADO' THEN
		UPDATE Billetes SET estado = 'ANULADO'
		WHERE viajeId = NEW.id AND estado = 'VALIDO';
	END IF;
END //

CREATE OR REPLACE TRIGGER tBilletes_validar_bi
BEFORE INSERT ON Billetes
FOR EACH ROW
BEGIN
	DECLARE v_estadoViaje VARCHAR(15);
	DECLARE v_salida DATETIME;
	DECLARE v_lineaId INT;
	DECLARE v_lineaOrigen INT;
	DECLARE v_lineaDestino INT;
	DECLARE v_ordenOrigen INT;
	DECLARE v_ordenDestino INT;

	SELECT estado, fechaHoraSalida, lineaId INTO v_estadoViaje, v_salida, v_lineaId
	FROM Viajes WHERE id = NEW.viajeId;
	SELECT lineaId, orden INTO v_lineaOrigen, v_ordenOrigen FROM Paradas WHERE id = NEW.paradaOrigenId;
	SELECT lineaId, orden INTO v_lineaDestino, v_ordenDestino FROM Paradas WHERE id = NEW.paradaDestinoId;

	IF v_estadoViaje <> 'PROGRAMADO' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.05: solo se venden billetes de viajes PROGRAMADOS';
	END IF;
	IF NEW.fechaHoraCompra >= v_salida THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.05: el billete debe comprarse antes de la salida del viaje';
	END IF;
	IF v_lineaOrigen <> v_lineaId OR v_lineaDestino <> v_lineaId THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.05: las paradas no pertenecen a la línea del viaje';
	END IF;
	IF v_ordenOrigen >= v_ordenDestino THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.05: la parada de origen debe ir antes que la de destino';
	END IF;

	IF NEW.estado = 'VALIDO' THEN
		IF fPlazasLibres(NEW.viajeId) <= 0 THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.04: el viaje no tiene plazas libres';
		END IF;
		IF NEW.asiento IS NOT NULL AND EXISTS (
			SELECT 1 FROM Billetes WHERE viajeId = NEW.viajeId
			AND asiento = NEW.asiento AND estado = 'VALIDO') THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.04: el asiento ya está ocupado en este viaje';
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER tBilletes_precio_bi
BEFORE INSERT ON Billetes
FOR EACH ROW FOLLOWS tBilletes_validar_bi
BEGIN
	SET NEW.tarifa = (SELECT tarifa FROM Clientes WHERE id = NEW.clienteId);
	SET NEW.precio = fPrecioBillete(NEW.viajeId, NEW.paradaOrigenId, NEW.paradaDestinoId, NEW.tarifa);
END //

CREATE OR REPLACE TRIGGER tBilletes_validar_bu
BEFORE UPDATE ON Billetes
FOR EACH ROW
BEGIN
	IF NEW.tarifa <> OLD.tarifa OR NEW.precio <> OLD.precio THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.06: la tarifa y el precio de un billete no se pueden modificar';
	END IF;
	IF NEW.estado = 'VALIDO' AND OLD.estado <> 'VALIDO' AND fPlazasLibres(NEW.viajeId) <= 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.04: el viaje no tiene plazas libres';
	END IF;
	IF NEW.estado = 'VALIDO' AND NEW.asiento IS NOT NULL
		AND (NEW.asiento <> COALESCE(OLD.asiento, -1) OR OLD.estado <> 'VALIDO')
		AND EXISTS (SELECT 1 FROM Billetes WHERE viajeId = NEW.viajeId AND asiento = NEW.asiento
			AND estado = 'VALIDO' AND id <> NEW.id) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.04: el asiento ya está ocupado en este viaje';
	END IF;
END //

CREATE OR REPLACE TRIGGER tPasosEstacion_validar_bi
BEFORE INSERT ON PasosEstacion
FOR EACH ROW
BEGIN
	IF NOT fViajePasaPorEstacion(NEW.viajeId, NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.15: la estación no es una parada de la línea del viaje';
	END IF;
	IF NEW.anden > (SELECT numeroAndenes FROM Estaciones WHERE id = NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.15: el andén no existe en la estación';
	END IF;
	IF NEW.controladorId IS NOT NULL AND
		(SELECT centralId FROM Controladores WHERE id = NEW.controladorId)
		<> (SELECT centralId FROM Estaciones WHERE id = NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.08: la estación no está supervisada por la central del controlador';
	END IF;
END //

CREATE OR REPLACE TRIGGER tPasosEstacion_validar_bu
BEFORE UPDATE ON PasosEstacion
FOR EACH ROW
BEGIN
	IF NEW.viajeId <> OLD.viajeId OR NEW.estacionId <> OLD.estacionId THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.15: no se puede cambiar el viaje ni la estación de un paso';
	END IF;
	IF NEW.anden > (SELECT numeroAndenes FROM Estaciones WHERE id = NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.15: el andén no existe en la estación';
	END IF;
	IF NEW.controladorId IS NOT NULL AND
		(SELECT centralId FROM Controladores WHERE id = NEW.controladorId)
		<> (SELECT centralId FROM Estaciones WHERE id = NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.08: la estación no está supervisada por la central del controlador';
	END IF;
END //

CREATE OR REPLACE TRIGGER tPasosEstacion_retraso_au
AFTER UPDATE ON PasosEstacion
FOR EACH ROW
BEGIN
	DECLARE v_retraso INT;
	DECLARE v_incidenciaId INT;
	IF OLD.fechaHoraReal IS NULL AND NEW.fechaHoraReal IS NOT NULL THEN
		SET v_retraso = TIMESTAMPDIFF(MINUTE, fHoraPrevistaPaso(NEW.viajeId, NEW.estacionId), NEW.fechaHoraReal);
		IF v_retraso > 15 THEN
			INSERT INTO Incidencias (fechaHora, tipo, gravedad, descripcion, resuelta, controladorId, estacionId)
			VALUES (NEW.fechaHoraReal, 'RETRASO', 'LEVE', CONCAT('Retraso automático de ', v_retraso, ' minutos'),
				FALSE, NEW.controladorId, NEW.estacionId);
			SET v_incidenciaId = LAST_INSERT_ID();
			INSERT INTO IncidenciasViajes (incidenciaId, viajeId) VALUES (v_incidenciaId, NEW.viajeId);
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER tPasosEstacion_retraso_ai
AFTER INSERT ON PasosEstacion
FOR EACH ROW
BEGIN
	DECLARE v_retraso INT;
	DECLARE v_incidenciaId INT;
	IF NEW.fechaHoraReal IS NOT NULL THEN
		SET v_retraso = TIMESTAMPDIFF(MINUTE, fHoraPrevistaPaso(NEW.viajeId, NEW.estacionId), NEW.fechaHoraReal);
		IF v_retraso > 15 THEN
			INSERT INTO Incidencias (fechaHora, tipo, gravedad, descripcion, resuelta, controladorId, estacionId)
			VALUES (NEW.fechaHoraReal, 'RETRASO', 'LEVE', CONCAT('Retraso automático de ', v_retraso, ' minutos'),
				FALSE, NEW.controladorId, NEW.estacionId);
			SET v_incidenciaId = LAST_INSERT_ID();
			INSERT INTO IncidenciasViajes (incidenciaId, viajeId) VALUES (v_incidenciaId, NEW.viajeId);
		END IF;
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidencias_validar_bi
BEFORE INSERT ON Incidencias
FOR EACH ROW
BEGIN
	IF NEW.estacionId IS NOT NULL AND
		(SELECT centralId FROM Controladores WHERE id = NEW.controladorId)
		<> (SELECT centralId FROM Estaciones WHERE id = NEW.estacionId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.08: la estación no está supervisada por la central del controlador';
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidencias_validar_bu
BEFORE UPDATE ON Incidencias
FOR EACH ROW
BEGIN
	IF OLD.resuelta AND NOT NEW.resuelta THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.16: una incidencia resuelta no puede volver a marcarse como no resuelta';
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidencias_resolver_au
AFTER UPDATE ON Incidencias
FOR EACH ROW
BEGIN
	IF NEW.tipo = 'AVERIA' AND NEW.resuelta AND NOT OLD.resuelta THEN
		UPDATE Vehiculos SET estado = 'OPERATIVO'
		WHERE estado = 'AVERIADO'
			AND id IN (SELECT vehiculoId FROM IncidenciasVehiculos WHERE incidenciaId = NEW.id);
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidenciasViajes_validar_bi
BEFORE INSERT ON IncidenciasViajes
FOR EACH ROW
BEGIN
	DECLARE v_centralId INT;
	DECLARE v_estacionId INT;
	SELECT c.centralId, i.estacionId INTO v_centralId, v_estacionId
	FROM Incidencias i
	JOIN Controladores c ON c.id = i.controladorId
	WHERE i.id = NEW.incidenciaId;

	IF NOT fViajePasaPorCentral(NEW.viajeId, v_centralId) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.08: el viaje no pasa por ninguna estación de la central del controlador';
	END IF;

	IF v_estacionId IS NOT NULL
		AND NOT fViajePasaPorEstacion(NEW.viajeId, v_estacionId)
		AND NOT EXISTS (SELECT 1 FROM IncidenciasViajes iv
			WHERE iv.incidenciaId = NEW.incidenciaId
			AND fViajePasaPorEstacion(iv.viajeId, v_estacionId)) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.16: ninguno de los viajes de la incidencia pasa por su estación';
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidenciasViajes_minimo_bd
BEFORE DELETE ON IncidenciasViajes
FOR EACH ROW
BEGIN
	IF (SELECT COUNT(*) FROM IncidenciasViajes WHERE incidenciaId = OLD.incidenciaId) <= 1 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN.16: una incidencia debe afectar al menos a un viaje';
	END IF;
END //

CREATE OR REPLACE TRIGGER tIncidenciasVehiculos_averia_ai
AFTER INSERT ON IncidenciasVehiculos
FOR EACH ROW
BEGIN
	IF EXISTS (SELECT 1 FROM Incidencias WHERE id = NEW.incidenciaId AND tipo = 'AVERIA' AND NOT resuelta) THEN
		UPDATE Vehiculos SET estado = 'AVERIADO' WHERE id = NEW.vehiculoId;
	END IF;
END //

DELIMITER ;
