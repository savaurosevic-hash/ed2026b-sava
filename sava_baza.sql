USE master;
GO

IF DB_ID('ednevnik') IS NOT NULL
BEGIN
    ALTER DATABASE [ednevnik]
        SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE [ednevnik];
END;
GO

CREATE DATABASE ednevnik;
GO

USE ednevnik;
GO

SET XACT_ABORT ON;
GO

BEGIN TRANSACTION;

-- ==========================================
-- TABELE
-- ==========================================

CREATE TABLE dbo.Smer (
    id INT IDENTITY(1,1) PRIMARY KEY,
    naziv NVARCHAR(60)
);

CREATE TABLE dbo.Skolska_godina (
    id INT IDENTITY(1,1) PRIMARY KEY,
    naziv NVARCHAR(15)
);

CREATE TABLE dbo.Predmet (
    id INT IDENTITY(1,1) PRIMARY KEY,
    naziv NVARCHAR(20),
    razred INT
);

CREATE TABLE dbo.Osoba (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ime NVARCHAR(20),
    prezime NVARCHAR(30),
    adresa NVARCHAR(30),
    jmbg VARCHAR(15),
    email VARCHAR(30),
    pass VARCHAR(20),
    uloga INT
);

CREATE TABLE dbo.Odeljenje (
    id INT IDENTITY(1,1) PRIMARY KEY,
    razred INT,
    indeks VARCHAR(10),
    smer_id INT FOREIGN KEY REFERENCES dbo.Smer(id),
    razredni_id INT FOREIGN KEY REFERENCES dbo.Osoba(id),
    godina_id INT FOREIGN KEY REFERENCES dbo.Skolska_godina(id)
);

CREATE TABLE dbo.Upisnica (
    id INT IDENTITY(1,1) PRIMARY KEY,
    osoba_id INT FOREIGN KEY REFERENCES dbo.Osoba(id),
    odeljenje_id INT FOREIGN KEY REFERENCES dbo.Odeljenje(id)
);

CREATE TABLE dbo.Raspodela (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nastavnik_id INT FOREIGN KEY REFERENCES dbo.Osoba(id),
    godina_id INT FOREIGN KEY REFERENCES dbo.Skolska_godina(id),
    predmet_id INT FOREIGN KEY REFERENCES dbo.Predmet(id),
    odeljenje_id INT FOREIGN KEY REFERENCES dbo.Odeljenje(id)
);

CREATE TABLE dbo.Ocena (
    id INT IDENTITY(1,1) PRIMARY KEY,
    datum DATE DEFAULT GETDATE(),
    raspodela_id INT FOREIGN KEY REFERENCES dbo.Raspodela(id),
    ocena INT,
    ucenik_id INT FOREIGN KEY REFERENCES dbo.Osoba(id)
);

-- ==========================================
-- SMEROVI
-- ==========================================

INSERT INTO dbo.Smer (naziv)
VALUES
    (N'Prirodni'),
    (N'Informaticki');

-- ==========================================
-- SKOLSKE GODINE
-- ==========================================

INSERT INTO dbo.Skolska_godina (naziv)
VALUES
    (N'2019/20'),
    (N'2020/21');

-- ==========================================
-- PREDMETI
-- ==========================================

INSERT INTO dbo.Predmet (naziv, razred)
VALUES
    (N'Baze Podataka', 4),
    (N'Programiranje', 3),
    (N'Srpski', 3),
    (N'Srpski', 4),
    (N'Matematika', 4),
    (N'Paradigme', 4);

-- ==========================================
-- UCENICI I NASTAVNICI
-- ==========================================

INSERT INTO dbo.Osoba
    (ime, prezime, adresa, jmbg, email, pass, uloga)
VALUES
    ('Teodor','Djelic','Adr1','123456789','teodor@gmail.com','12346',1),
    ('Matija','Zivanovic','Adr2','321654','matija@sbb.net','111',1),
    ('Marija','Draskovic','Adr3','321654','marija@sbb.net','111',1),
    ('Irena','Josifoski','Adr4','321654','irena@sbb.net','111',1),
    ('Dimitrije','Mickovski','Adr5','321654','dimi@sbb.net','111',1),
    ('Dusan','Derikonjic','Adr6','321654','dule@sbb.net','111',1),
    ('Milos','Pusic','Adr7','321654','smoki@sbb.net','111',2),
    ('Danijela','Vujetic','Adr8','321654','daca@sbb.net','111',2),
    ('Valentina','Popovic','Adr9','321654','valentina@sbb.net','111',2),
    ('Aleksandra','Nedic Filipovic','Adr10','321654','aleksandra@sbb.net','111',2);

