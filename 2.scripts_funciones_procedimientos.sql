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
