START TRANSACTION;
--
-- Script con la estructura de tablas para la homologación de robots.
-- Todas las tablas relacionadas con la homologación tienen el prefijo
-- "Homologacion"".
-- 
-- Guías de estilo. Obtenido de:
-- https://www.sqlstyle.guide/
-- https://videlcloud.wordpress.com/2017/03/05/buenas-practicas-para-el-diseno-
--   de-base-de-datos/

###############################################################################
###############################################################################
# Declaración de funciones.
###############################################################################
###############################################################################
DELIMITER $$
CREATE PROCEDURE homologar_equipo
-- Función para actualizar el campo homologado de la tabla Equipo.
-- NOTA: En la versión para servidor, esta función se sustituye por la misma
-- función pero actuando sobre la tabla Equipo en la base de datos de
-- administración (previo uso de la función a la cual nos da permiso el
-- administrador de la bd).
        (equipo INT UNSIGNED, estado BOOL)
         SQL SECURITY DEFINER
BEGIN
    UPDATE Equipo SET homologado = estado WHERE ID_EQUIPO = equipo;
END
$$
DELIMITER ;
/*
DELIMITER $$
--
-- Función que actualiza el estado homologado de la tabla 
-- Homologacion_EstadoEquipo. No confudir con la función que actualiza el
-- estado de la tabla Equipo (homologar_equipo), que
-- funcionalmente es lo mismo, pero la segunda actualiza en la base de datos
-- de administración, y por lo tanto, se hace de forma independiente. La
-- segunda función se llama desde esta otra.
CREATE PROCEDURE cambiar_estado_homologacion
        (equipo INT UNSIGNED, estado BOOL)
         SQL SECURITY DEFINER
BEGIN
	-- Actualizamos el campo homologado
    UPDATE Homologacion_EstadoEquipo SET homologado = estado WHERE FK_EQUIPO = equipo;
    -- Y también la hora a la que se realiza la homologación (y también)
    -- la deshomologación.
    UPDATE Homologacion_EstadoEquipo SET hora_hom = CURRENT_TIMESTAMP() WHERE FK_EQUIPO = equipo;
    -- Y fal
    CALL homologar_equipo(equipo, estado);
END
$$
DELIMITER ;
*/

###############################################################################
###############################################################################
# Fin definición de funciones.
###############################################################################
###############################################################################


