DROP DATABASE IF EXISTS Orasul_Medieval;

CREATE DATABASE Orasul_Medieval;
GO

USE Orasul_Medieval;
GO



 --1. CASTELUL – entitatea centrala
CREATE TABLE Castel(
Id_Castel INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Regiune NVARCHAR(100),
An_Constructie INT
);

-- 2. PERSOANE – baza pentru toate rolurile din castel
CREATE TABLE Persoana(
Id_Persoana INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100) NOT NULL,
Varsta INT CHECK (Varsta > 0),
Rol NVARCHAR(50),
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel)
);

-- 3. CNEAZ (1-m cu servitorii, sfetnicii etc.)
CREATE TABLE Cneaz(
Id_Cneaz INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Titlu NVARCHAR(50) DEFAULT 'Cneaz al Tarii',
Data_Intronarii DATETIME2
);

-- 4. CNEAZA
CREATE TABLE Cneaza(
Id_Cneaza INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Origine NVARCHAR(100),
Data_Cununiei DATETIME2
);

-- 5. SFETNICI (1-m fata de Cneaz)
CREATE TABLE Sfetnic(
Id_Sfetnic INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cneaz INT FOREIGN KEY REFERENCES Cneaz(Id_Cneaz),
Specializare NVARCHAR(100)
);

-- 6. SERVITORI (1-m fata de Cneaz)
CREATE TABLE Servitor(
Id_Servitor INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cneaz INT FOREIGN KEY REFERENCES Cneaz(Id_Cneaz),
Functie NVARCHAR(100)
);

-- 7. CAZARMA – locul unde stau militarii
CREATE TABLE Cazarma(
Id_Cazarma INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100),
Capacitate INT,
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel)
);

-- 8. MILITARI (1-m cu Cazarma)
CREATE TABLE Militar(
Id_Militar INT PRIMARY KEY IDENTITY,
Id_Persoana INT FOREIGN KEY REFERENCES Persoana(Id_Persoana),
Id_Cazarma INT FOREIGN KEY REFERENCES Cazarma(Id_Cazarma),
Grad NVARCHAR(50)
);

-- 9. MISIUNI – activitatile militare
CREATE TABLE Misiune(
Id_Misiune INT PRIMARY KEY IDENTITY,
Denumire NVARCHAR(100),
Descriere NVARCHAR(300),
Data_Start DATE,
Data_End DATE
);

-- 10. PARTICIPARE – relatie m-n intre Militari si Misiuni
CREATE TABLE Participare(
Id_Militar INT FOREIGN KEY REFERENCES Militar(Id_Militar),
Id_Misiune INT FOREIGN KEY REFERENCES Misiune(Id_Misiune),
Rol NVARCHAR(100),
CONSTRAINT pk_participare PRIMARY KEY (Id_Militar, Id_Misiune)
);

-- 11. PIATA – loc de comert in oras
CREATE TABLE Piata(
Id_Piata INT PRIMARY KEY IDENTITY,
Nume NVARCHAR(100),
Locatie NVARCHAR(100),
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel)
);

-- 12. TARABA – fiecare piata are mai multe tarabe
CREATE TABLE Taraba(
Id_Taraba INT PRIMARY KEY IDENTITY,
Id_Piata INT FOREIGN KEY REFERENCES Piata(Id_Piata),
Proprietar NVARCHAR(100),
Tip_Produse NVARCHAR(100)
);

-- 13. CASE – locuinte din oras
CREATE TABLE Casa(
Id_Casa INT PRIMARY KEY IDENTITY,
Adresa NVARCHAR(100),
Numar_Locuitori INT,
Id_Castel INT FOREIGN KEY REFERENCES Castel(Id_Castel)
);


-- CASTELE
INSERT INTO Castel (Nume, Regiune, An_Constructie)
VALUES 
('Rodna', 'Transilvania', 1000),
('Bistrita', 'Transilvania', 1100),
('Baia', 'Transilvania', 900),
('Suceava', 'Moldova', 1200);

