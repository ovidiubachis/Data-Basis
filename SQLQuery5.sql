USE Orasul_Medieval;
GO

-- 1. FUNCTII SCALAR-VALUED (VALIDARE PARAMETRI)
-- Cerinta: folosirea functiilor pentru formatarea/validarea datelor de intrare 

-- 1.1. Valideaza Grad Militar
IF OBJECT_ID(N'dbo.ValidateGrad', N'FN') IS NOT NULL DROP FUNCTION dbo.ValidateGrad;
GO
CREATE FUNCTION dbo.ValidateGrad (@Grad NVARCHAR(50))
RETURNS BIT
AS
BEGIN
    -- Grade acceptate: Soldat, Caporal, Sergent, Capitan
    IF @Grad IN ('Soldat', 'Caporal', 'Sergent', 'Capitan')
        RETURN 1;
    RETURN 0;
END;
GO

-- 1.2. Valideaza Durata Misiune
IF OBJECT_ID(N'dbo.ValidateDuration', N'FN') IS NOT NULL DROP FUNCTION dbo.ValidateDuration;
GO
CREATE FUNCTION dbo.ValidateDuration (@DataStart DATE, @DataEnd DATE)
RETURNS INT -- Returneaza numarul de zile. < 0 inseamna eroare.
AS
BEGIN
    DECLARE @Days INT;
    IF @DataEnd IS NULL OR @DataStart IS NULL
        RETURN 0;
        
    SELECT @Days = DATEDIFF(day, @DataStart, @DataEnd);
    
    IF @Days < 1
        RETURN -1; -- Eroare: Durata trebuie sa fie minim 1 zi
        
    RETURN @Days;
END;
GO

-- 1.3. Verifica Existenta Inregistrare M:N (Necesara in CRUD_C si CRUD_D)
IF OBJECT_ID(N'dbo.CheckParticipationExists', N'FN') IS NOT NULL DROP FUNCTION dbo.CheckParticipationExists;
GO
CREATE FUNCTION dbo.CheckParticipationExists (@IdMilitar INT, @IdMisiune INT)
RETURNS BIT
AS
BEGIN
    DECLARE @Count INT;
    SELECT @Count = COUNT(*) FROM Participare WHERE Id_Militar = @IdMilitar AND Id_Misiune = @IdMisiune;
    
    IF @Count > 0
        RETURN 1;
    RETURN 0;
END;
GO


-- 2. TABELE DE LOGARE & TRIGGER-E DML
-- Cerinta: Logging complet al inregistrarilor sterse/actualizate (forma originala) 

-- 2.1. Tabele de Logging

CREATE TABLE Log_Militar (
    Lid INT PRIMARY KEY IDENTITY,
    Id_Militar INT, LId_Persoana INT, LId_Cazarma INT, LGrad NVARCHAR(50),
    OperationType VARCHAR(50), ExecutionDate DATETIME, sLogin NVARCHAR(128)
);

CREATE TABLE Log_Misiune (
    Lid INT PRIMARY KEY IDENTITY,
    Id_Misiune INT, LDenumire NVARCHAR(100), LDescriere NVARCHAR(300), LData_Start DATE, LData_End DATE,
    OperationType VARCHAR(50), ExecutionDate DATETIME, sLogin NVARCHAR(128)
);

CREATE TABLE Log_Participare (
    Lid INT PRIMARY KEY IDENTITY,
    LId_Militar INT, LId_Misiune INT, LRol NVARCHAR(100),
    OperationType VARCHAR(50), ExecutionDate DATETIME, sLogin NVARCHAR(128)
);
GO

-- 2.2. Triggeere (FOR UPDATE, DELETE)

