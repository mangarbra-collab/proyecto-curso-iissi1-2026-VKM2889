-- (RF-07) Buscar grupos públicos por nombre o materia
SELECT g.grupoEstudioId, g.nombre, g.materia, COUNT(eg.usuarioId) AS miembros, g.maxMiembros
FROM GruposEstudio g
LEFT JOIN EstudiantesGrupos eg ON eg.grupoEstudioId = g.grupoEstudioId
WHERE g.esPrivado = FALSE AND g.esVetado = FALSE
  AND (g.nombre LIKE '%IISSI%' OR g.materia LIKE '%IISSI%')
GROUP BY g.grupoEstudioId, g.nombre, g.materia, g.maxMiembros;

	-- También se puede hacer la consulta de este modo:
	SELECT grupoEstudioId, nombre, materia, fNumMiembros(grupoEstudioId) AS miembros, maxMiembros
	FROM GruposEstudio
	WHERE esPrivado = FALSE AND esVetado = FALSE
  	AND (nombre LIKE '%IISSI%' OR materia LIKE '%IISSI%');


-- (RF-10) Buscar miembros de un grupo por nombre
SELECT u.usuarioId, u.nombre, e.carrera
FROM EstudiantesGrupos eg
JOIN Usuarios u ON u.usuarioId = eg.usuarioIdusuarios
JOIN Estudiantes e ON e.usuarioId = eg.usuarioId
WHERE eg.grupoEstudioId = 1 AND u.nombre LIKE '%Juan%';

-- (RF-20) Próximas quedadas de un grupo
SELECT q.titulo, q.fechaHora, q.duracionEstimada, q.ubicacionOEnlace, COUNT(eq.usuarioId) AS asistentes
FROM Quedadas q
LEFT JOIN EstudiantesQuedadas eq ON eq.quedadaId = q.quedadaId
WHERE q.grupoEstudioId = 1 AND q.fechaHora >= NOW()
GROUP BY q.quedadaId, q.titulo, q.fechaHora, q.duracionEstimada, q.ubicacionOEnlace
ORDER BY q.fechaHora ASC;

	-- También se puede hacer la consulta de este modo:
	SELECT titulo, fechaHora, duracionEstimada, ubicacionOEnlace, fNumAsistentes(quedadaId) AS asistentes
	FROM Quedadas
	WHERE grupoEstudioId = 1 AND fechaHora >= NOW()
	ORDER BY fechaHora ASC;


-- (RF-26) Perfiles de los miembros de un grupo
SELECT u.nombre, e.carrera, e.biografia, e.disponibilidad, e.objetivos, e.contacto
FROM EstudiantesGrupos eg
JOIN Usuarios u ON u.usuarioId = eg.usuarioId
JOIN Estudiantes e ON e.usuarioId = eg.usuarioId
WHERE eg.grupoEstudioId = 1;

-- (RF-27, RF-28) Material del tablón (publicaciones que no son pregunta ni respuesta)
SELECT p.publicacionId, p.contenido, p.fechaCreacion
FROM Publicaciones p
JOIN TablonesPreguntas t ON t.tablonPreguntasId = p.tablonPreguntasId
WHERE t.grupoEstudioId = 1
  AND p.publicacionId NOT IN (SELECT publicacionId FROM Preguntas)
  AND p.publicacionId NOT IN (SELECT publicacionId FROM Respuestas)
  AND p.contenido LIKE '%apuntes%';

-- (RF-29) Preguntas pendientes de un grupo
SELECT q.publicacionId, q.titulo, p.fechaCreacion
FROM Preguntas q
JOIN Publicaciones p ON p.publicacionId = q.publicacionId
JOIN TablonesPreguntas t ON t.tablonPreguntasId = p.tablonPreguntasId
WHERE t.grupoEstudioId = 1 AND q.estaResuelta = FALSE
ORDER BY p.fechaCreacion ASC;

-- (RF-30) Respuestas de una pregunta
SELECT u.nombre AS autor, p.contenido, p.fechaCreacion
FROM Respuestas r
JOIN Publicaciones p ON p.publicacionId = r.publicacionId
JOIN Usuarios u ON u.usuarioId = p.autorId
WHERE r.preguntaId = 1
ORDER BY p.fechaCreacion ASC;

-- (RF-31, RF-32) Usuarios vetados
SELECT usuarioId, nombre, email, fechaRegistro
FROM Usuarios
WHERE esVetado = TRUE;

-- (RF-33, RI-07) Estadísticas globales
SELECT (SELECT COUNT(*) FROM Usuarios) AS totalUsuarios,
       (SELECT COUNT(*) FROM GruposEstudio) AS totalGrupos,
       (SELECT COUNT(*) FROM Quedadas) AS totalQuedadas,
       (SELECT COUNT(*) FROM Publicaciones) AS totalPublicaciones,
       (SELECT COUNT(*) FROM Usuarios WHERE esVetado = TRUE) AS usuariosVetados,
       (SELECT COUNT(*) FROM GruposEstudio WHERE esVetado = TRUE) AS gruposVetados;

-- (RI-03) Contadores de cada tablón
SELECT t.grupoEstudioId,
       COUNT(q.publicacionId) AS totalPreguntas,
       COALESCE(SUM(q.estaResuelta), 0) AS totalResueltas
FROM TablonesPreguntas t
LEFT JOIN Publicaciones p ON p.tablonPreguntasId = t.tablonPreguntasId
LEFT JOIN Preguntas q ON q.publicacionId = p.publicacionId
GROUP BY t.grupoEstudioId;
