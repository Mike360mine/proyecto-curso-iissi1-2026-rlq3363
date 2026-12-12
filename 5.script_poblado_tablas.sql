INSERT INTO Centrales (codigo, nombre, ciudad, direccion, telefono) VALUES
('C01', 'Central Sevilla', 'Sevilla', 'Av. de Kansas City 12', '954000111'),
('C02', 'Central Cádiz',   'Cádiz',   'Plaza de Sevilla 1',	'956000222');

SET @c01 = (SELECT id FROM Centrales WHERE codigo = 'C01');
SET @c02 = (SELECT id FROM Centrales WHERE codigo = 'C02');

INSERT INTO Estaciones (codigo, nombre, ciudad, direccion, tipo, numeroAndenes, centralId) VALUES
('E01', 'Plaza de Armas',		   'Sevilla',				'Puente del Cachorro s/n',		  'AUTOBUS',	6,  @c01),
('E02', 'Dos Hermanas',			 'Dos Hermanas',		   'Av. de Andalucía 40',			  'INTERMODAL', 4,  @c01),
('E03', 'Utrera',				   'Utrera',				 'Paseo de Consolación 2',		   'AUTOBUS',	3,  @c01),
('E04', 'Sevilla Santa Justa',	  'Sevilla',				'Av. de Kansas City s/n',		   'TREN',	   12, @c01),
('E05', 'Jerez de la Frontera',	 'Jerez de la Frontera',   'Calle Diego Fernández Herrera s/n','INTERMODAL', 5,  @c02),
('E06', 'Cádiz',					'Cádiz',				  'Plaza de Sevilla s/n',			 'TREN',	   5,  @c02),
('E07', 'Prado de San Sebastián',   'Sevilla',				'Calle Manuel Vázquez Sagastizábal','AUTOBUS',	8,  @c01),
('E08', 'El Puerto de Santa María', 'El Puerto de Santa María','Plaza de la Estación s/n',		'INTERMODAL', 3,  @c02);

CALL pInsertarAdministrador('28765432K', 'Lucía', 'Romero', 'Vega', '1980-03-12', '654111222',
	'lucia.romero@transruta.es', 'Adm1n!2026', 'lromero', 'EMP-001', '2015-09-01', 2800.00, 'Planificación', @lucia);
CALL pInsertarAdministrador('30987654B', 'Andrés', 'Gil', 'Campos', '1975-10-04', '654333444',
	'andres.gil@transruta.es', 'Andres#2026', 'agil', 'EMP-002', '2010-02-15', 3000.00, 'Operaciones', @andres);

CALL pInsertarControlador('30123456L', 'Antonio', 'Ruiz', 'Marín', '1978-11-02', '611222333',
	'antonio.ruiz@transruta.es', 'Ctrl#2026a', 'aruiz', 'EMP-010', '2012-02-15', 2100.00, 'MAÑANA', @c01, @antonio);
CALL pInsertarControlador('31234567T', 'Marta', 'Peña', 'Ortiz', '1988-07-21', '611444555',
	'marta.pena@transruta.es', 'Ctrl#2026m', 'mpena', 'EMP-012', '2017-05-02', 2100.00, 'TARDE', @c01, @marta_c);
CALL pInsertarControlador('44556677S', 'Elena', 'Sánchez', 'Ríos', '1983-04-18', '677889900',
	'elena.sanchez@transruta.es', 'Cadiz!2026e', 'esanchez', 'EMP-011', '2016-10-03', 2100.00, 'MAÑANA', @c02, @elena);

CALL pInsertarConductor('29456789M', 'Manuel', 'Ortega', 'Díaz', '1985-06-20', '622333444',
	'manuel.ortega@transruta.es', 'Cond*2026m', 'mortega', 'EMP-020', '2018-01-08', 1950.00,
	'LIC-4471', 'AUTOBUS', '2029-05-31', @manuel);
