-- R.F.07: Búsqueda de grupos (se delega la tarea de filtrado por nombre/materia a la aplicación final)
SELECT 
    g.grupoEstudioId,
    g.nombre,
    g.materia,
    g.descripcion,
    g.minMiembros,
    g.maxMiembros,
    COUNT(eg.usuarioId) AS miembrosActuales,
    g.fechaCreacion
FROM GruposEstudio g
LEFT JOIN EstudiantesGrupos eg ON g.grupoEstudioId = eg.grupoEstudioId
WHERE g.esPrivado = FALSE
  AND g.esVetado = FALSE
GROUP BY g.grupoEstudioId
ORDER BY g.fechaCreacion DESC;

-- R.F.10: Búsqueda de miembros en un grupo (se delega el filtrado por grupo de estudio y nombre de usuario a la aplicación final)
SELECT 
    eg.grupoEstudioId,
    u.usuarioId,
    u.nombre,
    e.carrera,
    e.disponibilidad,
    e.contacto
FROM EstudiantesGrupos eg
JOIN Estudiantes e ON eg.usuarioId = e.usuarioId
JOIN Usuarios u ON e.usuarioId = u.usuarioId
WHERE u.esVetado = FALSE
GROUP BY eg.grupoEstudioId
ORDER BY eg.grupoEstudioId, u.nombre ASC;

-- R.F.16: Búsqueda de salas virtuales activas y participantes conectados (se delega el filtro por grupo de estudio a la aplicación final)
SELECT 
    sv.grupoEstudioId,
    sv.salaVirtualId,
    sv.nombre AS nombreSala,
    sv.activa,
    COUNT(esv.usuarioId) AS participantesConectados
FROM SalasVirtuales sv
LEFT JOIN EstudiantesSalasVirtuales esv ON sv.salaVirtualId = esv.salaVirtualId
WHERE sv.activa = TRUE
GROUP BY sv.grupoEstudioId;

-- R.F.20: Búsqueda de quedadas futuras de los grupos (se delega el filtrado por un grupo de estudio y fecha a la aplicación final)
SELECT 
    q.grupoEstudioId,
    q.quedadaId,
    q.titulo,
    q.fechaHora,
    q.duracionEstimada,
    q.esVirtual,
    q.ubicacionOEnlace,
    COUNT(eq.usuarioId) AS totalAsistentes
FROM Quedadas q
LEFT JOIN EstudiantesQuedadas eq ON q.quedadaId = eq.quedadaId
WHERE q.fechaHora >= NOW()
GROUP BY q.grupoEstudioId
ORDER BY q.grupoEstudioId, q.fechaHora ASC;

-- R.F.24: Consulta de quedadas de cualquier grupo (Admin)
SELECT 
    q.quedadaId,
    g.nombre AS nombreGrupo,
    g.esPrivado,
    q.titulo,
    q.fechaHora,
    q.duracionEstimada,
    q.esVirtual,
    q.ubicacionOEnlace
FROM Quedadas q
JOIN GruposEstudio g ON q.grupoEstudioId = g.grupoEstudioId
ORDER BY q.fechaHora DESC;

-- R.F.26: Búsqueda de datos de perfil de estudiantes (se delega el filtrado por usuarios a la aplicación final)
SELECT 
    u.usuarioId,
    u.nombre,
    e.carrera,
    e.biografia,
    e.disponibilidad,
    e.objetivos,
    e.contacto
FROM Usuarios u
JOIN Estudiantes e ON u.usuarioId = e.usuarioId
WHERE u.esVetado = FALSE;

-- R.F.27 y R.F.28: Consulta y filtrado de material de estudio (se delega el filtro por grupo y texto a la aplicación final)
SELECT 
    tp.grupoEstudioId,
    p.publicacionId,
    u.nombre AS autor,
    p.contenido,
    p.fechaCreacion
