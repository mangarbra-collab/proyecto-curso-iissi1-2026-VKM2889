-- F1 (RN-02)
DELIMITER //
CREATE OR REPLACE FUNCTION fEsMiembro(p_usuario INT, p_grupo INT) RETURNS BOOLEAN
BEGIN
    DECLARE v_encontrado INT;
    SELECT COUNT(*) INTO v_encontrado
    FROM EstudiantesGrupos
    WHERE usuarioId = p_usuario AND grupoEstudioId = p_grupo;
    RETURN (v_encontrado > 0);
END //
DELIMITER ;

-- F2 (permisos de administrador)
DELIMITER //
CREATE OR REPLACE FUNCTION fEsAdmin(p_usuario INT) RETURNS BOOLEAN
BEGIN
    DECLARE v_encontrado INT;
    SELECT COUNT(*) INTO v_encontrado
    FROM Administradores
    WHERE usuarioId = p_usuario;
    RETURN (v_encontrado > 0);
END //
DELIMITER ;

-- F3 (RN-01)
DELIMITER //
CREATE OR REPLACE FUNCTION fNumMiembros(p_grupo INT) RETURNS INT
BEGIN
    DECLARE v_num INT;
    SELECT COUNT(*) INTO v_num
    FROM EstudiantesGrupos
    WHERE grupoEstudioId = p_grupo;
    RETURN v_num;
END //
DELIMITER ;

-- F4 (RF-16)
DELIMITER //
CREATE OR REPLACE FUNCTION fHaySalaActiva(p_grupo INT) RETURNS BOOLEAN
BEGIN
    DECLARE v_activa INT;
    SELECT COUNT(*) INTO v_activa
    FROM SalasVirtuales
    WHERE grupoEstudioId = p_grupo AND activa = TRUE;
    RETURN (v_activa > 0);
END //
DELIMITER ;

-- F5 (RI-04)
DELIMITER //
CREATE OR REPLACE FUNCTION fNumAsistentes(p_quedada INT) RETURNS INT
BEGIN
    DECLARE v_asistentes INT;
    SELECT COUNT(*) INTO v_asistentes
    FROM EstudiantesQuedadas
    WHERE quedadaId = p_quedada;
    RETURN v_asistentes;
END //
DELIMITER ;

-- P1 (RF-01)
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarEstudiante(p_nombre VARCHAR(100), p_email VARCHAR(100), p_carrera VARCHAR(100))
BEGIN
    DECLARE v_usuarioId INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO Usuarios(nombre, email, fechaRegistro, esVetado)
        VALUES (p_nombre, p_email, NOW(), FALSE);
        SET v_usuarioId = LAST_INSERT_ID();
        INSERT INTO Estudiantes(usuarioId, carrera)
        VALUES (v_usuarioId, p_carrera);
    COMMIT;
END //
DELIMITER ;

-- P2 (RF-06)
DELIMITER //
CREATE OR REPLACE PROCEDURE pCrearGrupo(p_creador INT, p_nombre VARCHAR(100), p_materia VARCHAR(100),
    p_privado BOOLEAN, p_codigo VARCHAR(20), p_max INT)
BEGIN
    DECLARE v_grupo INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO GruposEstudio(creadorId, nombre, materia, esPrivado, codigoUnion, minMiembros, maxMiembros, fechaCreacion, esVetado)
        VALUES (p_creador, p_nombre, p_materia, p_privado, p_codigo, 2, p_max, NOW(), FALSE);
        SET v_grupo = LAST_INSERT_ID();
        INSERT INTO TablonesPreguntas(grupoEstudioId) VALUES (v_grupo);
        INSERT INTO EstudiantesGrupos(usuarioId, grupoEstudioId) VALUES (p_creador, v_grupo);
    COMMIT;
END //
DELIMITER ;

-- P3 (RF-08, RF-09, RN-05)
DELIMITER //
CREATE OR REPLACE PROCEDURE pUnirseGrupo(p_usuario INT, p_grupo INT, p_codigo VARCHAR(20))
BEGIN
    DECLARE v_vetado BOOLEAN;
    DECLARE v_privado BOOLEAN;
    DECLARE v_codigoReal VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT esVetado, esPrivado, codigoUnion INTO v_vetado, v_privado, v_codigoReal
    FROM GruposEstudio
    WHERE grupoEstudioId = p_grupo;

    IF v_vetado IS NULL OR v_vetado = TRUE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grupo inexistente o vetado';
    END IF;

    IF v_privado = TRUE AND (v_codigoReal IS NULL OR v_codigoReal <> p_codigo) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-05: código incorrecto';
    END IF;

    INSERT INTO EstudiantesGrupos(usuarioId, grupoEstudioId) VALUES (p_usuario, p_grupo);
END //
DELIMITER ;

-- P4 (RF-13)
DELIMITER //
CREATE OR REPLACE PROCEDURE pPublicarPregunta(p_autor INT, p_grupo INT, p_titulo VARCHAR(200), p_contenido TEXT)
BEGIN
    DECLARE v_esMiembro BOOLEAN;
    DECLARE v_tablonId INT;
    DECLARE v_pubId INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_esMiembro = fEsMiembro(p_autor, p_grupo);
    IF v_esMiembro = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No perteneces al grupo';
    END IF;

    IF p_titulo IS NULL OR p_titulo = '' OR p_contenido IS NULL OR p_contenido = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Faltan título o contenido';
    END IF;

    SELECT tablonPreguntasId INTO v_tablonId
    FROM TablonesPreguntas
    WHERE grupoEstudioId = p_grupo;

    START TRANSACTION;
        INSERT INTO Publicaciones(tablonPreguntasId, autorId, contenido, fechaCreacion)
        VALUES (v_tablonId, p_autor, p_contenido, NOW());
        SET v_pubId = LAST_INSERT_ID();
        INSERT INTO Preguntas(publicacionId, titulo, estaResuelta)
        VALUES (v_pubId, p_titulo, FALSE);
    COMMIT;
END //
DELIMITER ;

-- P5 (RF-19)
DELIMITER //
CREATE OR REPLACE PROCEDURE pCrearQuedada(p_usuario INT, p_grupo INT, p_titulo VARCHAR(100),
    p_fecha DATETIME, p_minutos INT, p_virtual BOOLEAN, p_lugar VARCHAR(200))
BEGIN
    DECLARE v_esMiembro BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_esMiembro = fEsMiembro(p_usuario, p_grupo);
    IF v_esMiembro = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-02: no perteneces al grupo';
    END IF;

    IF p_fecha < NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La fecha está en el pasado';
    END IF;

    IF p_minutos IS NULL OR p_minutos <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-10: duración no válida';
    END IF;

    INSERT INTO Quedadas(grupoEstudioId, titulo, fechaHora, duracionEstimada, esVirtual, ubicacionOEnlace)
    VALUES (p_grupo, p_titulo, p_fecha, p_minutos, p_virtual, p_lugar);
END //
DELIMITER ;

