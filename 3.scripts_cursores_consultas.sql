CREATE OR REPLACE VIEW vPasosEstacion AS
SELECT p.id, p.viajeId, p.estacionId, p.controladorId, p.anden,
	   fHoraPrevistaPaso(p.viajeId, p.estacionId) AS fechaHoraPrevista,
	   p.fechaHoraReal,
	   TIMESTAMPDIFF(MINUTE, fHoraPrevistaPaso(p.viajeId, p.estacionId), p.fechaHoraReal) AS retrasoMinutos
FROM PasosEstacion p;

DELIMITER //

CREATE OR REPLACE PROCEDURE pBuscarViajes(p_estacionOrigen INT, p_estacionDestino INT, p_fecha DATE)
BEGIN
	SELECT v.codigo AS viaje,
		   l.nombre AS linea,
		   v.fechaHoraSalida + INTERVAL po.minutosDesdeOrigen MINUTE AS horaSalidaOrigen,
		   v.fechaHoraSalida + INTERVAL pd.minutosDesdeOrigen MINUTE AS horaLlegadaDestino,
		   fPrecioBillete(v.id, po.id, pd.id, 'GENERAL') AS precioGeneral,
		   fPlazasLibres(v.id) AS plazasLibres
	FROM Viajes v
	JOIN Lineas l ON l.id = v.lineaId
	JOIN Paradas po ON po.lineaId = v.lineaId AND po.estacionId = p_estacionOrigen
	JOIN Paradas pd ON pd.lineaId = v.lineaId AND pd.estacionId = p_estacionDestino
	WHERE v.estado = 'PROGRAMADO'
	  AND DATE(v.fechaHoraSalida) = p_fecha
	  AND po.orden < pd.orden
	ORDER BY v.fechaHoraSalida;
END //

CREATE OR REPLACE PROCEDURE pHistorialBilletes(p_clienteId INT, p_estado VARCHAR(10), p_desde DATE, p_hasta DATE)
BEGIN
	SELECT b.codigo, l.nombre AS linea, DATE(v.fechaHoraSalida) AS fechaViaje,
		   eo.nombre AS origen, ed.nombre AS destino, b.precio, b.estado
	FROM Billetes b
	JOIN Viajes v ON v.id = b.viajeId
	JOIN Lineas l ON l.id = v.lineaId
	JOIN Paradas po ON po.id = b.paradaOrigenId
	JOIN Estaciones eo ON eo.id = po.estacionId
	JOIN Paradas pd ON pd.id = b.paradaDestinoId
	JOIN Estaciones ed ON ed.id = pd.estacionId
	WHERE b.clienteId = p_clienteId
	  AND (p_estado IS NULL OR b.estado = p_estado)
	  AND (p_desde IS NULL OR DATE(v.fechaHoraSalida) >= p_desde)
	  AND (p_hasta IS NULL OR DATE(v.fechaHoraSalida) <= p_hasta)
	ORDER BY v.fechaHoraSalida DESC;

	SELECT COALESCE(SUM(b.precio), 0) AS gastoTotal
	FROM Billetes b JOIN Viajes v ON v.id = b.viajeId
	WHERE b.clienteId = p_clienteId AND b.estado <> 'ANULADO'
	  AND (p_estado IS NULL OR b.estado = p_estado)
	  AND (p_desde IS NULL OR DATE(v.fechaHoraSalida) >= p_desde)
	  AND (p_hasta IS NULL OR DATE(v.fechaHoraSalida) <= p_hasta);
END //

CREATE OR REPLACE PROCEDURE pAgendaConductor(p_conductorId INT, p_desde DATE, p_hasta DATE)
BEGIN
	SELECT v.codigo AS viaje, l.nombre AS linea, v.fechaHoraSalida, v.fechaHoraLlegadaPrevista,
		   ve.codigo AS vehiculo, ve.matricula, v.estado,
		   IF(v.estado = 'CANCELADO', 'CANCELADO', '') AS aviso
	FROM Viajes v
	JOIN Lineas l ON l.id = v.lineaId
	JOIN Vehiculos ve ON ve.id = v.vehiculoId
	WHERE v.conductorId = p_conductorId
	  AND DATE(v.fechaHoraSalida) BETWEEN p_desde AND p_hasta
	ORDER BY v.fechaHoraSalida;
