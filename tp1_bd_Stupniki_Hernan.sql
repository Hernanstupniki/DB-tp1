/* 
Ingenieria en Sistemas de Informacion
3er anio comision "a"
Bases de Datos
Alumno: Stupniki Hernan
Docente: Mgst. Ing. Gonzalo Pallotta
*/

/* 1. creacion de la bd y tablas */

/* 1.1 crear la base de datos 'aerolinea_ki'. reinicio el entorno para evitar conflictos con ejecuciones previas.
   suposiciones: ejecucion local y configuracion por defecto de mysql. */
DROP DATABASE IF EXISTS aerolinea_ki;
CREATE DATABASE aerolinea_ki;
USE aerolinea_ki;

/* 1.2 crear la tabla 'pasajero'. pk autoincremental; email unico; documento unico (tipo+nro);
   fecha_alta con default para trazabilidad.
   suposiciones: sin foreign keys a proposito; email puede ser null y unique permite varios null. */
CREATE TABLE pasajero (
  pasajero_id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL,
  apellido VARCHAR(50) NOT NULL,
  email VARCHAR(100) UNIQUE,
  tipo_documento VARCHAR(20) NOT NULL,
  nro_documento VARCHAR(15) NOT NULL,
  fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_documento UNIQUE (tipo_documento, nro_documento)
);

/* 1.3 crear la tabla 'vuelo'. combustible y capacidad con defaults > 0; fechas con hora (datetime).
   suposiciones: la capacidad se modela en el servicio (vuelo) y no en el avion. */
CREATE TABLE vuelo (
  vuelo_id INT AUTO_INCREMENT PRIMARY KEY,
  origen VARCHAR(50) NOT NULL,
  destino VARCHAR(50) NOT NULL,
  fecha_salida DATETIME,
  fecha_estimada_arribo DATETIME,
  combustible INT DEFAULT 1000,
  capacidad INT DEFAULT 180
);

/* 1.4 crear la tabla 'reserva'. fecha_reserva con default current_date; forma_pago como enum con default;
   indices para joins (sin fk).
   suposiciones: no se aplican fk para simplificar reruns. */
CREATE TABLE reserva (
  reserva_id INT AUTO_INCREMENT PRIMARY KEY,
  pasajero_id INT,
  vuelo_id INT,
  fecha_reserva DATE DEFAULT (CURRENT_DATE),
  monto DECIMAL(10,2),
  forma_pago ENUM('Efectivo','Tarjeta','Transferencia') DEFAULT 'Efectivo',
  observaciones TEXT,
  INDEX idx_reserva_pasajero (pasajero_id),
  INDEX idx_reserva_vuelo (vuelo_id)
);

/* 1.5 crear la tabla 'avion'. dos defaults (marca, activo) y anio_contratacion; indice por vuelo_id.*/
CREATE TABLE avion (
  avion_id INT AUTO_INCREMENT PRIMARY KEY,
  vuelo_id INT,
  marca VARCHAR(50) DEFAULT 'Boeing',
  modelo VARCHAR(50),
  anio_contratacion YEAR DEFAULT 2020,
  activo BOOLEAN DEFAULT TRUE,
  INDEX idx_avion_vuelo (vuelo_id)
);

/* 2. insercion de datos */

/* 2.1 insertar un registro por cada tabla para probar consultas y joins.
   suposiciones: ids comienzan en 1 y quedan alineados para los inserts siguientes. */
USE aerolinea_ki;
INSERT INTO pasajero (nombre, apellido, email, tipo_documento, nro_documento)
VALUES ('Hernan','Stupniki','hernanstupniki@gmail.com','DNI','46085546');

INSERT INTO vuelo (origen, destino, fecha_salida, fecha_estimada_arribo, combustible, capacidad)
VALUES ('Buenos Aires','Madrid','2025-09-10 22:00:00','2025-09-11 14:00:00',1500,250);

INSERT INTO reserva (pasajero_id, vuelo_id, monto, forma_pago, observaciones)
VALUES (1,1,120000,'Tarjeta','pago en cuotas');

INSERT INTO avion (vuelo_id, modelo) VALUES (1,'737 MAX');

/* 2.2 insertar multiples registros en una sola sentencia (mas eficiente y compacto).
   suposiciones: los ids referenciados existen por los inserts previos. */
INSERT INTO pasajero (nombre, apellido, email, tipo_documento, nro_documento) VALUES
('Juan','Gomez','juan.gomez@gmail.com','DNI','12345678'),
('Lucia','Fernandez','lucia@hotmail.com','DNI','44552112');

