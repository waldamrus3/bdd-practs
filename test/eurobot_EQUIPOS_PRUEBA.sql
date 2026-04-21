START TRANSACTION;

-- Script para insertar equipos de prueba para la aplicación de homologación.
###############################################################################
###############################################################################
# Datos genéricos.
###############################################################################
###############################################################################
###############################################################################

INSERT INTO General_Competicion(
        ID_COMPETICION,
        nombre) VALUES
    (1, "junior"),
    (2, "senior"),
    (3, "profes");

INSERT INTO Equipo (ID_EQUIPO, FK_COMPETICION, equipo, logo) VALUES
    (101, 1,'Aula Da Vinci',            'equipo1001.png'),
    (102, 1,'MEJORADADELCAMPO',         'equipo1002.png'),
	(103, 1,'robotunas',                'equipo1003.png'),
	(104, 1,'ALFA TEAM',                'equipo1004.png'),
	(105, 1,'BETA TEAM',                'equipo1005.png'),
	(106, 1,'GAMMA TEAM',               'equipo1006.png'),
	(107, 1,'DELTA TEAM',               'equipo1007.png'),
	(108, 1,'Copper Team',              'equipo1008.png'),
	(109, 1,'Key Bot',                  'equipo1009.png'),
	(110, 1,'HT',                       'equipo1010.png'),
	(201, 1,'Gaudí Robotics',           'equipo1010.png'),
	(202, 1,'Garrins Metàl-lics',       'equipo1010.png'),
	(203, 1,'GROMEP',                   'equipo1010.png'),
	(204, 1,'ARI2A',                    'equipo1010.png'),
	(301, 1,'URO',                      'equipo1010.png'),
	(302, 1,'Hitabot Fenix',            'equipo1010.png'),
	(303, 1,'VORTEx',                   'equipo1010.png');

COMMIT;