-- ==========================================
-- ODELJENJA
-- ==========================================

INSERT INTO dbo.Odeljenje
    (razred, indeks, smer_id, razredni_id, godina_id)
VALUES
    (4,'R',2,7,2),
    (3,'10',2,8,2),
    (3,'9',2,9,2),
    (3,'R',2,7,1);

-- ==========================================
-- UPISNICE
-- ==========================================

INSERT INTO dbo.Upisnica (osoba_id, odeljenje_id)
VALUES
    (1,1),
    (2,1),
    (3,1),
    (4,1),
    (5,1),
    (6,1);

-- ==========================================
-- RASPODELA
-- ==========================================

INSERT INTO dbo.Raspodela
    (nastavnik_id, godina_id, predmet_id, odeljenje_id)
VALUES
    (7,2,1,1),
    (7,1,2,4),
    (8,2,4,1),
    (8,1,3,4),
    (10,2,5,1),
    (9,2,6,1),
    (7,2,2,2),
    (7,2,2,3);

-- ==========================================
-- OCENE
-- ==========================================

INSERT INTO dbo.Ocena
    (raspodela_id, ocena, ucenik_id)
VALUES
    (1,3,1),
    (1,4,2),
    (1,5,3),
    (1,5,4),
    (1,4,5),
    (1,5,6),

    (3,2,1),
    (3,4,2),
    (3,5,3),
    (3,2,4),
    (3,4,5),
    (3,5,6),

    (5,3,1),
    (5,4,2),
    (5,5,3),
    (5,5,4),
    (5,4,5),
    (5,5,6);

COMMIT TRANSACTION;
GO

-- ==========================================
-- VIEW: UCENIK
-- ==========================================

CREATE VIEW dbo.ucenik AS
SELECT
    id,
    ime,
    prezime,
    adresa,
    jmbg,
    email,
    pass,
    uloga
FROM dbo.Osoba
WHERE uloga = 1;
GO

-- ==========================================
-- VIEW: NASTAVNIK
-- ==========================================

CREATE VIEW dbo.nastavnik AS
SELECT
    id,
    ime,
    prezime,
    adresa,
    jmbg,
    email,
    pass,
    uloga
FROM dbo.Osoba
WHERE uloga = 2;
GO

-- ==========================================
-- PROVERA TABELE RASPODELA
-- ==========================================

SELECT
    o.ime + ' ' + o.prezime AS Nastavnik,
    sg.naziv AS Godina,
    p.naziv AS Predmet,
    CONCAT(od.razred, '/', od.indeks) AS Odeljenje
FROM dbo.Raspodela r
LEFT JOIN dbo.Osoba o
    ON r.nastavnik_id = o.id
LEFT JOIN dbo.Skolska_godina sg
    ON r.godina_id = sg.id
LEFT JOIN dbo.Predmet p
    ON r.predmet_id = p.id
LEFT JOIN dbo.Odeljenje od
    ON r.odeljenje_id = od.id;
GO

-- ==========================================
-- ZAVRSNA PROVERA
-- ==========================================

PRINT '=== TABELE I VIEW OBJEKTI ===';

SELECT
    name AS Naziv,
    type_desc AS Tip
FROM sys.objects
WHERE type IN ('U', 'V')
ORDER BY type, name;
GO

PRINT '=== UCENICI ===';

SELECT id, ime, prezime
FROM dbo.ucenik;
GO

PRINT '=== NASTAVNICI ===';

SELECT id, ime, prezime
FROM dbo.nastavnik;
GO

PRINT '=== BROJ PODATAKA ===';

SELECT 'Ucenici' AS Objekat, COUNT(*) AS Broj
FROM dbo.ucenik
UNION ALL
SELECT 'Nastavnici', COUNT(*)
FROM dbo.nastavnik
UNION ALL
SELECT 'Ocene', COUNT(*)
FROM dbo.Ocena;
GO

PRINT 'BAZA EDNEVNIK USPESNO KREIRANA';
GO