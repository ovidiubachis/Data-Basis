USE Orasul_Medieval;
GO

-- 4. RE-PROIECTARE BD (TEMA 4): CURATARE DDL SI TRANSFORMARI GENERICE

-- CURATARE OBIECTE DDL CREATE DE TRANSFORMARILE ANTERIOARE
DECLARE @DropSQL NVARCHAR(MAX);
PRINT '--- PREGATIRE: Curatare DDL Obiecte Tema 4 ---';

-- 1. Sterge FK nou create in transformarile 1:N -> N:1 si M:N -> 1:N
SELECT @DropSQL = COALESCE(@DropSQL + ' ', '') + 
    'ALTER TABLE ' + OBJECT_NAME(parent_object_id) + 
    ' DROP CONSTRAINT ' + name + ';'
FROM sys.foreign_keys
WHERE name IN ('FK_Castel_Cazarma_Nou', 'FK_Militar_Misiune_Nou');
IF @DropSQL IS NOT NULL BEGIN PRINT 'Stergerea FK-urilor create anterior...'; EXEC sp_executesql @DropSQL; END

-- 2. Sterge constrangerea UNIQUE 1:N -> 1:1
IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'UQ_Sfetnic_Id_Cneaz' AND type = 'UQ') BEGIN
    PRINT 'Sterge UQ_Sfetnic_Id_Cneaz...';
    ALTER TABLE Sfetnic DROP CONSTRAINT UQ_Sfetnic_Id_Cneaz;
END

-- 3. Sterge tabelele intermediare/coloanele nou adaugate
IF OBJECT_ID('Piata_Taraba_Nou', 'U') IS NOT NULL BEGIN PRINT 'Sterge tabela Piata_Taraba_Nou...'; DROP TABLE Piata_Taraba_Nou; END
IF EXISTS (SELECT 1 FROM sys.columns WHERE Name = N'Id_Cazarma_Nou' AND Object_ID = OBJECT_ID(N'Castel')) BEGIN
    PRINT 'Sterge coloana Id_Cazarma_Nou din Castel...';
    ALTER TABLE Castel DROP COLUMN Id_Cazarma_Nou;
END
IF EXISTS (SELECT 1 FROM sys.columns WHERE Name = N'Id_Misiune_Nou' AND Object_ID = OBJECT_ID(N'Militar')) BEGIN
    PRINT 'Sterge coloana Id_Misiune_Nou din Militar...';
    ALTER TABLE Militar DROP COLUMN Id_Misiune_Nou;
END
IF OBJECT_ID('Legaturi_Eliminate', 'U') IS NOT NULL BEGIN PRINT 'Curata log Legaturi_Eliminate...'; TRUNCATE TABLE Legaturi_Eliminate; END
GO

-- 4.1. TRANSFORMARE 1:N -> N:1 (Castel -> Cazarma)

SELECT '--- 4.1. TRANSFORMARE 1:N -> N:1 ---' AS Status;
PRINT '1. Inversarea relatiei Castel (1) -> Cazarma (N) in N:1...';
GO
DECLARE @sql NVARCHAR(MAX);
SELECT @sql = 'ALTER TABLE Cazarma DROP CONSTRAINT ' + name
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('Cazarma') AND OBJECT_NAME(referenced_object_id) = 'Castel';
PRINT CONCAT('2. DROP FK [', @sql, ']...');
EXEC sp_executesql @sql;

IF OBJECT_ID('tempdb..#Legaturi_Initiale_Cazarma') IS NOT NULL DROP TABLE #Legaturi_Initiale_Cazarma;
PRINT '3. Salvare legaturi initiale si calcul Id_Cazarma MAX...';
SELECT Id_Castel, Id_Cazarma,
    ROW_NUMBER() OVER (PARTITION BY Id_Castel ORDER BY Id_Cazarma DESC) as rn
INTO #Legaturi_Initiale_Cazarma
FROM Cazarma;

INSERT INTO Legaturi_Eliminate (NumeTabelSt, IdSt, NumeTabelDr, IdDr, Transformare)
SELECT 
    'Castel', R.Id_Castel, 'Cazarma', R.Id_Cazarma,
    '1:N -> N:1'
FROM #Legaturi_Initiale_Cazarma R
WHERE R.rn > 1;
PRINT CONCAT('4. Logare: ', @@ROWCOUNT, ' legaturi mai mici decat MAX (Cazarma.Id_Cazarma) eliminate.');

