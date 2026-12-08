-- 1. Borrar primero las tablas hijas y al final las tablas padre
DROP TABLE IF EXISTS EstudiantesQuedadas;
DROP TABLE IF EXISTS Quedadas;
DROP TABLE IF EXISTS EstudiantesSalasVirtuales;
DROP TABLE IF EXISTS SalasVirtuales;
DROP TABLE IF EXISTS Respuestas;
DROP TABLE IF EXISTS Preguntas;
DROP TABLE IF EXISTS Publicaciones;
DROP TABLE IF EXISTS TablonesPreguntas;
DROP TABLE IF EXISTS EstudiantesGrupos;
DROP TABLE IF EXISTS GruposEstudio;
DROP TABLE IF EXISTS Administradores;
DROP TABLE IF EXISTS Estudiantes;
DROP TABLE IF EXISTS Usuarios;

-- 2. Creación de tablas
CREATE TABLE Usuarios(
    usuarioId INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    fechaRegistro DATETIME NOT NULL,
    esVetado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY(usuarioId),
    UNIQUE(email)
);

CREATE TABLE Estudiantes(
    usuarioId INT NOT NULL,
    carrera VARCHAR(150),
    biografia TEXT,
    disponibilidad VARCHAR(255),
    objetivos TEXT,
    contacto VARCHAR(255),
    PRIMARY KEY(usuarioId),
    FOREIGN KEY(usuarioId)
        REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
);

CREATE TABLE Administradores(
    usuarioId INT NOT NULL,
    PRIMARY KEY(usuarioId),
    FOREIGN KEY(usuarioId)
        REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
);

CREATE TABLE GruposEstudio(
    grupoEstudioId INT NOT NULL AUTO_INCREMENT,
    creadorId INT NULL, -- Cambiado a NULL para permitir ON DELETE SET NULL
    nombre VARCHAR(150) NOT NULL,
    materia VARCHAR(150) NOT NULL,
    descripcion TEXT,
    esPrivado BOOLEAN NOT NULL DEFAULT FALSE,
    codigoUnion VARCHAR(50),
    minMiembros INT NOT NULL DEFAULT 2,
    maxMiembros INT NOT NULL,
    fechaCreacion DATETIME NOT NULL,
    esVetado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY(grupoEstudioId),
    FOREIGN KEY(creadorId)
        REFERENCES Estudiantes(usuarioId) -- Eliminada la coma sobrante
        ON DELETE SET NULL,
    CHECK (minMiembros >= 1),
    CHECK (maxMiembros >= minMiembros AND maxMiembros <= 20),
    CHECK (esPrivado = FALSE OR codigoUnion IS NOT NULL)
);

CREATE TABLE EstudiantesGrupos(
    estudianteGrupoId INT NOT NULL AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    grupoEstudioId INT NOT NULL,
    PRIMARY KEY(estudianteGrupoId),
    FOREIGN KEY(usuarioId)
        REFERENCES Estudiantes(usuarioId)
        ON DELETE CASCADE,
    FOREIGN KEY(grupoEstudioId)
        REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE,
    UNIQUE(usuarioId, grupoEstudioId)
);

CREATE TABLE TablonesPreguntas(
    tablonPreguntasId INT NOT NULL AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    PRIMARY KEY(tablonPreguntasId),
    FOREIGN KEY(grupoEstudioId)
        REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE,
    UNIQUE(grupoEstudioId)
);

CREATE TABLE Publicaciones(
    publicacionId INT NOT NULL AUTO_INCREMENT,
    tablonPreguntasId INT NOT NULL,
    autorId INT NOT NULL,
    contenido TEXT NOT NULL,
    fechaCreacion DATETIME NOT NULL,
    PRIMARY KEY(publicacionId),
    FOREIGN KEY(tablonPreguntasId)
        REFERENCES TablonesPreguntas(tablonPreguntasId)
        ON DELETE CASCADE,
    FOREIGN KEY(autorId)
        REFERENCES Estudiantes(usuarioId)
);

CREATE TABLE Preguntas(
    publicacionId INT NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    estaResuelta BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY(publicacionId),
    FOREIGN KEY(publicacionId)
        REFERENCES Publicaciones(publicacionId)
        ON DELETE CASCADE
);

CREATE TABLE Respuestas(
    publicacionId INT NOT NULL,
    preguntaId INT NOT NULL,
    PRIMARY KEY(publicacionId),
    FOREIGN KEY(publicacionId)
        REFERENCES Publicaciones(publicacionId)
        ON DELETE CASCADE,
    FOREIGN KEY(preguntaId)
        REFERENCES Preguntas(publicacionId)
        ON DELETE CASCADE
);

CREATE TABLE SalasVirtuales(
    salaVirtualId INT NOT NULL AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY(salaVirtualId),
    FOREIGN KEY(grupoEstudioId)
        REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE
);

CREATE TABLE EstudiantesSalasVirtuales(
    estudianteSalaVirtualId INT NOT NULL AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    salaVirtualId INT NOT NULL,
    PRIMARY KEY(estudianteSalaVirtualId),
    FOREIGN KEY(usuarioId)
        REFERENCES Estudiantes(usuarioId)
        ON DELETE CASCADE,
    FOREIGN KEY(salaVirtualId)
        REFERENCES SalasVirtuales(salaVirtualId)
        ON DELETE CASCADE,
    UNIQUE(usuarioId, salaVirtualId)
);

CREATE TABLE Quedadas(
    quedadaId INT NOT NULL AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    fechaHora DATETIME NOT NULL,
    duracionEstimada INT,
    esVirtual BOOLEAN NOT NULL DEFAULT FALSE,
    ubicacionOEnlace VARCHAR(500),
    PRIMARY KEY(quedadaId),
    FOREIGN KEY(grupoEstudioId)
        REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE,
    CHECK (duracionEstimada IS NULL OR duracionEstimada > 0)
);

CREATE TABLE EstudiantesQuedadas(
    estudianteQuedadaId INT NOT NULL AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    quedadaId INT NOT NULL,
    PRIMARY KEY(estudianteQuedadaId),
    FOREIGN KEY(usuarioId)
        REFERENCES Estudiantes(usuarioId)
        ON DELETE CASCADE,
    FOREIGN KEY(quedadaId)
        REFERENCES Quedadas(quedadaId)
        ON DELETE CASCADE,
    UNIQUE(usuarioId, quedadaId)
);