CALL pInsertarConductor('31567890P', 'Rocío', 'Navarro', 'Gil', '1990-09-05', '633444555',
	'rocio.navarro@transruta.es', 'Tren!2026r', 'rnavarro', 'EMP-021', '2019-03-11', 2050.00,
	'LIC-5820', 'TREN', '2030-01-31', @rocio);
CALL pInsertarConductor('32678901Q', 'José', 'Prieto', 'Luna', '1972-12-01', '644555666',
	'jose.prieto@transruta.es', 'Bus$2026jp', 'jprieto', 'EMP-022', '2005-06-01', 2200.00,
	'LIC-1093', 'AUTOBUS', '2027-01-15', @jose);
CALL pInsertarConductor('33789012R', 'Isabel', 'Moreno', 'Cano', '1986-02-27', '655666777',
	'isabel.moreno@transruta.es', 'Tren#2026i', 'imoreno', 'EMP-023', '2014-09-15', 2050.00,
	'LIC-7731', 'TREN', '2028-03-31', @isabel);
CALL pInsertarConductor('34890123W', 'David', 'León', 'Ruiz', '1995-08-14', '666777888',
	'david.leon@transruta.es', 'Bus*2026dl', 'dleon', 'EMP-024', '2021-04-19', 1900.00,
	'LIC-8842', 'AUTOBUS', '2028-11-30', @david);

INSERT INTO Lineas (codigo, nombre, tipo, precioPorKm, activa, administradorId) VALUES
('L01', 'Sevilla - Utrera',			  'AUTOBUS', 0.100, TRUE,  @lucia),
('L02', 'Sevilla - Cádiz',			   'TREN',	0.080, TRUE,  @lucia),
('L03', 'Sevilla - Jerez',			   'AUTOBUS', 0.090, TRUE,  @andres),
('L04', 'Jerez - El Puerto',			 'AUTOBUS', 0.110, TRUE,  @andres),
('L05', 'Dos Hermanas - Utrera exprés',  'AUTOBUS', 0.120, FALSE, @lucia);

SET @l01 = (SELECT id FROM Lineas WHERE codigo = 'L01');
SET @l02 = (SELECT id FROM Lineas WHERE codigo = 'L02');
SET @l03 = (SELECT id FROM Lineas WHERE codigo = 'L03');
SET @l04 = (SELECT id FROM Lineas WHERE codigo = 'L04');
SET @l05 = (SELECT id FROM Lineas WHERE codigo = 'L05');

SET @e01 = (SELECT id FROM Estaciones WHERE codigo = 'E01');
SET @e02 = (SELECT id FROM Estaciones WHERE codigo = 'E02');
SET @e03 = (SELECT id FROM Estaciones WHERE codigo = 'E03');
SET @e04 = (SELECT id FROM Estaciones WHERE codigo = 'E04');
SET @e05 = (SELECT id FROM Estaciones WHERE codigo = 'E05');
SET @e06 = (SELECT id FROM Estaciones WHERE codigo = 'E06');
SET @e07 = (SELECT id FROM Estaciones WHERE codigo = 'E07');
SET @e08 = (SELECT id FROM Estaciones WHERE codigo = 'E08');

INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, lineaId, estacionId) VALUES
(1,   0,   0.00, @l01, @e01),
(2,  20,  15.00, @l01, @e02),
(3,  45,  35.00, @l01, @e03);
INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, lineaId, estacionId) VALUES
(1,   0,   0.00, @l02, @e04),
(2,  15,  14.00, @l02, @e02),
(3,  65,  90.00, @l02, @e05),
(4,  80, 103.00, @l02, @e08),
(5, 100, 125.00, @l02, @e06);
INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, lineaId, estacionId) VALUES
(1,   0,   0.00, @l03, @e07),
(2,  25,  16.00, @l03, @e02),
(3,  75,  95.00, @l03, @e05);
INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, lineaId, estacionId) VALUES
(1,   0,   0.00, @l04, @e05),
(2,  20,  15.00, @l04, @e08);
INSERT INTO Paradas (orden, minutosDesdeOrigen, kmDesdeOrigen, lineaId, estacionId) VALUES
(1,   0,   0.00, @l05, @e02),
(2,  15,  20.00, @l05, @e03);