IF NOT EXISTS (SELECT * FROM sys.columns WHERE Name = N'Id_Cazarma_Nou' AND Object_ID = OBJECT_ID(N'Castel'))
BEGIN
    PRINT '5. ALTER TABLE Castel: Adaugare coloana Id_Cazarma_Nou.';
    ALTER TABLE Castel ADD Id_Cazarma_Nou INT NULL;
END

UPDATE C
SET C.Id_Cazarma_Nou = R.Id_Cazarma
FROM Castel C
JOIN #Legaturi_Initiale_Cazarma R ON C.Id_Castel = R.Id_Castel
WHERE R.rn = 1;
PRINT '6. UPDATE Castel: Populare noul FK (Id_Cazarma_Nou) cu valoarea MAX.';

ALTER TABLE Castel ADD CONSTRAINT FK_Castel_Cazarma_Nou FOREIGN KEY (Id_Cazarma_Nou) REFERENCES Cazarma(Id_Cazarma);
PRINT '7. CREATE CONSTRAINT: Adaugare FK_Castel_Cazarma_Nou (N:1).';
GO

-- 4.2. TRANSFORMARE 1:N -> M:N (Piata -> Taraba)

SELECT '--- 4.2. TRANSFORMARE 1:N -> M:N ---' AS Status;
PRINT '1. Transformarea relatiei Piata (1) -> Taraba (N) in M:N...';
GO
IF OBJECT_ID('tempdb..#Legaturi_Initiale_Taraba') IS NOT NULL DROP TABLE #Legaturi_Initiale_Taraba;
SELECT Id_Piata, Id_Taraba INTO #Legaturi_Initiale_Taraba FROM Taraba;
PRINT '2. Salvare legaturi initiale in #Legaturi_Initiale_Taraba.';

DECLARE @sql NVARCHAR(MAX);
SELECT @sql = 'ALTER TABLE Taraba DROP CONSTRAINT ' + name
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('Taraba') AND OBJECT_NAME(referenced_object_id) = 'Piata';
PRINT CONCAT('3. DROP FK [', @sql, ']...');
EXEC sp_executesql @sql;

PRINT '4. ALTER TABLE Taraba: Eliminare coloana Id_Piata.';
ALTER TABLE Taraba DROP COLUMN Id_Piata;

IF OBJECT_ID('Piata_Taraba_Nou', 'U') IS NOT NULL DROP TABLE Piata_Taraba_Nou;
CREATE TABLE Piata_Taraba_Nou (
    Id_Piata INT NOT NULL FOREIGN KEY REFERENCES Piata(Id_Piata),
    Id_Taraba INT NOT NULL FOREIGN KEY REFERENCES Taraba(Id_Taraba),
    CONSTRAINT PK_Piata_Taraba_Nou PRIMARY KEY (Id_Piata, Id_Taraba)
);
PRINT '5. CREATE TABLE: Tabela intermediara Piata_Taraba_Nou (M:N) creata.';

INSERT INTO Piata_Taraba_Nou (Id_Piata, Id_Taraba)
SELECT Id_Piata, Id_Taraba 
FROM #Legaturi_Initiale_Taraba;
PRINT CONCAT('6. INSERT: ', @@ROWCOUNT, ' legaturi transferate in tabela M:N.');
GO

-- 4.3. TRANSFORMARE M:N -> 1:N (Militar <-> Misiune)


SELECT '--- 4.3. TRANSFORMARE M:N -> 1:N ---' AS Status;
PRINT '1. Transformarea relatiei Militar <-> Misiune (M:N) in 1:N...';
GO
IF OBJECT_ID('tempdb..#Participare_Maxima') IS NOT NULL DROP TABLE #Participare_Maxima;

SELECT 
    Id_Militar, 
    Id_Misiune, 
    ROW_NUMBER() OVER (PARTITION BY Id_Militar ORDER BY Id_Misiune DESC) as rn
INTO #Participare_Maxima
FROM Participare;
PRINT '2. Calcul Id_Misiune MAX pentru fiecare Militar.';

INSERT INTO Legaturi_Eliminate (NumeTabelSt, IdSt, NumeTabelDr, IdDr, Transformare)
SELECT 
    'Militar', Id_Militar, 'Misiune', Id_Misiune,
    'M:N -> 1:N'
FROM #Participare_Maxima
WHERE rn > 1;
PRINT CONCAT('3. Logare: ', @@ROWCOUNT, ' legaturi eliminate (s-a pastrat Misiunea MAX).');