INSERT INTO vuelo (origen, destino, fecha_salida, fecha_estimada_arribo, combustible, capacidad) VALUES
('Cordoba','Miami','2025-09-12 18:00:00','2025-09-13 07:00:00',1200,200),
('Rosario','Misiones','2025-09-15 09:30:00','2025-09-15 12:10:00',900,180);

INSERT INTO reserva (pasajero_id, vuelo_id, monto, forma_pago, observaciones) VALUES
(1,2,95000,'Efectivo','pago directo'),
(2,1,110000,'Transferencia','cliente frecuente');

INSERT INTO avion (vuelo_id, modelo) VALUES
(2,'A320'),
(3,'A321');

/* 3. modificaciones sobre las tablas */

/* 3.1 agregar columna en 'pasajero' y ubicarla despues de nro_documento.
   suposiciones: longitud 20 alcanza para formatos comunes. */
ALTER TABLE pasajero ADD COLUMN telefono VARCHAR(20) AFTER nro_documento;

/* 3.2 ampliar el tipo de 'monto' en 'reserva' a DECIMAL(12,2) para admitir importes mayores.
   suposiciones: dos decimales son suficientes para moneda. */
ALTER TABLE reserva MODIFY COLUMN monto DECIMAL(12,2);

/* 3.3 eliminar la columna 'telefono' en 'pasajero'.*/
ALTER TABLE pasajero DROP COLUMN telefono;

/* 3.4 renombrar columna en 'pasajero': fecha_alta -> fecha_registro, manteniendo default current_timestamp.
   suposiciones: la semantica temporal se mantiene. */
ALTER TABLE pasajero CHANGE COLUMN fecha_alta fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

/* 3.5 agregar columna 'categoria' en 'reserva' (despues de monto) para clasificar.
   suposiciones: 20 caracteres son suficientes. */
ALTER TABLE reserva ADD COLUMN categoria VARCHAR(20) AFTER monto;

/* 3.6/3.7 agregar 'estado' en 'vuelo' como enum con default 'Programado'.
   suposiciones: estados suficientes. */
ALTER TABLE vuelo ADD COLUMN estado ENUM('Programado','En vuelo','Cancelado') DEFAULT 'Programado';

/* 4. usuarios y roles */

/* 4.0 limpieza previa para reruns con DROP IF EXISTS.
   suposiciones: ejecucion con permisos suficientes. */
USE aerolinea_ki;
DROP USER IF EXISTS 'usuario_aerolinea'@'localhost';
DROP USER IF EXISTS 'hernan_reservas'@'localhost';
DROP USER IF EXISTS 'usuario_admin'@'localhost';
DROP ROLE IF EXISTS 'rol_reserva';

/* 4.1 crear usuario de solo lectura y otorgar SELECT sobre toda la bd.*/
CREATE USER 'usuario_aerolinea'@'localhost' IDENTIFIED BY 'ae_ki_read_2025';
GRANT SELECT ON aerolinea_ki.* TO 'usuario_aerolinea'@'localhost';

/* 4.2 crear rol para negocio y dar SELECT/INSERT/UPDATE en pasajero y reserva.
   suposiciones: principio de menor privilegio. */
CREATE ROLE 'rol_reserva';
GRANT SELECT, INSERT, UPDATE ON aerolinea_ki.pasajero TO 'rol_reserva';
GRANT SELECT, INSERT, UPDATE ON aerolinea_ki.reserva TO 'rol_reserva';

/* 4.3 crear usuario operativo y asignar el rol.
   suposiciones: tareas de carga y consulta. */
CREATE USER 'hernan_reservas'@'localhost' IDENTIFIED BY 'hr_ki_reservas_2025';
GRANT 'rol_reserva' TO 'hernan_reservas'@'localhost';

/* 4.4 conceder DELETE al rol para pruebas de baja.
   4.5 revocar DELETE para dejar el rol restringido.
   suposiciones: demostracion de administracion de privilegios. */
GRANT DELETE ON aerolinea_ki.reserva TO 'rol_reserva';
REVOKE DELETE ON aerolinea_ki.reserva FROM 'rol_reserva';

/* 4.6 asignar el rol tambien al usuario de lectura.
   suposiciones: ejemplo de combinacion de roles. */
GRANT 'rol_reserva' TO 'usuario_aerolinea'@'localhost';

/* 4.7 cambiar la clave del usuario de lectura (rotacion de credenciales). */
ALTER USER 'usuario_aerolinea'@'localhost' IDENTIFIED BY 'ae_ki_read_2025_new';

/* 4.8/4.9 eliminar usuario y rol con IF EXISTS para mantener el script rerunnable. */
DROP USER IF EXISTS 'usuario_aerolinea'@'localhost';
DROP ROLE IF EXISTS 'rol_reserva';