-- Trigger pentru Militar
CREATE OR ALTER TRIGGER TR_Militar_Log ON Militar
FOR UPDATE, DELETE
AS
BEGIN
    DECLARE @operation VARCHAR(50) = CASE
        WHEN EXISTS(SELECT * FROM inserted) AND EXISTS(SELECT * FROM deleted) THEN 'UPDATE'
        WHEN EXISTS(SELECT * FROM deleted) THEN 'DELETE'
        ELSE 'UNKNOWN' END;
        
    -- Logheaza versiunea ORIGINALA (deleted) 
    INSERT INTO Log_Militar (Id_Militar, LId_Persoana, LId_Cazarma, LGrad, OperationType, ExecutionDate, sLogin)
    SELECT Id_Militar, Id_Persoana, Id_Cazarma, Grad, @operation, SYSDATETIME(), SUSER_SNAME()
    FROM deleted;
END;
GO

-- Trigger pentru Misiune
CREATE OR ALTER TRIGGER TR_Misiune_Log ON Misiune
FOR UPDATE, DELETE
AS
BEGIN
    DECLARE @operation VARCHAR(50) = CASE
        WHEN EXISTS(SELECT * FROM inserted) AND EXISTS(SELECT * FROM deleted) THEN 'UPDATE'
        WHEN EXISTS(SELECT * FROM deleted) THEN 'DELETE'
        ELSE 'UNKNOWN' END;
        
    INSERT INTO Log_Misiune (Id_Misiune, LDenumire, LDescriere, LData_Start, LData_End, OperationType, ExecutionDate, sLogin)
    SELECT Id_Misiune, Denumire, Descriere, Data_Start, Data_End, @operation, SYSDATETIME(), SUSER_SNAME()
    FROM deleted;
END;
GO

-- Trigger pentru Participare
CREATE OR ALTER TRIGGER TR_Participare_Log ON Participare
FOR UPDATE, DELETE
AS
BEGIN
    DECLARE @operation VARCHAR(50) = CASE
        WHEN EXISTS(SELECT * FROM inserted) AND EXISTS(SELECT * FROM deleted) THEN 'UPDATE'
        WHEN EXISTS(SELECT * FROM deleted) THEN 'DELETE'
        ELSE 'UNKNOWN' END;
        
    INSERT INTO Log_Participare (LId_Militar, LId_Misiune, LRol, OperationType, ExecutionDate, sLogin)
    SELECT Id_Militar, Id_Misiune, Rol, @operation, SYSDATETIME(), SUSER_SNAME()
    FROM deleted;
END;
GO

-- 3. PROCEDURI CRUD PENTRU TABELA M:N (PARTICIPARE)


-- 3.1. CREATE (INSERT) - Participare
CREATE OR ALTER PROCEDURE CRUD_Participare_C
    @IdMilitar_In INT,
    @IdMisiune_In INT,
    @Rol_In NVARCHAR(100),
    @Success BIT OUTPUT 
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Validare: FK trebuie sã existe
    IF NOT EXISTS (SELECT 1 FROM Militar WHERE Id_Militar = @IdMilitar_In) OR 
       NOT EXISTS (SELECT 1 FROM Misiune WHERE Id_Misiune = @IdMisiune_In)
    BEGIN
        PRINT 'Eroare: Id_Militar sau Id_Misiune nu exista.';
        RETURN;
    END

    -- Validare: Combinatia nu trebuie sa existe deja (PK) 
    IF dbo.CheckParticipationExists(@IdMilitar_In, @IdMisiune_In) = 1
    BEGIN
        PRINT 'Eroare: Participarea deja exista (PK conflict).';
        RETURN;
    END

    INSERT INTO Participare (Id_Militar, Id_Misiune, Rol)
    VALUES (@IdMilitar_In, @IdMisiune_In, @Rol_In);

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 3.2. READ (SELECT) - Participare
CREATE OR ALTER PROCEDURE CRUD_Participare_R
    @IdMilitar_In INT = NULL,
    @IdMisiune_In INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        M.Id_Militar, 
        P_Mil.Nume AS NumeMilitar,
        T.Id_Misiune, 
        MI.Denumire AS NumeMisiune,
        T.Rol
    FROM Participare T
    INNER JOIN Militar M ON T.Id_Militar = M.Id_Militar
    INNER JOIN Persoana P_Mil ON M.Id_Persoana = P_Mil.Id_Persoana
    INNER JOIN Misiune MI ON T.Id_Misiune = MI.Id_Misiune
    WHERE 
        (@IdMilitar_In IS NULL OR M.Id_Militar = @IdMilitar_In) AND
        (@IdMisiune_In IS NULL OR T.Id_Misiune = @IdMisiune_In);
