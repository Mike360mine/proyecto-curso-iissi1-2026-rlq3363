-- NO SUBIR. Llamadas para enseñar en la defensa (ejecutar después de los scripts 1-5).

-- Consultas (RF.01 - RF.10)
CALL pBuscarViajes((SELECT id FROM Estaciones WHERE codigo='E04'), (SELECT id FROM Estaciones WHERE codigo='E05'), '2026-12-15');
CALL pHistorialBilletes((SELECT c.id FROM Clientes c JOIN Usuarios u ON u.id=c.usuarioId WHERE u.dni='77889900T'), NULL, NULL, NULL);
CALL pAgendaConductor((SELECT c.id FROM Conductores c JOIN Empleados e ON e.id=c.empleadoId JOIN Usuarios u ON u.id=e.usuarioId WHERE u.dni='32678901Q'), '2026-11-01', '2026-12-31');
CALL pPanelPasosCentral(1, '2026-11-10', NULL, NULL);
CALL pIncidenciasAbiertasCentral(1, NULL);
CALL pOcupacionLinea(1, '2026-11-01', '2026-11-30');
CALL pPuntualidadLineas(2026, 11, NULL);
CALL pIngresosLineas('2026-11-01', '2026-11-30', NULL);
CALL pVehiculosAverias('2026-12-14');
CALL pConductoresLicenciaProxima('2026-12-14');

-- Pruebas de los triggers 
-- Herencia disjunta
INSERT INTO Clientes (usuarioId, fechaRegistro) VALUES (1, '2026-01-01');  -- falla
INSERT INTO Empleados (usuarioId, numeroEmpleado, fechaIngreso, salario) VALUES (11, 'EMP-999', '2026-01-01', 1500);  -- falla

-- RN.06: tarifa según la edad
UPDATE Clientes SET tarifa = 'JUBILADO' WHERE id = 1;  -- falla (tiene 22 años)
UPDATE Clientes SET tarifa = 'GENERAL' WHERE id = 1;  -- funciona

-- RN.01: habilitación del conductor
INSERT INTO ConductoresLineas (conductorId, lineaId) VALUES (1, 2);  -- falla (autobús en línea de tren)
INSERT INTO ConductoresLineas (conductorId, lineaId) VALUES (1, 4);  -- funciona

-- RN.14: orden de las paradas consecutivo
INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, estacionId, lineaId) VALUES (9, 90, 90, 7, 1);  -- falla (la línea 1 tiene 3 paradas)

-- RN.05: solo billetes de viajes PROGRAMADOS
INSERT INTO Billetes (codigo, fechaHoraCompra, metodoPago, tarifa, precio, clienteId, viajeId, paradaOrigenId, paradaDestinoId)
VALUES ('B-TEST1', '2026-11-01 10:00', 'TARJETA', 'GENERAL', 0, 1, 1, 1, 2);  -- falla (viaje 1 FINALIZADO)
INSERT INTO Billetes (codigo, fechaHoraCompra, metodoPago, tarifa, precio, clienteId, viajeId, paradaOrigenId, paradaDestinoId)
VALUES ('B-TEST2', '2026-12-01 10:00', 'TARJETA', 'GENERAL', 0, 1, 10, 1, 2);  -- funciona
SELECT codigo, precio FROM Billetes WHERE codigo = 'B-TEST2';  -- el trigger calcula el precio: 1.50

-- RN.06: el precio de un billete no se modifica
UPDATE Billetes SET precio = 0 WHERE id = 1;  -- falla

-- RN.07: un viaje FINALIZADO no se cancela
UPDATE Viajes SET estado = 'CANCELADO' WHERE id = 1;  -- falla

-- Al cancelar un viaje se anulan sus billetes
SELECT id, estado FROM Billetes WHERE viajeId = 12;  -- VALIDO
UPDATE Viajes SET estado = 'CANCELADO' WHERE id = 12;  -- funciona
SELECT id, estado FROM Billetes WHERE viajeId = 12;  -- ANULADO

-- RN.15: el andén tiene que existir
UPDATE PasosEstacion SET anden = 99 WHERE id = 1;  -- falla

-- RN.16: una incidencia resuelta no se reabre
UPDATE Incidencias SET resuelta = FALSE WHERE id = 5;  -- falla

-- Al resolver una avería el vehículo vuelve a OPERATIVO
SELECT codigo, estado FROM Vehiculos WHERE id = 8;  -- AVERIADO
UPDATE Incidencias SET resuelta = TRUE WHERE id = 4;  -- funciona
SELECT codigo, estado FROM Vehiculos WHERE id = 8;  -- OPERATIVO