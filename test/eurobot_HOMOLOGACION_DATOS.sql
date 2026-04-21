START TRANSACTION;
--
-- Script para insertar los datos para la homologación.
-- 
-- Guías de estilo. Obtenido de:
-- https://www.sqlstyle.guide/
-- https://videlcloud.wordpress.com/2017/03/05/buenas-practicas-para-el-diseno-
--   de-base-de-datos/


###############################################################################
###############################################################################
# Datos para la aplicación de homologación:
###############################################################################
###############################################################################

-- Definición de las diferentes zonas donde se realizará la homologación.
INSERT INTO Homologacion_Zona (
        ID_HOMOLOGACION_ZONA,
        descripcion) VALUES
    (1, "Dimensiones"),
    (2, "Estructura"),
    (3, "Dinámica");

-- Definición de los distintos puntos a revisar en los robots.
INSERT INTO Homologacion_Punto (
        ID_HOMOLOGACION_PUNTO,
        FK_HOMOLOGACION_ZONA,
        FK_HOMOLOGACION_SECCION,
       descripcion) VALUES
    (  1, 1, NULL, "Perímetro no desplegado menor de 1200 mm."),
    (  2, 1, NULL, "Perímetro desplegado menor de 1400 mm (si no pueden desplegar todos a la vez, indicarlo en comentarios)."),
    (  3, 1, NULL, "Altura menor de 350 mm (sin contar botón de parada de emergencia ni soporte para baliza)."),
    (  4, 1, NULL, "Espacio vertical de 100 (ancho) x 70 (alto) para dorsal."),
    (  5, 1, NULL, "Display de estimación dinámica visible a unos 4 metros, o no tiene display."),

    (  7, 1, NULL, "Cordón de arranque del robot principal mayor de 500 mm."),
    (  8, 1, NULL, "Botón de parada de emergencia (20 mm diámetro, rojo y accesible)."),
    (  9, 1, NULL, "Mástil del soporte para la baliza, tamaño entre un círculo de 70 mm de diámetro y un cuadrado de 100 mm de lado."),
    ( 10, 1, NULL, "Mástil del soporte para la baliza, lo más relleno posible (máx retirado en horizontal 20 mm) y el resto es opaco al infrarrojo y visible."),
    ( 11, 1, NULL, "Altura de la superficie del soporte para la baliza respecto del suelo igual a 4300 mm."),
    ( 12, 1, NULL, "Soporte con velcro del lado del gancho para identificador / baliza, mínimo un cuadrado de 100 x 100 mm."),
    ( 13, 1, NULL, "Soporte estable, inmovil, y puede soportar un peso de 400 gr sin doblarse ni comprimirse."),
    ( 14, 1, NULL, "Mástil para la baliza colocado en el centro del robot (dentro de un círculo de 200 mm alrededor del centro del robot)."),

    ( 16, 1, NULL, "Botón de parada de emergencia (20 mm diámetro, rojo y accesible) solo si las baterías están incluidas dentro del robot."),
    ( 17, 1, NULL, "Soporte con velcro del lado del gancho para identificador, mínimo un cuadrado de 100 x 100 mm."),
    ( 18, 1, NULL, "Si el robot principal está contrado por cable:"),
    ( 19, 1,   18, "Longitud del cable desde el mando hasta el robot mayor de 5 m."),
    ( 20, 1,   18, "Longitud del cable de alimentación desde el mando hasta la toma de corriente mayor de 2 m."),

    ( 21, 1, NULL, "Si tiene balizas fijas:"),
    ( 22, 1,   21, "Dimensiones menores de 100 x 100 mm."),
    ( 23, 1,   21, "Altura menor de 1000 mm."),
    ( 24, 1,   21, "Peso menor de 1,5 kg."),
    ( 25, 1,   21, "Fijación: tornillo de 8 mm de diámetro y rosca para fijar."),
    ( 26, 1,   21, "Sólo incluye sensores y sistemas de comunicaciones (ningún elemento mecánico)."),

    ( 27, 1, NULL, "Si tiene baliza embarcada:"),
    ( 28, 1,   27, "Dimensiones menores de 100 x 100 mm."),
    ( 29, 1,   27, "Altura menor de 80 mm."),
    ( 30, 1,   27, "Peso menor de 300 g."),
    ( 31, 1,   27, "Superficie inferior cubierta de velcro lado de la malla. Se debe comprobar que se engancha en su propio soporte para la baliza."),
    ( 32, 1,   27, "Superficie superior cubierta de velcro lado del gancho."),
    ( 33, 1,   27, "Sólo incluye sensores y sistemas de comunicaciones (ningún elemento mecánico)."),

    ( 34, 1, NULL, "Si tiene centro de cálculo:"),
    ( 35, 1,   34, "Altura no superior a 1600 mm."),
    ( 36, 1,   34, "Altura debajo del soporte del campo no superior a 22 mm."),
    ( 37, 1,   34, "Ancho no superior a 450 mm."),
    ( 38, 1,   34, "Profundidad no superior a 322 mm."),
    ( 39, 1,   34, "Peso menor de 5 kg."),
    ( 40, 1,   34, "Fijación: tornillo de 8 mm de diámetro y rosca para fijar."),
    ( 41, 1,   34, "Botón de parada de emergencia (20 mm diámetro, rojo y accesible) sólo si incluye elementos móviles."),

    ( 42, 1, NULL, "Si tiene SIMAs (el proceso se realiza por cada una, se descartarán las qe no cumplan, es decir, no se le asignará dorsal) Indicar número de SIMAs que cumplen en comentarios."),
    ( 43, 1,   42, "No está construida a partir de un diseño comercial, o en caso contrario, éste ha sido modificado significativamente."),
    ( 44, 1,   42, "En horizontal, la proyección vertical de todo el perímetro 'indeformable' es mayor que un cuadrado de 60 mm de lado."),
    ( 45, 1,   42, "En verticcal, la altura indeformable en algún punto es mayor de 60 mm."),
    ( 46, 1,   42, "Perímetro SIMA desplegada provoca aumento menor de 100 mm en su perímetro no desplegado (sin contar actuador para la 'fiesta')."),
    ( 47, 1,   42, "Altura plegada menor de 150 mm (sin contar botón de parada de emergencia)."),
    ( 48, 1,   42, "Altura desplegada menor de 350 mm (contando actuador para la 'fiesta')."),
    ( 49, 1,   42, "Espacio de 30 x 30 mm para dorsal."),
    ( 50, 1,   42, "Si debe ser actiavada por un miembro del equipo, cordón de arranque mayor de 500 mm."),
    ( 56, 1,   42, "Peso menor de 1,5 kg."),
    ( 57, 1,   42, "Botón de parada de emergencia (20 mm diámetro, rojo y accesible)."),

    ( 51, 1, NULL, "Si tiene cartel."),
    ( 52, 1,   51, "Ancho mayor de 500 mm."),
    ( 53, 1,   51, "Alto mayor de 250 mm."),
    ( 54, 1,   51, "Si se despliega dentro del campo, menos de 50 mm dentro del campo."),
    ( 55, 1,   51, "Botón de parada de emergencia (sólo si incluye elementos móviles)."),

