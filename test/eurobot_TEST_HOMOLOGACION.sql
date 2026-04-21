-- Script principal para generar toda la estructura, junto con los registros
-- iniciales, de la base de datos de la competición.
-- NOTA: Como no es posible usar variables para identificar bases de datos,
-- tenemos que modificar todas las sentencias que incluyan el nombre de la
-- base de datos por el nombre que queramos darle. Dentro de los script
-- secundarios, no es necesario.

DROP DATABASE IF EXISTS eurobot_TEST_HOMOLOGACION;
CREATE DATABASE eurobot_TEST_HOMOLOGACION;
USE eurobot_TEST_HOMOLOGACION;

-- Creamos la tabla con los equipos
SOURCE /home/jorge/Desktop/test/eurobot_EQUIPOS.sql;
SOURCE /home/jorge/Desktop/test/eurobot_EQUIPOS_PRUEBA.sql;

-- Añadimos las tablas para la aplicación de homologación.
SOURCE /home/jorge/Desktop/test/eurobot_HOMOLOGACION.sql;
SOURCE /home/jorge/Desktop/test/eurobot_HOMOLOGACION_DATOS.sql;



