DROP DATABASE IF EXISTS Orasul_Medieval;
DROP TABLE IF EXISTS Castel;
DROP TABLE IF EXISTS Persoana;
DROP TABLE IF EXISTS Cneaz;
DROP TABLE IF EXISTS Cneaza;
DROP TABLE IF EXISTS Sfetnic;
DROP TABLE IF EXISTS Militar;
DROP TABLE IF EXISTS Cazarma;
DROP TABLE IF EXISTS Misiune;
DROP TABLE IF EXISTS Taraba;
DROP TABLE IF EXISTS Servitor;
DROP TABLE IF EXISTS Casa;
DROP TABLE IF EXISTS Piata;
DROP TABLE IF EXISTS Participare;
DROP TABLE IF EXISTS Legaturi_Eliminate;
CREATE DATABASE Orasul_Medieval;
GO

USE Orasul_Medieval;
GO



-- 1. CASTELUL
CREATE TABLE Castel(Id_Castel INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Regiune NVARCHAR(100),
An_Constructie INT);

-- 2. PERSOANE
CREATE TABLE Persoana(Id_Persoana INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Varsta INT CHECK (Varsta > 0),
Rol NVARCHAR(50),
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel));

-- 3. CNEAZ
CREATE TABLE Cneaz(Id_Cneaz INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Titlu NVARCHAR(50) DEFAULT 'Cneaz al Tarii',
Data_Intronarii DATETIME2);

-- 4. CNEAZA
CREATE TABLE Cneaza(Id_Cneaza INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Origine NVARCHAR(100),
Data_Cununiei DATETIME2);

-- 5. SFETNICI
CREATE TABLE Sfetnic(Id_Sfetnic INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cneaz INT FOREIGN KEY REFERENCES Cneaz(Id_Cneaz),
Specializare NVARCHAR(100));

-- 6. SERVITORI
CREATE TABLE Servitor(Id_Servitor INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cneaz INT FOREIGN KEY REFERENCES Cneaz(Id_Cneaz),
Functie NVARCHAR(100));

-- 7. CAZARMA
CREATE TABLE Cazarma(Id_Cazarma INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100),
Capacitate INT,
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel));

-- 8. MILITARI
CREATE TABLE Militar(Id_Militar INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cazarma INT FOREIGN KEY REFERENCES Cazarma(Id_Cazarma),
Grad NVARCHAR(50));

-- 9. MISIUNI
CREATE TABLE Misiune(Id_Misiune INT PRIMARY KEY IDENTITY,
Denumire NVARCHAR(100),
Descriere NVARCHAR(300),
Data_Start DATE,
Data_End DATE);

-- 10. PARTICIPARE (relatie m-n)
CREATE TABLE Participare(Id_Militar INT FOREIGN KEY REFERENCES Militar(Id_Militar),
Id_Misiune INT FOREIGN KEY REFERENCES Misiune(Id_Misiune),
Rol NVARCHAR(100),
CONSTRAINT pk_participare PRIMARY KEY (Id_Militar, Id_Misiune));

-- 11. PIATA
CREATE TABLE Piata(Id_Piata INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100),
Locatie NVARCHAR(100),
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel));

-- 12. TARABA
CREATE TABLE Taraba(Id_Taraba INT PRIMARY KEY IDENTITY,
Id_Piata INT FOREIGN KEY REFERENCES Piata(Id_Piata),
Proprietar NVARCHAR(100),
Tip_Produse NVARCHAR(100));

-- 13. CASE
CREATE TABLE Casa(Id_Casa INT PRIMARY KEY IDENTITY,
Adresa NVARCHAR(100),
Numar_Locuitori INT,
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel));

-- 14. TABELA DE LOG PENTRU LEGAURI ELIMINATE
CREATE TABLE Legaturi_Eliminate (
Id_Legatura INT PRIMARY KEY IDENTITY,
NumeTabelSt NVARCHAR(100), IdSt INT,
NumeTabelDr NVARCHAR(100), 
IdDr INT, 
Transformare NVARCHAR(50));
GO