###############################################################################

    (  1, 2, NULL, "Si usa cable para telecontrol, la tensión en el cable es inferior a 13,8 V."),
    (  2, 2, NULL, "La tensión en cualquier parte del robot es inferior a 48 V."),
    (  3, 2, NULL, "La presión es inferior a 4 bars en cualquier punto de un sistema de aire comprimido no comercial."),
    (  4, 2, NULL, "Si usa baterías de litio, están en su bolsa de seguridad (excepto LiFePo4 & mindstorm permitido). Necesario presentar cargador original para su aprobación."),
    (  5, 2, NULL, "No incluye elementos afilados o punzantes, que puedan dañar el campo, los elementos de juego, los demás robots o las personas."),
    (  6, 2, NULL, "No proyectan, voluntaria o involuntariamente, cualquier tipo de elemento a los demás robots o a las personas."),
    (  7, 2, NULL, "Si emplea algún tipo de LÁSER:"),

    (  8, 2, NULL, "Si tiene SIMAs (el proceso se realiza por cada una, se descartarán las qe no cumplan, es decir, no se le asignará dorsal) Indicar número de SIMAs que cumplen en comentarios."),
    (  9, 2,    8, "La superestrella y los grupies están bien diferenciados, o bien el equipo aporta elementos para su diferenciación (por ejemplo, pegatinas de diferetes colores)."),
    ( 10, 2,    8, "Presión inferior a 4 bars en cualquier punto de un sistema de aire comprimido no comercial."),
    ( 11, 2,    8, "Si usa baterías de litio, están en su bolsa de seguridad (excepto LiFePo4 & mindstorm permitido). Necesario presentar cargador original para su aprobación.."),
    ( 12, 2,    8, "No incluye elementos peligrosos ni para las personas ni los elementos del juego."),
    ( 13, 2,    8, "Si emplea algún tipo de LÁSER:"),

    ( 14, 2, NULL, "Si tiene baliza embarcada:"),
    ( 15, 2,   14, "Tiene utilidad real."),
    ( 16, 2,   14, "Si usa baterías de litio, están en su bolsa de seguridad (excepto LiFePo4 & mindstorm permitido). Necesario presentar cargador original para su aprobación.."),
    ( 17, 2,   14, "Si emplea algún tipo de LÁSER:"),

    ( 18, 2, NULL, "Si tiene cartel."),
    ( 19, 2,   18, "No incluye elementos peligrosos ni para las personas ni los elementos del juego."),
    ( 20, 2,   18, "Si usa baterías de litio, están en su bolsa de seguridad (excepto LiFePo4 & mindstorm permitido). Necesario presentar cargador original para su aprobación.."),

    ( 21, 2,    7, "Clase 1 1M está permitido."),
    ( 22, 2,    7, "No usa clase 2, o si lo usa, el rayo no sale del campo de juego."),
    ( 23, 2,    7, "No usa clase 2M, 3R, 3B y 4."),
    ( 24, 2,    7, "No emplea fuentes de luz peligrosas en ningún caso."),

    ( 25, 2,   13, "Clase 1 1M está permitido."),
    ( 26, 2,   13, "No usa clase 2, o si lo usa, el rayo no sale del campo de juego."),
    ( 27, 2,   13, "No usa clase 2M, 3R, 3B y 4."),
    ( 28, 2,   13, "No emplea fuentes de luz peligrosas en ningún caso."),

    ( 29, 2,   17, "Clase 1 1M está permitido."),
    ( 30, 2,   17, "No usa clase 2, o si lo usa, el rayo no sale del campo de juego."),
    ( 31, 2,   17, "No usa clase 2M, 3R, 3B y 4."),
    ( 32, 2,   17, "No emplea fuentes de luz peligrosas en ningún caso."),


