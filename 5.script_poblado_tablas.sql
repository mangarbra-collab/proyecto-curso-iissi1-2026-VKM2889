INSERT INTO Usuarios (nombre, email, fechaRegistro, esVetado) VALUES
('Álvaro García', 'alvaro.garcia@alum.us.es', '2026-09-01 10:00:00', FALSE),
('Ángel Piñero', 'angel.pinero@alum.us.es', '2026-09-02 11:30:00', FALSE),
('Juan de Dios Sánchez', 'juan.sanchez@alum.us.es', '2026-09-03 09:15:00', FALSE),
('Manuel García', 'manuel.garcia@alum.us.es', '2026-09-04 16:45:00', FALSE),
('Usuario Infractor', 'infractor@alum.us.es', '2026-09-05 18:20:00', TRUE),
('Carlos Admin', 'carlos.admin@alum.us.es', '2026-08-25 08:00:00', FALSE);

INSERT INTO Estudiantes (usuarioId, carrera, biografia, disponibilidad, objetivos, contacto) VALUES
(1, 'Ingeniería del Software', 'Estudiante de 2º curso cursando IISSI-1 y Redes.', 'Lunes a Viernes por las tardes en el CRAI', 'Aprobar IISSI-1 con buena nota', '@alvarog_sw'),
(2, 'Ingeniería del Software', 'Interesado en diseño de bases de datos y SQL.', 'Mañanas y tardes entre semana', 'Dominar el modelo relacional y normalización', '@angelp_dev'),
(3, 'Ingeniería de Computadores', 'Preparando prácticas de Redes y Sistemas Operativos.', 'Martes y Jueves de 16:00 a 20:00', 'Sacar adelante las prácticas de laboratorio', '@juand_redes'),
(4, 'Ingeniería del Software', 'Busco grupo para estudiar en remoto y hacer simulacros.', 'Fines de semana y tardes', 'Aprobar todas las asignaturas del cuatrimestre', '@manuel_gcb'),
(5, 'Ingeniería Informática', 'Cuenta suspendida por incumplir las normas del tablón.', 'Sin disponibilidad', 'Ninguno', '@infractor');

INSERT INTO Administradores (usuarioId) VALUES
(6);

INSERT INTO GruposEstudio (creadorId, nombre, materia, descripcion, esPrivado, codigoUnion, minMiembros, maxMiembros, fechaCreacion, esVetado) VALUES
(1, 'Repaso IISSI-1', 'IISSI-1', 'Grupo público para repasar diseño conceptual, lógico y SQL.', FALSE, NULL, 2, 10, '2026-09-10 12:00:00', FALSE),
(3, 'Prácticas de Redes', 'Redes de Computadores', 'Grupo privado para hacer las prácticas de Packet Tracer.', TRUE, 'REDES26', 2, 6, '2026-09-12 15:30:00', FALSE),
(1, 'Grupo Lleno Prueba RN01', 'Estadística', 'Grupo de prueba con capacidad máxima de 2 miembros completa.', FALSE, NULL, 2, 2, '2026-09-13 10:00:00', FALSE),
(2, 'Grupo Clausurado RN06', 'Física', 'Grupo vetado por moderación.', FALSE, NULL, 2, 5, '2026-09-14 09:00:00', TRUE);

INSERT INTO EstudiantesGrupos (usuarioId, grupoEstudioId) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 2),
(1, 3),
(2, 3),
(3, 4);

INSERT INTO TablonesPreguntas (grupoEstudioId) VALUES
(1),
(2),
(3),
(4);

INSERT INTO Publicaciones (tablonPreguntasId, autorId, contenido, fechaCreacion) VALUES
(1, 2, 'No termino de entender cómo aplicar la Tercera Forma Normal (3FN) cuando hay dependencias transitivas. ¿Alguien me lo explica?', '2026-09-16 10:05:00'),
(1, 1, 'Para pasar a 3FN tienes que sacar a una nueva tabla los atributos no clave que dependan de otro atributo que tampoco sea clave candidata.', '2026-09-16 10:22:00'),
(1, 1, 'Apuntes resumen Tema 4: Transformación del Modelo Conceptual al Modelo Relacional (PDF adjunto).', '2026-09-17 12:00:00'),
(2, 4, '¿Qué máscara de subred debemos configurar en el router 2 de la práctica de Packet Tracer?', '2026-09-18 17:10:00'),
(2, 3, 'Usa /26 (255.255.255.192) para que te quepan los 50 hosts de esa subred.', '2026-09-18 17:45:00');

INSERT INTO Preguntas (publicacionId, titulo, estaResuelta) VALUES
(1, 'Duda sobre normalización en 3FN', TRUE),
(4, 'Configuración de subredes en Packet Tracer', FALSE);

INSERT INTO Respuestas (publicacionId, preguntaId) VALUES
(2, 1),
(5, 4);

INSERT INTO SalasVirtuales (grupoEstudioId, nombre, activa) VALUES
(2, 'Sala Packet Tracer', TRUE),
(1, 'Sala Repaso SQL - Cerrada', FALSE);

INSERT INTO EstudiantesSalasVirtuales (usuarioId, salaVirtualId) VALUES
(3, 1),
(4, 1);

INSERT INTO Quedadas (grupoEstudioId, titulo, fechaHora, duracionEstimada, esVirtual, ubicacionOEnlace) VALUES
(1, 'Repaso examen IISSI-1', '2026-10-20 17:00:00', 120, FALSE, 'CRAI de Reina Mercedes - Sala de estudio 4'),
(2, 'Sesión online Packet Tracer', '2026-10-22 19:00:00', 90, TRUE, 'https://meet.us.es/redes26');

INSERT INTO EstudiantesQuedadas (usuarioId, quedadaId) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 2);