END //

CREATE OR REPLACE PROCEDURE pPanelPasosCentral(p_controladorId INT, p_fecha DATE, p_estacionId INT, p_lineaId INT)
BEGIN
	SELECT e.nombre AS estacion, l.nombre AS linea, v.codigo AS viaje,
		   ps.fechaHoraPrevista, ps.fechaHoraReal, ps.anden, ps.retrasoMinutos,
		   IF(ps.retrasoMinutos > 15, 'RETRASO > 15 MIN', '') AS alerta
	FROM vPasosEstacion ps
	JOIN Viajes v ON v.id = ps.viajeId
	JOIN Lineas l ON l.id = v.lineaId
	JOIN Estaciones e ON e.id = ps.estacionId
	JOIN Controladores c ON c.centralId = e.centralId
	WHERE c.id = p_controladorId
	  AND v.estado <> 'CANCELADO'
	  AND DATE(ps.fechaHoraPrevista) = p_fecha
	  AND (p_estacionId IS NULL OR ps.estacionId = p_estacionId)
	  AND (p_lineaId IS NULL OR v.lineaId = p_lineaId)
	ORDER BY ps.fechaHoraPrevista;
END //

CREATE OR REPLACE PROCEDURE pIncidenciasAbiertasCentral(p_controladorId INT, p_tipo VARCHAR(15))
BEGIN
	DECLARE v_central INT;
	SELECT centralId INTO v_central FROM Controladores WHERE id = p_controladorId;

	SELECT i.id, i.tipo, i.gravedad, i.fechaHora, i.descripcion,
		   CONCAT(u.nombre, ' ', u.apellido1) AS reportadaPor,
		   e.nombre AS estacion,
		   (SELECT GROUP_CONCAT(v.codigo ORDER BY v.codigo) FROM IncidenciasViajes r
			JOIN Viajes v ON v.id = r.viajeId WHERE r.incidenciaId = i.id) AS viajes,
		   (SELECT GROUP_CONCAT(ve.codigo ORDER BY ve.codigo) FROM IncidenciasVehiculos rv
			JOIN Vehiculos ve ON ve.id = rv.vehiculoId WHERE rv.incidenciaId = i.id) AS vehiculos
	FROM Incidencias i
	JOIN Controladores co ON co.id = i.controladorId
	JOIN Empleados em ON em.id = co.empleadoId
	JOIN Usuarios u ON u.id = em.usuarioId
	LEFT JOIN Estaciones e ON e.id = i.estacionId
	WHERE NOT i.resuelta
	  AND (p_tipo IS NULL OR i.tipo = p_tipo)
	  AND (e.centralId = v_central
		   OR EXISTS (SELECT 1 FROM IncidenciasViajes r
					  WHERE r.incidenciaId = i.id
						AND fViajePasaPorCentral(r.viajeId, v_central)))
	ORDER BY FIELD(i.gravedad, 'MUY_GRAVE', 'GRAVE', 'MODERADA', 'LEVE'), i.fechaHora;
END //

