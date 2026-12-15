# Base de datos para una empresa de transporte.
<!-- Añadir aquí una imagen de portada (logo inventado de TransRuta, foto de una estación, un autobús o un tren...) -->

## Miembros del grupo L5-AM-8
| Integrantes |  |
| :--- | :---: |
| 1. Morilla Rodríguez, Jorge | <img src="foto_grupo.jpg" height="300" alt="Grupo"> |

---
## Índice
- [Base de datos para una empresa de transporte.](#base-de-datos-para-una-empresa-de-transporte)
  - [Miembros del grupo L5-AM-8](#miembros-del-grupo-l5-am-8)
- [1. Introducción al problema](#1-introducción-al-problema)
  - [Contexto del problema](#contexto-del-problema)
  - [Problemática actual](#problemática-actual)
  - [Expectativas del sistema](#expectativas-del-sistema)
- [2. Glosario de términos](#2-glosario-de-términos)
- [3. Visión general del sistema](#3-visión-general-del-sistema)
  - [3.1. Requisitos generales](#31-requisitos-generales)
  - [3.2. Usuarios del sistema](#32-usuarios-del-sistema)
- [4. Catálogo de requisitos](#4-catálogo-de-requisitos)
  - [4.1. Requisitos funcionales](#41-requisitos-funcionales)
      - [4.1.1. Requisitos de información](#411-requisitos-de-información)
      - [4.1.2. Reglas de negocio](#412-reglas-de-negocio)
  - [4.2. Mapa de historias de usuario](#42-mapa-de-historias-de-usuario)
  - [4.3. Requisitos no funcionales (opcional)](#43-requisitos-no-funcionales-opcional)
- [5. Modelo conceptual](#5-modelo-conceptual)
    - [5.1. Diagramas de clases UML](#51-diagramas-de-clases-uml)
    - [5.2. Escenarios de prueba](#52-escenarios-de-prueba)
      - [5.2.1 Retraso en la línea Sevilla - Dos Hermanas](#521-retraso-en-la-línea-sevilla---dos-hermanas)
      - [5.2.2 Avería de un tren en Dos Hermanas](#522-avería-de-un-tren-en-dos-hermanas)
- [6. Matrices de trazabilidad](#6-matrices-de-trazabilidad)
  - [Matriz de Trazabilidad - Entidades](#matriz-de-trazabilidad---entidades)
  - [Matriz de Trazabilidad - Asociaciones y Restricciones](#matriz-de-trazabilidad---asociaciones-y-restricciones)
- [7. Modelo relacional en 3FN](#7-modelo-relacional-en-3fn)
  - [7.1. Justificación de la estrategia de transformación de jerarquías](#71-justificación-de-la-estrategia-de-transformación-de-jerarquías)
- [8. Matriz de trazabilidad MC/SQL](#8-matriz-de-trazabilidad-mcsql-opcional)
- [9. Scripts](#9-scripts)
  - [9.1. Script de tablas y restricciones](1.scripts_tablas_restricciones.sql)
  - [9.2. Script de funciones y procedimientos](2.scripts_funciones_procedimientos.sql)
  - [9.3. Script de cursores y consultas](3.scripts_cursores_consultas.sql)
  - [9.4. Script de triggers](4.scripts_triggers.sql)
  - [9.5. Script de poblado de tablas](5.script_poblado_tablas.sql)

---
---


## 1. Introducción al problema

### Contexto del problema

TransRuta es una empresa de transporte interurbano que opera líneas de autobús y de tren. Cada estación de la red está supervisada por una central de control, donde trabajan controladores organizados por turnos. Los controladores vigilan el paso de los viajes por las estaciones de su central: anotan la hora real de llegada, detectan los retrasos y reportan las incidencias (averías, accidentes, problemas meteorológicos...). Cada viaje lo realiza un conductor habilitado con un vehículo de la flota, y los clientes compran billetes para un viaje concreto, entre una parada de origen y otra de destino de la línea.

La empresa necesita una nueva base de datos que centralice la red (centrales, estaciones, líneas y paradas), la flota, el personal, la planificación de viajes, la venta de billetes y el control operativo.


### Problemática actual

- **Información dispersa**: Los horarios, las asignaciones de conductores y vehículos y la venta de billetes se gestionan en sistemas separados (hojas de cálculo, una taquilla antigua y partes en papel), que no se comunican entre sí.
- **Control operativo manual**: Los controladores apuntan a mano o por radio los pasos de los viajes y las incidencias, de modo que no existen estadísticas fiables de puntualidad y los retrasos se detectan tarde.
- **Errores de planificación**: Se llegan a asignar conductores sin la habilitación adecuada o con la licencia caducada, vehículos que están en el taller y conductores o vehículos a dos viajes que se solapan.
- **Problemas en la venta**: No se comprueba la capacidad del vehículo al vender, lo que provoca overbooking; cuando se cancela un viaje, la anulación de billetes y los reembolsos se hacen uno a uno.
- **Seguridad y cumplimiento**: Los datos personales de clientes y empleados no están cifrados, los permisos son poco detallados y existe riesgo de incumplir la normativa de protección de datos.

### Expectativas del sistema

- **Centralización**: Una única base de datos fiable con toda la red, la flota, el personal, los viajes y las ventas.
- **Planificación sin errores**: El sistema valida automáticamente las asignaciones de conductores y vehículos a los viajes.
- **Venta controlada**: Los billetes se venden respetando el aforo y las condiciones de la línea, con el precio calculado automáticamente según el tramo y la tarifa del cliente.
- **Control operativo en tiempo real**: Los controladores registran los pasos y las incidencias desde la central; los retrasos se calculan y notifican solos.
- **Información para la gestión**: Informes de ocupación, puntualidad, ingresos y averías para tomar decisiones.

---
---

## 2. Glosario de términos

- **Administrador**: Empleado que gestiona la red, la flota, el personal y la planificación de los viajes, y elabora los informes del servicio. Cada línea está gestionada por un administrador.

- **Aforo**: Número máximo de viajeros de un viaje. Coincide con la capacidad del vehículo asignado.

- **Andén**: Zona de una estación donde los vehículos se detienen para que suban y bajen los viajeros. Cada estación tiene un número de andenes y cada paso se asigna a uno de ellos.

- **Anulación**: Paso de un billete VALIDO a ANULADO, por decisión del cliente o por la cancelación del viaje. Un billete anulado no cuenta para el aforo ni para los ingresos.

- **Asiento**: Plaza numerada del vehículo que puede asignarse a un billete. Es opcional.

- **Billete**: Título de transporte que da derecho a un cliente a viajar en un viaje concreto, entre una parada de origen y otra de destino.

- **Central de control**: Centro desde el que los controladores supervisan un conjunto de estaciones de la red.

- **Cliente**: Usuario registrado que consulta viajes y compra billetes.

- **Conductor**: Empleado encargado de conducir los vehículos en los viajes. Tiene una licencia con fecha de caducidad y una habilitación para un tipo de transporte, y está asignado a una o varias líneas, que son las únicas en las que puede conducir.

- **Controlador**: Empleado que trabaja en una central de control durante un turno, anota los pasos de los viajes por las estaciones y reporta incidencias.

- **Empleado**: Usuario que trabaja para la empresa (controlador, conductor o administrador).

- **Estación**: Instalación de la red donde paran los vehículos. Puede ser de tipo AUTOBUS, TREN o INTERMODAL.

- **Estado (billete)**: Situación de un billete:
  VALIDO, USADO, ANULADO.

- **Estado (vehículo)**: Disponibilidad de un vehículo de la flota:
  OPERATIVO, EN_MANTENIMIENTO, AVERIADO, BAJA.

- **Estado (viaje)**: Fase en la que se encuentra un viaje:
  PROGRAMADO, EN_CURSO, FINALIZADO, CANCELADO.

- **Gravedad (incidencia)**: Nivel de impacto de una incidencia:
  LEVE, MODERADA, GRAVE, MUY_GRAVE.

- **Habilitación**: Tipo de transporte que un conductor está autorizado a conducir:
  AUTOBUS o TREN.

- **Incidencia**: Suceso que afecta al servicio normal de uno o varios viajes; si no hay viaje, no hay incidencia. Puede ocurrir en una estación e implicar a uno o varios vehículos. Puede ser de tipo AVERIA, RETRASO, ACCIDENTE, METEOROLOGICA, SEGURIDAD u OTRA.

- **Intermodal (estación)**: Estación en la que paran tanto líneas de autobús como de tren, permitiendo transbordos entre ambos medios.

- **Licencia**: Permiso de conducción de un conductor, con un número único y una fecha de caducidad.

- **Línea**: Recorrido fijo, de autobús o de tren, formado por una secuencia ordenada de paradas.

- **Método de pago**: Forma en la que se paga un billete:
  TARJETA, EFECTIVO, APP_MOVIL.

- **Ocupación**: Porcentaje de plazas vendidas de un viaje respecto a la capacidad del vehículo asignado.

- **Overbooking**: Venta de más billetes que plazas tiene el vehículo asignado a un viaje.

- **Parada**: Posición de una estación dentro de una línea, con su orden, los minutos y los kilómetros desde el origen.

- **Paso por estación**: Registro de la llegada de un viaje a una estación de su línea, con la hora prevista, la hora real y el andén.

- **Plaza libre**: Plaza de un viaje que no está ocupada por ningún billete VALIDO. Las plazas libres son la capacidad del vehículo menos los billetes VALIDOS.

- **Puntualidad**: Grado de cumplimiento de los horarios de una línea. Se mide con el retraso medio de sus pasos y el porcentaje de pasos con más de 15 minutos de retraso.

- **Retraso**: Diferencia en minutos entre la hora real y la hora prevista de un paso por estación.

- **Tarifa**: Categoría del cliente que determina el descuento aplicado al precio del billete; la tarifa vigente en el momento de la compra queda guardada en el billete:
  GENERAL, ESTUDIANTE, JUBILADO, INFANTIL.

- **Tipo de estación**: Clasificación de una estación según los medios que la usan:
  AUTOBUS, TREN, INTERMODAL.

- **Tipo de transporte**: Medio con el que opera una línea o un vehículo:
  AUTOBUS, TREN.

- **Tramo**: Parte de una línea entre la parada de origen y la de destino de un billete. Su longitud en km determina el precio.

- **Turno**: Franja horaria de trabajo de un controlador:
  MAÑANA, TARDE, NOCHE.

- **Usuario**: Persona con credenciales de acceso al sistema (email, contraseña y nombre de usuario).

- **Vehículo**: Autobús o tren de la flota de la empresa, con una capacidad máxima de viajeros.

- **Viaje**: Realización concreta de una línea en una fecha y hora, con un vehículo y un conductor asignados.


----
----

## 3. Visión general del sistema

### 3.1. Requisitos generales

**1 — Consulta y compra de billetes**

Como cliente quiero consultar los viajes disponibles entre dos estaciones y comprar y anular billetes de forma sencilla para planificar mis desplazamientos.

**2 — Control operativo de la red**

Como controlador quiero registrar el paso de los viajes por las estaciones de mi central y las incidencias que se produzcan para mantener el servicio bajo control.

**3 — Gestión de la red y de los recursos**

Como administrador quiero gestionar las líneas, estaciones, vehículos, empleados y viajes, y obtener informes sobre el servicio, para planificarlo correctamente.

**4 — Consulta de la planificación**

Como conductor quiero consultar los viajes que tengo asignados y el vehículo de cada uno para organizar mi jornada.

### 3.2. Usuarios del sistema

**Cliente**
- Consulta los viajes disponibles entre dos estaciones.
- Compra billetes y consulta su historial.
- Anula sus billetes antes de la salida del viaje.

**Controlador**
- Consulta los pasos previstos en las estaciones de su central.
- Registra la hora real de paso y el andén de cada viaje.
- Reporta incidencias y las marca como resueltas.
- Solo puede actuar sobre las estaciones de su central y los viajes que pasan por ellas.

**Conductor**
- Consulta su agenda de viajes y el vehículo asignado a cada uno.
- Consulta las paradas y los horarios de las líneas que conduce.

**Administrador**
- Da de alta y actualiza centrales, estaciones, líneas, paradas, vehículos y empleados.
- Programa los viajes y les asigna conductor y vehículo.
- Cancela viajes cuando es necesario.
- Elabora informes de ocupación, puntualidad, ingresos y averías.

---
---

## 4. Catálogo de requisitos

### 4.1. Requisitos funcionales

**RF.01 - Búsqueda de viajes disponibles**

Como cliente quiero consultar los viajes programados cuya línea pase por una estación de origen y después por una de destino en una fecha determinada, con la hora de paso por el origen, la hora de llegada al destino, el precio del tramo y las plazas libres, ordenados por hora de salida, para elegir el que mejor me convenga.

---

**RF.02 - Historial de billetes del cliente**

Como cliente quiero consultar los billetes que he comprado, con su código, la línea, la fecha del viaje, las paradas de origen y destino, el precio y el estado, pudiendo filtrar por estado y por fechas y viendo el gasto total sin contar los anulados, para llevar un control de mis viajes y gastos.

---

**RF.03 - Agenda del conductor**

Como conductor quiero consultar en orden cronológico los viajes que tengo asignados en un rango de fechas, con la línea, la hora de salida, la hora de llegada prevista, el vehículo y el estado, marcando los cancelados, para organizar mi jornada.

---

**RF.04 - Panel de pasos de la central**

Como controlador quiero listar los pasos previstos para hoy en las estaciones de mi central, con la estación, la línea, el viaje, la hora prevista, la hora real, el andén y el retraso, destacando los de más de 15 minutos y pudiendo filtrar por estación y por línea, para supervisar el servicio en tiempo real.

---

**RF.05 - Incidencias abiertas de la central**

Como controlador quiero listar las incidencias no resueltas de las estaciones de mi central y de los viajes que pasan por ellas, con su tipo, gravedad, fecha, descripción, el controlador que la reportó y el viaje, estación o vehículo afectados, ordenadas de más a menos grave y por fecha, para priorizar su resolución.

---

**RF.06 - Ocupación de los viajes de una línea**

Como administrador quiero consultar, para los viajes no cancelados de una línea en un periodo, los billetes vendidos y el porcentaje de ocupación respecto a la capacidad del vehículo, junto con la ocupación media de la línea, para ajustar la oferta a la demanda.

---

**RF.07 - Puntualidad por línea**

Como administrador quiero obtener, para cada línea en un mes, el número de viajes, el retraso medio de sus pasos registrados y el porcentaje de pasos con más de 15 minutos de retraso, ordenadas de mayor a menor retraso y pudiendo filtrar por tipo de transporte, para detectar las líneas con más problemas de puntualidad.

---

**RF.08 - Ingresos por línea y tarifa**

Como administrador quiero consultar los ingresos de cada línea en un periodo, sin contar los billetes anulados, desglosados por la tarifa aplicada en cada billete, con el top 5 de líneas con más ingresos y pudiendo filtrar por método de pago, para analizar la rentabilidad del servicio.

---

**RF.09 - Vehículos con más averías**

Como administrador quiero listar los vehículos que han tenido incidencias de tipo AVERIA en el último año, ordenados por número de averías, con su tipo, modelo, fecha de adquisición y estado actual e indicando si tienen alguna avería sin resolver, para planificar el mantenimiento y la renovación de la flota.

---

**RF.10 - Conductores con licencia próxima a caducar**

Como administrador quiero listar, ordenados por fecha de caducidad, los conductores cuya licencia caduca en los próximos 60 días, junto con los viajes programados que tienen asignados después de esa fecha, para evitar asignaciones no válidas.


---
---


#### 4.1.1. Requisitos de información

**R.I.01 - Información sobre usuarios y roles**
Como administrador, quiero disponer de la siguiente información sobre los usuarios del sistema. Cada usuario es un cliente o un empleado, y cada empleado es un controlador, un conductor o un administrador:
- **Datos de todos los usuarios:**
    - DNI
    - Nombre
    - Apellido 1
    - Apellido 2 (opcional)
    - Fecha de nacimiento
    - Teléfono
    - Email
    - Contraseña
    - Nombre de usuario
- **Datos de los empleados:**
    - Número de empleado
    - Fecha de ingreso
    - Salario
- **Datos de los administradores:**
    - Departamento
    - Líneas que gestiona

---

**R.I.02 - Información sobre clientes**
Como administrador, quiero disponer de la siguiente información sobre los clientes, además de sus datos como usuarios (R.I.01):
- Fecha de registro
- Tarifa
- Billetes que ha comprado

---

**R.I.03 - Información sobre controladores**
Como administrador, quiero disponer de la siguiente información sobre los controladores, además de sus datos como empleados (R.I.01):
- Turno
- Central en la que trabaja
- Pasos por estación que ha anotado
- Incidencias que ha reportado

---

**R.I.04 - Información sobre conductores**
Como administrador, quiero disponer de la siguiente información sobre los conductores, además de sus datos como empleados (R.I.01):
- Número de licencia
- Habilitación
- Fecha de caducidad de la licencia
- Líneas a las que está asignado
- Viajes que conduce

---

**R.I.05 - Información sobre centrales**
Como administrador, quiero disponer de la siguiente información sobre las centrales de control:
- Código
- Nombre
- Ciudad
- Dirección
- Teléfono
- Estaciones que supervisa (al menos una)
- Controladores que trabajan en ella (al menos uno)

---

**R.I.06 - Información sobre estaciones**
Como controlador, quiero disponer de la siguiente información sobre las estaciones:
- Código
- Nombre
- Ciudad
- Dirección
- Tipo
- Número de andenes
- Central que la supervisa
- Paradas de las líneas que se sitúan en ella
- Pasos de los viajes por ella
- Incidencias ocurridas en ella

---

**R.I.07 - Información sobre líneas**
Como administrador, quiero disponer de la siguiente información sobre las líneas:
- Código
- Nombre
- Tipo
- Precio por km
- Activa
- Paradas que la componen (al menos dos)
- Administrador que la gestiona
- Conductores asignados a ella
- Viajes que se realizan en ella

---

**R.I.08 - Información sobre paradas**
Como administrador, quiero disponer de la siguiente información sobre las paradas de cada línea:
- Orden
- Minutos desde el origen
- Km desde el origen
- Línea a la que pertenece
- Estación en la que se sitúa
- Billetes que la tienen como origen
- Billetes que la tienen como destino

---

**R.I.09 - Información sobre vehículos**
Como administrador, quiero disponer de la siguiente información sobre los vehículos de la flota:
- Código
- Tipo
- Matrícula (solo autobuses)
- Modelo
- Capacidad
- Fecha de adquisición
- Estado
- Viajes que realiza
- Incidencias en las que está implicado

---

**R.I.10 - Información sobre viajes**
Como administrador, quiero disponer de la siguiente información sobre los viajes:
- Código
- Fecha y hora de salida
- Fecha y hora de llegada prevista
- Estado
- Línea a la que pertenece
- Vehículo con el que se realiza
- Conductor que lo conduce
- Pasos por las estaciones de su línea
- Billetes vendidos
- Incidencias que le afectan

---

**R.I.11 - Información sobre pasos por estación**
Como controlador, quiero disponer de la siguiente información sobre los pasos de los viajes por las estaciones:
- Fecha y hora prevista (calculada)
- Fecha y hora real (cuando se registra el paso)
- Andén
- Retraso en minutos (calculado)
- Viaje que pasa
- Estación por la que pasa
- Controlador que lo anota (solo cuando se registra la hora real)

---

**R.I.12 - Información sobre billetes**
Como cliente, quiero disponer de la siguiente información sobre los billetes:
- Código
- Fecha y hora de compra
- Asiento (opcional)
- Método de pago
- Tarifa aplicada
- Precio
- Estado
- Cliente que lo compra
- Viaje para el que es válido
- Parada de origen
- Parada de destino

---

**R.I.13 - Información sobre incidencias**
Como controlador, quiero disponer de la siguiente información sobre las incidencias:
- ID
- Fecha y hora
- Tipo
- Gravedad
- Descripción
- Resuelta
- Controlador que la reporta
- Viajes a los que afecta (al menos uno)
- Estación en la que ocurre (si la hay)
- Vehículos implicados (si los hay)

---
---


#### 4.1.2. Reglas de negocio

**RN.01- Habilitación del conductor**

Como administrador quiero que un conductor solo pueda conducir viajes de líneas a las que esté asignado y del mismo tipo que su habilitación, que tenga la licencia en vigor en la fecha del viaje y al menos 21 años, para garantizar la seguridad del servicio.

Pruebas de aceptación:
- Se intenta asignar un conductor habilitado para AUTOBUS a un viaje de una línea de TREN; el sistema rechaza la asignación.
- Se intenta asignar un conductor cuya licencia caduca antes de la fecha del viaje; el sistema rechaza la asignación.
- Se intenta asignar un conductor a un viaje de una línea a la que no está asignado; el sistema rechaza la asignación.
- Se asigna un conductor asignado a la línea, con la habilitación correcta y la licencia en vigor; el sistema acepta la asignación.

---

**RN.02- Compatibilidad del vehículo con la línea**

Como administrador quiero que el vehículo asignado a un viaje sea del mismo tipo que la línea y esté en estado OPERATIVO.

Pruebas de aceptación:
- Se intenta asignar un tren a un viaje de una línea de autobús; el sistema rechaza la asignación.
- Se intenta asignar un vehículo EN_MANTENIMIENTO, AVERIADO o de BAJA; el sistema rechaza la asignación.
- Se asigna un vehículo OPERATIVO del tipo correcto; el sistema acepta la asignación.

---

**RN.03- Prohibición de solapamientos**

Como administrador quiero que ni un conductor ni un vehículo puedan tener asignados dos viajes cuyos horarios se solapen.

Pruebas de aceptación:
- Se intenta asignar a un conductor un viaje que empieza antes de la llegada prevista de otro de sus viajes; el sistema rechaza la asignación.
- Se intenta asignar un vehículo a dos viajes solapados; el sistema rechaza la asignación.
- Se asigna un viaje que empieza después de la llegada del anterior; el sistema la acepta.

---

**RN.04- Control de aforo**

Como administrador quiero que el número de billetes VALIDOS de un viaje no pueda superar la capacidad del vehículo asignado, para evitar el overbooking. Además, en un mismo viaje no puede haber dos billetes VALIDOS con el mismo asiento.

Pruebas de aceptación:
- Se intenta vender un billete para un viaje con todas las plazas ocupadas; el sistema rechaza la venta.
- Se intenta vender un billete con un asiento que ya tiene otro billete VALIDO del mismo viaje; el sistema rechaza la venta.
- Se anula un billete de un viaje completo; el sistema permite vender una nueva plaza.

---

**RN.05- Condiciones de venta de billetes**

Como cliente quiero que solo se puedan comprar billetes de viajes PROGRAMADOS, antes de su hora de salida, y cuyas paradas de origen y destino pertenezcan a la línea del viaje, con el origen antes que el destino.

Pruebas de aceptación:
- Se intenta comprar un billete de un viaje EN_CURSO, FINALIZADO o CANCELADO; el sistema rechaza la compra.
- Se intenta comprar un billete con una parada que no pertenece a la línea del viaje; el sistema rechaza la compra.
- Se intenta comprar un billete cuyo origen tiene un orden mayor o igual que el destino; el sistema rechaza la compra.
- Se compra un billete válido; el sistema lo registra en estado VALIDO.

---

**RN.06- Cálculo del precio del billete**

Como administrador quiero que, en el momento de la compra, el precio del billete se calcule automáticamente como el precio por km de la línea multiplicado por los km entre origen y destino, aplicando el descuento de la tarifa que tenga el cliente en ese momento: ESTUDIANTE 20 %, JUBILADO 30 % e INFANTIL 50 %. La tarifa aplicada y el precio quedan guardados en el billete. La tarifa JUBILADO solo puede tenerla un cliente con al menos 65 años y la INFANTIL uno con menos de 12.

Pruebas de aceptación:
- Se compra un billete de 100 km en una línea de 0,10 €/km con tarifa GENERAL; el precio es 10,00 €.
- Se compra el mismo billete con tarifa JUBILADO; el precio es 7,00 €.
- Se intenta asignar la tarifa JUBILADO a un cliente menor de 65 años; el sistema rechaza el cambio.
- Se cambia la tarifa de un cliente después de una compra; el precio y la tarifa de ese billete no cambian.

---

**RN.07- Anulación automática por cancelación**

Como cliente quiero que, si se cancela un viaje, todos sus billetes VALIDOS pasen automáticamente a ANULADO para poder recibir el reembolso.

Pruebas de aceptación:
- Se cancela un viaje con billetes vendidos; el sistema cambia todos sus billetes VALIDOS a ANULADO.
- Se intenta cancelar un viaje FINALIZADO; el sistema rechaza la acción.

---

**RN.08- Ámbito de actuación del controlador**

Como administrador quiero que un controlador solo pueda anotar pasos y reportar incidencias en estaciones supervisadas por la central en la que trabaja o sobre viajes que pasan por ellas.

Pruebas de aceptación:
- Un controlador intenta registrar un paso en una estación de otra central; el sistema rechaza la acción.
- Un controlador registra un paso en una estación de su central; el sistema lo acepta.

---

**RN.09- Incidencia automática por retraso**

Como controlador quiero que, al registrar un paso con más de 15 minutos de retraso, el sistema genere automáticamente una incidencia de tipo RETRASO asociada al viaje y a la estación, reportada por el controlador que anota el paso.

Pruebas de aceptación:
- Se registra un paso con 20 minutos de retraso; el sistema crea una incidencia RETRASO no resuelta.
- Se registra un paso con 5 minutos de retraso; el sistema no crea ninguna incidencia.

---

**RN.10- Bloqueo de vehículos averiados**

Como administrador quiero que, al reportar una incidencia de tipo AVERIA, los vehículos implicados pasen a estado AVERIADO y no puedan asignarse a nuevos viajes hasta que la incidencia se resuelva.

Pruebas de aceptación:
- Se reporta una avería que implica a un vehículo; el sistema cambia su estado a AVERIADO.
- Se intenta asignar ese vehículo a un viaje; el sistema rechaza la asignación (según RN.02).
- Se resuelve la incidencia; los vehículos implicados vuelven a estado OPERATIVO.

---

**RN.11- Compatibilidad de estaciones y líneas**

Como administrador quiero que las estaciones de tipo AUTOBUS solo puedan ser parada de líneas de autobús, las de tipo TREN solo de líneas de tren y las INTERMODAL de ambos tipos.

Pruebas de aceptación:
- Se intenta añadir una estación de TREN como parada de una línea de autobús; el sistema rechaza la acción.
- Se añade una estación INTERMODAL a una línea de autobús y a una de tren; el sistema acepta ambas.

---

**RN.12- Validez de los datos de los usuarios**

Como administrador quiero que el DNI, el email y el nombre de usuario sean únicos, que la contraseña tenga al menos 8 caracteres y que la fecha de registro de un cliente no sea posterior a la fecha actual, para evitar usuarios duplicados y datos erróneos.

Pruebas de aceptación:
- Se intenta registrar un usuario con un DNI que ya existe; el sistema rechaza el registro.
- Se intenta registrar un usuario con una contraseña de 6 caracteres; el sistema rechaza el registro.
- Se intenta dar de alta un cliente con fecha de registro posterior a hoy; el sistema rechaza el alta.
- Se registra un usuario con datos únicos y contraseña válida; el sistema lo acepta.

---

**RN.13- Validez de los datos de la red y de la flota**

Como administrador quiero que los códigos de centrales, estaciones, líneas, vehículos, viajes y billetes, el número de empleado, el número de licencia y la matrícula sean únicos; que los autobuses tengan matrícula; y que la capacidad de los vehículos, el número de andenes de las estaciones y el precio por km de las líneas sean mayores que 0.

Pruebas de aceptación:
- Se intenta dar de alta una estación con un código que ya existe; el sistema rechaza el alta.
- Se intenta dar de alta un autobús sin matrícula; el sistema rechaza el alta.
- Se da de alta un tren sin matrícula; el sistema lo acepta.
- Se intenta dar de alta un vehículo con capacidad 0; el sistema rechaza el alta.

---

**RN.14- Estructura de las líneas y horario de los viajes**

Como administrador quiero que el orden de las paradas de una línea sea único y consecutivo empezando en 1, que la primera parada tenga 0 minutos y 0 km desde el origen y que ambos valores crezcan con el orden, que una estación no aparezca dos veces en la misma línea, que no se puedan programar viajes en líneas inactivas y que la llegada prevista de un viaje sea posterior a su salida.

Pruebas de aceptación:
- Se intenta añadir una parada con orden 4 a una línea que tiene dos; el sistema rechaza la parada.
- Se intenta añadir una segunda parada con menos km desde el origen que la primera; el sistema la rechaza.
- Se intenta añadir a una línea una estación que ya es parada de ella; el sistema la rechaza.
- Se intenta programar un viaje en una línea inactiva; el sistema lo rechaza.
- Se intenta programar un viaje con la llegada prevista anterior a la salida; el sistema lo rechaza.

---

**RN.15- Registro de los pasos por estación**

Como controlador quiero que la hora prevista de un paso se calcule como la salida del viaje más los minutos desde el origen de la parada, y el retraso como la diferencia en minutos entre la hora real y la prevista. La estación del paso debe ser una parada de la línea del viaje, el andén no puede superar el número de andenes de la estación y el paso solo tiene controlador cuando se registra su hora real.

Pruebas de aceptación:
- Un viaje sale a las 08:00 y la parada está a 20 minutos del origen; la hora prevista del paso es las 08:20.
- Se registra la hora real de ese paso a las 08:25; el retraso es de 5 minutos y el paso queda asociado al controlador que lo anota.
- Se intenta registrar un paso en el andén 7 de una estación con 4 andenes; el sistema lo rechaza.
- Se intenta registrar un paso en una estación que no es parada de la línea del viaje; el sistema lo rechaza.

---

**RN.16- Gestión de las incidencias**

Como controlador quiero que toda incidencia afecte al menos a un viaje, que si ocurre en una estación esta sea una parada de la línea de alguno de los viajes a los que afecta, y que una incidencia resuelta no pueda volver a marcarse como no resuelta.

Pruebas de aceptación:
- Se intenta registrar una incidencia sin ningún viaje; el sistema la rechaza.
- Se intenta registrar una incidencia en una estación que no es parada de la línea de ninguno de sus viajes; el sistema la rechaza.
- Se registra una incidencia que afecta a un viaje y ocurre en una parada de su línea; el sistema la acepta.
- Se intenta marcar como no resuelta una incidencia resuelta; el sistema lo rechaza.


---
---

### 4.2. Mapa de historias de usuario

**1 — CONSULTA Y COMPRA DE BILLETES** (Cliente)
* RF.01 - Búsqueda de viajes disponibles
  - Buscar viajes por estación de origen, destino y fecha
  - Ver la hora de salida y de llegada de cada viaje
  - Consultar el precio del tramo y las plazas libres
* RF.02 - Historial de billetes del cliente
  - Consultar los billetes comprados
  - Filtrar por estado y por fechas
  - Ver el gasto total del periodo

**2 — CONTROL OPERATIVO DE LA RED** (Controlador)
* RF.04 - Panel de pasos de la central
  - Ver los pasos previstos del día en las estaciones de la central
  - Consultar la hora real, el andén y el retraso de cada paso
  - Detectar los pasos con más de 15 minutos de retraso
* RF.05 - Incidencias abiertas de la central
  - Listar las incidencias no resueltas
  - Ordenarlas por gravedad y fecha
  - Filtrar por tipo de incidencia

**3 — GESTIÓN DE LA RED Y DE LOS RECURSOS** (Administrador)
* RF.06 - Ocupación de los viajes de una línea
  - Consultar los billetes vendidos de cada viaje
  - Calcular la ocupación de cada viaje y la media de la línea
* RF.07 - Puntualidad por línea
  - Calcular el retraso medio de cada línea
  - Ver el porcentaje de pasos con más de 15 minutos de retraso
  - Filtrar por tipo de transporte
* RF.08 - Ingresos por línea y tarifa
  - Calcular los ingresos de cada línea
  - Desglosar los ingresos por tarifa
  - Ver el top 5 de líneas y filtrar por método de pago
* RF.09 - Vehículos con más averías
  - Listar los vehículos con averías en el último año
  - Ver su estado y si tienen averías sin resolver
* RF.10 - Conductores con licencia próxima a caducar
  - Listar los conductores cuya licencia caduca en 60 días
  - Ver los viajes que tienen asignados después de la caducidad

**4 — CONSULTA DE LA PLANIFICACIÓN** (Conductor)
* RF.03 - Agenda del conductor
  - Consultar los viajes asignados en un rango de fechas
  - Ver la línea, el horario y el vehículo de cada viaje
  - Identificar los viajes cancelados


---
---


### 4.3. Requisitos no funcionales (opcional)

*R.N.F. 01. Alta disponibilidad del sistema*

El sistema deberá garantizar una disponibilidad del 99.9 % anual, ya que la venta de billetes y el control operativo funcionan todos los días del año.

*R.N.F. 02. Capacidad de usuarios concurrentes*

El sistema debe soportar al menos 1.000 sesiones simultáneas en horas punta, garantizando que la búsqueda de viajes no supere los 2 segundos.

*R.N.F. 03. Respaldo de datos periódico*

Como administrador quiero que se realicen copias de seguridad incrementales cada hora y completas cada 24 horas para no perder ventas ni registros de pasos.

*R.N.F. 04. Tiempo real en el control operativo*

Como controlador quiero que los pasos e incidencias registrados se reflejen en el panel de la central en menos de 5 segundos.

*R.N.F. 05. Accesibilidad multiplataforma*

Como cliente quiero poder consultar viajes y comprar billetes desde el ordenador, la tablet o el móvil, en los navegadores más utilizados.

*R.N.F. 06. Seguridad de datos personales*

Como usuario del sistema quiero que mis datos personales y de pago estén cifrados en reposo y en tránsito, cumpliendo el RGPD.

*R.N.F. 07. Auditoría y trazabilidad*

Como administrador quiero que el sistema registre cada cambio en viajes, billetes e incidencias, incluyendo el usuario y la fecha.


---
---


## 5. Modelo conceptual

### 5.1. Diagramas de clases UML

![](https://uml.planttext.com/plantuml/svg/hLVDSjis4BxpAL1TEkDfd3f7JTe9BN4QjOgiaLHVEZsioRKC1mHO0FIXIPwYJz9hhtwnBW3-W19RipFrHHBmOVVRtG-xy3jZGTkw5CbNzW5BP9K0BfFaQ_RT2ty4MQpJVRPdszrgirXjqtMsdt8k5s0C-zdKeBbYdnB62iddR6yrbqVw9LLvfp5QW0g5u8Mw6bbxqwwnNxwzlBpwbRRkCN-03UIyv2YjchCbMAHrYmBlbLIH5Io1Y-XthgJLOF3vJpWZr13krhyaJIGBuVoWZyJxtk6H6wiZptJmdYmUUAKE_dj_EYihWL24HCYwHAtQfOY2jxkIHuscDsj014PBLTy9Z1YvC9GW4zgRjRLsOH_Snm1LrBbjCC7rckSeSnv7_m1tN71B-LIo2K63D9NIdeHdjW2on0ie-lEUO-ShBKekNL8wJWLM93meGudESegk4C8ZSrNme_etWUIy9j_HGi4rve5mjtPM_hu49aJtltgZF8LijTQx7AUoG8bcpbQacYFgdiYQIuI9B7e7Wt9KH8MhhT8_bPqkwBRabZzHKQwL8cN9tkCMg2B1fT94goV565MijieiqHHue_bnkFkn76oSIl0M7tXU2pKUpJ-GBu40T0hEBtMf2XInYHmgy9ABINanfiLlDJSy5AIvAaX5S1SgyvyjkOWkXqSSv-fjlbSQza0Dfr7sWPSOxwq57YcHMurFfF8XwCItynGNmAY1_bvtDaUDTRix1D7lz8a2ULB6rnfTJrCVGZb7P7VDXK3xKlWBLLPwI0PCqs4Rar6vqAf2RS6P-j1z7s-5hMWZlGvJrl3h2Q-enHI-ptZE_5m3Zl20Qg-u_Z0j7pKyeHVH3ystmNQ19jUyEhdRr8Hh57PudoODpFVPBgDHcKwQa-s4VFlvrQjso0mNsq6H959H_KX1WikFnF1JhjoMXM-eEPd7Mbhuag0icCCbIJTpWkb-MfplX0bniZxevl_L-QH4xR8bMsRii4it--tDxf1DEHQFlTdLvUN5Z17PsTMi6oTpHXzty0WC9Vi-QPSTn2FzcUuwpfcfAzHq2O70eJaxw8N3ll7Ofd_EcOkvTh9brCm8tMpCUWwnMMI6s-U_6Xh3uTYIePF1vPmToJ2TT2pweTsQZd1q7u_ILSaXfoNwPfljqiNg-O-Do_VjAlrnsYCkDCmel9O39SpIUClHapY3TNDXJjU86khlZYuzkyQmVQmklz8_CLIJtmRSLiEN8kgaS_QMxFjd65M4TkWg9mF4U6LyFKPnhhFD1YyhoZSf6ZfAqn9-csqEgSlrzMgzpWxJijrsw3WvpQipI4_tD4Qm8LbK6nBbEABJiVBp_0LGuVGerUIOtRy7o-cDBshlGpL4gTVe7WsEJeXwx8o_eMtiG7E1RYUCOqDr8o6elDOQWnv6y1S39NFgTpmFnfDtrEhS_rF9tm00)

![](https://uml.planttext.com/plantuml/svg/ZL91ReCm4Bpp2cvzHQKiU4CTOHiP6wczH5QWBHM1Y40lLHxHD_LZNUCeLTDABGSOhsR6ioDMnycDqxplefluze-7A2YjAFz3RVfv7vjvx8VuBOfZ0H_l886G0SsGlbAbTnYTeZEpFGncTFtnC8nJiqZ06fNOqaiqoczCfD2xTkX_uyKnbmQrK0poYyWBwg5gdjlTt8L4ga0DXbUACCgj0599BZXAuqTGeUR0F4nW0zTEhNi9AGkjCWqYCCadjRhqSCqbvFmXp5EGAUOUVzlNZUsZMrmob9GcznQbiOpxC7JOs8JdmOBBDGtvrqgYcOPwADnJM8TgtQ3n1UCQq_DUK1HReIf-NKJITbrphhcYcCiDjWmtWRG_el9-rzODlKBSK0u1ZKR3iY-aAMSOOWiqgBJALSPJpoenivepOBvs4boiiz6zDhMhh-nph1ORnQWKvXseuZ2ozzk0Jz6gwMl_ttu2)


![](https://uml.planttext.com/plantuml/svg/XLV1Sjis4BtxAt39J39L7CkftRIPp4GPAwrIH_98SWwzmIGY8o415Y0rKVycnnvooEIMgtwiRnS0ITbiEvDnQ1BOVVjsz-twfQ-bgvkoE3AsLa9wCJuIujg8p9gyoMhhXBU55LMZSXLVQYUsMdvGNk1LiVzY5Av9KU3dduqIojVxpx2aDqRc5jPsE5U8KllIYbfNba_vHjpA6rteMcPw_ysCo3XiY49docHQ2cNWPWC0Yj-_LzcjP4lidEtMocXbSYiax2jZlJWT2xd_Qltn4TuBYkceZUmKTwQuhcxtNx86GG5-Ou8vFDy0b793M0aLXybE5L56eEW1lXTNq-LaFNkt6FBv55VccjnqX1h-lOF1t1eA1kuJRnuNyJCnpPGfoeMio3N-5G2eoieEkVqnX6hstqlbE51GNQWQbjvDBcSNYzL1y2Obs3ULSjBXDcBEP8NSv38FhBTu4yHZScB8Ik3hZYsab-X43FTyKwfRcc5EcNemZ3DuM57v8VGjFYFirXOyH6wkbejVbvEt4xAy4zB4hwWmBmlW9voNKbJIoPmgI5YdDp2reo1pIhsljR5S0aQ00Cf4HhdeCd-dyF2BTGGdvoSsrrOGLQ8BhL3mWUXWACBpaAZAgKpRW0ZLfTy7Xp5O2l-z_Y1JtajR4cFSVaYJBIidVu6XQEL5VBYoxlTIV18FFvONokTgaN26S1-Bm_SXZ4TqOOoFE9OrvERH2APZS_QmPGMbJOL6K2scXzFL-lfYDfclf-BqvC58lBb-DRj4RiHJ-cqsVurFiqjnTlBWKKnCDDeUL9y0f6lfyxFGqe6Tra3u20h6fqF4_WJR4w2K9bC5-ZNL-aZKbchIDmDrMKaFagMOpAy9oN6Gmb3NhsTpdFg30BObdgnxDGJXMQkajKFVveTQAd4CkE2IGtEgievUQ8XVpWheayWWbqQH871xRhL77NjHaRr6G2rh1xBG9FR6gRvWX73ed2gWpaCOVmuqERNH7cQO9uB42I_tdmF3PsXLqzI1RwTmq7DFRaYo9Ex87cmIBXN4SpbTBoUhnIX5X_OBQ0v88QZC1dqWvqD0noVCPjzHwsRoRhgSJM3Qg9ukXxT85tgOX3JfL-16bnKcZNmEgvBYHsQs2eaSYMsZy4Xby9_AFXvpzVfUXZf0r-l5g-jLBzr9teC87KnEgWLmUxF_xaSil9sTzN8w3qOEpzSkofT7FwodoxUBYyab6ofl41_T7SpsE8x0Y_biH6IhKkeYo9cn9LKFJGNVe26fd8pOVpSw8rlSg9mqwTN-gupZ8vt593Aq7a3EIy3K-FyPkiF9h5RWDjvF8poLMvh0IKgwCKHCMO-xsaOPXgL65eD1qOozHDZP_bkEXO4PYbsX_AYNdr7YSDIhXb7gc5sh1vG6TJ0zCMSBXQ8QtNdVBYkiJQMi7LkLzyW3AavouxbCRjg2wEuyvpAbrEA8iOdptX0-M1lkGf4q7ZaCrSuJQhQF9OCfvSwwg0idWpJ6dI7DDQwkNhbIayTP23CXDZX3JNYLDRNUMc99_ILf7uE5SHgxJfSa4d7yXaevQGLbXsT0p6aGYMwOxc8fRsN1i3C4f4nQ71ZZSHI4a5-ia5tzW3F74vmtA3pvk4JInf72eFjpbh7OePMp6oTBsQwtT2SsdJOeGBsLzqeP5RDXNNCAmbpBWxrA-RjbJCKTbvA15D2-yuHD_sQTl4ecNuZstOelTzk8-24nUJZYoLTWd00_YPhzDfBUCxXKaB_7ufxJ66T7ReYBPqExwL1DT6lLmB8K9oZVIXhHcuOQUMPvmrFuV83hE5GaAch_zm60k_lglxH2mDI6C4Zv-Vsn8W42hBSBYEmI-X10uVnMxj8s4N_hhlDMizB2PerpF8-QVf46FVfV2iCGbSMcCK5ekZy5mZZZeSb0Z-z7W8x148ERbgWjZpT16kKoMbY2MEDxEjjZvoMUw4_2ety0)


---

### 5.2. Escenarios de prueba
#### 5.2.1 Retraso en la línea Sevilla - Dos Hermanas
![](https://uml.planttext.com/plantuml/svg/ZLZDRkCs4BxxARZfeK01svHi9tQ0BQAr1QntvH_OJguBHc8SffBeKbA0fkWZzD37w64FHM-z-iKwGygAADj8SafcXiDlFivyf7AJvKpbHHAtFkIFFE5a5pEHjbe_aezl_438ujCNVxDOauaVaB6tNboJbRzPmI_4dvF08y7-pxdlaRL_DmtWppQPGF1dVpNpvjxwFLkqvFqJ3tDo4LA7N9CnJtF5uWl2CeAMtrk4X38IMqa-aeinTIx0aChaNd5jCE5apPz573DqXgA8M8JEcZ4IYeUXa2dQlUSEYJZvoj8CTXcB_3VYk1YLyvW_o5HlDHhqAQME0nl-yGgIfRbCXKIW4dQMCOkaqc0F7WGSfG9JzAZZzlg3oy36x9b8DB8TZsCHIGVjgqAyr8qk6cTCxR-dQ7xWuIERir0a0ef6ZDJjEaxN6LqD6zWl7STrtLwlX-jumaICrX9XHy4-Dy1QcgaYPnsUQTQm79Rn_JzCyvgh-0UNkfVi5VjjLZ0bz0PCbLZJ8k5A-iakvi04klpPiaqTMY6Ufbl5CtGvWouWTe4Ky6KiBfEv3gKTYXKKIiEVUVk_e7lgjCT5A1YGxaM9I4K6I0-q6q-DT7TuTJdezzolDkb14Uw_isFE9U8_OlsERzbfpXstItl0-P0sEH_q7KsxnRc6rr5wbxSuX-ASz0EIVfBpM5LOpx1kXgF1EdMwT8Ii3spMXoNh4T-1Eh2ahEzY6RDKF8WGYjx_crhD3xhnmZoL0EtNn0TLmO7Ifr3ps0FhDmTsYP4uVJhwVVEwB00SXqKn6RFmKIebITRLGv6B7UxZtMuMdsxN5JLU6l6KP-2vh1SGoUmpXttJumhghcO9hbt2H6Ra46iNqFISKXs0ncBTZAHFQoLCvnjGpSN42qvKqRU6GGjb85BEp0WSoMJGPBra5kMv0V68m1r05d8frTS4kwVZO9EmC1VFsAIvAhZL4WXboM0U3PQTWI8L8CTfWTzXOejSPXEUHNoXn5OxCEalISC6_LXFxJPIkrPgzrngzrHkPs0dX_eBQ2Sjur4HvgMQbEQwd8n0mA-6evbDw4m77id9GkMbSbXoCe7JVZcj9oxjqalKaq5JJxI0z_jzIqyCm8xK-xmfub3RJwWdoKb1IMI5zeoWkATad0wxe2aWA4DBK9pHm0YAoHM8aASepTYEqt6xtx_IFVd8xaKipE1PVQTt6JCu307JL5lU0m4Rm7xkg7w0zqMcn-2EFugmYAK-FcEqPm6ojyqu7BLwmdA5YpL8lAhRmMoEaOa4hT6hfqgyC4M4bkIGxPX61vx1u83PYtujH2RAWb1k-uWM-vE3mcWw5qj_vMscTujw2SzF-C306WHxuhg0qcHNSFUbJUlQ_bagjcRGN8ZReVW6m4E6Wxccj1uKn72y4Ligc7v0SXIj9wN2wC-_ZMzNQmlYZjt7-h4JOxyQZCPM6v6hg-5mDA9qqr1wZ3kQa2yYsV-TykE7pfZ1jIxFNBfzytAW_UQGZ4PuvpOUEXfXvqd0dSPVRaAuBxWyFI4QOmSJdvoGNPcZGhNYMtnzI4EblbTTFRYmuW4p-klDxMJgWPPRpKffUTIVG8PvIUJ1skZNjZ5RnpsMoKvXVfY4mm4wm-kUrkRizMs2lSjp6SabqzcyvVBRR05FypCO3tAFYpjsEznvmNJIQ8PC6hdFf7txQmUMqQqGdsqwkqLNdCN78LW7IutEzp2judXgScRqNgj_0vXx3fZxNc3ksy3wj0RCEGtCkcP46ffpduAOHLhHDB3IZiX4LEQgjZwzRQbUvTSN6BQAFNCZHe5_v-kdN1OgiJiyE5O66puwN7guAmbWhxy1o4ugKgI4vImB9Nf13hssdWSGVBXiD5KFBCxqnV-kZyQL7tZZwMBkhq5LDYl_y1Nvhk_1muTKkqtC9o5KSS-U66BxkOKcy5XFqQpOSGM7obxzzakl7c0-6234FAEsqF30b_QKgT4Smi0LE0kQdrUVUyAtEu68aqpa-_zAqB3i69CTKYf_XGi0vo0z8IVCyXxkFGNz2LSJZ2f8cXLHFMr2_RG1VIrnbevg2n2EROePS8U3664bfUY7MdIgvRM8wkQ2JuVcOZHBy-oo7KXTX6o3T0CbMZFgkPJHLgQd5flM1Bdl2Je-0SFxORrDVUNJoru_wLagyzTwgyNd0ieXjY8K1n_4iAEOgWG6Wmwzmool3L261TnP1cVhXiCnmZzlMly3)

#### 5.2.2 Avería de un tren en Dos Hermanas
![](https://uml.planttext.com/plantuml/svg/dLZDRkCs4BxxARZfeQVOb6pv9y0MKHplRhAE4pW_G8yJYN6Oog9BIG6Qee_GGz4dw0FieTXRhtwnpf2IBSfED-XUifcXPhxvE7_CSPQ3pejbqdgNFugbOAi4PDfgVS_UV-CV7hayEP_SN5wpqycKZSFhooCMtatcwzz3bB3R6RkPJsRiHrJDnfDfE3vR_papP-_EmlF9MroqrFsJY79s476F7R6nI7CDoG63Z97arnPZaOhbGh7tx63ClGCKf6fvhuKHsEFiMZpB905IHhA88IPbJHXBBQ98gfJauNERnO9zXZH3BsEP_y8ydqxb8X4FAZMkHa6FS-vvwF2tBKX8SvLAHK0LUbO9n4eRi9M60CUf91DTxldTNj2VkfX3UvA4i1998cFbaNnUo9Uwq2VX1UZrbvJ43o9wX1b4SYanQCB8_OxdTRpHODZ0tlSyt_UxtIvz9vOW4vAM2DiQ_HmZQsccYnpQ8ZEiKJYGYVNVO7ZDTVATp_q-RB7VPWLeQHo0Bh6cnL9eDLck4e5Ca6foSNN8FRv1V9OkjCX8vGKTHEmZAQZB82cD-HxdRKuH5Dh0lmZNVuIpi4vxKaGIaFGmNifKPeYqejrgQgJxmq4_w7Nzpoxfqo9QVu5TpXNXts7zJYnWF-UUt-5Tv7p8cvm7FS_Gxd1kuBMryV8jpZ4uBtr7fE_bFD4RhA-mRekZmJhtEdn4h0SkwyEIzLYii3l0ieplu2g1L3x828DUVqsTvCymW-2ym7Q2Lp717rHGvXPg6hTW9xpdtaDPa-oQlc3ca_zTj5d754OkL-IBEj66cp2DHIeoSs7r46ALVH9w2IdQQCHGLpM3yDqWJbN6ghCk-gPcNmY83HAJZgp7Qm6SpMucyulBqt2w9unUFOe8OldIn6-5JUJzHhzS_nNRojrYtieSj9W8Bq1ugojx4zs1KxRSHvHJcGgmnOg_km2dJMehPuTi2ylrk4ACKbqf_Nb9wTtcrFqWokKpLL6k2r67iEeXWYl0Xc4XuE-4G6a4JDc1_yUMKkGgEnLPB2wrN1W5bSPFouOC2wPkEcYO3XpJ_ckcJIKsRNkzXl5-mtZVCTvzrJZVXzpp0zUyLb4rnU8YoijcQgNr2UO5_S5mnA_SIvehpDxT0JQ3Pz1xkkb7cRmom0BgJTvejDDCkzrUhnS4WTDC3RnsQhrygvlUQ66RgTxRJNMw1VjAE_NtjLCSkDZ_iPsEt7RA0zjEhQsfZ4HAWubI_6ny60nzK-cFS2yJQOjscz76nHZm8YIMPEtRBZhpq5dNkRiS8-DTlBmxyIYZ8b7cxagfMrxau91tTujegMAHs9Kg_83Tz5dQDWmhC238kSaaWosCVova9alKDCVx5GK2Mv3XZDR2i_3qiexq-GbNg04XbV0a3CnIvCAyEpyawORkJqh3DM3-W9su7f7Wzp6vZxQWwD0qmK4TmvN6ha73nptj7VLu7MAvfBeO8z0u-wWK4afBKVPI8wol5GDAoI2OD_gfERXJ2TFrrvNONUQkj1IvsbyBNTxX0wo58DXPB8BHQ3WS39nQi0ZRYK8_nv7IMgXNDZbpaEpkhOF8MDX0cei5hLSsfJjOdyXaZm3X-GUoTtvxSjQay9xpyfvFi7UBaiDAwbxroQ4LEtSzLikL9kjykBqztzurP1L3FM9cYGJ6wWgCjPjmZg-JS2--Qb2WRD3cJXw4izjc22l8b9qKcNAcgbLG39qDt5VIhPcSSm79xX6QE93QBawJgwC5NPUwiDtSpAGQC9b6t4pHC-m9iMaC1bSf9s0oBgVDnlEELxDobnt05Yh-lj3mB6ojVvoZr2o3MQJbgbe1Fa22JGAXYWI9IFFrL_pcGU6nnFGR1Wn7jNc2nMPLQAu_s3GBaHYc7Y39p6H-qxDpRXwJbxF9DPlCi6TLxz0tlIYhfzZX8REFIiHt3q-4bFtG8X5gd6KsArP2uvt2LkzkYdiEL4jONMLV8wYqcyy2KmwfD1eKeDoi8n6cUq7Po5PArtJ1V-ZwUtHeR2SGmJAPh_yfOqMJkw4qZlITO5nbsQqt0M6aEIvwaM3WQ3SZIMFEonSgCsn3pf5guuZCne4TiGp2oZSUiDmNANrF3geMOW2MRJeolMBpUUt8PjhWWwRnjQ5TsMt8LH2lCLqJDbiamrHxtPQs3H5C8w0KhnrocBTaLghjtmaWLVaMRbcspWajK9TJ1JNFR500bZPw0KVhNgkA2Xm25iRspEPY96ut-AWp9bh70ky0_nxK-XS0)

---
---

## 6. Matrices de trazabilidad

- Matriz de trazabilidad entre los elementos del modelo conceptual y los requisitos.

# Matriz de Trazabilidad - Entidades

| Requisito | Usuario | Cliente | Empleado | Controlador | Conductor | Administrador | Central | Estacion | Linea | Parada | Vehiculo | Viaje | PasoEstacion | Billete | Incidencia |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **RI.01 - Información sobre usuarios y roles** | **X** | | X | | | X | | | X | | | | | | |
| **RI.02 - Información sobre clientes** | X | **X** | | | | | | | | | | | | X | |
| **RI.03 - Información sobre controladores** | | | | **X** | | | X | | | | | | X | | X |
| **RI.04 - Información sobre conductores** | | | | | **X** | | | | X | | | X | | | |
| **RI.05 - Información sobre centrales** | | | | X | | | **X** | X | | | | | | | |
| **RI.06 - Información sobre estaciones** | | | | | | | X | **X** | | X | | | X | | X |
| **RI.07 - Información sobre líneas** | | | | | X | X | | | **X** | X | | X | | | |
| **RI.08 - Información sobre paradas** | | | | | | | | X | X | **X** | | | | X | |
| **RI.09 - Información sobre vehículos** | | | | | | | | | | | **X** | X | | | X |
| **RI.10 - Información sobre viajes** | | | | | X | | | | X | | X | **X** | X | X | X |
| **RI.11 - Información sobre pasos por estación** | | | | X | | | | X | | X | | X | **X** | | |
| **RI.12 - Información sobre billetes** | | X | | | | | | | | X | | X | | **X** | |
| **RI.13 - Información sobre incidencias** | | | | X | | | | X | | | X | X | | | **X** |
| **RN.01 - Habilitación del conductor** | X | | | | X | | | | X | | | X | | | |
| **RN.02 - Compatibilidad del vehículo con la línea** | | | | | | | | | X | | X | X | | | |
| **RN.03 - Prohibición de solapamientos** | | | | | X | | | | | | X | X | | | |
| **RN.04 - Control de aforo** | | | | | | | | | | | X | X | | X | |
| **RN.05 - Condiciones de venta de billetes** | | | | | | | | | X | X | | X | | X | |
| **RN.06 - Cálculo del precio del billete** | X | X | | | | | | | X | X | | | | X | |
| **RN.07 - Anulación automática por cancelación** | | | | | | | | | | | | X | | X | |
| **RN.08 - Ámbito de actuación del controlador** | | | | X | | | X | X | | | | X | X | | X |
| **RN.09 - Incidencia automática por retraso** | | | | X | | | | X | | | | X | X | | X |
| **RN.10 - Bloqueo de vehículos averiados** | | | | | | | | | | | X | | | | X |
| **RN.11 - Compatibilidad de estaciones y líneas** | | | | | | | | X | X | X | | | | | |
| **RN.12 - Validez de los datos de los usuarios** | X | X | | | | | | | | | | | | | |
| **RN.13 - Validez de los datos de la red y de la flota** | | | X | | X | | X | X | X | | X | X | | X | |
| **RN.14 - Estructura de las líneas y horario de los viajes** | | | | | | | | X | X | X | | X | | | |
| **RN.15 - Registro de los pasos por estación** | | | | X | | | | X | | X | | X | X | | |
| **RN.16 - Gestión de las incidencias** | | | | | | | | X | | | | X | | | X |
| **RF.01 - Búsqueda de viajes disponibles** | | | | | | | | X | X | X | X | X | | X | |
| **RF.02 - Historial de billetes del cliente** | | X | | | | | | | X | X | | X | | X | |
| **RF.03 - Agenda del conductor** | | | | | X | | | | X | | X | X | | | |
| **RF.04 - Panel de pasos de la central** | | | | X | | | X | X | X | | | X | X | | |
| **RF.05 - Incidencias abiertas de la central** | | | | X | | | X | X | | | X | X | X | | X |
| **RF.06 - Ocupación de los viajes de una línea** | | | | | | | | | X | | X | X | | X | |
| **RF.07 - Puntualidad por línea** | | | | | | | | | X | | | X | X | | |
| **RF.08 - Ingresos por línea y tarifa** | | | | | | | | | X | | | X | | X | |
| **RF.09 - Vehículos con más averías** | | | | | | | | | | | X | | | | X |
| **RF.10 - Conductores con licencia próxima a caducar** | X | | X | | X | | | | | | | X | | | |

# Matriz de Trazabilidad - Asociaciones y Restricciones

| Requisito | Controlador → Central | Central → Estacion | Linea ◆ Parada | Parada → Estacion | Administrador → Linea | Conductor → Linea | Viaje → Linea | Viaje → Vehiculo | Viaje → Conductor | Viaje ◆ PasoEstacion | PasoEstacion → Estacion | PasoEstacion → Controlador | Billete → Cliente | Billete → Viaje | Billete → Parada (O) | Billete → Parada (D) | Incidencia → Controlador | Incidencia → Viaje | Incidencia → Estacion | Incidencia → Vehiculo | Card_Linea_Parada | Card_Central_Estacion | Card_Central_Controlador | Card_Paso_Controlador | Card_Incidencia_Viaje | Herencia_Usuario | Herencia_Empleado |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **RI.01** | | | | | X | | | | | | | | | | | | | | | | | | | | | X | X |
| **RI.02** | | | | | | | | | | | | | X | | | | | | | | | | | | | X | |
| **RI.03** | X | | | | | | | | | | | X | | | | | X | | | | | | X | | | | X |
| **RI.04** | | | | | | X | | | X | | | | | | | | | | | | | | | | | | X |
| **RI.05** | X | X | | | | | | | | | | | | | | | | | | | | X | X | | | | |
| **RI.06** | | X | | X | | | | | | | X | | | | | | | | X | | | X | | | | | |
| **RI.07** | | | X | | X | X | X | | | | | | | | | | | | | | X | | | | | | |
| **RI.08** | | | X | X | | | | | | | | | | | X | X | | | | | X | | | | | | |
| **RI.09** | | | | | | | | X | | | | | | | | | | | | X | | | | | | | |
| **RI.10** | | | | | | | X | X | X | X | | | | X | | | | X | | | | | | | | | |
| **RI.11** | | | | | | | | | | X | X | X | | | | | | | | | | | | X | | | |
| **RI.12** | | | | | | | | | | | | | X | X | X | X | | | | | | | | | | | |
| **RI.13** | | | | | | | | | | | | | | | | | X | X | X | X | | | | | X | | |
| **RN.01** | | | | | | X | X | | X | | | | | | | | | | | | | | | | | X | |
| **RN.02** | | | | | | | X | X | | | | | | | | | | | | | | | | | | | |
| **RN.03** | | | | | | | | X | X | | | | | | | | | | | | | | | | | | |
| **RN.04** | | | | | | | | X | | | | | | X | | | | | | | | | | | | | |
| **RN.05** | | | X | | | | X | | | | | | | X | X | X | | | | | | | | | | | |
| **RN.06** | | | | | | | | | | | | | X | | X | X | | | | | | | | | | X | |
| **RN.07** | | | | | | | | | | | | | | X | | | | | | | | | | | | | |
| **RN.08** | X | X | | | | | | | | | X | X | | | | | X | | X | | | X | X | | | | |
| **RN.09** | | | | | | | | | | X | X | X | | | | | X | X | X | | | | | | | | |
| **RN.10** | | | | | | | | X | | | | | | | | | | | | X | | | | | | | |
| **RN.11** | | | X | X | | | | | | | | | | | | | | | | | | | | | | | |
| **RN.12** | | | | | | | | | | | | | | | | | | | | | | | | | | X | |
| **RN.13** | | | | | | | | | | | | | | | | | | | | | | | | | | | X |
| **RN.14** | | | X | X | | | X | | | | | | | | | | | | | | X | | | | | | |
| **RN.15** | | | X | | | | X | | | X | X | X | | | | | | | | | | | | X | | | |
| **RN.16** | | | X | X | | | X | | | | | | | | | | | X | X | | | | | | X | | |
| **RF.01** | | | X | X | | | X | X | | | | | | X | | | | | | | X | | | | | | |
| **RF.02** | | | | | | | X | | | | | | X | X | X | X | | | | | | | | | | | |
| **RF.03** | | | | | | | X | X | X | | | | | | | | | | | | | | | | | | |
| **RF.04** | X | X | | | | | X | | | X | X | | | | | | | | | | | X | X | X | | | |
| **RF.05** | X | X | | | | | | | | X | X | | | | | | X | X | X | X | | | X | | X | | |
| **RF.06** | | | | | | | X | X | | | | | | X | | | | | | | | | | | | | |
| **RF.07** | | | | | | | X | | | X | | | | | | | | | | | | | | | | | |
| **RF.08** | | | | | | | X | | | | | | | X | | | | | | | | | | | | | |
| **RF.09** | | | | | | | | | | | | | | | | | | | | X | | | | | | | |
| **RF.10** | | | | | | | | | X | | | | | | | | | | | | | | | | | X | X |


---
---


## 7. Modelo relacional en 3FN

A continuación se detallan las relaciones resultantes tras la transformación del Modelo Conceptual al Modelo Relacional, garantizando el cumplimiento de la **Tercera Forma Normal (3FN)**. Las claves primarias aparecen subrayadas y las claves foráneas en cursiva.


### Entidades Fuertes y Subclases

* **Usuarios** (__<u>id</u>__, dni, nombre, apellido1, apellido2, fechaNacimiento, telefono, email, contraseña, nombreUsuario)
    * *AK: `dni`*
    * *AK: `email`*
    * *AK: `nombreUsuario`*
* **Clientes** (__<u>id</u>__, *usuarioId*, fechaRegistro, tarifa)
    * *FK: `usuarioId` referencia a `Usuarios(id)`.*
    * *AK: `usuarioId` (herencia 1:1)*
* **Empleados** (__<u>id</u>__, *usuarioId*, numeroEmpleado, fechaIngreso, salario)
    * *FK: `usuarioId` referencia a `Usuarios(id)`.*
    * *AK: `numeroEmpleado`*
    * *AK: `usuarioId` (herencia 1:1)*
* **Centrales** (__<u>id</u>__, codigo, nombre, ciudad, direccion, telefono)
    * *AK: `codigo`*
* **Controladores** (__<u>id</u>__, *empleadoId*, turno, *centralId*)
    * *FK: `empleadoId` referencia a `Empleados(id)`.*
    * *FK: `centralId` referencia a `Centrales(id)`.*
    * *AK: `empleadoId` (herencia 1:1)*
* **Conductores** (__<u>id</u>__, *empleadoId*, numeroLicencia, habilitacion, fechaCaducidadLicencia)
    * *FK: `empleadoId` referencia a `Empleados(id)`.*
    * *AK: `empleadoId` (herencia 1:1)*
    * *AK: `numeroLicencia`*
* **Administradores** (__<u>id</u>__, *empleadoId*, departamento)
    * *FK: `empleadoId` referencia a `Empleados(id)`.*
    * *AK: `empleadoId` (herencia 1:1)*
* **Estaciones** (__<u>id</u>__, codigo, nombre, ciudad, direccion, tipo, numeroAndenes, *centralId*)
    * *FK: `centralId` referencia a `Centrales(id)`.*
    * *AK: `codigo`*
* **Lineas** (__<u>id</u>__, codigo, nombre, tipo, precioPorKm, activa, *administradorId*)
    * *FK: `administradorId` referencia a `Administradores(id)`.*
    * *AK: `codigo`*
* **Paradas** (__<u>id</u>__, orden, minutosDesdeOrigen, kmDesdeOrigen, *estacionId*, *lineaId*)
    * *FK: `estacionId` referencia a `Estaciones(id)`.*
    * *FK: `lineaId` referencia a `Lineas(id)`.*
    * *UNIQUE: `(lineaId, orden)`*
    * *UNIQUE: `(lineaId, estacionId)`*
* **Vehiculos** (__<u>id</u>__, codigo, tipo, matricula, modelo, capacidad, fechaAdquisicion, estado)
    * *AK: `codigo`*
    * *AK: `matricula`*
* **Viajes** (__<u>id</u>__, codigo, fechaHoraSalida, fechaHoraLlegadaPrevista, estado, *lineaId*, *vehiculoId*, *conductorId*)
    * *FK: `lineaId` referencia a `Lineas(id)`.*
    * *FK: `vehiculoId` referencia a `Vehiculos(id)`.*
    * *FK: `conductorId` referencia a `Conductores(id)`.*
    * *AK: `codigo`*
* **PasosEstacion** (__<u>id</u>__, fechaHoraReal, anden, *viajeId*, *estacionId*, *controladorId*)
    * *FK: `viajeId` referencia a `Viajes(id)`.*
    * *FK: `estacionId` referencia a `Estaciones(id)`.*
    * *FK: `controladorId` referencia a `Controladores(id)`.*
    * *UNIQUE: `(viajeId, estacionId)`*
* **Billetes** (__<u>id</u>__, codigo, fechaHoraCompra, asiento, metodoPago, tarifa, precio, estado, *clienteId*, *viajeId*, *paradaOrigenId*, *paradaDestinoId*)
    * *FK: `clienteId` referencia a `Clientes(id)`.*
    * *FK: `viajeId` referencia a `Viajes(id)`.*
    * *FK: `paradaOrigenId` referencia a `Paradas(id)`.*
    * *FK: `paradaDestinoId` referencia a `Paradas(id)`.*
    * *AK: `codigo`*
* **Incidencias** (__<u>id</u>__, fechaHora, tipo, gravedad, descripcion, resuelta, *controladorId*, *estacionId*)
    * *FK: `controladorId` referencia a `Controladores(id)`.*
    * *FK: `estacionId` referencia a `Estaciones(id)`.*

### Relaciones N:M (Tablas Intermedias)

* **ConductoresLineas** (__<u>id</u>__, *conductorId*, *lineaId*)
    * *FK: `conductorId` referencia a `Conductores(id)`.*
    * *FK: `lineaId` referencia a `Lineas(id)`.*
    * *UNIQUE: `(conductorId, lineaId)`*
* **IncidenciasViajes** (__<u>id</u>__, *incidenciaId*, *viajeId*)
    * *FK: `incidenciaId` referencia a `Incidencias(id)`.*
    * *FK: `viajeId` referencia a `Viajes(id)`.*
    * *UNIQUE: `(incidenciaId, viajeId)`*
* **IncidenciasVehiculos** (__<u>id</u>__, *incidenciaId*, *vehiculoId*)
    * *FK: `incidenciaId` referencia a `Incidencias(id)`.*
    * *FK: `vehiculoId` referencia a `Vehiculos(id)`.*
    * *UNIQUE: `(incidenciaId, vehiculoId)`*

### Otras decisiones del paso a tablas

* **Composiciones** (`Linea ◆ Parada` y `Viaje ◆ PasoEstacion`): la clave foránea hacia el todo (`Paradas.lineaId` y `PasosEstacion.viajeId`) lleva `ON DELETE CASCADE`, de forma que al borrar una línea o un viaje se borran sus partes.
* **Asociación `Incidencia * — 1..* Viaje`**: el mínimo de un viaje no se puede expresar con una clave foránea. Se garantiza con el procedimiento `pRegistrarIncidencia`, que inserta la incidencia y su primer viaje en la misma transacción, y con el trigger `tIncidenciasViajes_minimo_bd`, que impide borrar el último viaje de una incidencia. La clave foránea `IncidenciasViajes.viajeId` es `ON DELETE RESTRICT` por el mismo motivo.
* **Atributos derivados** (`/fechaHoraPrevista` y `/retrasoMinutos` de `PasoEstacion`): no se almacenan, ya que dependen de la hora de salida del viaje y de los minutos de la parada y guardarlos rompería la 3FN. Se calculan en la vista `vPasosEstacion` mediante la función `fHoraPrevistaPaso`.
* **Restricciones sobre una sola fila** (por ejemplo, que la primera parada esté a 0 km o que un tren no tenga matrícula) se implementan con `CHECK`. Las que necesitan consultar otras tablas o la fecha actual se implementan con triggers (script 4).
* MariaDB no permite usar en un `CHECK` una columna que tenga `ON UPDATE CASCADE`, por lo que `Billetes.paradaOrigenId`, `Billetes.paradaDestinoId` y `PasosEstacion.controladorId` solo tienen `ON DELETE RESTRICT`.

---

### 7.1. Justificación de la estrategia de transformación de jerarquías

En el Modelo Conceptual hay dos jerarquías de generalización, ambas **{completa, disjunta}**:

1. **Usuario (Superclase)** $\rightarrow$ **Cliente**, **Empleado** (Subclases).
2. **Empleado (Superclase)** $\rightarrow$ **Controlador**, **Conductor**, **Administrador** (Subclases).

Para las dos se ha elegido la estrategia de **una tabla por cada clase de la jerarquía**.

**Justificación técnica de la elección:**

1. **Eliminación de nulos:**

   * Con una sola tabla `Usuarios` habría que guardar en ella los atributos de todas las subclases (`tarifa`, `salario`, `turno`, `numeroLicencia`, `departamento`...), y la mayoría quedarían a `NULL`: un cliente no tiene salario y un administrador no tiene licencia. Con una tabla por clase, cada una contiene solo los atributos que le corresponden.

2. **Mantenimiento de la 3FN:**

   * Los atributos de cada subclase dependen solo de su clave. Además, otras tablas apuntan directamente a la subclase que les corresponde (`Viajes.conductorId` a `Conductores`, `Billetes.clienteId` a `Clientes`, `Lineas.administradorId` a `Administradores`), con lo que la propia clave foránea garantiza que el usuario tiene el rol correcto.

3. **Integridad referencial:**

   * Cada subclase tiene su propia clave subrogada `id` y una clave foránea hacia la superclase (`usuarioId` o `empleadoId`) con restricción `UNIQUE`, que convierte la relación en 1 a 1, y con `ON DELETE CASCADE ON UPDATE CASCADE`, de forma que al borrar un usuario se borran también sus filas en las subclases.

4. **Cumplimiento de {completa, disjunta}:**

   * **Completa:** los usuarios se dan de alta con los procedimientos `pInsertarCliente`, `pInsertarControlador`, `pInsertarConductor` y `pInsertarAdministrador`, que insertan en la superclase y en la subclase dentro de una misma transacción. Si falla cualquier paso se hace `ROLLBACK`, por lo que nunca queda un usuario o un empleado sin subclase.
   * **Disjunta:** los triggers `tClientes_disjunta`, `tEmpleados_disjunta`, `tControladores_disjunta`, `tConductores_disjunta` y `tAdministradores_disjunta` impiden que un mismo usuario sea a la vez cliente y empleado, o que un mismo empleado tenga más de un rol.

5. **Extensibilidad del modelo:**

   * Si en el futuro hiciera falta un nuevo tipo de empleado, bastaría con añadir una nueva tabla enlazada a `Empleados`, sin modificar las tablas existentes ni los datos ya almacenados.


---
---

### 8. Matriz de trazabilidad MC/SQL (opcional):

-Restricciones sobre el MC -> SQL, incluyendo relaciones entre clases, tablas, triggers y constraints. Columnas **E:** entidades, **A:** asociaciones y **R:** restricciones.

| Elemento SQL (Fila) | Tipo | E:Usuario | E:Cliente | E:Empleado | E:Controlador | E:Conductor | E:Administrador | E:Central | E:Estacion | E:Linea | E:Parada | E:Vehiculo | E:Viaje | E:PasoEstacion | E:Billete | E:Incidencia | A:Herencia Usuario | A:Herencia Empleado | A:Controlador → Central | A:Estacion → Central | A:Linea → Administrador | A:Conductor → Linea | A:Linea ◆ Parada | A:Parada → Estacion | A:Viaje → Linea | A:Viaje → Vehiculo | A:Viaje → Conductor | A:Viaje ◆ PasoEstacion | A:PasoEstacion → Estacion | A:PasoEstacion → Controlador | A:Billete → Cliente | A:Billete → Viaje | A:Billete → Parada | A:Incidencia → Controlador | A:Incidencia → Estacion | A:Incidencia → Viaje | A:Incidencia → Vehiculo | R: Completa/Disjunta | R: Regla de negocio |
|---|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TABLA: Usuarios | Tabla | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Clientes | Tabla |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Empleados | Tabla |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Centrales | Tabla |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Controladores | Tabla |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Conductores | Tabla |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Administradores | Tabla |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Estaciones | Tabla |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Lineas | Tabla |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Paradas | Tabla |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Vehiculos | Tabla |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: Viajes | Tabla |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: PasosEstacion | Tabla |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |
| TABLA: Billetes | Tabla |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X | X |   |   |   |   |   |   |
| TABLA: Incidencias | Tabla |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |
| TABLA: ConductoresLineas | Tabla |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| TABLA: IncidenciasViajes | Tabla |   |   |   |   |   |   |   |   |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |
| TABLA: IncidenciasVehiculos | Tabla |   |   |   |   |   |   |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |
| TRIG: tClientes_disjunta | Trigger |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |
| TRIG: tEmpleados_disjunta | Trigger |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |
| TRIG: tControladores_disjunta | Trigger |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |
| TRIG: tConductores_disjunta | Trigger |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |
| TRIG: tAdministradores_disjunta | Trigger |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |
| TRIG: tClientes_validar_bi / _bu (RN.06, RN.12) | Trigger | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tConductoresLineas_habilitacion (RN.01) | Trigger |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tParadas_validar_bi (RN.11, RN.14) | Trigger |   |   |   |   |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tViajes_validar_bi / _bu (RN.01, RN.02, RN.03, RN.07, RN.14) | Trigger |   |   |   |   | X |   |   |   | X |   | X | X |   |   |   |   |   |   |   |   | X |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tViajes_anularBilletes_au (RN.07) | Trigger |   |   |   |   |   |   |   |   |   |   |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   | X |
| TRIG: tBilletes_validar_bi (RN.04, RN.05) | Trigger |   |   |   |   |   |   |   |   |   | X |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   | X |
| TRIG: tBilletes_precio_bi (RN.06) | Trigger |   | X |   |   |   |   |   |   | X | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   | X |   |   |   |   |   | X |
| TRIG: tBilletes_validar_bu (RN.04, RN.06) | Trigger |   |   |   |   |   |   |   |   |   |   |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tPasosEstacion_validar_bi / _bu (RN.08, RN.15) | Trigger |   |   |   | X |   |   | X | X |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   | X |
| TRIG: tPasosEstacion_retraso_ai / _au (RN.09) | Trigger |   |   |   |   |   |   |   |   |   |   |   | X | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   | X |
| TRIG: tIncidencias_validar_bi (RN.08) | Trigger |   |   |   | X |   |   |   | X |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   | X |
| TRIG: tIncidencias_validar_bu (RN.16) | Trigger |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| TRIG: tIncidencias_resolver_au (RN.10) | Trigger |   |   |   |   |   |   |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   | X |
| TRIG: tIncidenciasViajes_validar_bi (RN.08, RN.16) | Trigger |   |   |   |   |   |   |   | X |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   | X |
| TRIG: tIncidenciasViajes_minimo_bd (RN.16) | Trigger |   |   |   |   |   |   |   |   |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   | X |
| TRIG: tIncidenciasVehiculos_averia_ai (RN.10) | Trigger |   |   |   |   |   |   |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   | X |
| FK: Clientes.usuarioId → Usuarios | Constraint | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Empleados.usuarioId → Usuarios | Constraint | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Controladores.empleadoId → Empleados | Constraint |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Conductores.empleadoId → Empleados | Constraint |   |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Administradores.empleadoId → Empleados | Constraint |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Controladores.centralId → Centrales | Constraint |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Estaciones.centralId → Centrales | Constraint |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Lineas.administradorId → Administradores | Constraint |   |   |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Paradas.lineaId → Lineas (CASCADE) | Constraint |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Paradas.estacionId → Estaciones | Constraint |   |   |   |   |   |   |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Viajes.lineaId → Lineas | Constraint |   |   |   |   |   |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Viajes.vehiculoId → Vehiculos | Constraint |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: Viajes.conductorId → Conductores | Constraint |   |   |   |   | X |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: PasosEstacion.viajeId → Viajes (CASCADE) | Constraint |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |
| FK: PasosEstacion.estacionId → Estaciones | Constraint |   |   |   |   |   |   |   | X |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |
| FK: PasosEstacion.controladorId → Controladores | Constraint |   |   |   | X |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |
| FK: Billetes.clienteId → Clientes | Constraint |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |
| FK: Billetes.viajeId → Viajes | Constraint |   |   |   |   |   |   |   |   |   |   |   | X |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |
| FK: Billetes.paradaOrigenId / paradaDestinoId → Paradas | Constraint |   |   |   |   |   |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |
| FK: Incidencias.controladorId → Controladores | Constraint |   |   |   | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |
| FK: Incidencias.estacionId → Estaciones | Constraint |   |   |   |   |   |   |   | X |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |
| FK: ConductoresLineas.conductorId / lineaId | Constraint |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| FK: IncidenciasViajes.incidenciaId / viajeId | Constraint |   |   |   |   |   |   |   |   |   |   |   | X |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |
| FK: IncidenciasVehiculos.incidenciaId / vehiculoId | Constraint |   |   |   |   |   |   |   |   |   |   | X |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |
| UK: Clientes(usuarioId), Empleados(usuarioId) | Constraint |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| UK: Controladores / Conductores / Administradores(empleadoId) | Constraint |   |   |   | X | X | X |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| UK: Usuarios(dni), (email), (nombreUsuario) (RN.12) | Constraint | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| UK: Paradas(lineaId, orden), (lineaId, estacionId) (RN.14) | Constraint |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| UK: PasosEstacion(viajeId, estacionId) | Constraint |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   | X | X |   |   |   |   |   |   |   |   |   |   |
| UK: ConductoresLineas(conductorId, lineaId) | Constraint |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| UK: IncidenciasViajes(incidenciaId, viajeId) | Constraint |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |
| UK: IncidenciasVehiculos(incidenciaId, vehiculoId) | Constraint |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |
| CK: Usuarios contraseña ≥ 8 caracteres | Constraint | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| CK: Empleados salario > 0 | Constraint |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| CK: Vehiculos autobús con matrícula / tren sin matrícula (RN.13) | Constraint |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| CK: Paradas primera parada a 0 min y 0 km (RN.14) | Constraint |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |
| CK: Viajes llegada prevista > salida | Constraint |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |
| CK: PasosEstacion hora real ⇔ controlador (RN.15) | Constraint |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   | X |
| CK: Billetes origen ≠ destino, precio ≥ 0 | Constraint |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   |   | X |   |   |   |   |   |   |

---
---

## 9. Scripts

### 9.1. [Script de tablas y restricciones](1.scripts_tablas_restricciones.sql)

### 9.2. [Script de funciones y procedimientos](2.scripts_funciones_procedimientos.sql)

### 9.3. [Script de cursores y consultas](3.scripts_cursores_consultas.sql)

### 9.4. [Script de triggers](4.scripts_triggers.sql)

### 9.5. [Script de poblado de tablas](5.script_poblado_tablas.sql)

---
---

## Referencias