DROP TABLE Participare;
PRINT '4. DROP TABLE: Tabela intermediara Participare stearsa.';

IF NOT EXISTS (SELECT * FROM sys.columns WHERE Name = N'Id_Misiune_Nou' AND Object_ID = OBJECT_ID(N'Militar'))
BEGIN
    PRINT '5. ALTER TABLE Militar: Adaugare coloana Id_Misiune_Nou (Noul FK).';
    ALTER TABLE Militar ADD Id_Misiune_Nou INT NULL;
END
GO

UPDATE M
SET M.Id_Misiune_Nou = PM.Id_Misiune
FROM Militar M
JOIN #Participare_Maxima PM ON M.Id_Militar = PM.Id_Militar
WHERE PM.rn = 1;
PRINT '6. UPDATE Militar: Populare noul FK cu valoarea MAX.';

ALTER TABLE Militar ADD CONSTRAINT FK_Militar_Misiune_Nou FOREIGN KEY (Id_Misiune_Nou) REFERENCES Misiune(Id_Misiune);
PRINT '7. CREATE CONSTRAINT: Adaugare FK_Militar_Misiune_Nou (1:N).';
GO

-- 4.4. TRANSFORMARE 1:N -> 1:1 (Cneaz -> Sfetnic)

SELECT '--- 4.4. TRANSFORMARE 1:N -> 1:1 ---' AS Status;
PRINT '1. Transformarea relatiei Cneaz (1) -> Sfetnic (N) in 1:1...';
GO
IF OBJECT_ID('tempdb..#SfetnicMaxim') IS NOT NULL DROP TABLE #SfetnicMaxim;

SELECT 
    Id_Sfetnic, 
    Id_Cneaz, 
    ROW_NUMBER() OVER (PARTITION BY Id_Cneaz ORDER BY Id_Sfetnic DESC) as rn
INTO #SfetnicMaxim
FROM Sfetnic;
PRINT '2. Calcul Id_Sfetnic MAX pentru fiecare Cneaz.';

INSERT INTO Legaturi_Eliminate (NumeTabelSt, IdSt, NumeTabelDr, IdDr, Transformare)
SELECT 
    'Cneaz', SM.Id_Cneaz, 'Sfetnic', SM.Id_Sfetnic,
    '1:N -> 1:1'
FROM #SfetnicMaxim SM
WHERE SM.rn > 1;
DECLARE @RowsDeleted INT = @@ROWCOUNT;
PRINT CONCAT('3. Logare: ', @RowsDeleted, ' Sfetnici in exces (Id_Sfetnic mai mic) logati pentru stergere.');

DELETE FROM Sfetnic
WHERE Id_Sfetnic IN (
    SELECT Id_Sfetnic FROM #SfetnicMaxim WHERE rn > 1
);
PRINT CONCAT('4. DELETE: ', @RowsDeleted, ' Sfetnici in exces stersi din tabela.');

ALTER TABLE Sfetnic ADD CONSTRAINT UQ_Sfetnic_Id_Cneaz UNIQUE (Id_Cneaz);
PRINT '5. CREATE CONSTRAINT: Adaugare UQ_Sfetnic_Id_Cneaz (Impune 1:1).';
GO


-- 5. VERIFICARE FINALA A SCHEMEI


SELECT '--- 5. VERIFICARE FINALA A SCHEMEI ---' AS Status;
GO

SELECT 'Verificare Legaturi_Eliminate' AS Rezultat;
SELECT * FROM Legaturi_Eliminate;
GO

INSERT INTO Castel(Nume,Regiune,An_Constructie,Id_Cazarma_Nou)
VALUES ('Soroca','Moldova',1300,3);
GO

SELECT 'Verificare Castel (N:1)' AS Rezultat;
SELECT Id_Castel, Nume, Id_Cazarma_Nou 
FROM Castel;
GO

INSERT INTO Piata_Taraba_Nou(Id_Piata, Id_Taraba)
VALUES 
(9,1);
GO

SELECT 'Verificare Piata/Taraba (M:N)' AS Rezultat;
SELECT * FROM Piata_Taraba_Nou;
GO

SELECT 'Verificare Militar (1:N)' AS Rezultat;
SELECT Id_Militar, Id_Misiune_Nou FROM Militar;
GO

SELECT 'Verificare Sfetnic (1:1)' AS Rezultat;
SELECT Id_Sfetnic, Id_Cneaz, Specializare FROM Sfetnic;
GO