CREATE OR REPLACE PROCEDURE pOcupacionLinea(p_lineaId INT, p_desde DATE, p_hasta DATE)
BEGIN
	SELECT v.codigo AS viaje, v.fechaHoraSalida, ve.capacidad,
		   COUNT(b.id) AS billetesVendidos,
		   ROUND(100 * COUNT(b.id) / ve.capacidad, 2) AS porcentajeOcupacion
	FROM Viajes v
	JOIN Vehiculos ve ON ve.id = v.vehiculoId
	LEFT JOIN Billetes b ON b.viajeId = v.id AND b.estado <> 'ANULADO'
	WHERE v.lineaId = p_lineaId AND v.estado <> 'CANCELADO'
	  AND DATE(v.fechaHoraSalida) BETWEEN p_desde AND p_hasta
	GROUP BY v.id, v.codigo, v.fechaHoraSalida, ve.capacidad
	ORDER BY v.fechaHoraSalida;

	SELECT ROUND(AVG(t.porcentaje), 2) AS ocupacionMediaLinea
	FROM (SELECT 100 * COUNT(b.id) / ve.capacidad AS porcentaje
		  FROM Viajes v
		  JOIN Vehiculos ve ON ve.id = v.vehiculoId
		  LEFT JOIN Billetes b ON b.viajeId = v.id AND b.estado <> 'ANULADO'
		  WHERE v.lineaId = p_lineaId AND v.estado <> 'CANCELADO'
			AND DATE(v.fechaHoraSalida) BETWEEN p_desde AND p_hasta
		  GROUP BY v.id, ve.capacidad) t;
END //

CREATE OR REPLACE PROCEDURE pPuntualidadLineas(p_anio INT, p_mes INT, p_tipo VARCHAR(10))
BEGIN
	DECLARE v_fin BOOLEAN DEFAULT FALSE;
	DECLARE v_lineaId INT;
	DECLARE v_nombre VARCHAR(100);
	DECLARE v_tipo VARCHAR(10);
	DECLARE v_viajes INT;
	DECLARE v_retrasoMedio DECIMAL(6,2);
	DECLARE v_pasos INT;
	DECLARE v_pasosRetraso INT;

	DECLARE cLineas CURSOR FOR
		SELECT id, nombre, tipo FROM Lineas
		WHERE p_tipo IS NULL OR tipo = p_tipo;
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

	DROP TEMPORARY TABLE IF EXISTS tmpPuntualidad;
	CREATE TEMPORARY TABLE tmpPuntualidad (
		linea VARCHAR(100), tipo VARCHAR(10), viajes INT,
		retrasoMedio DECIMAL(6,2), porcentajeRetrasoMayor15 DECIMAL(5,2));

	OPEN cLineas;
	bucle: LOOP
		FETCH cLineas INTO v_lineaId, v_nombre, v_tipo;
		IF v_fin THEN
			LEAVE bucle;
		END IF;

		SELECT COUNT(*) INTO v_viajes FROM Viajes
		WHERE lineaId = v_lineaId AND estado <> 'CANCELADO'
		  AND YEAR(fechaHoraSalida) = p_anio AND MONTH(fechaHoraSalida) = p_mes;

		SELECT AVG(ps.retrasoMinutos), COUNT(*), SUM(ps.retrasoMinutos > 15)
		  INTO v_retrasoMedio, v_pasos, v_pasosRetraso
		FROM vPasosEstacion ps JOIN Viajes v ON v.id = ps.viajeId
		WHERE v.lineaId = v_lineaId AND ps.fechaHoraReal IS NOT NULL
		  AND YEAR(v.fechaHoraSalida) = p_anio AND MONTH(v.fechaHoraSalida) = p_mes;

		IF v_viajes > 0 THEN
			INSERT INTO tmpPuntualidad VALUES (v_nombre, v_tipo, v_viajes, COALESCE(v_retrasoMedio, 0),
				IF(v_pasos = 0, 0, ROUND(100 * v_pasosRetraso / v_pasos, 2)));
		END IF;
	END LOOP;
	CLOSE cLineas;

	SELECT * FROM tmpPuntualidad ORDER BY retrasoMedio DESC;
	DROP TEMPORARY TABLE tmpPuntualidad;
END //