###############################################################################

    (  1, 3, NULL, "Objetos manipulados por debajo de 350 mm, o por debajo de 430 mm sólo en zonas de construcción"),
    (  2, 3, NULL, "El robot cabe dentro de la zona de salida."),
    (  3, 3, NULL, "El robot se mueve y es capaz de hacer puntos."),

    (  5, 3,    4, "Detección de obstáculos robot principal: es capaz de detectar un robot de 350 mm de altura."),
    (  6, 3,    4, "Detección de obstáculos robot principal: es capaz de detectar una SIMA de 6 cm de altura (o en su defecto, se ha advertido al equipo no mover el robot por la zona de SIMAs a partir del segundo 85)."),
    (  7, 3,    4, "Detección de obstáculos SIMAs: es capaz de detectar otras SIMA de 6 cm de altura (descartar las que no cumplan)."),

    (  8, 3, NULL, "Si tienen SIMAs (el proceso se realiza por cada una, se descartarán las qe no cumplan, es decir, no se le asignará dorsal):"),
    (  9, 3,    8, "Todas las SIMAs caben juntas dentro de la zona de salida de SIMAs."),
    ( 10, 3,    8, "Es capaz de salir por si misma de la zona de salida.");
    
INSERT INTO Homologacion_PuntoCompeticion (
        FK_HOMOLOGACION_PUNTO,
        FK_HOMOLOGACION_ZONA,
        FK_COMPETICION) VALUES
#   JUNIOR        SENIOR        PROFES
    (  1, 1, 1),  (  1, 1, 2),  (  1, 1, 3),
    (  2, 1, 1),  (  2, 1, 2),  (  2, 1, 3),
    (  3, 1, 1),  (  3, 1, 2),  (  3, 1, 3),
    (  4, 1, 1),  (  4, 1, 2),  (  4, 1, 3),
    (  5, 1, 1),  (  5, 1, 2),  (  5, 1, 3),
                  (  7, 1, 2),              
                  (  8, 1, 2),  
                  (  9, 1, 2),  
                  ( 10, 1, 2),  
                  ( 11, 1, 2),  
                  ( 12, 1, 2),  
                  ( 13, 1, 2),  
                  ( 14, 1, 2),  

    ( 16, 1, 1),                ( 16, 1, 3),
    ( 17, 1, 1),                ( 17, 1, 3),
    ( 18, 1, 1),                ( 18, 1, 3),
    ( 19, 1, 1),                ( 19, 1, 3),
    ( 20, 1, 1),                ( 20, 1, 3),
                  ( 21, 1, 2),  
                  ( 22, 1, 2),  
                  ( 23, 1, 2),  
                  ( 24, 1, 2),  
                  ( 25, 1, 2),  
                  ( 26, 1, 2),  
                  ( 27, 1, 2),  
                  ( 28, 1, 2),  
                  ( 29, 1, 2),  
                  ( 30, 1, 2),  
                  ( 31, 1, 2),  
                  ( 32, 1, 2),  
                  ( 33, 1, 2),  
                  ( 34, 1, 2),  
                  ( 35, 1, 2),  
                  ( 36, 1, 2),  
                  ( 37, 1, 2),  
                  ( 38, 1, 2),  
                  ( 39, 1, 2),  
                  ( 40, 1, 2),  
                  ( 41, 1, 2),  
    ( 42, 1, 1),  ( 42, 1, 2),  ( 42, 1, 3),
    ( 43, 1, 1),  ( 43, 1, 2),  ( 43, 1, 3),
    ( 44, 1, 1),  ( 44, 1, 2),  ( 44, 1, 3),
    ( 45, 1, 1),  ( 45, 1, 2),  ( 45, 1, 3),
    ( 46, 1, 1),  ( 46, 1, 2),  ( 46, 1, 3),
    ( 47, 1, 1),  ( 47, 1, 2),  ( 47, 1, 3),
    ( 48, 1, 1),  ( 48, 1, 2),  ( 48, 1, 3),
    ( 49, 1, 1),  ( 49, 1, 2),  ( 49, 1, 3),
    ( 50, 1, 1),  ( 50, 1, 2),  ( 50, 1, 3),
    ( 51, 1, 1),  ( 51, 1, 2),  ( 51, 1, 3),
    ( 52, 1, 1),  ( 52, 1, 2),  ( 52, 1, 3),
    ( 53, 1, 1),  ( 53, 1, 2),  ( 53, 1, 3),
    ( 54, 1, 1),  ( 54, 1, 2),  ( 54, 1, 3),
    ( 55, 1, 1),  ( 55, 1, 2),  ( 55, 1, 3),