INSERT INTO ConductoresLineas (conductorId, lineaId) VALUES
(@manuel, @l01), (@manuel, @l03),
(@david,  @l01),
(@jose,   @l03), (@jose, @l04),
(@rocio,  @l02),
(@isabel, @l02);

INSERT INTO Vehiculos (codigo, tipo, matricula, modelo, capacidad, fechaAdquisicion, estado) VALUES
('BUS-01',  'AUTOBUS', '1234-LMN', 'Irizar i6',		   55,  '2022-04-01', 'OPERATIVO'),
('BUS-02',  'AUTOBUS', '5678-KPR', 'Mercedes Tourismo',   50,  '2021-06-15', 'OPERATIVO'),
('BUS-03',  'AUTOBUS', '9012-HJT', 'Setra S 415',		 59,  '2023-01-20', 'OPERATIVO'),
('BUS-04',  'AUTOBUS', '3456-MBC', 'Mercedes Sprinter',   19,  '2024-03-05', 'OPERATIVO'),
('BUS-05',  'AUTOBUS', '7890-GFD', 'Irizar i4',		   49,  '2016-09-12', 'EN_MANTENIMIENTO'),
('BUS-06',  'AUTOBUS', '2468-CDF', 'Scania Interlink',	53,  '2008-11-03', 'BAJA'),
('TREN-01', 'TREN',	NULL,	   'CAF Civia',		   300, '2019-06-15', 'OPERATIVO'),
('TREN-03', 'TREN',	NULL,	   'Alstom Coradia',	  280, '2020-02-10', 'OPERATIVO');

SET @bus01  = (SELECT id FROM Vehiculos WHERE codigo = 'BUS-01');
SET @bus02  = (SELECT id FROM Vehiculos WHERE codigo = 'BUS-02');
SET @bus03  = (SELECT id FROM Vehiculos WHERE codigo = 'BUS-03');
SET @bus04  = (SELECT id FROM Vehiculos WHERE codigo = 'BUS-04');
SET @tren01 = (SELECT id FROM Vehiculos WHERE codigo = 'TREN-01');
SET @tren03 = (SELECT id FROM Vehiculos WHERE codigo = 'TREN-03');

CALL pInsertarCliente('77889900T', 'Pablo',  'Jiménez',   'Castro',  '2004-02-14', '699112233',
	'pablo.jimenez@correo.es',   'Pablo.2004',  'pjimenez',   '2025-09-10', 'ESTUDIANTE', @pablo);
CALL pInsertarCliente('27334455R', 'Carmen', 'López',	 'Prieto',  '1955-07-30', '655998877',
	'carmen.lopez@correo.es',	'Carmen1955',  'clopez',	 '2024-05-20', 'JUBILADO', @carmen);
CALL pInsertarCliente('53221144V', 'Marta',  'Fernández', 'Ruiz',	'1996-01-09', '688776655',
	'marta.fernandez@correo.es', 'Marta#1996',  'mfernandez', '2026-03-03', 'GENERAL', @marta);
CALL pInsertarCliente('49887766H', 'Lucas',  'Díaz',	  'Fernández','2017-05-22','688776656',
	'familia.diaz@correo.es',	'LucasDiaz17', 'ldiaz',	  '2025-12-01', 'INFANTIL', @lucas);
CALL pInsertarCliente('52113355J', 'Ana',	'Torres',	'Blanco',  '1991-10-30', '611998877',
	'ana.torres@correo.es',	  'AnaT.1991',   'atorres',	'2023-11-11', 'GENERAL', @ana);