END;
GO

-- 3.3. UPDATE - Participare
CREATE OR ALTER PROCEDURE CRUD_Participare_U
    @IdMilitar_PK INT,
    @IdMisiune_PK INT,
    @NewRol NVARCHAR(100),
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Validare: Inregistrarea trebuie sa existe
    IF dbo.CheckParticipationExists(@IdMilitar_PK, @IdMisiune_PK) = 0
    BEGIN
        PRINT 'Eroare: Inregistrarea nu exista.';
        RETURN;
    END
    
    -- UPDATE (Nu se face UPDATE pe PK) 
    UPDATE Participare
    SET Rol = @NewRol
    WHERE Id_Militar = @IdMilitar_PK AND Id_Misiune = @IdMisiune_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 3.4. DELETE - Participare
CREATE OR ALTER PROCEDURE CRUD_Participare_D
    @IdMilitar_PK INT,
    @IdMisiune_PK INT,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Validare: Inregistrarea trebuie sa existe
    IF dbo.CheckParticipationExists(@IdMilitar_PK, @IdMisiune_PK) = 0
    BEGIN
        PRINT 'Eroare: Inregistrarea nu exista.';
        RETURN;
    END

    -- DELETE 
    DELETE FROM Participare
    WHERE Id_Militar = @IdMilitar_PK AND Id_Misiune = @IdMisiune_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 4. PROCEDURI CRUD PENTRU TABELA MILITAR (1-side)


-- 4.1. CREATE (INSERT) - Militar
CREATE OR ALTER PROCEDURE CRUD_Militar_C
    @IdPersoana_In INT,
    @IdCazarma_In INT,
    @Grad_In NVARCHAR(50),
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Validare: Grad (Folosind functie) 
    IF dbo.ValidateGrad(@Grad_In) = 0
    BEGIN
        PRINT 'Eroare: Grad invalid.';
        RETURN;
    END

    -- Validare: Id_Persoana (PK) nu trebuie sa fie deja Militar (validare logica)
    IF EXISTS (SELECT 1 FROM Militar WHERE Id_Persoana = @IdPersoana_In) OR 
       NOT EXISTS (SELECT 1 FROM Persoana WHERE Id_Persoana = @IdPersoana_In)
    BEGIN
        PRINT 'Eroare: Id_Persoana invalid sau deja alocat unui militar.';
        RETURN;
    END

    -- INSERT (Id_Militar este IDENTITY, nu necesita specificare) [cite: 661]
    INSERT INTO Militar (Id_Persoana, Id_Cazarma, Grad)
    VALUES (@IdPersoana_In, @IdCazarma_In, @Grad_In);

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 4.2. READ (SELECT) - Militar
CREATE OR ALTER PROCEDURE CRUD_Militar_R
    @IdMilitar_In INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        M.Id_Militar, 
        P.Nume AS NumeMilitar, 
        P.Varsta,
        C.Nume AS NumeCazarma, 
        M.Grad
    FROM Militar M
    INNER JOIN Persoana P ON M.Id_Persoana = P.Id_Persoana
    INNER JOIN Cazarma C ON M.Id_Cazarma = C.Id_Cazarma
    WHERE (@IdMilitar_In IS NULL OR M.Id_Militar = @IdMilitar_In);
END;
GO