###############################################################################
    (  1, 2, 1),                (  1, 2, 3),
    (  2, 2, 1),  (  2, 2, 2),  (  2, 2, 3),
    (  3, 2, 1),  (  3, 2, 2),  (  3, 2, 3),
    (  4, 2, 1),  (  4, 2, 2),  (  4, 2, 3),
    (  5, 2, 1),  (  5, 2, 2),  (  5, 2, 3),
    (  6, 2, 1),  (  6, 2, 2),  (  6, 2, 3),
    (  7, 2, 1),  (  7, 2, 2),  (  7, 2, 3),
    (  8, 2, 1),  (  8, 2, 2),  (  8, 2, 3),
    (  9, 2, 1),  (  9, 2, 2),  (  9, 2, 3),
    ( 10, 2, 1),  ( 10, 2, 2),  ( 10, 2, 3),
    ( 11, 2, 1),  ( 11, 2, 2),  ( 11, 2, 3),
    ( 12, 2, 1),  ( 12, 2, 2),  ( 12, 2, 3),
    ( 13, 2, 1),  ( 13, 2, 2),  ( 13, 2, 3),
                  ( 14, 2, 2),              
                  ( 15, 2, 2),              
                  ( 16, 2, 2),              
                  ( 17, 2, 2),              
    ( 18, 2, 1),  ( 18, 2, 2),  ( 18, 2, 3),
    ( 19, 2, 1),  ( 19, 2, 2),  ( 19, 2, 3),
    ( 20, 2, 1),  ( 20, 2, 2),  ( 20, 2, 3),
    ( 21, 2, 1),  ( 21, 2, 2),  ( 21, 2, 3),
    ( 22, 2, 1),  ( 22, 2, 2),  ( 22, 2, 3),
    ( 23, 2, 1),  ( 23, 2, 2),  ( 23, 2, 3),
    ( 24, 2, 1),  ( 24, 2, 2),  ( 24, 2, 3),
    ( 25, 2, 1),  ( 25, 2, 2),  ( 25, 2, 3),
    ( 26, 2, 1),  ( 26, 2, 2),  ( 26, 2, 3),
    ( 27, 2, 1),  ( 27, 2, 2),  ( 27, 2, 3),
    ( 28, 2, 1),  ( 28, 2, 2),  ( 28, 2, 3),
    ( 29, 2, 1),  ( 29, 2, 2),  ( 29, 2, 3),
    ( 30, 2, 1),  ( 30, 2, 2),  ( 30, 2, 3),
    ( 31, 2, 1),  ( 31, 2, 2),  ( 31, 2, 3),
    ( 32, 2, 1),  ( 32, 2, 2),  ( 32, 2, 3),
###############################################################################
    (  1, 3, 1),  (  1, 3, 2),  (  1, 3, 3),
    (  2, 3, 1),  (  2, 3, 2),  (  2, 3, 3),
    (  3, 3, 1),  (  3, 3, 2),  (  3, 3, 3),

                  (  5, 3, 2),  
                  (  6, 3, 2),  
                  (  7, 3, 2),  
    (  8, 3, 1),  (  8, 3, 2),  (  8, 3, 3),
    (  9, 3, 1),  (  9, 3, 2),  (  9, 3, 3),
    ( 10, 3, 1),  ( 10, 3, 2),  ( 10, 3, 3);
COMMIT;