CALL pInsertarCliente('48776655C', 'Javier', 'Castillo',  'Mora',	'2003-04-02', '622887766',
	'javier.castillo@correo.es', 'Javi#2003c',  'jcastillo',  '2024-09-30', 'ESTUDIANTE', @javier);
CALL pInsertarCliente('26112233D', 'Rosa',   'Medina',	'Sanz',	'1950-12-12', '633776655',
	'rosa.medina@correo.es',	 'RosaM1950!',  'rmedina',	'2022-01-15', 'JUBILADO', @rosa);
CALL pInsertarCliente('51998877F', 'Hugo',   'Serrano',   NULL,	  '1990-06-06', '644665544',
	'hugo.serrano@correo.es',	'HugoS.1990',  'hserrano',   '2026-06-18', 'GENERAL', @hugo);

CALL pProgramarViaje('VJ-0001', '2026-11-10 08:00', '2026-11-10 08:45', @l01, @bus01,  @manuel, @vj1);
CALL pProgramarViaje('VJ-0002', '2026-11-10 09:30', '2026-11-10 10:15', @l01, @bus01,  @manuel, @vj2);
CALL pProgramarViaje('VJ-0003', '2026-11-10 08:30', '2026-11-10 09:15', @l01, @bus02,  @david, @vj3);
CALL pProgramarViaje('VJ-0004', '2026-11-11 07:00', '2026-11-11 08:15', @l03, @bus03,  @jose, @vj4);
CALL pProgramarViaje('VJ-0005', '2026-11-12 10:00', '2026-11-12 11:40', @l02, @tren03, @rocio, @vj5);
CALL pProgramarViaje('VJ-0006', '2026-11-12 18:00', '2026-11-12 19:40', @l02, @tren01, @isabel, @vj6);
CALL pProgramarViaje('VJ-0007', '2026-11-13 09:00', '2026-11-13 09:20', @l04, @bus04,  @jose, @vj7);
CALL pProgramarViaje('VJ-0008', '2026-11-20 07:00', '2026-11-20 08:15', @l03, @bus03,  @jose, @vj8);
CALL pProgramarViaje('VJ-0009', '2026-11-20 09:00', '2026-11-20 10:15', @l03, @bus02,  @manuel, @vj9);
CALL pProgramarViaje('VJ-0010', '2026-12-15 08:00', '2026-12-15 08:45', @l01, @bus01,  @manuel, @vj10);
CALL pProgramarViaje('VJ-0011', '2026-12-15 10:00', '2026-12-15 11:40', @l02, @tren01, @rocio, @vj11);
CALL pProgramarViaje('VJ-0012', '2026-12-16 07:00', '2026-12-16 08:15', @l03, @bus03,  @jose, @vj12);
CALL pProgramarViaje('VJ-0013', '2026-12-16 09:00', '2026-12-16 09:20', @l04, @bus04,  @jose, @vj13);

SET @l01p1 = (SELECT id FROM Paradas WHERE lineaId = @l01 AND orden = 1);
SET @l01p2 = (SELECT id FROM Paradas WHERE lineaId = @l01 AND orden = 2);
SET @l01p3 = (SELECT id FROM Paradas WHERE lineaId = @l01 AND orden = 3);
SET @l02p1 = (SELECT id FROM Paradas WHERE lineaId = @l02 AND orden = 1);
SET @l02p2 = (SELECT id FROM Paradas WHERE lineaId = @l02 AND orden = 2);
SET @l02p3 = (SELECT id FROM Paradas WHERE lineaId = @l02 AND orden = 3);
SET @l02p5 = (SELECT id FROM Paradas WHERE lineaId = @l02 AND orden = 5);
SET @l03p1 = (SELECT id FROM Paradas WHERE lineaId = @l03 AND orden = 1);
SET @l03p2 = (SELECT id FROM Paradas WHERE lineaId = @l03 AND orden = 2);
SET @l03p3 = (SELECT id FROM Paradas WHERE lineaId = @l03 AND orden = 3);
SET @l04p1 = (SELECT id FROM Paradas WHERE lineaId = @l04 AND orden = 1);
SET @l04p2 = (SELECT id FROM Paradas WHERE lineaId = @l04 AND orden = 2);

