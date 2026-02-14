USE Orasul_Medieval;

GO





-- 1. Tabela pentru versiunea curenta a bazei de date



IF OBJECT_ID('VersiuneBD', 'U') IS NULL

BEGIN

    CREATE TABLE VersiuneBD (

        Id_Versiune INT PRIMARY KEY,

        Data_Modificare DATETIME2 DEFAULT SYSDATETIME(),

        Descriere NVARCHAR(200)

    );



    INSERT INTO VersiuneBD (Id_Versiune, Descriere)

    VALUES (1, 'Versiunea initiala - structura de baza');

END;

GO







-- 2. Upgrade/Downgrade – MODIFICARE TIP COLOANA (Versiunea 2)



CREATE OR ALTER PROCEDURE Upgrade_Versiune_2

AS

BEGIN

    PRINT ' Versiune 2: Modificare tip coloana Regiune la NVARCHAR(200)';

    ALTER TABLE Castel ALTER COLUMN Regiune NVARCHAR(200);

    INSERT INTO VersiuneBD VALUES (2, SYSDATETIME(), 'Extindere dimensiune coloanei Regiune');

END;

GO



CREATE OR ALTER PROCEDURE Downgrade_Versiune_2

AS

BEGIN

    PRINT ' Revenire la versiunea 1: Regiune NVARCHAR(100)';

    ALTER TABLE Castel ALTER COLUMN Regiune NVARCHAR(100);

    DELETE FROM VersiuneBD WHERE Id_Versiune = 2;

END;

GO







-- 3. Upgrade/Downgrade – ADAUGARE CONSTRANGERE DEFAULT (Versiunea 3)



CREATE OR ALTER PROCEDURE Upgrade_Versiune_3

AS

BEGIN

    PRINT 'Versiune 3: Adaugare constrangere default pentru An_Constructie';

    ALTER TABLE Castel ADD CONSTRAINT DF_Castel_AnConstr DEFAULT 1000 FOR An_Constructie;

    INSERT INTO VersiuneBD VALUES (3, SYSDATETIME(), 'Adaugare constrnagere default pentru An_Constructie');

END;

GO



CREATE OR ALTER PROCEDURE Downgrade_Versiune_3

AS

BEGIN

    PRINT 'Revenire la versiunea 2: Stergere constrangere default DF_Castel_AnConstr';

    ALTER TABLE Castel DROP CONSTRAINT DF_Castel_AnConstr;

    DELETE FROM VersiuneBD WHERE Id_Versiune = 3;

END;

GO





-- 4. Upgrade/Downgrade – CREARE/STERGERE TABELA(Versiunea 4)

CREATE OR ALTER PROCEDURE Upgrade_Versiune_4

AS

BEGIN

    PRINT 'Versiune 4: Creare tabela Eveniment';

    CREATE TABLE Eveniment (

        Id_Eveniment INT PRIMARY KEY IDENTITY,

        Nume NVARCHAR(100),

        Data_Eveniment DATE,

        Locatie NVARCHAR(100)

    );

    INSERT INTO VersiuneBD VALUES (4, SYSDATETIME(), 'Creare tabela Eveniment');

END;

GO



CREATE OR ALTER PROCEDURE Downgrade_Versiune_4

AS

BEGIN

    PRINT ' Revenire la versiunea 3: Stergere tabela Eveniment';

    DROP TABLE IF EXISTS Eveniment;

    DELETE FROM VersiuneBD WHERE Id_Versiune = 4;

END;

GO







-- 5. Upgrade/Downgrade – ADAUGARE CAMP NOU (Versiunea 5)

CREATE OR ALTER PROCEDURE Upgrade_Versiune_5

AS

BEGIN

    PRINT ' Versiune 5: Adaugare camp Data_Renovarii in Castel';

    ALTER TABLE Castel ADD Data_Renovarii DATE NULL;

    INSERT INTO VersiuneBD VALUES (5, SYSDATETIME(), 'Adaugare camp Data_Renovarii in Castel');

END;

GO



CREATE OR ALTER PROCEDURE Downgrade_Versiune_5

AS

BEGIN

    PRINT 'Revenire la versiunea 4: Eliminare camp Data_Renovarii din Castel';

    ALTER TABLE Castel DROP COLUMN Data_Renovarii;

    DELETE FROM VersiuneBD WHERE Id_Versiune = 5;

END;

GO





-- 6. Upgrade/Downgrade – CHEIE STRAINA (Versiunea 6)



CREATE OR ALTER PROCEDURE Upgrade_Versiune_6

AS

BEGIN

    PRINT ' Versiune 6: Adaugare cheie straina FK_Eveniment_Castel';

    ALTER TABLE Eveniment ADD Id_Castel INT;

    ALTER TABLE Eveniment ADD CONSTRAINT FK_Eveniment_Castel FOREIGN KEY (Id_Castel) REFERENCES Castel(Id_Castel);

    INSERT INTO VersiuneBD VALUES (6, SYSDATETIME(), 'Adaugare FK intre Eveniment si Castel');

END;

GO



CREATE OR ALTER PROCEDURE Downgrade_Versiune_6

AS

BEGIN

    PRINT ' Revenire la versiunea 5: Eliminare FK_Eveniment_Castel si coloana Id_Castel';

    ALTER TABLE Eveniment DROP CONSTRAINT FK_Eveniment_Castel;

    ALTER TABLE Eveniment DROP COLUMN Id_Castel;

    DELETE FROM VersiuneBD WHERE Id_Versiune = 6;

