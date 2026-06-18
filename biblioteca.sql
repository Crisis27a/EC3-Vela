CREATE DATABASE BibliotecaDB;
GO

USE BibliotecaDB;
GO


CREATE TABLE Estudiantes(
    id_estudiante INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100),
    carrera VARCHAR(100)
);
GO

CREATE TABLE Libros(
    id_libro INT IDENTITY(1,1) PRIMARY KEY,
    titulo VARCHAR(100),
    autor VARCHAR(100),
    genero VARCHAR(50),
    disponible BIT DEFAULT 1
);
GO

CREATE TABLE Prestamos(
    id_prestamo INT IDENTITY(1,1) PRIMARY KEY,
    id_estudiante INT,
    id_libro INT,
    fecha_prestamo DATE,

    CONSTRAINT FK_Prestamos_Estudiantes
    FOREIGN KEY(id_estudiante)
    REFERENCES Estudiantes(id_estudiante),

    CONSTRAINT FK_Prestamos_Libros
    FOREIGN KEY(id_libro)
    REFERENCES Libros(id_libro)
);
GO




/* AGREGAR*/

CREATE PROCEDURE AgregarLibro
    @titulo VARCHAR(100),
    @autor VARCHAR(100),
    @genero VARCHAR(50)
AS
BEGIN

    INSERT INTO Libros(
        titulo,
        autor,
        genero
    )
    VALUES(
        @titulo,
        @autor,
        @genero
    );

END;
GO

/*  EDITAR */

CREATE PROCEDURE EditarLibro
    @id INT,
    @titulo VARCHAR(100),
    @autor VARCHAR(100),
    @genero VARCHAR(50)
AS
BEGIN

    UPDATE Libros
    SET titulo = @titulo,
        autor = @autor,
        genero = @genero
    WHERE id_libro = @id;

END;
GO

/*  ELIMINAR */

CREATE PROCEDURE EliminarLibro
    @id INT
AS
BEGIN

    DELETE FROM Libros
    WHERE id_libro = @id;

END;
GO



/*FUNCION*/

CREATE FUNCTION CantidadLibrosDisponibles()
RETURNS INT
AS
BEGIN

    DECLARE @total INT;

    SELECT @total = COUNT(*)
    FROM Libros
    WHERE disponible = 1;

    RETURN @total;

END;
GO

/*  VISTA*/

CREATE VIEW VistaBiblioteca
AS
SELECT
    l.titulo,
    l.autor,
    e.nombre,
    p.fecha_prestamo
FROM Prestamos p
INNER JOIN Libros l
    ON p.id_libro = l.id_libro
INNER JOIN Estudiantes e
    ON p.id_estudiante = e.id_estudiante;
GO

/* TRIGGER*/

CREATE TRIGGER ValidarPrestamo
ON Prestamos
INSTEAD OF INSERT
AS
BEGIN

    IF EXISTS(
        SELECT 1
        FROM inserted i
        INNER JOIN Libros l
            ON i.id_libro = l.id_libro
        WHERE l.disponible = 0
    )
    BEGIN
        RAISERROR(
            'El libro no esta disponible',
            16,
            1
        );
        RETURN;
    END

    INSERT INTO Prestamos(
        id_estudiante,
        id_libro,
        fecha_prestamo
    )
    SELECT
        id_estudiante,
        id_libro,
        fecha_prestamo
    FROM inserted;

END;
GO




/* Registros*/

USE BibliotecaDB;
GO
INSERT INTO Estudiantes(nombre, carrera)
VALUES
('Juan Perez', 'Ingenieria de Sistemas'),
('Maria Lopez', 'Ingenieria Industrial'),
('Carlos Ramirez', 'Ingenieria Electronica');

USE BibliotecaDB;
GO
INSERT INTO Libros(titulo, autor, genero)
VALUES
('Clean Code', 'Robert Martin', 'Programacion'),
('El Principito', 'Antoine de Saint-Exupery', 'Literatura'),
('Cien Anos de Soledad', 'Gabriel Garcia Marquez', 'Novela');

USE BibliotecaDB;
GO
INSERT INTO Prestamos(
    id_estudiante,
    id_libro,
    fecha_prestamo
)
VALUES
(1, 1, GETDATE()),
(2, 2, GETDATE()),
(3, 3, GETDATE());