/* 4.10 crear usuario administrador con todos los privilegios y grant option. */
CREATE USER 'usuario_admin'@'localhost' IDENTIFIED BY 'Admin.KI_2025#db';
GRANT ALL PRIVILEGES ON *.* TO 'usuario_admin'@'localhost' WITH GRANT OPTION;

/* 5. consultas condicionadas */

/* 5.1 listar pasajeros de apellido 'gomez' con email de gmail usando igualdad y like con comodin.*/
USE aerolinea_ki;
SELECT * FROM pasajero
WHERE apellido = 'Gomez' AND email LIKE '%gmail.com';

/* 5.2 listar aviones cuyos vuelos tienen capacidad entre 150 y 300 (incluye bordes) filtrando sobre v.capacidad via join.
   suposiciones: la capacidad corresponde al vuelo (servicio). */
SELECT a.*
FROM avion a
JOIN vuelo v ON v.vuelo_id = a.vuelo_id
WHERE v.capacidad BETWEEN 150 AND 300;
/* equivalente: v.capacidad >= 150 AND v.capacidad <= 300 */

/* 5.3 listar reservas de monto > 100000 pagadas con 'tarjeta' (criterios combinados con AND).
   suposiciones: monto en misma moneda. */
SELECT * FROM reserva
WHERE monto > 100000 AND forma_pago = 'Tarjeta';

/* 5.4 ejemplos adicionales con and/or/like para cubrir distintos escenarios. */
SELECT * FROM vuelo WHERE origen = 'Buenos Aires' AND estado = 'Programado';
SELECT * FROM pasajero WHERE apellido LIKE 'S%' OR apellido LIKE 'F%';

/* 6. consultas ordenadas */

/* 6.1 ordenar pasajeros por fecha_registro desc y luego apellido asc (desempate).
   suposiciones: fecha_registro existe tras el rename. */
USE aerolinea_ki;
SELECT * FROM pasajero
ORDER BY fecha_registro DESC, apellido ASC;

/* 6.2 ordenar reservas por monto desc y forma_pago asc (alfabetico por enum). */
SELECT * FROM reserva
ORDER BY monto DESC, forma_pago ASC;

/* 6.3 ordenar vuelos por destino asc y fecha_salida desc para ver lo mas reciente primero. */
SELECT * FROM vuelo
ORDER BY destino ASC, fecha_salida DESC;

/* 7. consultas agrupadas */

/* 7.1 sumar reservas por pasajero con SUM(monto) y GROUP BY.
   suposiciones: montos no nulos. */
USE aerolinea_ki;
SELECT pasajero_id, SUM(monto) AS total_reservas
FROM reserva
GROUP BY pasajero_id;

/* 7.2 total por forma de pago agrupando por forma_pago y sumando montos.
   suposiciones: enum acotado a los valores definidos. */
SELECT forma_pago, SUM(monto) AS total_ventas
FROM reserva
GROUP BY forma_pago;

/* 7.3 contar vuelos por origen con COUNT(*) y GROUP BY.
   suposiciones: origen presente en todos los vuelos. */
SELECT origen, COUNT(*) AS cantidad_vuelos
FROM vuelo
GROUP BY origen;

/* 7.4 contar reservas por vuelo agrupando por vuelo_id.
   suposiciones: reservas refieren a vuelos existentes. */
SELECT vuelo_id, COUNT(*) AS cantidad_reservas
FROM reserva
GROUP BY vuelo_id;

/* 8. abm de datos */

/* 8.1 actualizar email de un pasajero por pk (id=1).
   suposiciones: existe el id 1. */
USE aerolinea_ki;
UPDATE pasajero SET email = 'nuevo.mail@gmail.com' WHERE pasajero_id = 1;

/* 8.2 actualizar el monto de una reserva por pk (id=1).
   suposiciones: existe el id 1. */
UPDATE reserva SET monto = 130000 WHERE reserva_id = 1;

/* 8.3 eliminar una reserva especifica por pk (id=2).
   suposiciones: existe el id 2 por los inserts. */
DELETE FROM reserva WHERE reserva_id = 2;

/* 8.4 eliminar aviones inactivos por condicion (activo=0); si no hay, no borra filas.*/
DELETE FROM avion WHERE activo = 0;

/* 8.5 actualizar el destino de un vuelo (id=1) a 'roma'.
   suposiciones: existe el id 1. */
UPDATE vuelo SET destino = 'Roma' WHERE vuelo_id = 1;

/* 8.6 eliminar reservas con monto < 50000 (baja masiva controlada).*/
DELETE FROM reserva WHERE monto < 50000;