-- CASTELE (10 inregistrari)
INSERT INTO Castel (Nume, Regiune, An_Constructie)
VALUES 
('Rodna', 'Transilvania', 1000), ('Bistrita', 'Transilvania', 1100), ('Baia', 'Transilvania', 900),
('Suceava', 'Moldova', 1200), ('Sighisoara', 'Transilvania', 1250), ('Deva', 'Transilvania', 1300),
('Neamt', 'Moldova', 1350), ('Poenari', 'Muntenia', 1400), ('Fagaras', 'Transilvania', 1450),
('Rasnov', 'Transilvania', 1500);

-- PERSOANE (26 inregistrari)
INSERT INTO Persoana (Nume, Varsta, Rol, Id_Castel)
VALUES 
('Ovidiu Cneaz', 40, 'Cneaz', 1), ('Flavius Cneaz', 45, 'Cneaz', 2), ('Catalin Cneaz', 50, 'Cneaz', 3),
('Bardan Cneaz', 35, 'Cneaz', 4), ('Ovidia Cneaza', 30, 'Cneaza', 1), ('Flaviusina Cneaza', 32, 'Cneaza', 2),
('Catalina Cneaza', 38, 'Cneaza', 3), ('Bardania Cneaza', 28, 'Cneaza', 4), ('Stefan Sfetnic', 45, 'Sfetnic', 1),
('Andrei Sfetnic', 40, 'Sfetnic', 2), ('Radu Sfetnic', 38, 'Sfetnic', 3), ('Mihai Sfetnic', 42, 'Sfetnic', 4),
('Ion Militar', 30, 'Militar', 1), ('Vasile Militar', 25, 'Militar', 1), ('Gheorghe Militar', 28, 'Militar', 2),
('Petru Militar', 26, 'Militar', 3), ('Nicu Militar', 29, 'Militar', 4), ('Marian Militar', 31, 'Militar', 1),
('Dragos Militar', 27, 'Militar', 2), ('Andrei M. Militar', 29, 'Militar', 3), ('Lucian Militar', 32, 'Militar', 4),
('Iacob Servitor', 33, 'Servitor', 1), ('Costin Servitor', 28, 'Servitor', 2), ('Dorin Servitor', 35, 'Servitor', 3),
('Alexandru Servitor', 40, 'Servitor', 4), ('Matei Servitor', 26, 'Servitor', 1);

-- CNEAZ
INSERT INTO Cneaz (Id_Persoana, Data_Intronarii)
VALUES (1, '1020-01-01'), (2, '1120-01-01'), (3, '0920-01-01'), (4, '1220-01-01');

-- CNEAZA
INSERT INTO Cneaza (Id_Persoana, Origine, Data_Cununiei)
VALUES (5, 'Maramures', '1019-05-10'), (6, 'Sibiu', '1119-06-15'), (7, 'Iasi', '0919-03-20'), (8, 'Bucovina', '1219-08-25');

-- SFETNICI (Contine duplicate pentru a testa 1:N -> 1:1)
INSERT INTO Sfetnic (Id_Persoana, Id_Cneaz, Specializare)
VALUES
(9, 1, 'Diplomatie'), (10, 2, 'Razboi'), (11, 3, 'Economie'), (12, 4, 'Religie'),
(13, 1, 'Drept'), (14, 2, 'Comert'); 

-- CAZARME (Contine duplicate pentru a testa 1:N -> N:1)
INSERT INTO Cazarma (Nume, Capacitate, Id_Castel)
VALUES 
('Cazarma Rodna A', 100, 1), ('Cazarma Rodna B', 50, 1), ('Cazarma Rodna C', 80, 1), 
('Cazarma Bistrita', 120, 2), ('Cazarma Baia', 80, 3), ('Cazarma Suceava', 150, 4), 
('Cazarma Sighisoara', 90, 5), ('Cazarma Deva', 110, 6), ('Cazarma Neamt', 130, 7), 
('Cazarma Poenari', 60, 8);

-- MILITARI (10 inregistrari)
INSERT INTO Militar (Id_Persoana, Id_Cazarma, Grad)
VALUES 
(13, 1, 'Caporal'), (14, 1, 'Soldat'), (15, 2, 'Sergent'), (16, 3, 'Soldat'), (17, 4, 'Caporal'),
(18, 5, 'Soldat'), (19, 6, 'Caporal'), (20, 7, 'Sergent'), (21, 8, 'Soldat'), (22, 9, 'Soldat');

