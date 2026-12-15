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

CREATE TABLE Usuarios(
    usuarioId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    fechaRegistro DATE NOT NULL,
    esVetado BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE(email)
);

CREATE TABLE Estudiantes(
    usuarioId INT NOT NULL PRIMARY KEY,
    carrera VARCHAR(150),
    biografia TEXT,
    disponibilidad VARCHAR(255),
    objetivos TEXT,
    contacto VARCHAR(255),
    FOREIGN KEY(usuarioId) REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Administradores(
    usuarioId INT NOT NULL PRIMARY KEY,
    FOREIGN KEY(usuarioId) REFERENCES Usuarios(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE GruposEstudio(
    grupoEstudioId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    creadorId INT,
    nombre VARCHAR(150) NOT NULL,
    materia VARCHAR(150) NOT NULL,
    descripcion TEXT,
    esPrivado BOOLEAN NOT NULL DEFAULT FALSE,
    codigoUnion VARCHAR(50) CHECK (esPrivado = FALSE OR codigoUnion IS NOT NULL),
    minMiembros INT NOT NULL DEFAULT 1 CHECK (minMiembros >= 1),
    maxMiembros INT NOT NULL,
    fechaCreacion DATE NOT NULL,
    esVetado BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (maxMiembros >= minMiembros AND maxMiembros <= 20),
    FOREIGN KEY(creadorId) REFERENCES Estudiantes(usuarioId)
        ON DELETE SET NULL
		  ON UPDATE CASCADE
);

CREATE TABLE EstudiantesGrupos(
    estudianteGrupoId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    grupoEstudioId INT NOT NULL,
    FOREIGN KEY(usuarioId) REFERENCES Estudiantes(usuarioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY(grupoEstudioId) REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    UNIQUE(usuarioId, grupoEstudioId)
);

CREATE TABLE TablonesPreguntas(
    tablonPreguntasId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    FOREIGN KEY(grupoEstudioId) REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    UNIQUE(grupoEstudioId)
);

CREATE TABLE Publicaciones(
    publicacionId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    tablonPreguntasId INT NOT NULL,
    autorId INT,
    contenido TEXT NOT NULL,
    fechaCreacion DATE NOT NULL,
    FOREIGN KEY(tablonPreguntasId) REFERENCES TablonesPreguntas(tablonPreguntasId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    FOREIGN KEY(autorId) REFERENCES Estudiantes(usuarioId)
		  ON DELETE SET NULL
		  ON UPDATE CASCADE
);

CREATE TABLE Preguntas(
    publicacionId INT NOT NULL PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    estaResuelta BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY(publicacionId) REFERENCES Publicaciones(publicacionId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Respuestas(
    publicacionId INT NOT NULL PRIMARY KEY,
    preguntaId INT NOT NULL,
    FOREIGN KEY(publicacionId) REFERENCES Publicaciones(publicacionId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    FOREIGN KEY(preguntaId) REFERENCES Preguntas(publicacionId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE SalasVirtuales(
    salaVirtualId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY(grupoEstudioId) REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Quedadas(
    quedadaId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    grupoEstudioId INT NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    fechaHora DATETIME NOT NULL,
    duracionEstimada INT CHECK (duracionEstimada IS NULL OR duracionEstimada > 0),
    esVirtual BOOLEAN NOT NULL DEFAULT FALSE,
    ubicacionOEnlace VARCHAR(500),
    FOREIGN KEY(grupoEstudioId)
        REFERENCES GruposEstudio(grupoEstudioId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE
);

CREATE TABLE EstudiantesQuedadas(
    estudianteQuedadaId INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    usuarioId INT NOT NULL,
    quedadaId INT NOT NULL,
    FOREIGN KEY(usuarioId) REFERENCES Estudiantes(usuarioId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    FOREIGN KEY(quedadaId) REFERENCES Quedadas(quedadaId)
        ON DELETE CASCADE
		  ON UPDATE CASCADE,
    UNIQUE(usuarioId, quedadaId)
);