CALL pComprarBillete(@pablo,  @vj1,  @l01p1, @l01p2, 'APP_MOVIL', 12,   '2026-11-05 18:30');
CALL pComprarBillete(@ana,	@vj1,  @l01p1, @l01p3, 'TARJETA',   13,   '2026-11-06 09:00');
CALL pComprarBillete(@rosa,   @vj2,  @l01p2, @l01p3, 'EFECTIVO',  NULL, '2026-11-10 09:10');
CALL pComprarBillete(@javier, @vj3,  @l01p1, @l01p3, 'APP_MOVIL', 3,	'2026-11-09 22:15');
CALL pComprarBillete(@hugo,   @vj4,  @l03p1, @l03p3, 'TARJETA',   20,   '2026-11-08 12:00');
CALL pComprarBillete(@marta,  @vj4,  @l03p2, @l03p3, 'APP_MOVIL', 21,   '2026-11-10 20:45');
CALL pComprarBillete(@carmen, @vj5,  @l02p1, @l02p5, 'TARJETA',   45,   '2026-11-08 12:00');
CALL pComprarBillete(@marta,  @vj5,  @l02p2, @l02p5, 'APP_MOVIL', NULL, '2026-11-09 21:30');
CALL pComprarBillete(@lucas,  @vj6,  @l02p1, @l02p2, 'TARJETA',   101,  '2026-11-11 10:00');
CALL pComprarBillete(@ana,	@vj6,  @l02p1, @l02p2, 'TARJETA',   102,  '2026-11-11 10:00');
CALL pComprarBillete(@hugo,   @vj7,  @l04p1, @l04p2, 'EFECTIVO',  NULL, '2026-11-13 08:40');
CALL pComprarBillete(@javier, @vj8,  @l03p1, @l03p3, 'APP_MOVIL', 5,	'2026-11-18 19:00');
CALL pComprarBillete(@pablo,  @vj9,  @l03p2, @l03p3, 'APP_MOVIL', 7,	'2026-11-19 08:00');
CALL pComprarBillete(@pablo,  @vj10, @l01p1, @l01p3, 'APP_MOVIL', 10,   '2026-11-25 17:20');
CALL pComprarBillete(@carmen, @vj11, @l02p1, @l02p3, 'TARJETA',   12,   '2026-11-24 11:00');
CALL pComprarBillete(@rosa,   @vj11, @l02p2, @l02p5, 'EFECTIVO',  NULL, '2026-11-25 10:30');
CALL pComprarBillete(@hugo,   @vj12, @l03p1, @l03p2, 'TARJETA',   1,	'2026-11-26 09:00');

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id = @vj1;
CALL pRegistrarPaso(@vj1, @e01, '2026-11-10 08:02', 3, @antonio);
CALL pRegistrarPaso(@vj1, @e02, '2026-11-10 08:40', 1, @antonio);
CALL pRegistrarPaso(@vj1, @e03, '2026-11-10 09:01', 2, @antonio);
UPDATE Viajes SET estado = 'FINALIZADO' WHERE id = @vj1;

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id IN (@vj2, @vj3);
CALL pRegistrarPaso(@vj3, @e01, '2026-11-10 08:30', 4, @antonio);
CALL pRegistrarPaso(@vj3, @e02, '2026-11-10 08:52', 2, @antonio);
CALL pRegistrarPaso(@vj3, @e03, '2026-11-10 09:16', 1, @antonio);
CALL pRegistrarPaso(@vj2, @e01, '2026-11-10 09:31', 3, @antonio);
CALL pRegistrarPaso(@vj2, @e02, '2026-11-10 09:53', 1, @antonio);
CALL pRegistrarPaso(@vj2, @e03, '2026-11-10 10:18', 2, @antonio);
UPDATE Viajes SET estado = 'FINALIZADO' WHERE id IN (@vj2, @vj3);

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id = @vj4;
CALL pRegistrarPaso(@vj4, @e07, '2026-11-11 07:00', 5, @antonio);
CALL pRegistrarPaso(@vj4, @e02, '2026-11-11 07:31', 3, @antonio);
CALL pRegistrarPaso(@vj4, @e05, '2026-11-11 08:33', 2, @elena);
UPDATE Viajes SET estado = 'FINALIZADO' WHERE id = @vj4;

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id = @vj5;
CALL pRegistrarPaso(@vj5, @e04, '2026-11-12 10:01', 8, @antonio);
CALL pRegistrarIncidencia('2026-11-12 10:12', 'AVERIA', 'GRAVE',
	'Fallo en el pantógrafo del tren a la entrada de Dos Hermanas',
	@antonio, @e02, @vj5, @tren03, @inc1);