-- PERSOANE
INSERT INTO Persoana (Nume, Varsta, Rol, Id_Castel)
VALUES 
('Ovidiu', 19, 'Cneaz', 1),
('Flavius', 19, 'Cneaz', 2),
('Catalin', 19, 'Cneaz', 3),
('Bardan', 19, 'Cneaz', 4),
('Ovidia', 19, 'Cneaza', 1),
('Flaviusina', 19, 'Cneaza', 2),
('Catalina', 19, 'Cneaza', 3),
('Bardania', 19, 'Cneaza', 4),
('Stefan', 45, 'Sfetnic', 1),
('Andrei', 40, 'Sfetnic', 2),
('Radu', 38, 'Sfetnic', 3),
('Mihai', 42, 'Sfetnic', 4),
('Ion', 30, 'Militar', 1),
('Vasile', 25, 'Militar', 1),
('Gheorghe', 28, 'Militar', 2),
('Petru', 26, 'Militar', 3),
('Nicu', 29, 'Militar', 4),
('Marian', 31, 'Militar', 1),
('Dragos', 27, 'Militar', 2),
('Andrei M.', 29, 'Militar', 3),
('Lucian', 32, 'Militar', 4),
('Iacob', 33, 'Servitor', 1),
('Costin', 28, 'Servitor', 2),
('Dorin', 35, 'Servitor', 3),
('Alexandru', 40, 'Servitor', 4),
('Matei', 26, 'Servitor', 1);

-- CNEAZ
INSERT INTO Cneaz (Id_Persoana, Data_Intronarii)
VALUES 
(1, '1020-01-01'),
(2, '1120-01-01'),
(3, '0920-01-01'),
(4, '1220-01-01');

-- CNEAZA
INSERT INTO Cneaza (Id_Persoana, Origine, Data_Cununiei)
VALUES 
(5, 'Maramures', '1019-05-10'),
(6, 'Sibiu', '1119-06-15'),
(7, 'Iasi', '0919-03-20'),
(8, 'Bucovina', '1219-08-25');

-- SFETNICI
INSERT INTO Sfetnic (Id_Persoana, Id_Cneaz, Specializare)
VALUES
(9, 1, 'Diplomatie'),
(10, 2, 'Razboi'),
(11, 3, 'Economie'),
(12, 4, 'Religie');

-- CAZARME
INSERT INTO Cazarma (Nume, Capacitate, Id_Castel)
VALUES 
('Cazarma Rodna', 100, 1),
('Cazarma Bistrita', 120, 2),
('Cazarma Baia', 80, 3),
('Cazarma Suceava', 150, 4);

-- MILITARI
INSERT INTO Militar (Id_Persoana, Id_Cazarma, Grad)
VALUES 
(13, 1, 'Caporal'),
(14, 1, 'Soldat'),
(15, 2, 'Sergent'),
(16, 3, 'Soldat'),
(17, 4, 'Caporal'),
(18, 1, 'Soldat'),
(19, 2, 'Caporal'),
(20, 3, 'Sergent'),
(21, 4, 'Soldat');

-- MISIUNI
INSERT INTO Misiune (Denumire, Descriere, Data_Start, Data_End)
VALUES
('Apararea Nordului', 'Paza frontierei nordice', '2024-01-01', '2024-03-01'),
('Expeditie Sud', 'Explorarea granitelor sudice', '2024-04-01', '2024-06-01');

-- PARTICIPARE
INSERT INTO Participare (Id_Militar, Id_Misiune, Rol)
VALUES
(1, 1, 'Comandant'),
(2, 1, 'Soldat'),
(3, 2, 'Sergent'),
(4, 2, 'Soldat'),
(6, 1, 'Soldat'),
(7, 1, 'Soldat'),
(8, 2, 'Ofiter'),
(9, 2, 'Comandant');

-- PIATA
INSERT INTO Piata (Nume, Locatie, Id_Castel)
VALUES 
('Piata Mare', 'Centru Rodna', 1),
('Piata de Jos', 'Sud Bistrita', 2),
('Piata Vest', 'Vest Baia', 3),
('Piata Est', 'Est Suceava', 4);

-- TARABA
INSERT INTO Taraba (Id_Piata, Proprietar, Tip_Produse)
VALUES 
(1, 'Matei', 'Legume'),
(1, 'Ioana', 'Fructe'),
(2, 'George', 'Carne'),
(3, 'Ioan', 'Legume'),
(3, 'Maria', 'Branza'),
(4, 'Cristian', 'Textile'),
(4, 'Raluca', 'Condimente');

-- CASE
INSERT INTO Casa (Adresa, Numar_Locuitori, Id_Castel)
VALUES
('Str. Florilor 1', 5, 1),
('Str. Lalelelor 3', 3, 2),
('Str. Castanilor 10', 4, 3),
('Str. Nucilor 7', 2, 4),
('Str. Viilor 12', 6, 1),
('Str. Soarelui 5', 4, 2),
('Str. Garoafelor 9', 3, 3),
('Str. Molidului 2', 5, 4);

-- SERVITORI
INSERT INTO Servitor (Id_Persoana, Id_Cneaz, Functie)
VALUES 
(22, 1, 'Bucatar'),
(23, 2, 'Gradinar'),
(24, 3, 'Paznic'),
(25, 4, 'Scrib'),
(26, 1, 'Ajutor de bucatar');