CREATE OR REPLACE PROCEDURE pIngresosLineas(p_desde DATE, p_hasta DATE, p_metodoPago VARCHAR(10))
BEGIN
	SELECT l.nombre AS linea, b.tarifa, COUNT(*) AS billetes, SUM(b.precio) AS ingresos
	FROM Billetes b
	JOIN Viajes v ON v.id = b.viajeId
	JOIN Lineas l ON l.id = v.lineaId
	WHERE b.estado <> 'ANULADO'
	  AND DATE(v.fechaHoraSalida) BETWEEN p_desde AND p_hasta
	  AND (p_metodoPago IS NULL OR b.metodoPago = p_metodoPago)
	GROUP BY l.id, l.nombre, b.tarifa
	ORDER BY l.nombre, b.tarifa;

	SELECT l.nombre AS linea, SUM(b.precio) AS ingresos
	FROM Billetes b
	JOIN Viajes v ON v.id = b.viajeId
	JOIN Lineas l ON l.id = v.lineaId
	WHERE b.estado <> 'ANULADO'
	  AND DATE(v.fechaHoraSalida) BETWEEN p_desde AND p_hasta
	  AND (p_metodoPago IS NULL OR b.metodoPago = p_metodoPago)
	GROUP BY l.id, l.nombre
	ORDER BY ingresos DESC
	LIMIT 5;
END //

CREATE OR REPLACE PROCEDURE pVehiculosAverias(p_fecha DATE)
BEGIN
	SELECT ve.codigo, ve.tipo, ve.modelo, ve.fechaAdquisicion, ve.estado,
		   COUNT(*) AS averias,
		   IF(SUM(NOT i.resuelta) > 0, 'SÍ', 'NO') AS averiaSinResolver
	FROM Vehiculos ve
	JOIN IncidenciasVehiculos rv ON rv.vehiculoId = ve.id
	JOIN Incidencias i ON i.id = rv.incidenciaId
	WHERE i.tipo = 'AVERIA'
	  AND i.fechaHora BETWEEN p_fecha - INTERVAL 1 YEAR AND p_fecha + INTERVAL 1 DAY
	GROUP BY ve.id, ve.codigo, ve.tipo, ve.modelo, ve.fechaAdquisicion, ve.estado
	ORDER BY averias DESC;
END //

CREATE OR REPLACE PROCEDURE pConductoresLicenciaProxima(p_fecha DATE)
BEGIN
	DECLARE v_fin BOOLEAN DEFAULT FALSE;
	DECLARE v_id INT;
	DECLARE v_nombre VARCHAR(101);
	DECLARE v_licencia VARCHAR(15);
	DECLARE v_caducidad DATE;
	DECLARE v_viajes INT;

	DECLARE cConductores CURSOR FOR
		SELECT c.id, CONCAT(u.nombre, ' ', u.apellido1), c.numeroLicencia, c.fechaCaducidadLicencia
		FROM Conductores c
		JOIN Empleados e ON e.id = c.empleadoId
		JOIN Usuarios u ON u.id = e.usuarioId
		WHERE c.fechaCaducidadLicencia BETWEEN p_fecha AND p_fecha + INTERVAL 60 DAY
		ORDER BY c.fechaCaducidadLicencia;
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

	DROP TEMPORARY TABLE IF EXISTS tmpLicencias;
	CREATE TEMPORARY TABLE tmpLicencias (
		conductor VARCHAR(101), numeroLicencia VARCHAR(15), fechaCaducidad DATE,
		diasRestantes INT, viajesProgramados INT);

	OPEN cConductores;
	bucle: LOOP
		FETCH cConductores INTO v_id, v_nombre, v_licencia, v_caducidad;
		IF v_fin THEN
			LEAVE bucle;
		END IF;
		SELECT COUNT(*) INTO v_viajes FROM Viajes
		WHERE conductorId = v_id AND estado = 'PROGRAMADO' AND fechaHoraSalida >= p_fecha;
		INSERT INTO tmpLicencias VALUES (v_nombre, v_licencia, v_caducidad,
										 DATEDIFF(v_caducidad, p_fecha), v_viajes);
	END LOOP;
	CLOSE cConductores;

	SELECT * FROM tmpLicencias ORDER BY fechaCaducidad;
	DROP TEMPORARY TABLE tmpLicencias;
END //

DELIMITER ;
