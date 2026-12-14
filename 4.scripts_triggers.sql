-- T1 (RN-07): Dominio de correo institucional
DELIMITER //
CREATE OR REPLACE TRIGGER tCorreoInstitucional
BEFORE INSERT ON Estudiantes FOR EACH ROW
BEGIN
    DECLARE v_email VARCHAR(100);
    SELECT email INTO v_email FROM Usuarios WHERE usuarioId = NEW.usuarioId;
    IF v_email NOT LIKE '%@alum.us.es' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-07: el correo debe ser @alum.us.es';
    END IF;
END //
DELIMITER ;

-- T2 (RN-01 y RN-06): Límites de tamaño en grupos y Restricción a grupos de los estudiantes vetados
DELIMITER //
CREATE OR REPLACE TRIGGER tAccesoGrupo
BEFORE INSERT ON EstudiantesGrupos FOR EACH ROW
BEGIN
    DECLARE v_vetado BOOLEAN;
    DECLARE v_actuales INT;
    DECLARE v_max INT;

    SELECT esVetado INTO v_vetado FROM Usuarios WHERE usuarioId = NEW.usuarioId;
    IF v_vetado = TRUE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-06: usuario vetado';
    END IF;

    SET v_actuales = fNumMiembros(NEW.grupoEstudioId);
    SELECT maxMiembros INTO v_max FROM GruposEstudio WHERE grupoEstudioId = NEW.grupoEstudioId;
    IF v_actuales >= v_max THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-01: grupo completo';
    END IF;
END //
DELIMITER ;

-- T3 (RN-04): Coexistencia de Salas
DELIMITER //
CREATE OR REPLACE TRIGGER tUnaSalaActiva
BEFORE INSERT ON SalasVirtuales FOR EACH ROW
BEGIN
    DECLARE v_hayActiva BOOLEAN;
    SET v_hayActiva = fHaySalaActiva(NEW.grupoEstudioId);
    IF NEW.activa = TRUE AND v_hayActiva = TRUE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-04: ya hay una sala activa';
    END IF;
END //
DELIMITER ;

-- T4 (RN-09): Cronología de Quedadas respecto al Grupo
DELIMITER //
CREATE OR REPLACE TRIGGER tFechaQuedada
BEFORE INSERT ON Quedadas FOR EACH ROW
BEGIN
    DECLARE v_fechaGrupo DATETIME;
    SELECT fechaCreacion INTO v_fechaGrupo FROM GruposEstudio WHERE grupoEstudioId = NEW.grupoEstudioId;
    IF NEW.fechaHora < v_fechaGrupo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-09: quedada anterior al grupo';
    END IF;
END //
DELIMITER ;

-- T5 (RN-11): Cronología de Publicaciones en el Tablón
DELIMITER //
CREATE OR REPLACE TRIGGER tFechaPublicacion
BEFORE INSERT ON Publicaciones FOR EACH ROW
BEGIN
    DECLARE v_fechaGrupo DATETIME;
    SELECT g.fechaCreacion INTO v_fechaGrupo
    FROM GruposEstudio g
    JOIN TablonesPreguntas t ON t.grupoEstudioId = g.grupoEstudioId
    WHERE t.tablonPreguntasId = NEW.tablonPreguntasId;

    IF NEW.fechaCreacion < v_fechaGrupo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-11: publicación anterior al grupo';
    END IF;
END //
DELIMITER ;

-- INSERTS DE PRUEBA PARA TRIGGERS
-- PRUEBA T1 (RN-07): tCorreoInstitucional
-- Error esperado: 'RN-07: el correo debe ser @alum.us.es'
INSERT INTO Usuarios (nombre, email, fechaRegistro, esVetado)
VALUES ('Usuario Externo', 'externo@gmail.com', '2026-09-20', FALSE);

INSERT INTO Estudiantes (usuarioId, carrera, biografia, disponibilidad, objetivos, contacto)
VALUES (LAST_INSERT_ID(), 'Derecho', 'Prueba RN-07', 'Tardes', 'Probar trigger', '@externo');


-- PRUEBA T2a (RN-06): tAccesoGrupo - Usuario vetado
-- Error esperado: 'RN-06: usuario vetado'
INSERT INTO EstudiantesGrupos (usuarioId, grupoEstudioId)
VALUES (5, 1);


-- PRUEBA T2b (RN-01): tAccesoGrupo - Grupo completo
-- Error esperado: 'RN-01: grupo completo'
INSERT INTO EstudiantesGrupos (usuarioId, grupoEstudioId)
VALUES (3, 3);


-- PRUEBA T3 (RN-04): tUnaSalaActiva
-- Error esperado: 'RN-04: ya hay una sala activa'
INSERT INTO SalasVirtuales (grupoEstudioId, nombre, activa)
VALUES (2, 'Segunda Sala Activa', TRUE);


-- PRUEBA T4 (RN-09): tFechaQuedada
-- Error esperado: 'RN-09: quedada anterior al grupo'
INSERT INTO Quedadas (grupoEstudioId, titulo, fechaHora, duracionEstimada, esVirtual, ubicacionOEnlace)
VALUES (1, 'Quedada imposible', '2026-09-01 10:00:00', 60, TRUE, 'https://meet.us.es/error');


-- PRUEBA T5 (RN-11): tFechaPublicacion
-- Error esperado: 'RN-11: publicación anterior al grupo'
INSERT INTO Publicaciones (tablonPreguntasId, autorId, contenido, fechaCreacion)
VALUES (1, 1, 'Publicación con fecha anterior a la creación del grupo.', '2026-09-05');