CALL pCancelarViaje(@vj5);

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id IN (@vj6, @vj7);
CALL pRegistrarPaso(@vj6, @e04, '2026-11-12 18:00', 6, @marta_c);
CALL pRegistrarPaso(@vj6, @e02, '2026-11-12 18:16', 4, @marta_c);
CALL pRegistrarPaso(@vj6, @e05, '2026-11-12 19:07', 1, @elena);
CALL pRegistrarPaso(@vj6, @e08, '2026-11-12 19:21', 1, @elena);
CALL pRegistrarPaso(@vj6, @e06, '2026-11-12 19:42', 3, @elena);
CALL pRegistrarPaso(@vj7, @e05, '2026-11-13 09:00', 4, @elena);
CALL pRegistrarPaso(@vj7, @e08, '2026-11-13 09:22', 2, @elena);
UPDATE Viajes SET estado = 'FINALIZADO' WHERE id IN (@vj6, @vj7);

UPDATE Viajes SET estado = 'EN_CURSO' WHERE id IN (@vj8, @vj9);
CALL pRegistrarIncidencia('2026-11-20 07:45', 'METEOROLOGICA', 'MODERADA',
	'Fuertes lluvias e inundación parcial del acceso a la estación de Jerez',
	@elena, @e05, @vj8, NULL, @inc2);
INSERT INTO IncidenciasViajes (incidenciaId, viajeId) VALUES (@inc2, @vj9);
CALL pRegistrarPaso(@vj8, @e07, '2026-11-20 07:00', 5, @antonio);
CALL pRegistrarPaso(@vj8, @e02, '2026-11-20 07:27', 3, @antonio);
CALL pRegistrarPaso(@vj8, @e05, '2026-11-20 08:40', 2, @elena);
CALL pRegistrarPaso(@vj9, @e07, '2026-11-20 09:00', 5, @marta_c);
CALL pRegistrarPaso(@vj9, @e02, '2026-11-20 09:26', 3, @marta_c);
CALL pRegistrarPaso(@vj9, @e05, '2026-11-20 10:25', 2, @elena);
UPDATE Viajes SET estado = 'FINALIZADO' WHERE id IN (@vj8, @vj9);
CALL pResolverIncidencia(@inc2);

CALL pRegistrarIncidencia('2026-11-10 09:20', 'ACCIDENTE', 'LEVE',
	'Roce entre dos autobuses en la maniobra de salida del andén 3',
	@antonio, @e01, @vj3, @bus02, @inc3);
INSERT INTO IncidenciasViajes (incidenciaId, viajeId) VALUES (@inc3, @vj2);
INSERT INTO IncidenciasVehiculos (incidenciaId, vehiculoId) VALUES (@inc3, @bus01);
CALL pResolverIncidencia(@inc3);

UPDATE Billetes b JOIN Viajes v ON v.id = b.viajeId
SET b.estado = 'USADO'
WHERE v.estado = 'FINALIZADO' AND b.estado = 'VALIDO';