###############################################################################
###############################################################################
# Tablas y triggers
###############################################################################
###############################################################################
--
-- Tabla HomologacionEstadoEquipo
--
-- Esta tabla es una prolongación de la tabla Equipo, que al estar en una bd
-- diferente, no puede emplearse aquí (no tenemos acceso de escritura en dicha
-- tabla.)
--
CREATE TABLE Homologacion_EstadoEquipo (
       FK_EQUIPO INT UNSIGNED NOT NULL,
       registrado BOOL NOT NULL DEFAULT FALSE,
       homologado BOOL NOT NULL DEFAULT FALSE,
       hora_reg DATETIME DEFAULT NULL,
       hora_hom DATETIME DEFAULT NULL,
       PRIMARY KEY (FK_EQUIPO)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Homologacion_EstadoEquipo
    ADD KEY equipo_admin (FK_EQUIPO),
    ADD CONSTRAINT equipo_admin FOREIGN KEY (FK_EQUIPO)
        REFERENCES Equipo (ID_EQUIPO);

###############################################################################
###############################################################################
--
-- Tabla HomologacionZona
--
-- Esta tabla permite definir diferentes zonas donde realizar la homologación,
-- en la que cada zona de encarga de una parte de ésta, por ejemplo, una zona
-- para comprobar las medidas, otra para la homologación dinámica, etc.
--
CREATE TABLE Homologacion_Zona (
       ID_HOMOLOGACION_ZONA INT UNSIGNED NOT NULL,
       descripcion VARCHAR(20) NOT NULL,
       PRIMARY KEY (ID_HOMOLOGACION_ZONA)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;

###############################################################################
###############################################################################
--
-- Tabla Homologacion_Punto
--
-- En esta tabla se definirán todos los puntos a revisar en el robot para
-- realizar la homologación. Todos los puntos a revisar serán del tipo si/no,
-- aunque en esta tabla, se recogen mediante un campo numérico (superado=0,
-- por superar=1), de tal forma que cuando la suma de todos los puntos sea
-- igual a 0, es cuando el equipo está homologado.
--
-- El campo FK_HOMOLOGACION_SECCION permite crear secciones dentro de la misma
-- tabla, es decir, un registro puede apuntar a un registro anterior, lo que
-- crearía un punto que está dentro de la sección definida por el primero.
-- Para evitar referencias cruzadas, se exige que el campo SECCION sea menor
-- que el campo PUNTO. De esta forma, obligamos a que un registro hijo siempre
-- apunte a un registro padre anterior, y nunca a uno posterior.
--
CREATE TABLE Homologacion_Punto (
       ID_HOMOLOGACION_PUNTO INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_ZONA INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_SECCION INT UNSIGNED DEFAULT NULL
           CHECK (FK_HOMOLOGACION_SECCION < ID_HOMOLOGACION_PUNTO),
       descripcion VARCHAR(256) NOT NULL,
       PRIMARY KEY (ID_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Homologacion_Punto
    ADD KEY zona_punto (FK_HOMOLOGACION_ZONA),
    ADD CONSTRAINT zona_punto FOREIGN KEY (FK_HOMOLOGACION_ZONA)
        REFERENCES Homologacion_Zona (ID_HOMOLOGACION_ZONA),
    ADD KEY seccion_punto (FK_HOMOLOGACION_SECCION),
    ADD CONSTRAINT seccion_punto FOREIGN KEY (FK_HOMOLOGACION_SECCION)
        REFERENCES Homologacion_Punto (ID_HOMOLOGACION_PUNTO);

###############################################################################
###############################################################################
--
-- Tabla Homologacion_PuntoCompeticion
--
-- Esta tabla permite definir qué puntos de la tabla HomologacionPunto
-- corresponde a cada competición. Es decir, sólo aquellos puntos que existan
-- en esta tabla para la competición seleccionada son puntos a homologar por
-- los equipos de dicha competición. Esto permite asignar algunos puntos solo
-- a determinadas competiciones (por ejemplo, si el robot lleva cable a Junior).
--

CREATE TABLE Homologacion_PuntoCompeticion (
       FK_HOMOLOGACION_PUNTO INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_ZONA INT UNSIGNED NOT NULL,
       FK_COMPETICION INT UNSIGNED NOT NULL,
       PRIMARY KEY (FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA, FK_COMPETICION)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Homologacion_PuntoCompeticion
    ADD KEY punto_categoria (FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA),
    ADD CONSTRAINT punto_categoria 
        FOREIGN KEY (FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA)
        REFERENCES Homologacion_Punto (ID_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA);

###############################################################################
###############################################################################
--
-- Tabla Homologacion_Equipo
--
-- En esta tabla se replicarán todos los registros de la tabla Homologacion_Punto
-- para cada uno de los equipos, con el campo valor igual a 1 para todos los
-- registros creados. El objetivo durante la homologación es ir poniendo a 0
-- cada uno de los puntos que se vayan cumpliendo. Cuando todos estén a 0, el
-- equipo estará homologado.
--
-- Los registros en esta tabla se crean cuando se marca el campo Registrado
-- de la tabla Equipo a TRUE (ver trigger más abajo)
--
CREATE TABLE Homologacion_Equipo (
       FK_EQUIPO INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_PUNTO INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_ZONA INT UNSIGNED NOT NULL,
       valor TINYINT UNSIGNED NOT NULL DEFAULT 1 CHECK (valor BETWEEN 0 AND 1),
       PRIMARY KEY (FK_EQUIPO, FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Homologacion_Equipo
    ADD KEY equipo_punto (FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA),
    ADD CONSTRAINT equipo_punto 
        FOREIGN KEY (FK_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA)
        REFERENCES Homologacion_Punto (ID_HOMOLOGACION_PUNTO, FK_HOMOLOGACION_ZONA),
    ADD KEY equipo_homologacion (FK_EQUIPO),
    ADD CONSTRAINT equipo_homologacion FOREIGN KEY (FK_EQUIPO)
        REFERENCES Homologacion_EstadoEquipo (FK_EQUIPO);

###############################################################################
-- Copiar todos los puntos de homologación en la tabla del equipo, una vez
-- el equipo se ha registrado.
DELIMITER $$
CREATE PROCEDURE anadir_puntos_homologacion
        (equipo INT UNSIGNED)
         SQL SECURITY DEFINER
BEGIN
    -- Determinamos la competición del equipo, ya que en función de ésta,
    -- se añadirán unos puntos u otros.
    DECLARE competicion INT UNSIGNED;
    SELECT FK_COMPETICION INTO competicion
      FROM Vista_Equipo
     WHERE ID_EQUIPO = equipo;

    -- Insertamos todos los registros de la tabla de puntos en la
    -- tabla de puntos del equipo.
    INSERT INTO Homologacion_Equipo(FK_EQUIPO, 
                                   FK_HOMOLOGACION_PUNTO, 
                                   FK_HOMOLOGACION_ZONA)
        SELECT equipo, 
               ID_HOMOLOGACION_PUNTO, 
               FK_HOMOLOGACION_ZONA 
          FROM Homologacion_ListaPuntoCompeticion
         WHERE FK_COMPETICION = competicion AND
               NOT EXISTS (
               SELECT 1 
                 FROM Homologacion_Equipo
                WHERE Homologacion_Equipo.FK_EQUIPO = equipo AND
                      Homologacion_Equipo.FK_HOMOLOGACION_PUNTO = 
                      Homologacion_ListaPuntoCompeticion.ID_HOMOLOGACION_PUNTO AND
                      Homologacion_Equipo.FK_HOMOLOGACION_ZONA = 
                      Homologacion_ListaPuntoCompeticion.FK_HOMOLOGACION_ZONA
                      );
    -- Añadimos un registro de comentarios por cada zona de
    -- homologación en la tabla del equipo.
    INSERT INTO Homologacion_Comentario(FK_EQUIPO, 
                                         FK_HOMOLOGACION_ZONA)
        SELECT equipo, 
               ID_HOMOLOGACION_ZONA 
          FROM Homologacion_Zona
         WHERE NOT EXISTS (
               SELECT 1 
                 FROM Homologacion_Comentario
                WHERE Homologacion_Comentario.FK_EQUIPO = equipo AND
                      Homologacion_Comentario.FK_HOMOLOGACION_ZONA = 
                      Homologacion_Zona.ID_HOMOLOGACION_ZONA
                      );

END;
$$
DELIMITER ;

###############################################################################
DELIMITER $$
CREATE TRIGGER anadir_datos_homologacion BEFORE UPDATE ON Homologacion_EstadoEquipo 
FOR EACH ROW BEGIN
    DECLARE faltan INT UNSIGNED;


    -- Volcamos los datos de la tabla Homologacion_Punto a la tabla
    -- Homologacion_Equipo cuando el campo Registrado pasa a TRUE
    IF NEW.registrado = TRUE AND OLD.registrado = FALSE THEN
        -- NOTA: Esta instrucción hay que ejecutarla antes que la
        -- que viene después, si no podría resultan en un error.
        -- Ver NOTA trigger "anadir_datos_homologacion" en test
        -- "tablas_homologacion.py"
        CALL anadir_puntos_homologacion(NEW.FK_EQUIPO);
        -- Y si se diera el caso de que el equipo estaba previamente registrado
        -- y por error lo desregistramos, es posible que ya estuviera
        -- homologado, así que tenemos que comprobar esto.
        SELECT TotalFaltan INTO faltan 
          FROM Homologacion_PuntosFaltanTotal 
         WHERE FK_EQUIPO = NEW.FK_EQUIPO;
        -- El equipo ya estaba homologado previamente, así que lo corregimos.
        IF faltan = 0 THEN
            -- IMPORTANTE: Estas funciones, y las del ELSE debajo, son similares
            -- a las que existen en el trigger:
            -- TRIGGER actualizar_homologacion AFTER UPDATE ON Homologacion_Equipo
            -- Sin embargo, se hacen así y no en una función global para ambos
            -- ya que aquí no se podría utilizar, al ser una llamada recursiva.
            SET NEW.homologado = TRUE;
            -- Y actualizamos también en la tabla Equipo.
            CALL homologar_equipo(NEW.FK_EQUIPO, TRUE);
        END IF;
        -- Actualizamos la hora en que realizamos el registro.
        SET NEW.hora_reg = CURRENT_TIMESTAMP();
    ELSEIF NEW.registrado = FALSE AND OLD.registrado = TRUE THEN
        IF OLD.homologado = TRUE THEN
            -- En caso de que se desregistre, lo deshomologamos, en el caso de
            -- que estuviera homologado.
            SET NEW.homologado = FALSE;
            -- Y también en la tabla Equipo.
            CALL homologar_equipo(NEW.FK_EQUIPO, FALSE);
        END IF;
        -- En este caso, también guardamos la hora. Esto nos puede servir por
        -- si nos hemos equivocado de equipo, saber cuál es el último equipo
        -- registrado, y poder deshacer el cambio.
        SET NEW.hora_reg = CURRENT_TIMESTAMP();
    END IF;
END
$$
DELIMITER ;

################################################################################
DELIMITER $$
-- Función para comprobar si el equipo ya ha superado todos los puntos de la
-- homologación. Devuelve:
--  1 si hay que cambiar el estado del equipo a homologado.
--  2 si hay que cambiar el estado del equipo a no homologado.
--  0 si no hay que hacer cambios en el estado.
CREATE FUNCTION comprobar_homologacion_equipo
        (equipo INT UNSIGNED, valor INT UNSIGNED)
        RETURNS INT
         SQL SECURITY DEFINER
BEGIN
    DECLARE competicion INT UNSIGNED;
    DECLARE puntos_eq INT UNSIGNED;
    DECLARE puntos_bd INT UNSIGNED;
    DECLARE faltan INT UNSIGNED;
    -- Determinamos la competición del equipo, ya que en función de ésta,
    -- se utilizarán unos puntos u otros.
    SELECT FK_COMPETICION INTO competicion
      FROM Vista_Equipo
     WHERE ID_EQUIPO = equipo;

    -- En primer lugar comprobamos que este equipo tenga añadidos todos los 
    -- puntos de homologación, es decir, no se ha borrado por accidente ningún
    -- punto.
    -- Comprobamos cuantos puntos existen en la base de datos.
    SELECT COUNT(*)
      INTO puntos_eq
      FROM Homologacion_Equipo
     WHERE FK_EQUIPO = equipo;
    -- Y cuantos puntos tiene asignado este equipo.
    SELECT COUNT(*) INTO puntos_bd FROM Homologacion_ListaPuntoCompeticion WHERE FK_COMPETICION = competicion;

    IF puntos_eq < puntos_bd THEN
        -- Si faltan puntos, se trata de un error de la aplicación. No debería
        -- ocurrir, pero si ocurre, avisamos al usuario. La única solución es 
        -- volver a generar los puntos que faltan, desregistrando y volviendo a
        -- registrar al equipo.
        -- NOTA: Este problema se podría solucionar simplemente copiando los
        -- puntos que faltan, pero lo hacemos de esta forma, para avisar al
        -- usuario, ya que esto sería un funcionamiento anómalo de la base de
        -- datos.
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 
            "Error en la tabla de homologación. Vuelve a registrar el equipo para proseguir.";
    ELSE
       -- Comprobamos cuantos puntos le faltan por validar.
        SELECT TotalFaltan 
          INTO faltan  
          FROM Homologacion_PuntosFaltanTotal 
               WHERE FK_EQUIPO = equipo;

        IF valor = 0 THEN
            -- Si todo está correcto, que es lo normal, comprobamos si tiene 
            -- todos los puntos superados:
            IF faltan = 0 THEN
                -- El equipo tiene todos los puntos superados. Actualizamos el 
                -- campo homologado.
                RETURN 1;
            END IF;
        ELSE
            RETURN 2;
        END IF;
    END IF;
    RETURN 0;
END$$
DELIMITER ;

################################################################################
DELIMITER $$
CREATE TRIGGER actualizar_homologacion AFTER UPDATE ON Homologacion_Equipo 
FOR EACH ROW BEGIN
    -- Cada vez que marcamos un punto como superado, comprobamos si ya tiene
    -- todos sus puntos superados, y por tanto, estaría homologado.
    DECLARE homologado INT;
    SET homologado = comprobar_homologacion_equipo(NEW.FK_EQUIPO, NEW.valor);
    IF homologado = 1 THEN
        -- IMPORTANTE: Ver nota IMPORTANTE en:
        -- TRIGGER anadir_datos_homologacion BEFORE UPDATE ON Homologacion_EstadoEquipo 
        UPDATE Homologacion_EstadoEquipo SET homologado = TRUE WHERE FK_EQUIPO = NEW.FK_EQUIPO;
        UPDATE Homologacion_EstadoEquipo SET hora_hom = CURRENT_TIMESTAMP() WHERE FK_EQUIPO = NEW.FK_EQUIPO;
        CALL homologar_equipo(NEW.FK_EQUIPO, TRUE);
        -- CALL cambiar_estado_homologacion(NEW.FK_EQUIPO, TRUE);
    ELSEIF homologado = 2 THEN
        UPDATE Homologacion_EstadoEquipo SET homologado = FALSE WHERE FK_EQUIPO = NEW.FK_EQUIPO;
        UPDATE Homologacion_EstadoEquipo SET hora_hom = CURRENT_TIMESTAMP() WHERE FK_EQUIPO = NEW.FK_EQUIPO;
        CALL homologar_equipo(NEW.FK_EQUIPO, FALSE);
    END IF;
END$$
DELIMITER ;

###############################################################################
###############################################################################
--
-- Tabla Homologacion_Comentarios
--
-- Tabla para que el homologador pueda añadir comentarios para que puedan
-- servir de notas para el árbitro
--
CREATE TABLE Homologacion_Comentario (
       FK_EQUIPO INT UNSIGNED NOT NULL,
       FK_HOMOLOGACION_ZONA INT UNSIGNED NOT NULL,
       comentario TEXT DEFAULT NULL,
       PRIMARY KEY (FK_EQUIPO, FK_HOMOLOGACION_ZONA)
) ENGINE=InnoDB DEFAULT CHARSET=utf16 COLLATE=utf16_spanish_ci;
ALTER TABLE Homologacion_Comentario
    ADD KEY comentario_zona (FK_HOMOLOGACION_ZONA),
    ADD CONSTRAINT comentario_zona 
        FOREIGN KEY (FK_HOMOLOGACION_ZONA)
        REFERENCES Homologacion_Zona (ID_HOMOLOGACION_ZONA),
    ADD KEY comentario_equipo (FK_EQUIPO),
    ADD CONSTRAINT comentario_equipo FOREIGN KEY (FK_EQUIPO)
        REFERENCES Homologacion_EstadoEquipo (FK_EQUIPO);

###############################################################################
###############################################################################
# Vistas
###############################################################################
###############################################################################
--
-- Vista auxiliar para filtrar los puntos que corresponden a cada una de las
-- competiciones.
--
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_ListaPuntoCompeticion AS
    SELECT Homologacion_Punto.*,
           Homologacion_PuntoCompeticion.FK_COMPETICION
      FROM Homologacion_Punto
      INNER JOIN Homologacion_PuntoCompeticion
            ON Homologacion_Punto.ID_HOMOLOGACION_PUNTO = Homologacion_PuntoCompeticion.FK_HOMOLOGACION_PUNTO AND
               Homologacion_Punto.FK_HOMOLOGACION_ZONA = Homologacion_PuntoCompeticion.FK_HOMOLOGACION_ZONA;

###############################################################################
--
-- Vista auxiliar obtener los puntos que son secciones.
--
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_Secciones AS
    SELECT UNIQUE
           TRUE AS es_seccion,
           Homologacion_Punto.ID_HOMOLOGACION_PUNTO,
           Homologacion_Punto.FK_HOMOLOGACION_ZONA
      FROM Homologacion_Punto
      INNER JOIN Homologacion_Punto AS HomologacionSeccion
            ON Homologacion_Punto.ID_HOMOLOGACION_PUNTO =
               HomologacionSeccion.FK_HOMOLOGACION_SECCION AND
               Homologacion_Punto.FK_HOMOLOGACION_ZONA =
               HomologacionSeccion.FK_HOMOLOGACION_ZONA;

###############################################################################
--
-- Vista auxiliar unir la tabla de puntos con la de los equipos, y la tabla
-- que determina si un punto es sección o no.
--
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_PuntosSecciones AS
    SELECT Homologacion_Equipo.*,
           Homologacion_Punto.FK_HOMOLOGACION_SECCION,
           IF (es_seccion, 0, 1) AS seccion,
           Homologacion_Punto.descripcion
      FROM Homologacion_Equipo
      INNER JOIN Homologacion_Punto
            ON Homologacion_Equipo.FK_HOMOLOGACION_PUNTO = 
               Homologacion_Punto.ID_HOMOLOGACION_PUNTO AND
               Homologacion_Equipo.FK_HOMOLOGACION_ZONA = 
               Homologacion_Punto.FK_HOMOLOGACION_ZONA
      LEFT JOIN Homologacion_Secciones
            ON Homologacion_Punto.ID_HOMOLOGACION_PUNTO = 
               Homologacion_Secciones.ID_HOMOLOGACION_PUNTO AND
               Homologacion_Punto.FK_HOMOLOGACION_ZONA = 
               Homologacion_Secciones.FK_HOMOLOGACION_ZONA;

###############################################################################
--
-- Vista recursiva para obtener el valor real de cada punto en función del
-- valor de la sección de la que depende.
--
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_ListaPuntos AS
WITH RECURSIVE Homologacion_ListaPuntosSecciones AS (
    SELECT *,
           IF (seccion=0, 0, valor) AS valor_final,
           valor AS valor_seccion,
           1 AS nivel
      FROM Homologacion_PuntosSecciones
     WHERE FK_HOMOLOGACION_SECCION IS NULL
     
     UNION ALL
     
    SELECT Puntos.*,
           IF (Puntos.seccion=0, 0, IF(Secciones.valor_seccion = 0, 0, Puntos.valor)) AS valor_final,
           IF (Secciones.valor_seccion = 0, 0, Puntos.valor) AS valor_seccion,
           Secciones.nivel + 1 AS nivel
      FROM Homologacion_PuntosSecciones AS Puntos
      INNER JOIN Homologacion_ListaPuntosSecciones AS Secciones
              ON Puntos.FK_HOMOLOGACION_SECCION =
                 Secciones.FK_HOMOLOGACION_PUNTO
             AND Puntos.FK_HOMOLOGACION_ZONA =
                 Secciones.FK_HOMOLOGACION_ZONA
             AND Puntos.FK_EQUIPO = Secciones.FK_EQUIPO
)
SELECT * FROM Homologacion_ListaPuntosSecciones
       ORDER BY FK_EQUIPO, 
                FK_HOMOLOGACION_ZONA, 
                nivel,
                FK_HOMOLOGACION_SECCION, 
                FK_HOMOLOGACION_PUNTO;

###############################################################################
-- Vista auxiliar para sumar todos los puntos que resta por validar cada
-- equipo que ya está registrado.
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_PuntosFaltanZona AS
    SELECT FK_EQUIPO,
           FK_HOMOLOGACION_ZONA,
           SUM(valor_final) AS TotalFaltan,
           SUM(seccion) AS TotalPuntos
      FROM Homologacion_ListaPuntos
           GROUP BY FK_EQUIPO, FK_HOMOLOGACION_ZONA;

###############################################################################
-- Vista auxiliar para comprobar si el equipo ya ha superado todos los puntos.
-- Ver función comprobar_homologacion_equipo 
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_PuntosFaltanTotal AS
    SELECT FK_EQUIPO,
           SUM(TotalFaltan) AS TotalFaltan,
           SUM(TotalPuntos) AS TotalPuntos
      FROM Homologacion_PuntosFaltanZona
           GROUP BY FK_EQUIPO;

###############################################################################
-- Vista con el resumen de todos los equipos que se encuentran en cada uno de
-- los estado.s 
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_ResumenEquipos AS
    SELECT 
        COUNT(*) AS total,
        SUM(IF (registrado, 0, 1)) AS inscrito,
        SUM(IF (registrado and not homologado, 1, 0)) AS registrado,
        SUM(IF (registrado and homologado, 1, 0)) AS homologado
    FROM Homologacion_EstadoEquipo;

###############################################################################
-- Vista con el resumen de puntos restantes por homologar por equipo.
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_ListaEquipos AS
    SELECT Homologacion_EstadoEquipo.FK_EQUIPO,
           equipo,
           FK_COMPETICION,
           competicion,
           registrado,
           homologado,
           IF(registrado, MAX( IF(FK_HOMOLOGACION_ZONA = 1, TotalFaltan, 0) ), NULL) AS Z1,
           IF(registrado, MAX( IF(FK_HOMOLOGACION_ZONA = 2, TotalFaltan, 0) ), NULL) AS Z2,
           IF(registrado, MAX( IF(FK_HOMOLOGACION_ZONA = 3, TotalFaltan, 0) ), NULL) AS Z3
      FROM Homologacion_EstadoEquipo
      LEFT JOIN Homologacion_PuntosFaltanZona
           ON Homologacion_EstadoEquipo.FK_EQUIPO = Homologacion_PuntosFaltanZona.FK_EQUIPO 
     INNER JOIN Vista_Equipo
           ON Homologacion_EstadoEquipo.FK_EQUIPO = Vista_Equipo.ID_EQUIPO
           GROUP BY FK_EQUIPO;

/*
###############################################################################
-- Vista para mostrar los comentarios de los equipos.
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER 
VIEW Homologacion_ComentariosPartido AS
    SELECT
        Homologacion_Comentario.FK_EQUIPO AS dorsal,
        Vista_Equipo.equipo AS equipo,
        Homologacion_Comentario.FK_HOMOLOGACION_ZONA,
        Homologacion_Comentario.comentario,
        Partido_Equipo.FK_LADO,
        Partido_Equipo.FK_PARTIDO
    FROM
        Partido_Equipo
  INNER JOIN Homologacion_Comentario
        ON Partido_Equipo.FK_EQUIPO = Homologacion_Comentario.FK_EQUIPO
  INNER JOIN Vista_Equipo
        ON Vista_Equipo.ID_EQUIPO = Homologacion_Comentario.FK_EQUIPO
  ORDER BY Homologacion_Comentario.FK_HOMOLOGACION_ZONA;
*/
COMMIT;

