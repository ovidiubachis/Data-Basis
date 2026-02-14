DROP DATABASE IF EXISTS EXAMEN;
CREATE DATABASE EXAMEN;

USE EXAMEN;
GO

CREATE TABLE Instructor(Id_Instructor INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Prenume NVARCHAR(100) NOT NULL,
Varsta INT,
Experienta INT
);

CREATE TABLE Echipament(Id_Echipament INT PRIMARY KEY IDENTITY,
Categorie NVARCHAR(100) NOT NULL,
Brand NVARCHAR(100) NOT NULL,
Model NVARCHAR(100) NOT NULL,
An_De_Fabricare INT
);


CREATE TABLE Cursant(Id_Cursant INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Prenume NVARCHAR(100) NOT NULL,
Data_Nasterii DATETIME2,
GEN NVARCHAR(100)  NOT NULL,
Restrictii NVARCHAR(100),
Id_Instructor INT FOREIGN KEY REFERENCES Instructor(Id_Instructor),
Id_Echipament INT FOREIGN KEY REFERENCES Echipament(Id_Echipament),
);

CREATE TABLE Partie(Id_Partie INT PRIMARY KEY IDENTITY,
Denumire NVARCHAR(100) NOT NULL,
Resort NVARCHAR(100) NOT NULL,
Zona NVARCHAR(100) NOT NULL,
Dificultate INT,
Siguranta INT,
Failitati NVARCHAR(100)
);

CREATE TABLE Lectie(Id_Partie INT FOREIGN KEY REFERENCES Partie(Id_Partie),
Id_Instructor INT FOREIGN KEY REFERENCES Instructor(Id_Instructor),
Data_Inceput DATETIME,
Data_Sfarsit DATETIME,
Cost INT,
CONSTRAINT pk_Partie PRIMARY KEY (Id_Partie,Id_Instructor)
);

GO


CREATE OR ALTER PROCEDURE Add_Lectie
	@IdPartie_IN INT,
	@IdInstructor_IN INT,
	@NewInceput DATETIME,
	@NewSfarsit DATETIME,
	@NewPret INT,
	@Success BIT OUTPUT
AS 
BEGIN
	SET NOCOUNT ON;
	SET @Success = 0;

	-- Aici verificam daca Este sau nu in baza de date
	IF EXISTS( SELECT 1 FROM Lectie WHERE (Id_Partie=@IdPartie_IN AND Id_Instructor=@IdInstructor_IN))
	BEGIN
		PRINT 'EXISTA LECTIE SI O VOM MODIFICA';
		UPDATE Lectie
		SET 
			Data_Inceput=@NewInceput,
			Data_Sfarsit=@NewSfarsit,
			Cost=@NewPret
		WHERE (Id_Partie=@IdPartie_IN AND Id_Instructor=@IdInstructor_IN);	END
	ELSE
	BEGIN
		PRINT 'ADAUGAM NOUA LECTIE';
		INSERT INTO Lectie(Id_Partie,Id_Instructor,Data_Inceput,Data_Sfarsit,Cost)
		VALUES(@IdPartie_IN ,@IdInstructor_IN ,@NewInceput ,@NewSfarsit ,@NewPret);
	END

	IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

INSERT INTO Instructor (Nume, Prenume, Varsta, Experienta)
VALUES 
('Popescu', 'Ion', 35, 10),
('Ionescu', 'Maria', 28, 5),
('Dumitru', 'Alexandru', 42, 15);

INSERT INTO Echipament (Categorie, Brand, Model, An_De_Fabricare)
VALUES 
('Schiuri', 'Rossignol', 'Hero Elite', 2023),
('Snowboard', 'Burton', 'Custom X', 2022),
('Clapari', 'Salomon', 'S/Pro 100', 2024);

INSERT INTO Partie (Denumire, Resort, Zona, Dificultate, Siguranta, Failitati)
VALUES 
('Bradul', 'Poiana Brasov', 'Postavaru', 1, 5, 'Nocturna, Tunuri Zapada'),
('Lupului', 'Poiana Brasov', 'Postavaru', 3, 4, 'Telescaun'),
('Subteleferic', 'Poiana Brasov', 'Postavaru', 3, 3, 'Tunuri Zapada');

INSERT INTO Cursant (Nume, Prenume, Data_Nasterii, GEN, Restrictii, Id_Instructor, Id_Echipament)
VALUES 
('Vasile', 'Andrei', '2010-05-15', 'Masculin', 'Niciuna', 1, 1),
('Enache', 'Elena', '1995-10-20', 'Feminin', 'Probleme genunchi', 2, 2);

GO

SELECT * FROM Instructor;
SELECT * FROM Echipament;
SELECT * FROM Partie;
SELECT * FROM Cursant;

GO

DECLARE @Succes_Status BIT;

EXEC Add_Lectie 
    @IdPartie_IN = 1, 
    @IdInstructor_IN = 1, 
    @NewInceput = '2024-02-15 09:00:01', 
    @NewSfarsit = '2024-02-15 11:00:00', 
    @NewPret = 300, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 2, 
    @IdInstructor_IN = 2, 
    @NewInceput = '2024-02-16 10:00:00', 
    @NewSfarsit = '2024-02-16 12:00:00', 
    @NewPret = 250, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 3, 
    @IdInstructor_IN = 3, 
    @NewInceput = '2024-02-15 09:00:01', 
    @NewSfarsit = '2024-02-15 11:00:00', 
    @NewPret = 200, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 3, 
    @IdInstructor_IN = 2, 
    @NewInceput = '2024-02-16 10:00:00', 
    @NewSfarsit = '2024-02-16 12:00:00', 
    @NewPret = 250, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 1, 
    @IdInstructor_IN = 2, 
    @NewInceput = '2024-02-15 09:00:01', 
    @NewSfarsit = '2024-02-15 11:00:00', 
    @NewPret = 200, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 1, 
    @IdInstructor_IN = 2, 
    @NewInceput = '2024-02-16 10:00:00', 
    @NewSfarsit = '2024-02-16 12:00:00', 
    @NewPret = 250, 
    @Success = @Succes_Status OUTPUT;

EXEC Add_Lectie 
    @IdPartie_IN = 2, 
    @IdInstructor_IN = 3, 
    @NewInceput = '2024-02-16 10:00:00', 
    @NewSfarsit = '2024-02-16 12:00:00', 
    @NewPret = 250, 
    @Success = @Succes_Status OUTPUT;

SELECT * FROM Lectie;

GO

CREATE OR ALTER VIEW View_Partii_Top_Instructori AS
SELECT TOP 1 
    P.Denumire, 
    COUNT(L.Id_Instructor) AS Numar_Instructori
FROM Partie P
JOIN Lectie L ON P.Id_Partie = L.Id_Partie
GROUP BY P.Denumire
ORDER BY Numar_Instructori DESC;
GO

SELECT * FROM View_Partii_Top_Instructori;

GO





