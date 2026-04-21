START TRANSACTION;
--
-- Script con la estructura de la base de datos para gestión de partidos.
-- 
-- Guías de estilo. Obtenido de:
-- https://www.sqlstyle.guide/
-- https://videlcloud.wordpress.com/2017/03/05/buenas-practicas-para-el-diseno-
--   de-base-de-datos/

DELIMITER $$


DELIMITER ;
###############################################################################
###############################################################################
# TABLAS DE LA BASE DE DATOS.
###############################################################################
###############################################################################
--
-- Permite definir varias competiciones independientes en la misma base de 
-- datos. La competición identifica tanto a los equipos, como a los partidos
-- entre equipos. Al crear partidos, se debe chequear que los equipos añadidos
-- corresponden a la competición del partido.
-- Ver nota en tabla Equipo
--
CREATE TABLE General_Competicion (
    ID_COMPETICION INT UNSIGNED PRIMARY KEY NOT NULL,
    nombre VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;

###############################################################################
###############################################################################
###############################################################################
--
-- NOTA: Esta tabla se emplea en aquellos casos en los que no tengamos la
-- tabla de equipos en una base de datos distinta. En el modelo normal, la
-- tabla de equipos se encontrá en la base de datos de administración, por lo
-- que esta tabla, y la tabla General_Competicion son eliminandas, para crear
-- las relaciones con la otra base de datos.  
--
-- Tabla Equipo
--
CREATE TABLE Equipo (
   ID_EQUIPO INT UNSIGNED PRIMARY KEY NOT NULL,
   FK_COMPETICION INT UNSIGNED NOT NULL,
   equipo VARCHAR(255) NOT NULL,
   logo VARCHAR(255) NOT NULL DEFAULT "--",
   homologado BOOLEAN NOT NULL DEFAULT FALSE,
   registrado BOOLEAN NOT NULL DEFAULT FALSE
--   compitiendo BOOLEAN NOT NULL DEFAULT FALSE,
--   institucion VARCHAR(255) NOT NULL DEFAULT "--",
--   localidad VARCHAR(255) NOT NULL DEFAULT "--",
--   provincia VARCHAR(255) NOT NULL DEFAULT "--",
--   max_miembros INT UNSIGNED   
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Equipo
    ADD KEY indice_competicion_localhost (FK_COMPETICION),
    ADD CONSTRAINT indice_competicion_localhost FOREIGN KEY (FK_COMPETICION) 	
        REFERENCES General_Competicion (ID_COMPETICION);

###############################################################################
###############################################################################
--
-- Vista para obtener todos los datos de los equipos de la base de datos de
-- administración.
-- NOTA: Esta vista está creada para poder cambiar el acceso a los equipos
-- registrados en la base de datos de administración.
--
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER 
       VIEW Vista_Equipo AS 
    SELECT Equipo.ID_EQUIPO,
           Equipo.FK_COMPETICION,
           Equipo.equipo,
           Equipo.logo,
           General_Competicion.nombre AS competicion
      FROM Equipo
          INNER JOIN General_Competicion
              ON Equipo.FK_COMPETICION = General_Competicion.ID_COMPETICION;