-- 4.3. UPDATE - Militar
CREATE OR ALTER PROCEDURE CRUD_Militar_U
    @IdMilitar_PK INT,
    @NewIdCazarma INT = NULL,
    @NewGrad NVARCHAR(50) = NULL,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;
    
    IF @NewGrad IS NOT NULL AND dbo.ValidateGrad(@NewGrad) = 0
    BEGIN
        PRINT 'Eroare: Grad nou invalid.';
        RETURN;
    END

    -- Verificare FK (Id_Cazarma)
    IF @NewIdCazarma IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Cazarma WHERE Id_Cazarma = @NewIdCazarma)
    BEGIN
        PRINT 'Eroare: Noua Id_Cazarma nu exista.';
        RETURN;
    END

    -- UPDATE
    UPDATE Militar
    SET 
        Id_Cazarma = COALESCE(@NewIdCazarma, Id_Cazarma),
        Grad = COALESCE(@NewGrad, Grad)
    WHERE Id_Militar = @IdMilitar_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 4.4. DELETE - Militar
CREATE OR ALTER PROCEDURE CRUD_Militar_D
    @IdMilitar_PK INT,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;
    
    -- Ordinea de stergere: Intai FK (Participare) apoi PK (Militar)
    
    -- 1. Sterge din tabela intermediara (Participare)
    DELETE FROM Participare WHERE Id_Militar = @IdMilitar_PK;

    -- 2. Sterge din Militar
    DELETE FROM Militar WHERE Id_Militar = @IdMilitar_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO


-- 5. PROCEDURI CRUD PENTRU TABELA MISIUNE (1-side)


-- 5.1. CREATE (INSERT) - Misiune
CREATE OR ALTER PROCEDURE CRUD_Misiune_C
    @Denumire_In NVARCHAR(100),
    @Descriere_In NVARCHAR(300),
    @DataStart_In DATE,
    @DataEnd_In DATE,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Validare Durata (Folosind functie) [cite: 487, 625]
    IF dbo.ValidateDuration(@DataStart_In, @DataEnd_In) = -1
    BEGIN
        PRINT 'Eroare: Data de sfarsit trebuie sa fie dupa data de inceput.';
        RETURN;
    END

    -- INSERT
    INSERT INTO Misiune (Denumire, Descriere, Data_Start, Data_End)
    VALUES (@Denumire_In, @Descriere_In, @DataStart_In, @DataEnd_In);

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 5.2. READ (SELECT) - Misiune
CREATE OR ALTER PROCEDURE CRUD_Misiune_R
    @IdMisiune_In INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        Id_Misiune, 
        Denumire, 
        Descriere, 
        Data_Start, 
        Data_End,
        DATEDIFF(day, Data_Start, Data_End) AS DurataZile
    FROM Misiune
    WHERE (@IdMisiune_In IS NULL OR Id_Misiune = @IdMisiune_In);
END;
GO

-- 5.3. UPDATE - Misiune
CREATE OR ALTER PROCEDURE CRUD_Misiune_U
    @IdMisiune_PK INT,
    @NewDenumire NVARCHAR(100) = NULL,
    @NewDataStart DATE = NULL,
    @NewDataEnd DATE = NULL,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;

    -- Preluarea datelor curente pentru validarea duratei
    DECLARE @CurrentStart DATE, @CurrentEnd DATE;
    SELECT @CurrentStart = Data_Start, @CurrentEnd = Data_End FROM Misiune WHERE Id_Misiune = @IdMisiune_PK;
    
    DECLARE @FinalStart DATE = COALESCE(@NewDataStart, @CurrentStart);
    DECLARE @FinalEnd DATE = COALESCE(@NewDataEnd, @CurrentEnd);

    -- Validare Durata pe noul interval
    IF dbo.ValidateDuration(@FinalStart, @FinalEnd) = -1
    BEGIN
        PRINT 'Eroare: Noul interval de timp este invalid.';
        RETURN;
    END

    -- UPDATE
    UPDATE Misiune
    SET 
        Denumire = COALESCE(@NewDenumire, Denumire),
        Data_Start = @FinalStart,
        Data_End = @FinalEnd
    WHERE Id_Misiune = @IdMisiune_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO

-- 5.4. DELETE - Misiune
CREATE OR ALTER PROCEDURE CRUD_Misiune_D
    @IdMisiune_PK INT,
    @Success BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Success = 0;
    
    -- Ordinea de stergere: Intai FK (Participare) apoi PK (Misiune) [cite: 653, 654]

    -- 1. Sterge din tabela intermediara (Participare)
    DELETE FROM Participare WHERE Id_Misiune = @IdMisiune_PK;

    -- 2. Sterge din Misiune
    DELETE FROM Misiune WHERE Id_Misiune = @IdMisiune_PK;

    IF @@ROWCOUNT > 0 SET @Success = 1;
END;
GO


-- 6. VIEWS SI INDEXARE NON-CLUSTERED
-- Cerinta: minim 2 view-uri, indecsi nonclustered pe tabelele folosite in view 


-- 6.1. View 1: Misiuni in desfasurare cu detalii despre Militar (4 tabele) 
CREATE OR ALTER VIEW V_ActiveMissionsDetails
AS
SELECT 
    MI.Denumire AS NumeMisiune, 
    P_Mil.Nume AS NumeMilitar,
    M.Grad,
    PA.Rol AS RolInMisiune,
    MI.Data_Start,
    MI.Data_End
FROM Misiune MI
INNER JOIN Participare PA ON MI.Id_Misiune = PA.Id_Misiune
INNER JOIN Militar M ON PA.Id_Militar = M.Id_Militar
INNER JOIN Persoana P_Mil ON M.Id_Persoana = P_Mil.Id_Persoana
WHERE MI.Data_End >= SYSDATETIME();
GO

-- 6.2. View 2: Sumar Militari pe Cazarma (3 tabele) 
CREATE OR ALTER VIEW V_MilitarySummaryByBarrack
AS
SELECT 
    C.Nume AS NumeCazarma,
    M.Grad,
    COUNT(M.Id_Militar) AS NumarMilitari
FROM Militar M
INNER JOIN Cazarma C ON M.Id_Cazarma = C.Id_Cazarma
GROUP BY C.Nume, M.Grad;
GO

-- 6.3. Indexare Non-Clustered (pentru a sprijini VIEW-urile si JOIN-urile CRUD)

IF EXISTS(SELECT name FROM sys.indexes WHERE name = 'IX_MILITAR_GRAD')
    DROP INDEX IX_MILITAR_GRAD ON Militar;

IF EXISTS(SELECT name FROM sys.indexes WHERE name = 'IX_Misiune_Dates')
    DROP INDEX IX_Misiune_Dates ON Misiune;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Militar_Grad')
    CREATE NONCLUSTERED INDEX IX_Militar_Grad ON Militar (Grad DESC);
    
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Participare_Rol')
    CREATE NONCLUSTERED INDEX IX_Participare_Rol ON Participare (Rol);
    
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Misiune_Dates')
    CREATE NONCLUSTERED INDEX IX_Misiune_Dates ON Misiune (Data_End , Data_Start);
    
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Militar_Cazarma')
    CREATE NONCLUSTERED INDEX IX_Militar_Cazarma ON Militar (Id_Cazarma);
GO

IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX_Participare_Militar_Misiune')
    DROP INDEX IX_Participare_Militar_Misiune ON Participare;
GO
CREATE NONCLUSTERED INDEX IX_Participare_Militar_Misiune 
ON Participare (Id_Militar ASC, Id_Misiune ASC) 
INCLUDE (Rol);
GO

IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX_Militar_Cazarma_Simple')
    DROP INDEX IX_Militar_Cazarma_Simple ON Militar;
GO
CREATE NONCLUSTERED INDEX IX_Militar_Cazarma_Simple 
ON Militar (Id_Cazarma ASC) 
INCLUDE (Grad);
GO

IF EXISTS (SELECT name FROM sys.indexes WHERE name = N'IX_Misiune_Recent_DESC')
    DROP INDEX IX_Misiune_Recent_DESC ON Misiune;
GO
CREATE NONCLUSTERED INDEX IX_Misiune_Recent_DESC 
ON Misiune (Data_End DESC) 
WHERE Data_End > '2024-01-01';
GO