-- MISIUNI (10 inregistrari)
INSERT INTO Misiune (Denumire, Descriere, Data_Start, Data_End)
VALUES
('Apararea Nordului', 'Paza frontierei nordice', '2024-01-01', '2024-03-01'),
('Expeditie Sud', 'Explorarea granitelor sudice', '2024-04-01', '2024-06-01'),
('Recunoastere Vest', 'Misiune de recunoastere', '2024-07-01', '2024-09-01'),
('Paza Castel', 'Paza de noapte', '2024-10-01', '2024-12-01'),
('Misiune 5', 'Escorta', '2025-01-01', '2025-03-01'),
('Misiune 6', 'Supraveghere', '2025-04-01', '2025-06-01'),
('Misiune 7', 'Asalt', '2025-07-01', '2025-09-01'),
('Misiune 8', 'Asistenta', '2025-10-01', '2025-12-01'),
('Misiune 9', 'Cercetare', '2026-01-01', '2026-03-01'),
('Misiune 10', 'Antrenament', '2026-04-01', '2026-06-01');

-- PARTICIPARE (Contine duplicate pentru a testa M:N -> 1:N)
INSERT INTO Participare (Id_Militar, Id_Misiune, Rol)
VALUES
(1, 1, 'Comandant'), (2, 1, 'Soldat'), (3, 2, 'Sergent'), (4, 3, 'Soldat'),
(5, 4, 'Caporal'), (6, 5, 'Soldat'), (7, 6, 'Caporal'), (8, 7, 'Sergent'),
(9, 8, 'Soldat'), (10, 9, 'Capitan'),
(1, 10, 'Ofiter Adj.'), (2, 9, 'Garderoba');

-- PIATA
INSERT INTO Piata (Nume, Locatie, Id_Castel)
VALUES 
('Piata Mare', 'Centru Rodna', 1), ('Piata de Jos', 'Sud Bistrita', 2), ('Piata Vest', 'Vest Baia', 3),
('Piata Est', 'Est Suceava', 4), ('Piata Centrala', 'Sighisoara', 5), ('Piata Deva', 'Deva', 6),
('Piata Neamt', 'Neamt', 7), ('Piata Poenari', 'Poenari', 8), ('Piata Fagaras', 'Fagaras', 9),
('Piata Rasnov', 'Rasnov', 10);

-- TARABA (Contine duplicate pentru a testa 1:N -> M:N)
INSERT INTO Taraba (Id_Piata, Proprietar, Tip_Produse)
VALUES 
(1, 'Matei', 'Legume'), (1, 'Ioana', 'Fructe'), (1, 'Tudor', 'Textile'),
(2, 'George', 'Carne'), (3, 'Ioan', 'Legume'), (3, 'Maria', 'Branza'),
(4, 'Cristian', 'Textile'), (4, 'Raluca', 'Condimente'),
(5, 'Petrescu', 'Paine'), (6, 'Zamfir', 'Peste'), (7, 'Alina', 'Flori');

-- CASE
INSERT INTO Casa (Adresa, Numar_Locuitori, Id_Castel)
VALUES
('Str. Florilor 1', 5, 1), ('Str. Lalelelor 3', 3, 2), ('Str. Castanilor 10', 4, 3),
('Str. Nucilor 7', 2, 4), ('Str. Viilor 12', 6, 1), ('Str. Soarelui 5', 4, 2),
('Str. Garoafelor 9', 3, 3), ('Str. Molidului 2', 5, 4), ('Str. Teilor 8', 7, 5),
('Str. Salciei 6', 3, 6);

-- SERVITORI
INSERT INTO Servitor (Id_Persoana, Id_Cneaz, Functie)
VALUES (22, 1, 'Bucatar'), (23, 2, 'Gradinar'), (24, 3, 'Paznic'), (25, 4, 'Scrib'), (26, 1, 'Ajutor de bucatar');
GO

SELECT * FROM Castel;
SELECT * FROM Persoana;
SELECT * FROM Cneaz;
SELECT * FROM Cneaza;
SELECT * FROM Sfetnic;
SELECT * FROM Servitor;
SELECT * FROM Cazarma;
SELECT * FROM Militar;
SELECT * FROM Misiune;
SELECT * FROM Participare;
SELECT * FROM Piata;
SELECT * FROM Taraba;
SELECT * FROM Casa;
GO