FROM Publicaciones p
JOIN TablonesPreguntas tp ON p.tablonPreguntasId = tp.tablonPreguntasId
JOIN Usuarios u ON p.autorId = u.usuarioId
LEFT JOIN Preguntas pr ON p.publicacionId = pr.publicacionId
LEFT JOIN Respuestas r ON p.publicacionId = r.publicacionId
WHERE pr.publicacionId IS NULL
  AND r.publicacionId IS NULL
GROUP BY tp.grupoEstudioId
ORDER BY tp.grupoEstudioId, p.fechaCreacion DESC;

-- R.F.29: Consulta de preguntas del tablón (se delega el filtrado por el grupo de estudio y resolución a la aplicación final)
SELECT 
    tp.grupoEstudioId,
    pr.publicacionId AS preguntaId,
    u.nombre AS autor,
    pr.titulo,
    p.contenido,
    pr.estaResuelta,
    p.fechaCreacion
FROM Preguntas pr
JOIN Publicaciones p ON pr.publicacionId = p.publicacionId
JOIN TablonesPreguntas tp ON p.tablonPreguntasId = tp.tablonPreguntasId
JOIN Usuarios u ON p.autorId = u.usuarioId
GROUP BY tp.grupoEstudioId
ORDER BY tp.grupoEstudioId, p.fechaCreacion DESC;

-- R.F.30: Consulta de respuestas del tablón asociadas a preguntas (se delega el filtrado por preguntas a la aplicación final)
SELECT 
    r.preguntaId,
    r.publicacionId AS respuestaId,
    u.nombre AS autorRespuesta,
    p.contenido,
    p.fechaCreacion
FROM Respuestas r
JOIN Publicaciones p ON r.publicacionId = p.publicacionId
JOIN Usuarios u ON p.autorId = u.usuarioId
GROUP BY r.preguntaId
ORDER BY r.preguntaId, p.fechaCreacion ASC;

-- R.F.31: Consulta global de usuarios registrados (Admin)
SELECT 
    usuarioId,
    nombre,
    email,
    fechaRegistro,
    esVetado
FROM Usuarios
ORDER BY fechaRegistro DESC;

-- R.F.32: Filtrado global de usuarios registrados por estado vetado/activo (Admin)
SELECT 
    usuarioId,
    nombre,
    email,
    fechaRegistro,
    esVetado
FROM Usuarios
WHERE esVetado = TRUE
ORDER BY fechaRegistro DESC;

-- R.F.33: Consulta global de estadísticas de la plataforma (Admin)
SELECT
    (SELECT COUNT(*) FROM Usuarios) AS totalUsuarios,
    (SELECT COUNT(*) FROM Usuarios WHERE esVetado = FALSE) AS totalUsuariosActivos,
    (SELECT COUNT(*) FROM Usuarios WHERE esVetado = TRUE) AS totalUsuariosVetados,
    (SELECT COUNT(*) FROM Estudiantes) AS totalEstudiantes,
    (SELECT COUNT(*) FROM Administradores) AS totalAdministradores,
    (SELECT COUNT(*) FROM GruposEstudio WHERE esVetado = FALSE) AS totalGruposActivos,
    (SELECT COUNT(*) FROM GruposEstudio WHERE esVetado = TRUE) AS totalGruposVetados,
    (SELECT COUNT(*) FROM TablonesPreguntas) AS totalTablones,
    (SELECT COUNT(*) FROM Publicaciones) AS totalPublicaciones,
    (SELECT COUNT(*) FROM Preguntas) AS totalPreguntas,
    (SELECT COUNT(*) FROM Preguntas WHERE estaResuelta = TRUE) AS totalPreguntasResueltas,
    (SELECT COUNT(*) FROM Respuestas) AS totalRespuestas,
    (SELECT COUNT(*) FROM SalasVirtuales WHERE activa = TRUE) AS totalSalasVirtualesActivas,
    (SELECT COUNT(*) FROM Quedadas) AS totalQuedadas,
    (SELECT COUNT(*) FROM Quedadas WHERE esVirtual = TRUE) AS totalQuedadasVirtuales;