USE Orasul_Medieval;
GO

--7.Teste

PRINT '=== TESTARE TABELA: MISIUNE ===';
DECLARE @succesMisiune BIT;

-- CREATE (Succes)
EXEC CRUD_Misiune_C 'Misiune Test', 'Descriere Test', '2025-01-01', '2025-01-10', @succesMisiune OUTPUT;
PRINT 'Create Misiune (Valid): ' + CAST(@succesMisiune AS VARCHAR);

-- CREATE (Esec - Data start > Data end)
EXEC CRUD_Misiune_C 'Misiune Esec', 'Test', '2025-05-01', '2025-01-01', @succesMisiune OUTPUT;
PRINT 'Create Misiune (Invalida): ' + CAST(@succesMisiune AS VARCHAR);

-- READ
EXEC CRUD_Misiune_R;

-- UPDATE
EXEC CRUD_Misiune_U 1, 'Nume Actualizat', NULL, NULL, @succesMisiune OUTPUT;
PRINT 'Update Misiune: ' + CAST(@succesMisiune AS VARCHAR);

-- DELETE
DECLARE @IdMTest INT = (SELECT MAX(Id_Misiune) FROM Misiune);
EXEC CRUD_Misiune_D @IdMTest, @succesMisiune OUTPUT;
PRINT 'Delete Misiune: ' + CAST(@succesMisiune AS VARCHAR);

SELECT * FROM Log_Misiune;
GO

PRINT '=== TESTARE TABELA: MILITAR ===';
DECLARE @succesMilitar BIT;

-- CREATE (Succes - Id_Persoana existent si nealocat)
EXEC CRUD_Militar_C 25, 1, 'Soldat', @succesMilitar OUTPUT;
PRINT 'Create Militar (Valid): ' + CAST(@succesMilitar AS VARCHAR);

-- CREATE (Esec - Grad invalid)
EXEC CRUD_Militar_C 26, 1, 'GradGresit', @succesMilitar OUTPUT;
PRINT 'Create Militar (Invalida): ' + CAST(@succesMilitar AS VARCHAR);

-- READ
EXEC CRUD_Militar_R;

-- UPDATE
DECLARE @IdMilTest INT = (SELECT MAX(Id_Militar) FROM Militar);
EXEC CRUD_Militar_U @IdMilTest, 1, 'Capitan', @succesMilitar OUTPUT;
PRINT 'Update Militar: ' + CAST(@succesMilitar AS VARCHAR);

-- DELETE
EXEC CRUD_Militar_D @IdMilTest, @succesMilitar OUTPUT;
PRINT 'Delete Militar: ' + CAST(@succesMilitar AS VARCHAR);

SELECT * FROM Log_Militar;
GO

PRINT '=== TESTARE TABELA: PARTICIPARE (M:N) ===';
DECLARE @succesMN BIT;

-- CREATE (Succes)
EXEC CRUD_Participare_C 1, 5, 'Garda', @succesMN OUTPUT;
PRINT 'Create Participare (Valid): ' + CAST(@succesMN AS VARCHAR);

-- CREATE (Esec - PK Duplicat)
EXEC CRUD_Participare_C 1, 1, 'Test', @succesMN OUTPUT;
PRINT 'Create Participare (Invalida): ' + CAST(@succesMN AS VARCHAR);

-- READ
EXEC CRUD_Participare_R;

-- UPDATE
EXEC CRUD_Participare_U 1, 5, 'Garda Regala', @succesMN OUTPUT;
PRINT 'Update Participare: ' + CAST(@succesMN AS VARCHAR);

-- DELETE
EXEC CRUD_Participare_D 1, 5, @succesMN OUTPUT;
PRINT 'Delete Participare: ' + CAST(@succesMN AS VARCHAR);

SELECT * FROM Log_Participare;
GO

PRINT '=== TESTARE VIEW-URI ===';
SELECT * FROM V_ActiveMissionsDetails;
SELECT * FROM V_MilitarySummaryByBarrack;
GO