END;

GO







-- 7. Procedura centrala – aducerea bazei la o anumita versiune



CREATE OR ALTER PROCEDURE SetVersiune

    @VersiuneTintita INT

AS

BEGIN



    DECLARE @VersiuneMaximaDisponibila INT = 7;

    DECLARE @cmd NVARCHAR(200);



    IF @VersiuneTintita IS NULL OR @VersiuneTintita < 0 OR @VersiuneTintita > @VersiuneMaximaDisponibila

    BEGIN

        PRINT 'EROARE: VERSIUNEA TINTITA TREBUIE SA FIE INTREG POZITIV SI MAI MIC DECAT 7';

        RETURN;

    END

    ELSE

    BEGIN

        

        --IF @VersiuneTintita > @VersiuneMaximaDisponibila

        --BEGIN

        --    PRINT 'EROARE: VERSIUNE INDISPONIBILA (Maxim: ' + CAST(@VersiuneMaximaDisponibila AS NVARCHAR(10)) + ')';

        --    RETURN;

        --END

        --ELSE

        --BEGIN

            

            DECLARE @VersiuneCurenta INT;

            

            SELECT @VersiuneCurenta = ISNULL(MAX(Id_Versiune), 0) FROM VersiuneBD;



            PRINT CONCAT('Versiune curenta: ', @VersiuneCurenta, ' | Tinta: ', @VersiuneTintita);



            

            IF @VersiuneTintita > @VersiuneCurenta

            BEGIN

                WHILE @VersiuneCurenta < @VersiuneTintita

                BEGIN

                    SET @VersiuneCurenta += 1;

                    SET @cmd = 'EXEC Upgrade_Versiune_' + CAST(@VersiuneCurenta AS NVARCHAR(10));

                    PRINT CONCAT('Aplic ', @cmd);

                    EXEC (@cmd);

                END

            END

            ELSE IF @VersiuneTintita < @VersiuneCurenta

            BEGIN

                WHILE @VersiuneCurenta > @VersiuneTintita

                BEGIN

                    SET @cmd = 'EXEC Downgrade_Versiune_' + CAST(@VersiuneCurenta AS NVARCHAR(10));

                    PRINT CONCAT('Aplic ', @cmd);

                    EXEC (@cmd);

                    SET @VersiuneCurenta -= 1;

                END

            END

            

            PRINT CONCAT('Baza de date este acum la versiunea ', @VersiuneTintita);

        

        END

        

   -- END

    

END;

GO



USE Orasul_Medieval;

GO



-- 1. Setare Baza de Date la Versiunea 1 (Baseline)

EXEC SetVersiune @VersiuneTintita = 1;

GO



SELECT '1. Verificare initiala (V1)' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



-- 2. Ciclul Versiunii 2: Modificare Tip Coloana

SELECT '2A. Rulare UPGRADE V2' AS Etapa;

EXEC Upgrade_Versiune_2;

GO

SELECT '2A. Verificare V2 UPGRADE' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



SELECT '2B. Rulare DOWNGRADE V2' AS Etapa;

EXEC Downgrade_Versiune_2;

GO

SELECT '2B. Verificare V2 DOWNGRADE (Revenire la V1)' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



-- 3. Ciclul Versiunii 3: Adaugare Constrangere Default

SELECT '3A. Rulare UPGRADE V3' AS Etapa;

EXEC Upgrade_Versiune_3;

GO

SELECT '3A. Verificare V3 UPGRADE' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



SELECT '3B. Rulare DOWNGRADE V3' AS Etapa;

EXEC Downgrade_Versiune_3;

GO

SELECT '3B. Verificare V3 DOWNGRADE (Revenire la V2)' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO





-- 5. Ciclul Versiunii 5: Adaugare/Eliminare Coloana

SELECT '5A. Rulare UPGRADE V5' AS Etapa;

EXEC Upgrade_Versiune_5;

GO

SELECT '5A. Verificare V5 UPGRADE' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



SELECT '5B. Rulare DOWNGRADE V5' AS Etapa;

EXEC Downgrade_Versiune_5;

GO

SELECT '5B. Verificare V5 DOWNGRADE (Revenire la V4)' AS Eteta;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Castel';

GO



-- 6. Ciclul Versiunii 6: Cheie Straina

SELECT '6A. Pregatire: Setare la V5 inainte de V6' AS Etapa;

EXEC SetVersiune @VersiuneTintita = 5;

GO



SELECT '6B. Rulare UPGRADE V6' AS Etapa;

EXEC Upgrade_Versiune_6;

GO

SELECT '6B. Verificare V6 UPGRADE' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Eveniment';

GO



SELECT '6C. Rulare DOWNGRADE V6' AS Etapa;

EXEC Downgrade_Versiune_6;

GO

SELECT '6C. Verificare V6 DOWNGRADE (Revenire la V5)' AS Etapa;

SELECT * FROM VersiuneBD;

EXEC sp_help 'Eveniment';

GO



-- 7. Finalizare: Revenire la Versiunea 1

SELECT '7. Finalizare: Revenire la V1' AS Etapa;

EXEC SetVersiune @VersiuneTintita = 11 ;

GO



SELECT '7. Verificare Finala V1' AS Etapa;

SELECT * FROM VersiuneBD;

GO