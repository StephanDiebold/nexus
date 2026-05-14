-- ============================================================
-- Nexus – Academy Modul
-- Datenbank Schema: Star Schema (Kimball-Ansatz)
-- Version: 1.0.0
-- Erstellt für: DIEBOLD Academy / Case Study Business Intelligence
-- ============================================================

CREATE DATABASE IF NOT EXISTS nexus
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE nexus;

-- ── DIMENSIONSTABELLEN ────────────────────────────────────

CREATE TABLE IF NOT EXISTS dim_kurs (
  id_kurs       INT AUTO_INCREMENT PRIMARY KEY,
  bezeichnung   VARCHAR(100) NOT NULL,
  variante      ENUM('Classic','Hybrid','DIY','Flipped_Classroom','KI_Kurs') NOT NULL,
  format        ENUM('Praesenz','Online','Hybrid','Asynchron') NOT NULL,
  preis_euro    DECIMAL(8,2) NOT NULL,
  aktiv         TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS dim_zeit (
  id_zeit       INT AUTO_INCREMENT PRIMARY KEY,
  datum         DATE NOT NULL,
  jahr          YEAR NOT NULL,
  quartal       TINYINT NOT NULL,
  monat         TINYINT NOT NULL,
  monat_name    VARCHAR(20) NOT NULL,
  kalenderwoche TINYINT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_ihk (
  id_ihk        INT AUTO_INCREMENT PRIMARY KEY,
  bezeichnung   VARCHAR(100) NOT NULL,
  region        VARCHAR(100) NOT NULL,
  bundesland    VARCHAR(50) NOT NULL,
  plz_bereich   VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS dim_bewertung (
  id_bewertung  INT AUTO_INCREMENT PRIMARY KEY,
  quelle        ENUM('Google','Intern','IHK') NOT NULL,
  typ           ENUM('Stern','Text','Fragebogen') NOT NULL
);

-- ── FAKTENTABELLEN ────────────────────────────────────────

CREATE TABLE IF NOT EXISTS fakt_kursdurchfuehrung (
  id_durchfuehrung      INT AUTO_INCREMENT PRIMARY KEY,
  id_kurs               INT NOT NULL,
  id_zeit               INT NOT NULL,
  id_ihk                INT NOT NULL,
  id_bewertung          INT,
  umsatz_euro           DECIMAL(10,2),
  fixkosten_euro        DECIMAL(10,2),
  variable_kosten_euro  DECIMAL(10,2),
  anzahl_teilnehmer     INT,
  anzahl_bestanden      INT,
  anzahl_nicht_bestanden INT,
  bewertung_durchschnitt DECIMAL(3,2),
  anzahl_bewertungen    INT,
  erstellt_am           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_kurs)      REFERENCES dim_kurs(id_kurs),
  FOREIGN KEY (id_zeit)      REFERENCES dim_zeit(id_zeit),
  FOREIGN KEY (id_ihk)       REFERENCES dim_ihk(id_ihk),
  FOREIGN KEY (id_bewertung) REFERENCES dim_bewertung(id_bewertung)
);

CREATE TABLE IF NOT EXISTS fakt_feedback (
  id_feedback           INT AUTO_INCREMENT PRIMARY KEY,
  id_durchfuehrung      INT NOT NULL,
  zeitpunkt             ENUM('Zwischenfeedback','Abschlussfeedback') NOT NULL,
  gesamtzufriedenheit   TINYINT COMMENT '1-5',
  inhalt_verstaendlich  TINYINT COMMENT '1-5',
  tempo_angemessen      TINYINT COMMENT '1-5',
  empfehlung            TINYINT(1) COMMENT '1=Ja, 0=Nein',
  freitext              TEXT,
  erstellt_am           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_durchfuehrung) REFERENCES fakt_kursdurchfuehrung(id_durchfuehrung)
);

-- ── STAMMDATEN ────────────────────────────────────────────

INSERT INTO dim_kurs (bezeichnung, variante, format, preis_euro) VALUES
  ('AEVO Classic',           'Classic',           'Praesenz',  650.00),
  ('AEVO Hybrid',            'Hybrid',            'Hybrid',    500.00),
  ('AEVO Do it yourself',    'DIY',               'Online',    250.00),
  ('AEVO Flipped Classroom', 'Flipped_Classroom', 'Hybrid',    550.00),
  ('AEVO KI-Kurs',           'KI_Kurs',           'Asynchron',   0.00);

INSERT INTO dim_ihk (bezeichnung, region, bundesland, plz_bereich) VALUES
  ('IHK Region Stuttgart', 'Stuttgart',  'Baden-Württemberg', '70000-70999'),
  ('IHK Reutlingen',       'Reutlingen', 'Baden-Württemberg', '72700-72799'),
  ('IHK Bundesweit',       'Bundesweit', 'Deutschland',        NULL);

INSERT INTO dim_bewertung (quelle, typ) VALUES
  ('Google', 'Stern'),
  ('Google', 'Text'),
  ('Intern', 'Fragebogen'),
  ('IHK',    'Fragebogen');

-- ── VIEWS FÜR POWER BI ───────────────────────────────────

CREATE OR REPLACE VIEW v_rentabilitaet AS
SELECT
  k.variante, k.bezeichnung, k.preis_euro,
  z.jahr, z.quartal,
  f.anzahl_teilnehmer, f.umsatz_euro,
  f.fixkosten_euro, f.variable_kosten_euro,
  (f.umsatz_euro - f.fixkosten_euro - (f.variable_kosten_euro * f.anzahl_teilnehmer)) AS gewinn_euro,
  CASE
    WHEN (f.umsatz_euro - f.fixkosten_euro - (f.variable_kosten_euro * f.anzahl_teilnehmer)) >= 0
    THEN 'Rentabel' ELSE 'Nicht rentabel'
  END AS rentabilitaet
FROM fakt_kursdurchfuehrung f
JOIN dim_kurs k ON f.id_kurs = k.id_kurs
JOIN dim_zeit z ON f.id_zeit = z.id_zeit;

CREATE OR REPLACE VIEW v_pruefungserfolg AS
SELECT
  k.variante, k.bezeichnung, z.jahr, z.quartal,
  SUM(f.anzahl_teilnehmer) AS gesamt_teilnehmer,
  SUM(f.anzahl_bestanden)  AS gesamt_bestanden,
  ROUND(SUM(f.anzahl_bestanden) * 100.0 / NULLIF(SUM(f.anzahl_teilnehmer), 0), 1) AS bestehensquote_prozent
FROM fakt_kursdurchfuehrung f
JOIN dim_kurs k ON f.id_kurs = k.id_kurs
JOIN dim_zeit z ON f.id_zeit = z.id_zeit
GROUP BY k.variante, k.bezeichnung, z.jahr, z.quartal;

CREATE OR REPLACE VIEW v_buchungsentwicklung AS
SELECT
  z.jahr, z.quartal, z.monat_name, k.variante,
  COUNT(f.id_durchfuehrung) AS anzahl_kurse,
  SUM(f.anzahl_teilnehmer)  AS gesamt_teilnehmer,
  SUM(f.umsatz_euro)        AS gesamt_umsatz
FROM fakt_kursdurchfuehrung f
JOIN dim_kurs k ON f.id_kurs = k.id_kurs
JOIN dim_zeit z ON f.id_zeit = z.id_zeit
GROUP BY z.jahr, z.quartal, z.monat_name, k.variante;

CREATE OR REPLACE VIEW v_kundenzufriedenheit AS
SELECT
  z.jahr, z.quartal, k.variante,
  ROUND(AVG(f.bewertung_durchschnitt), 2) AS avg_google_bewertung,
  SUM(f.anzahl_bewertungen)               AS gesamt_google_bewertungen,
  ROUND(AVG(fb.gesamtzufriedenheit), 2)   AS avg_intern_zufriedenheit,
  COUNT(fb.id_feedback)                   AS anzahl_feedbacks
FROM fakt_kursdurchfuehrung f
JOIN dim_kurs k ON f.id_kurs = k.id_kurs
JOIN dim_zeit z ON f.id_zeit = z.id_zeit
LEFT JOIN fakt_feedback fb ON f.id_durchfuehrung = fb.id_durchfuehrung
GROUP BY z.jahr, z.quartal, k.variante;
