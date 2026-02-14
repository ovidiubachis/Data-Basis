USE Orasul_Medieval;
GO

SELECT c.Nume AS Castel, p.Nume AS Cneaz, c.Regiune
FROM Cneaz cn, Persoana p, Castel c
WHERE cn.Id_Persoana = p.Id_Persoana AND p.Id_Castel = c.Id_Castel AND c.Regiune = 'Transilvania';
GO

SELECT p.Nume AS Cneaz, c.Regiune, COUNT(s.Id_Servitor) AS Nr_Servitori
FROM Servitor s, Cneaz cn, Persoana p, Castel c
WHERE s.Id_Cneaz = cn.Id_Cneaz AND cn.Id_Persoana = p.Id_Persoana AND p.Id_Castel = c.Id_Castel
GROUP BY p.Nume, c.Regiune
HAVING COUNT(s.Id_Servitor) > 0;
GO

SELECT c.Regiune, AVG(p.Varsta) AS Varsta_Medie
FROM Sfetnic s, Persoana p, Castel c
WHERE s.Id_Persoana = p.Id_Persoana AND p.Id_Castel = c.Id_Castel
GROUP BY c.Regiune
HAVING AVG(p.Varsta) > 35;
GO

SELECT p.Nume AS Militar, m.Grad, c.Nume AS Castel, cz.Nume AS Cazarma
FROM Militar m, Persoana p, Cazarma cz, Castel c
WHERE m.Id_Persoana = p.Id_Persoana AND m.Id_Cazarma = cz.Id_Cazarma AND cz.Id_Castel = c.Id_Castel
AND m.Grad IN ('Caporal', 'Sergent')
ORDER BY m.Grad;
GO

SELECT p.Nume AS Militar, misiune.Denumire AS Misiune, participare.Rol
FROM Participare participare, Militar mil, Persoana p, Misiune misiune
WHERE participare.Id_Militar = mil.Id_Militar AND mil.Id_Persoana = p.Id_Persoana AND participare.Id_Misiune = misiune.Id_Misiune;
GO

SELECT m.Denumire, COUNT(p.Id_Militar) AS Numar_Militari
FROM Misiune m, Participare p, Militar mil
WHERE m.Id_Misiune = p.Id_Misiune AND p.Id_Militar = mil.Id_Militar
GROUP BY m.Denumire;
GO

SELECT c.Nume AS Castel, pi.Nume AS Piata, t.Tip_Produse
FROM Taraba t, Piata pi, Castel c
WHERE t.Id_Piata = pi.Id_Piata AND pi.Id_Castel = c.Id_Castel AND t.Tip_Produse LIKE 'L%';
GO

SELECT c.Regiune, AVG(cs.Numar_Locuitori) AS Medie_Locuitori
FROM Casa cs, Castel ct, Castel c
WHERE cs.Id_Castel = ct.Id_Castel AND ct.Id_Castel = c.Id_Castel
GROUP BY c.Regiune;
GO

SELECT DISTINCT Regiune
FROM Castel
GROUP BY Regiune
HAVING COUNT(Id_Castel) > 1;
GO

SELECT DISTINCT c.Nume AS Castel, p1.Nume AS Cneaz, p2.Nume AS Cneaza
FROM Cneaz cn, Persoana p1, Castel c, Cneaza cz, Persoana p2
WHERE cn.Id_Persoana = p1.Id_Persoana AND p1.Id_Castel = c.Id_Castel
AND cz.Id_Persoana = p2.Id_Persoana AND p2.Id_Castel = c.Id_Castel;
GO
