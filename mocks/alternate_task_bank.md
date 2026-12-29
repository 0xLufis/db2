<a id="alt-bank"></a>
# 21. Alternate task bank (INGATLANIRODA, JEGYIRODA)

`-- @tag:alt-view` · `-- @tag:alt-dml` · `-- @tag:alt-cursor` · `-- @tag:alt-dynsql` · `-- @tag:alt-package`

Single-task variants on the tables of the two real exams, about 20% harder than the originals. Every item starts from the [base setup](#alt-base-ingatlan) and is independent of the other items.

| ID | Schema | Topic | Technique | Points |
|---|---|---|---|---|
| [V1](#alt-v1) | ALT_INGATLAN | view | `LEFT JOIN` + `GROUP BY` + distinct `LISTAGG` with default | 5 |
| [V2](#alt-v2) | ALT_INGATLAN | view | analytics over detail rows, two partitions, share of group | 5 |
| [V3](#alt-v3) | ALT_INGATLAN | view | conditional aggregation cross-tab, `ROLLUP` total row | 5 |
| [V4](#alt-v4) | ALT_INGATLAN | view | latest row per group, `LAG` | 6 |
| [V5](#alt-v5) | ALT_JEGY | view | analytics over grouped rows, `RANK` / `DENSE_RANK` / `ROW_NUMBER`, percent of total | 6 |
| [V6](#alt-v6) | ALT_JEGY | view | running total, `LAG`, window frame | 5 |
| [V7](#alt-v7) | ALT_JEGY | view | top-N per group with ties | 5 |
| [V8](#alt-v8) | ALT_JEGY | view | anti-join, `WITH READ ONLY`, `WITH CHECK OPTION` | 5 |
| [D1](#alt-d1) | ALT_JEGY | DML | CTAS, `INSERT FIRST` vs `INSERT ALL` | 4 |
| [D2](#alt-d2) | ALT_INGATLAN | DML | `MERGE` update (changed rows only) + delete + insert | 6 |
| [D3](#alt-d3) | ALT_INGATLAN | DML | correlated multi-column `UPDATE` | 4 |
| [D4](#alt-d4) | ALT_JEGY | DML | CTAS with data, `DELETE` with `EXISTS` / `NOT EXISTS` | 4 |
| [C1](#alt-c1) | ALT_JEGY | cursor | cursor `FOR` loop + associative array with accumulation | 9 |
| [C2](#alt-c2) | ALT_INGATLAN | cursor | `OPEN` / `FETCH` / `CLOSE`, early exit, cleanup | 9 |
| [C3](#alt-c3) | ALT_JEGY | cursor | nested parameterised cursors | 9 |
| [C4](#alt-c4) | ALT_INGATLAN | cursor | `FOR UPDATE` + `WHERE CURRENT OF`; `BULK COLLECT LIMIT` + `FORALL` | 10 |
| [S1](#alt-s1) | ALT_INGATLAN | dynamic SQL | 4 optional filters, native dynamic SQL, fixed `USING` | 10 |
| [S2](#alt-s2) | ALT_JEGY | dynamic SQL | `DBMS_SQL`, named binds, `column_value` loop | 11 |
| [S3](#alt-s3) | ALT_INGATLAN | dynamic SQL | `DBMS_SQL` + `to_refcursor` + `BULK COLLECT`, optional `HAVING` | 11 |
| [S4](#alt-s4) | ALT_JEGY | dynamic SQL | procedure with `OUT SYS_REFCURSOR` | 9 |
| [S5](#alt-s5) | ALT_INGATLAN | dynamic SQL | whitelisted column, operator and direction | 10 |
| [S6](#alt-s6) | ALT_JEGY | dynamic SQL | dynamic `UPDATE`, `RETURNING BULK COLLECT INTO`, `SQL%ROWCOUNT` | 10 |
| [S7](#alt-s7) | ALT_INGATLAN | dynamic SQL | dynamic DDL through `user_tables`, `INSERT … SELECT` with binds | 11 |
| [S8](#alt-s8) | ALT_JEGY | dynamic SQL | dynamic PL/SQL block with `OUT` binds, IN-list as bound collection | 11 |
| [P1](#alt-p1) | ALT_INGATLAN | package | guard trigger on `UPDATE OF` columns, package flag | 11 |
| [P2](#alt-p2) | ALT_JEGY | package | autonomous call log for OK and ERROR | 11 |
| [P3](#alt-p3) | ALT_JEGY | package | `FOR UPDATE NOWAIT`, named ORA-00054, two sessions | 12 |

Outputs come from SQL\*Plus with the settings below; column widths are trimmed.

```text
SET SERVEROUTPUT ON FORMAT WRAPPED
SET FEEDBACK OFF NULL (null)
ALTER SESSION SET nls_date_format = 'YYYY-MM-DD';
```

### Base setup

<a id="alt-base-ingatlan"></a>
<details>
<summary><b>ALT_INGATLAN (pót ZH tables)</b></summary>

```sql
-- @tag:alt-base  schema   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'ALT_INGATLAN';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER alt_ingatlan CASCADE';
  END IF;
END;
/
CREATE USER alt_ingatlan IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO alt_ingatlan;
```

```sql
-- @tag:alt-base  tables, constraints, ids   (as ALT_INGATLAN)
CREATE TABLE ingatlan (
  ingatlan_id     NUMBER         NOT NULL,
  helyrajzi_szam  VARCHAR2(20)   NOT NULL,
  telepules       VARCHAR2(50)   NOT NULL,
  energia_kod     CHAR(1)        NOT NULL,
  alapterulet     NUMBER(6,2)    NOT NULL
);
CREATE TABLE ugynok (
  ugynok_id    NUMBER         NOT NULL,
  ugynok_nev   VARCHAR2(100)  NOT NULL,
  telefonszam  VARCHAR2(20)   NOT NULL,
  szakterulet  VARCHAR2(50)   NOT NULL,
  alapber      NUMBER         NOT NULL
);
CREATE TABLE megbizas (
  megbizas_id  NUMBER         NOT NULL,
  ingatlan_id  NUMBER         NOT NULL,
  ugynok_id    NUMBER         NOT NULL,
  leiras       VARCHAR2(500),
  statusz      VARCHAR2(20)   NOT NULL,
  iranyar      NUMBER         NOT NULL,
  hatarido     DATE           NOT NULL
);

ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_ingatlan_id_pk    PRIMARY KEY (ingatlan_id);
ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_helyrajzi_szam_uk UNIQUE (helyrajzi_szam);
ALTER TABLE ingatlan ADD CONSTRAINT ingatlan_alapterulet_ck    CHECK (alapterulet > 0);
ALTER TABLE ugynok   ADD CONSTRAINT ugynok_ugynok_id_pk        PRIMARY KEY (ugynok_id);
ALTER TABLE ugynok   ADD CONSTRAINT ugynok_telefonszam_uk      UNIQUE (telefonszam);
ALTER TABLE ugynok   ADD CONSTRAINT ugynok_alapber_ck          CHECK (alapber > 0);
ALTER TABLE ugynok   ADD CONSTRAINT ugynok_ugynok_nev_ck       CHECK (LENGTH(ugynok_nev) >= 8);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_megbizas_id_pk    PRIMARY KEY (megbizas_id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_ingatlan_id_fk    FOREIGN KEY (ingatlan_id) REFERENCES ingatlan(ingatlan_id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_ugynok_id_fk      FOREIGN KEY (ugynok_id)   REFERENCES ugynok(ugynok_id);
ALTER TABLE megbizas ADD CONSTRAINT megbizas_iranyar_ck        CHECK (iranyar > 0);

CREATE SEQUENCE ingatlan_seq START WITH 10100 NOCACHE;
CREATE SEQUENCE ugynok_seq   START WITH 200   NOCACHE;
CREATE SEQUENCE megbizas_seq START WITH 1     NOCACHE;

CREATE OR REPLACE TRIGGER ingatlan_bi_trg
  BEFORE INSERT ON ingatlan FOR EACH ROW WHEN (new.ingatlan_id IS NULL)
BEGIN
  :new.ingatlan_id := ingatlan_seq.NEXTVAL;
END;
/
CREATE OR REPLACE TRIGGER ugynok_bi_trg
  BEFORE INSERT ON ugynok FOR EACH ROW WHEN (new.ugynok_id IS NULL)
BEGIN
  :new.ugynok_id := ugynok_seq.NEXTVAL;
END;
/
CREATE OR REPLACE TRIGGER megbizas_bi_trg
  BEFORE INSERT ON megbizas FOR EACH ROW WHEN (new.megbizas_id IS NULL)
BEGIN
  :new.megbizas_id := megbizas_seq.NEXTVAL;
END;
/
```

Run [`ZH_POT/potzh_insert.sql`](../ZH_POT/potzh_insert.sql) unmodified, then `COMMIT;`.

```sql
-- @tag:alt-base  test
SELECT m.megbizas_id AS id, i.helyrajzi_szam, i.telepules, u.ugynok_id, u.ugynok_nev, u.szakterulet
      ,m.statusz, m.iranyar, m.hatarido
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id   = u.ugynok_id
       LEFT JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id
ORDER  BY m.megbizas_id;
```

```text
         ID HELYRAJZI_SZAM TELEPULES UGYNOK_ID UGYNOK_NEV     SZAKTERULET STATUSZ           IRANYAR HATARIDO
----------- -------------- --------- --------- -------------- ----------- ------------- ----------- ----------
          1 1452/3         Pécs            200 Kovács Gergely Lakossági   AKTIV            78000000 2027-02-15
          2 8820/12        Budapest        201 Szabó Eszter   Üzleti      ELADVA           48000000 2026-11-20
          3 310/4          Győr            200 Kovács Gergely Lakossági   AKTIV            92000000 2027-04-10
          4 994/1          Szeged          202 Tóth Barnabás  Lakossági   FELFUGGESZTVE    32000000 2027-01-30
          5 1452/3         Pécs            201 Szabó Eszter   Üzleti      TERVEZETT        52000000 2027-05-01
(null)      (null)         (null)          203 Horváth Lilla  Ipari       (null)        (null)      (null)
```

</details>

<a id="alt-base-jegy"></a>
<details>
<summary><b>ALT_JEGY (pótpót ZH tables)</b></summary>

```sql
-- @tag:alt-base  schema   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'ALT_JEGY';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER alt_jegy CASCADE';
  END IF;
END;
/
CREATE USER alt_jegy IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO alt_jegy;
```

```sql
-- @tag:alt-base  tables, constraints, ids   (as ALT_JEGY)
CREATE TABLE latogato (
  latogato_id  NUMBER         NOT NULL,
  nev          VARCHAR2(100)  NOT NULL,
  email        VARCHAR2(150)  NOT NULL,
  telefonszam  VARCHAR2(20)   NOT NULL,
  tagsag_kod   CHAR(1)        NOT NULL
);
CREATE TABLE esemeny (
  esemeny_id     NUMBER         NOT NULL,
  esemeny_nev    VARCHAR2(100)  NOT NULL,
  kategoria      VARCHAR2(50)   NOT NULL,
  helyszin       VARCHAR2(100)  NOT NULL,
  jegy_ar        NUMBER         NOT NULL,
  szabad_hely    NUMBER         NOT NULL,
  esemeny_datum  DATE           NOT NULL
);
CREATE TABLE foglalas (
  foglalas_id     NUMBER        NOT NULL,
  latogato_id     NUMBER        NOT NULL,
  esemeny_id      NUMBER        NOT NULL,
  darabszam       NUMBER        NOT NULL,
  vegosszeg       NUMBER        NOT NULL,
  statusz         VARCHAR2(20)  NOT NULL,
  foglalas_datum  DATE          NOT NULL
);

ALTER TABLE latogato ADD CONSTRAINT latogato_latogato_id_pk PRIMARY KEY (latogato_id);
ALTER TABLE latogato ADD CONSTRAINT latogato_email_uk       UNIQUE (email);
ALTER TABLE esemeny  ADD CONSTRAINT esemeny_esemeny_id_pk   PRIMARY KEY (esemeny_id);
ALTER TABLE esemeny  ADD CONSTRAINT esemeny_jegy_ar_ck      CHECK (jegy_ar > 0);
ALTER TABLE esemeny  ADD CONSTRAINT esemeny_szabad_hely_ck  CHECK (szabad_hely >= 0);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_foglalas_id_pk PRIMARY KEY (foglalas_id);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_latogato_id_fk FOREIGN KEY (latogato_id) REFERENCES latogato(latogato_id);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_esemeny_id_fk  FOREIGN KEY (esemeny_id)  REFERENCES esemeny(esemeny_id);

CREATE SEQUENCE latogato_seq START WITH 12500 NOCACHE;
CREATE SEQUENCE esemeny_seq  START WITH 2000  NOCACHE;
CREATE SEQUENCE foglalas_seq START WITH 1000  NOCACHE;

CREATE OR REPLACE TRIGGER latogato_bi_trg
  BEFORE INSERT ON latogato FOR EACH ROW WHEN (new.latogato_id IS NULL)
BEGIN
  :new.latogato_id := latogato_seq.NEXTVAL;
END;
/
CREATE OR REPLACE TRIGGER esemeny_bi_trg
  BEFORE INSERT ON esemeny FOR EACH ROW WHEN (new.esemeny_id IS NULL)
BEGIN
  :new.esemeny_id := esemeny_seq.NEXTVAL;
END;
/
CREATE OR REPLACE TRIGGER foglalas_bi_trg
  BEFORE INSERT ON foglalas FOR EACH ROW WHEN (new.foglalas_id IS NULL)
BEGIN
  :new.foglalas_id := foglalas_seq.NEXTVAL;
END;
/
```

Run [`ZH_POT/potpotzh_insert.sql`](../ZH_POT/potpotzh_insert.sql) unmodified, then `COMMIT;`.

```sql
-- @tag:alt-base  test
SELECT e.esemeny_id, e.esemeny_nev, e.kategoria, e.jegy_ar, e.szabad_hely AS hely, f.foglalas_id AS fogl_id
      ,l.latogato_id AS lat_id, l.nev, f.darabszam AS db, f.vegosszeg, f.statusz, f.foglalas_datum
FROM   esemeny e
       LEFT JOIN foglalas f ON f.esemeny_id  = e.esemeny_id
       LEFT JOIN latogato l ON l.latogato_id = f.latogato_id
ORDER  BY e.esemeny_id, f.foglalas_id;
```

```text
ESEMENY_ID ESEMENY_NEV         KATEGORIA JEGY_AR HELY     FOGL_ID      LAT_ID NEV                   DB   VEGOSSZEG STATUSZ FOGLALAS_D
---------- ------------------- --------- ------- ---- ----------- ----------- ------------ ----------- ----------- ------- ----------
      2000 Tavaszi Szimfónia   Koncert     15000   10        1000       12500 Kovács Anna            2       30000 UJ      2026-12-01
      2000 Tavaszi Szimfónia   Koncert     15000   10        1002       12501 Nagy Péter             1       15000 UJ      2026-12-03
      2001 Hamlet              Színház      8500    3        1003       12501 Nagy Péter             2       17000 TOROLT  2026-12-04
      2001 Hamlet              Színház      8500    3        1004       12504 Varga Réka             4       34000 FIZETVE 2026-12-05
      2002 Jazz Est            Koncert     12000   20        1001       12500 Kovács Anna            3       36000 FIZETVE 2026-12-02
      2003 Modern Fotóművészet Kiállítás    4500   50 (null)      (null)      (null)       (null)      (null)      (null)  (null)
      2004 Stand-up Gála       Humor        9000    0        1005       12502 Szabó Eszter           4       36000 TOROLT  2026-12-06
```

Visitor 12503 (Tóth Gábor) has no booking.

</details>

### Views

<a id="alt-v1"></a>
#### V1 — `vw_ugynok_portfolio` (ALT_INGATLAN, 5 pont)

Készíts egy `vw_ugynok_portfolio` nevű nézetet, amely ügynökönként csoportosítva kilistázza az összes ügynököt – azokat is, akikhez még egyetlen megbízás sem tartozik. A nézetben jelenjenek meg az alábbi oszlopok:

- az ügynök neve és szakterülete,
- a megbízások darabszáma, ezen belül az `'AKTIV'` státuszúak darabszáma (ha nincs, 0),
- a megbízások irányárainak összege (ha nincs megbízás, 0),
- az érintett települések nevei pontosvesszővel és szóközzel (`'; '`) elválasztva, ABC sorrendben, **minden település csak egyszer** (ha nincs megbízás, `'Nincs ingatlan'`).

<details>
<summary><b>Solution V1</b></summary>

```sql
-- @tag:alt-view  V1
CREATE OR REPLACE VIEW vw_ugynok_portfolio AS
SELECT s.ugynok_nev
      ,s.szakterulet
      ,COUNT(s.megbizas_id)                             AS megbizas_db
      ,COUNT(CASE WHEN s.statusz = 'AKTIV' THEN 1 END)  AS aktiv_db
      ,NVL(SUM(s.iranyar), 0)                           AS ossz_iranyar
      ,NVL(LISTAGG(CASE WHEN s.rn = 1 THEN s.telepules END, '; ')
             WITHIN GROUP (ORDER BY s.telepules), 'Nincs ingatlan') AS telepulesek
FROM   (SELECT u.ugynok_id
              ,u.ugynok_nev
              ,u.szakterulet
              ,m.megbizas_id
              ,m.statusz
              ,m.iranyar
              ,i.telepules
              ,ROW_NUMBER() OVER (PARTITION BY u.ugynok_id, i.telepules
                                  ORDER BY m.megbizas_id) AS rn
        FROM   ugynok u
               LEFT JOIN megbizas m ON m.ugynok_id   = u.ugynok_id
               LEFT JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id) s
GROUP  BY s.ugynok_id, s.ugynok_nev, s.szakterulet;
```

```sql
-- @tag:alt-view  V1 test   (a second Pécs assignment for Kovács must not repeat the town)
INSERT INTO megbizas (ingatlan_id, ugynok_id, statusz, iranyar, hatarido)
VALUES (10100, 200, 'TERVEZETT', 10000000, DATE '2027-06-01');
SELECT * FROM vw_ugynok_portfolio ORDER BY ugynok_nev;
ROLLBACK;
```

```text
UGYNOK_NEV     SZAKTERULET MEGBIZAS_DB AKTIV_DB OSSZ_IRANYAR TELEPULESEK
-------------- ----------- ----------- -------- ------------ --------------
Horváth Lilla  Ipari                 0        0            0 Nincs ingatlan
Kovács Gergely Lakossági             3        2    180000000 Győr; Pécs
Szabó Eszter   Üzleti                2        0    100000000 Budapest; Pécs
Tóth Barnabás  Lakossági             1        0     32000000 Szeged
```

- 11g has no `LISTAGG(DISTINCT …)`. `LISTAGG` skips NULL, so blanking the repeated rows (`rn > 1`) is enough and the counts stay correct; a `SELECT DISTINCT` agent–town subquery would lose the assignments to be counted.
- Default (binary) sorting puts accented initials after `z`. For a real Hungarian order: `WITHIN GROUP (ORDER BY NLSSORT(s.telepules, 'NLS_SORT=HUNGARIAN'))`.

</details>

<a id="alt-v2"></a>
#### V2 — `vw_megbizas_arany` (ALT_INGATLAN, 5 pont)

Készíts egy `vw_megbizas_arany` nevű nézetet, amely kilistázza az összes ügynököt a megbízásaival együtt – azokat is, akikhez nem tartozik megbízás. A nézetben jelenjenek meg az alábbi oszlopok:

- ügynök neve, szakterülete, helyrajzi szám (`'Nincs ingatlan'`, ha nincs), irányár (0, ha nincs),
- minden sor mellett az adott **ügynök** megbízásainak darabszáma,
- minden sor mellett az adott **szakterülethez** tartozó megbízások irányárainak összege,
- a megbízás irányárának aránya a szakterület összegéhez képest, százalékban, 1 tizedesjegyre kerekítve (0, ha a szakterületnek nincs megbízása),
- szakterületenként a sorok sorszáma irányár szerint csökkenő sorrendben.

A megoldásban GROUP BY nem használható.

<details>
<summary><b>Solution V2</b></summary>

```sql
-- @tag:alt-view  V2
CREATE OR REPLACE VIEW vw_megbizas_arany AS
SELECT u.ugynok_nev
      ,u.szakterulet
      ,NVL(i.helyrajzi_szam, 'Nincs ingatlan')                          AS helyrajzi_szam
      ,NVL(m.iranyar, 0)                                                AS iranyar
      ,COUNT(m.megbizas_id)    OVER (PARTITION BY u.ugynok_id)          AS ugynok_db
      ,NVL(SUM(m.iranyar)      OVER (PARTITION BY u.szakterulet), 0)    AS szakterulet_ossz
      ,NVL(ROUND(100 * RATIO_TO_REPORT(m.iranyar)
                               OVER (PARTITION BY u.szakterulet), 1), 0) AS szazalek
      ,ROW_NUMBER() OVER (PARTITION BY u.szakterulet
                          ORDER BY m.iranyar DESC NULLS LAST, m.megbizas_id) AS sorszam
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id   = u.ugynok_id
       LEFT JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id;
```

```sql
-- @tag:alt-view  V2 test
SELECT * FROM vw_megbizas_arany ORDER BY szakterulet, sorszam;
```

```text
UGYNOK_NEV     SZAKTERULET HELYRAJZI_SZAM  IRANYAR UGYNOK_DB SZAKTERULET_OSSZ SZAZALEK SORSZAM
-------------- ----------- -------------- -------- --------- ---------------- -------- -------
Horváth Lilla  Ipari       Nincs ingatlan        0         0                0        0       1
Kovács Gergely Lakossági   310/4          92000000         2        202000000     45.5       1
Kovács Gergely Lakossági   1452/3         78000000         2        202000000     38.6       2
Tóth Barnabás  Lakossági   994/1          32000000         1        202000000     15.8       3
Szabó Eszter   Üzleti      1452/3         52000000         2        100000000       52       1
Szabó Eszter   Üzleti      8820/12        48000000         2        100000000       48       2
```

- `COUNT(*) OVER (…)` would give 1 for Horváth Lilla: the outer join produces one row. Count a column of the optional table.
- `ORDER BY … DESC` sorts NULL first; without `NULLS LAST` an agent without assignment gets number 1 inside a populated specialisation.

</details>

<a id="alt-v3"></a>
#### V3 — `vw_szakterulet_kereszttabla` (ALT_INGATLAN, 5 pont)

Készíts egy `vw_szakterulet_kereszttabla` nevű nézetet, amely szakterületenként egy sort tartalmaz (megbízás nélküli szakterület is jelenjen meg). Oszlopok: szakterület; ügynökök száma; az `'AKTIV'`, `'ELADVA'` és `'FELFUGGESZTVE'` státuszú megbízások darabszáma külön oszlopokban; az egyéb státuszúak darabszáma; az irányárak összege (0, ha nincs). A nézet utolsó soraként jelenjen meg egy `'ÖSSZESEN'` feliratú összesítő sor. UNION / UNION ALL nem használható. A sorrend biztosításához a nézet tartalmazhat egy segédoszlopot.

<details>
<summary><b>Solution V3</b></summary>

```sql
-- @tag:alt-view  V3
CREATE OR REPLACE VIEW vw_szakterulet_kereszttabla AS
SELECT GROUPING(u.szakterulet)                                 AS osszesito
      ,DECODE(GROUPING(u.szakterulet), 1, 'ÖSSZESEN', u.szakterulet) AS szakterulet
      ,COUNT(DISTINCT u.ugynok_id)                             AS ugynok_db
      ,COUNT(CASE WHEN m.statusz = 'AKTIV'         THEN 1 END) AS aktiv
      ,COUNT(CASE WHEN m.statusz = 'ELADVA'        THEN 1 END) AS eladva
      ,COUNT(CASE WHEN m.statusz = 'FELFUGGESZTVE' THEN 1 END) AS felfuggesztve
      ,COUNT(CASE WHEN m.statusz NOT IN ('AKTIV', 'ELADVA', 'FELFUGGESZTVE') THEN 1 END) AS egyeb
      ,NVL(SUM(m.iranyar), 0)                                  AS ossz_iranyar
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id = u.ugynok_id
GROUP  BY ROLLUP (u.szakterulet);
```

```sql
-- @tag:alt-view  V3 test
SELECT * FROM vw_szakterulet_kereszttabla ORDER BY osszesito, szakterulet;
```

```text
OSSZESITO SZAKTERULET UGYNOK_DB AKTIV ELADVA FELFUGGESZTVE EGYEB OSSZ_IRANYAR
--------- ----------- --------- ----- ------ ------------- ----- ------------
        0 Ipari               1     0      0             0     0            0
        0 Lakossági           2     2      0             1     0    202000000
        0 Üzleti              1     0      1             0     1    100000000
        1 ÖSSZESEN            4     2      1             1     1    302000000
```

- `COUNT(u.ugynok_id)` counts joined rows (Kovács twice); the number of agents needs `DISTINCT`.
- Identify the total row with `GROUPING()`, not with `NVL(szakterulet, 'ÖSSZESEN')`: a NULL group value would be labelled as total too.

</details>

<a id="alt-v4"></a>
#### V4 — `vw_ingatlan_utolso_megbizas` (ALT_INGATLAN, 6 pont)

Készíts egy `vw_ingatlan_utolso_megbizas` nevű nézetet, amely minden ingatlant pontosan egyszer jelenít meg – azt is, amelyre még nem érkezett megbízás. Oszlopok:

- helyrajzi szám, település, az ingatlanhoz tartozó megbízások száma,
- a **legkésőbbi határidejű** megbízás státusza (`'Nincs megbízás'`, ha nincs), ügynökének neve (`'-'`, ha nincs), határideje és irányára; azonos határidő esetén a nagyobb azonosítójú számít,
- az irányár változása az ugyanahhoz az ingatlanhoz tartozó, időben előző megbízáshoz képest (NULL, ha nincs előző).

<details>
<summary><b>Solution V4</b></summary>

```sql
-- @tag:alt-view  V4
CREATE OR REPLACE VIEW vw_ingatlan_utolso_megbizas AS
SELECT i.helyrajzi_szam
      ,i.telepules
      ,NVL(m.db, 0)                     AS megbizas_db
      ,NVL(m.statusz, 'Nincs megbízás') AS statusz
      ,NVL(u.ugynok_nev, '-')           AS ugynok_nev
      ,m.hatarido
      ,m.iranyar
      ,m.iranyar - m.elozo_iranyar      AS valtozas
FROM   ingatlan i
       LEFT JOIN (SELECT t.ingatlan_id
                        ,t.ugynok_id
                        ,t.statusz
                        ,t.hatarido
                        ,t.iranyar
                        ,COUNT(*)       OVER (PARTITION BY t.ingatlan_id) AS db
                        ,LAG(t.iranyar) OVER (PARTITION BY t.ingatlan_id
                                              ORDER BY t.hatarido, t.megbizas_id) AS elozo_iranyar
                        ,ROW_NUMBER()   OVER (PARTITION BY t.ingatlan_id
                                              ORDER BY t.hatarido DESC, t.megbizas_id DESC) AS rn
                  FROM   megbizas t) m
              ON m.ingatlan_id = i.ingatlan_id AND m.rn = 1
       LEFT JOIN ugynok u ON u.ugynok_id = m.ugynok_id;
```

```sql
-- @tag:alt-view  V4 test   (one extra property without assignment)
INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet) VALUES ('77/7', 'Siófok', 'A', 40);
SELECT * FROM vw_ingatlan_utolso_megbizas ORDER BY helyrajzi_szam;
ROLLBACK;
```

```text
HELYRAJZI_SZAM TELEPULES MEGBIZAS_DB STATUSZ        UGYNOK_NEV     HATARIDO       IRANYAR    VALTOZAS
-------------- --------- ----------- -------------- -------------- ---------- ----------- -----------
1452/3         Pécs                2 TERVEZETT      Szabó Eszter   2027-05-01    52000000   -26000000
310/4          Győr                1 AKTIV          Kovács Gergely 2027-04-10    92000000 (null)
77/7           Siófok              0 Nincs megbízás -              (null)     (null)      (null)
8820/12        Budapest            1 ELADVA         Szabó Eszter   2026-11-20    48000000 (null)
994/1          Szeged              1 FELFUGGESZTVE  Tóth Barnabás  2027-01-30    32000000 (null)
```

- `m.rn = 1` belongs in the `ON` clause (or an outer `NVL(m.rn, 1) = 1`); in `WHERE` it turns the outer join into an inner join.
- `LAG` must be computed in the same subquery as `ROW_NUMBER`: after filtering to `rn = 1` there is no previous row left to look at.

</details>

<a id="alt-v5"></a>
#### V5 — `vw_esemeny_rangsor` (ALT_JEGY, 6 pont)

Készíts egy `vw_esemeny_rangsor` nevű nézetet, amely eseményenként csoportosítva kilistázza az összes eseményt – azokat is, amelyekre még nem érkezett foglalás. A `'TOROLT'` státuszú foglalásokat ne vedd figyelembe. Oszlopok:

- az esemény neve, kategóriája, az eladott jegyek száma (0, ha nincs), a bevétel (0, ha nincs),
- az esemény helyezése az eladott jegyek száma szerint csökkenően háromféleképpen: holtverseny után kihagyással, holtverseny után kihagyás nélkül, valamint folyamatos sorszámként (holtverseny esetén a nagyobb bevételű kerüljön előre, azon belül a kisebb azonosítójú),
- a bevétel aránya a kategória bevételéhez és az összes bevételhez képest, százalékban, 1 tizedesjegyre kerekítve (0, ha a viszonyítási alap 0).

<details>
<summary><b>Solution V5</b></summary>

```sql
-- @tag:alt-view  V5
CREATE OR REPLACE VIEW vw_esemeny_rangsor AS
SELECT s.esemeny_nev
      ,s.kategoria
      ,s.jegy_db
      ,s.bevetel
      ,RANK()       OVER (ORDER BY s.jegy_db DESC) AS hely_rank
      ,DENSE_RANK() OVER (ORDER BY s.jegy_db DESC) AS hely_dense
      ,ROW_NUMBER() OVER (ORDER BY s.jegy_db DESC, s.bevetel DESC, s.esemeny_id) AS sorszam
      ,NVL(ROUND(100 * RATIO_TO_REPORT(s.bevetel) OVER (PARTITION BY s.kategoria), 1), 0) AS kat_szazalek
      ,NVL(ROUND(100 * RATIO_TO_REPORT(s.bevetel) OVER (), 1), 0)                         AS ossz_szazalek
FROM   (SELECT e.esemeny_id
              ,e.esemeny_nev
              ,e.kategoria
              ,NVL(SUM(f.darabszam), 0) AS jegy_db
              ,NVL(SUM(f.vegosszeg), 0) AS bevetel
        FROM   esemeny e
               LEFT JOIN foglalas f ON f.esemeny_id = e.esemeny_id AND f.statusz <> 'TOROLT'
        GROUP  BY e.esemeny_id, e.esemeny_nev, e.kategoria) s;
```

```sql
-- @tag:alt-view  V5 test
SELECT * FROM vw_esemeny_rangsor ORDER BY sorszam;
```

```text
ESEMENY_NEV         KATEGORIA JEGY_DB BEVETEL HELY_RANK HELY_DENSE SORSZAM KAT_SZAZALEK OSSZ_SZAZALEK
------------------- --------- ------- ------- --------- ---------- ------- ------------ -------------
Hamlet              Színház         4   34000         1          1       1          100          29.6
Tavaszi Szimfónia   Koncert         3   45000         2          2       2         55.6          39.1
Jazz Est            Koncert         3   36000         2          2       3         44.4          31.3
Modern Fotóművészet Kiállítás       0       0         4          3       4            0             0
Stand-up Gála       Humor           0       0         4          3       5            0             0
```

- The status filter goes in the `ON` clause. In `WHERE` it removes Modern Fotóművészet (no booking) and Stand-up Gála (only cancelled).
- `RATIO_TO_REPORT` returns NULL when the group sum is 0, it does not raise ORA-01476; a hand-written `100 * x / SUM(x) OVER (…)` needs `NULLIF(…, 0)`.

</details>

<a id="alt-v6"></a>
#### V6 — `vw_foglalas_gongyolt` (ALT_JEGY, 5 pont)

Készíts egy `vw_foglalas_gongyolt` nevű nézetet a nem `'TOROLT'` státuszú foglalásokról. Oszlopok: a látogató neve, a foglalás dátuma, a végösszeg; a látogató költéseinek göngyölt összege a foglalás dátuma (azon belül azonosító) szerint; a látogató előző foglalásának végösszege (0, ha nincs); az előző foglalás óta eltelt napok száma (NULL, ha nincs előző); valamint az összes látogató foglalásainak göngyölt összege. Azonos napon történt foglalások esetén is soronként növekedjen a göngyölt összeg.

<details>
<summary><b>Solution V6</b></summary>

```sql
-- @tag:alt-view  V6
CREATE OR REPLACE VIEW vw_foglalas_gongyolt AS
SELECT l.nev
      ,f.foglalas_datum
      ,f.vegosszeg
      ,SUM(f.vegosszeg)          OVER (PARTITION BY f.latogato_id
                                       ORDER BY f.foglalas_datum, f.foglalas_id
                                       ROWS UNBOUNDED PRECEDING)            AS latogato_gongyolt
      ,LAG(f.vegosszeg, 1, 0)    OVER (PARTITION BY f.latogato_id
                                       ORDER BY f.foglalas_datum, f.foglalas_id) AS elozo_osszeg
      ,f.foglalas_datum
       - LAG(f.foglalas_datum)   OVER (PARTITION BY f.latogato_id
                                       ORDER BY f.foglalas_datum, f.foglalas_id) AS eltelt_nap
      ,SUM(f.vegosszeg)          OVER (ORDER BY f.foglalas_datum, f.foglalas_id
                                       ROWS UNBOUNDED PRECEDING)            AS teljes_gongyolt
FROM   foglalas f
       JOIN latogato l ON l.latogato_id = f.latogato_id
WHERE  f.statusz <> 'TOROLT';
```

```sql
-- @tag:alt-view  V6 test   (two extra bookings of Kovács on the same day)
INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12500, 2003, 1, 4500, 'UJ', DATE '2026-12-10');
INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12500, 2003, 2, 9000, 'UJ', DATE '2026-12-10');
SELECT * FROM vw_foglalas_gongyolt ORDER BY teljes_gongyolt;
ROLLBACK;
```

```text
NEV         FOGLALAS_D VEGOSSZEG LATOGATO_GONGYOLT ELOZO_OSSZEG  ELTELT_NAP TELJES_GONGYOLT
----------- ---------- --------- ----------------- ------------ ----------- ---------------
Kovács Anna 2026-12-01     30000             30000            0 (null)                30000
Kovács Anna 2026-12-02     36000             66000        30000           1           66000
Nagy Péter  2026-12-03     15000             15000            0 (null)                81000
Varga Réka  2026-12-05     34000             34000            0 (null)               115000
Kovács Anna 2026-12-10      4500             70500        36000           8          119500
Kovács Anna 2026-12-10      9000             79500         4500           0          128500
```

- With `ORDER BY f.foglalas_datum` alone the default frame is `RANGE`: both rows of 2026-12-10 would show 79500. A unique sort key or `ROWS` prevents it.
- `ORDER BY` inside `OVER` does not order the result; the final `SELECT` needs its own `ORDER BY`.

</details>

<a id="alt-v7"></a>
#### V7 — `vw_kategoria_top2` (ALT_JEGY, 5 pont)

Készíts egy `vw_kategoria_top2` nevű nézetet, amely kategóriánként a két legnagyobb végösszegű, nem `'TOROLT'` státuszú foglalást listázza; ha a második helyen holtverseny van, minden érintett foglalás jelenjen meg. Oszlopok: kategória, helyezés, látogató neve, esemény neve, végösszeg, valamint a foglalás aránya a **kategória összes** (nem csak a listázott) nem törölt foglalásának végösszegéhez képest, százalékban, 1 tizedesjegyre kerekítve.

<details>
<summary><b>Solution V7</b></summary>

```sql
-- @tag:alt-view  V7
CREATE OR REPLACE VIEW vw_kategoria_top2 AS
SELECT s.kategoria, s.helyezes, s.nev, s.esemeny_nev, s.vegosszeg, s.szazalek
FROM   (SELECT e.kategoria
              ,l.nev
              ,e.esemeny_nev
              ,f.vegosszeg
              ,RANK() OVER (PARTITION BY e.kategoria ORDER BY f.vegosszeg DESC) AS helyezes
              ,ROUND(100 * RATIO_TO_REPORT(f.vegosszeg) OVER (PARTITION BY e.kategoria), 1) AS szazalek
        FROM   foglalas f
               JOIN esemeny  e ON e.esemeny_id  = f.esemeny_id
               JOIN latogato l ON l.latogato_id = f.latogato_id
        WHERE  f.statusz <> 'TOROLT') s
WHERE  s.helyezes <= 2;
```

```sql
-- @tag:alt-view  V7 test   (base data, then a tie on the second place)
SELECT * FROM vw_kategoria_top2 ORDER BY kategoria, helyezes, nev;
INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12503, 2000, 2, 30000, 'UJ', DATE '2026-12-10');
SELECT * FROM vw_kategoria_top2 ORDER BY kategoria, helyezes, nev;
ROLLBACK;
```

```text
KATEGORIA HELYEZES NEV         ESEMENY_NEV       VEGOSSZEG SZAZALEK
--------- -------- ----------- ----------------- --------- --------
Koncert          1 Kovács Anna Jazz Est              36000     44.4
Koncert          2 Kovács Anna Tavaszi Szimfónia     30000       37
Színház          1 Varga Réka  Hamlet                34000      100

KATEGORIA HELYEZES NEV         ESEMENY_NEV       VEGOSSZEG SZAZALEK
--------- -------- ----------- ----------------- --------- --------
Koncert          1 Kovács Anna Jazz Est              36000     32.4
Koncert          2 Kovács Anna Tavaszi Szimfónia     30000       27
Koncert          2 Tóth Gábor  Tavaszi Szimfónia     30000       27
Színház          1 Varga Réka  Hamlet                34000      100
```

- An analytic function is not allowed in `WHERE` (ORA-30483), hence the inline view. `WHERE ROWNUM <= 2` limits the whole result, not each category.
- `ROW_NUMBER` would drop one of the tied rows; `DENSE_RANK <= 2` returns the two highest *amounts*, which can be more than two rows even with a tie on the first place.

</details>

<a id="alt-v8"></a>
#### V8 — `vw_inaktiv_latogato`, `vw_uj_foglalas` (ALT_JEGY, 5 pont)

Készíts két nézetet:

- `vw_inaktiv_latogato`: azok a látogatók (azonosító, név, e-mail), akiknek egyetlen nem `'TOROLT'` státuszú foglalásuk sincs, valamint a törölt foglalásaik darabszáma. A nézeten keresztül semmilyen módosítás ne legyen végrehajtható.
- `vw_uj_foglalas`: az `'UJ'` státuszú foglalások összes oszlopa. A nézeten keresztül a foglalás módosítható, de csak úgy, hogy a sor a módosítás után is a nézet része maradjon; a megszorításnak beszédes neve legyen.

<details>
<summary><b>Solution V8</b></summary>

```sql
-- @tag:alt-view  V8
CREATE OR REPLACE VIEW vw_inaktiv_latogato AS
SELECT l.latogato_id
      ,l.nev
      ,l.email
      ,(SELECT COUNT(*) FROM foglalas t WHERE t.latogato_id = l.latogato_id) AS torolt_db
FROM   latogato l
WHERE  NOT EXISTS (SELECT 1
                   FROM   foglalas f
                   WHERE  f.latogato_id = l.latogato_id
                   AND    f.statusz <> 'TOROLT')
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_uj_foglalas AS
SELECT f.foglalas_id, f.latogato_id, f.esemeny_id, f.darabszam, f.vegosszeg, f.statusz, f.foglalas_datum
FROM   foglalas f
WHERE  f.statusz = 'UJ'
WITH CHECK OPTION CONSTRAINT vw_uj_foglalas_statusz_ck;
```

```sql
-- @tag:alt-view  V8 test
SELECT * FROM vw_inaktiv_latogato ORDER BY latogato_id;
BEGIN
  UPDATE vw_uj_foglalas SET darabszam = 3, vegosszeg = 45000 WHERE foglalas_id = 1000;
  dbms_output.put_line('1. módosított sorok: ' || SQL%ROWCOUNT);
  UPDATE vw_uj_foglalas SET darabszam = 9 WHERE foglalas_id = 1001;
  dbms_output.put_line('2. módosított sorok: ' || SQL%ROWCOUNT);
  BEGIN
    UPDATE vw_uj_foglalas SET statusz = 'FIZETVE' WHERE foglalas_id = 1000;
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('3. ' || SQLERRM);
  END;
  BEGIN
    EXECUTE IMMEDIATE 'DELETE FROM vw_inaktiv_latogato WHERE latogato_id = 12503';
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('4. ' || SQLERRM);
  END;
  ROLLBACK;
END;
/
```

```text
LATOGATO_ID NEV          EMAIL                TOROLT_DB
----------- ------------ -------------------- ---------
      12502 Szabó Eszter szabo.eszter@mail.hu         1
      12503 Tóth Gábor   toth.gabor@mail.hu           0

1. módosított sorok: 1
2. módosított sorok: 0
3. ORA-01402: view WITH CHECK OPTION where-clause violation
4. ORA-42399: cannot perform a DML operation on a read-only view
```

- `NOT IN (SELECT latogato_id …)` returns no rows at all if the subquery yields a single NULL; `NOT EXISTS` is safe.
- Without `WITH CHECK OPTION` update 3 succeeds and the row silently leaves the view. Update 2 is not an error: a `FIZETVE` row is not visible through the view.

</details>

### Set-based DML

<a id="alt-d1"></a>
#### D1 — szétválogatás sávokba és címkézés (ALT_JEGY, 4 pont)

Hozz létre a `foglalas` tábla szerkezete alapján három üres másolat táblát `foglalas_nagy`, `foglalas_kozepes` és `foglalas_kicsi` néven; a CREATE TABLE utasításban az oszlopok manuális felsorolása tilos.

- a) **Egyetlen SQL utasítással** válogasd szét a nem `'TOROLT'` státuszú foglalásokat úgy, hogy minden foglalás **pontosan egy** táblába kerüljön: legalább 35000 Ft végösszeg → `foglalas_nagy`; egyébként legalább 30000 Ft → `foglalas_kozepes`; minden más → `foglalas_kicsi`.
- b) Hozz létre egy `foglalas_cimke (foglalas_id, cimke)` táblát, majd **egyetlen SQL utasítással** töltsd fel az összes foglalás alapján; egy foglalás több címkét is kaphat: végösszeg legalább 30000 → `'NAGY'`; darabszám legalább 3 → `'CSOPORTOS'`; `'UJ'` státusz → `'UJ'`.

<details>
<summary><b>Solution D1</b></summary>

```sql
-- @tag:alt-dml  D1
CREATE TABLE foglalas_nagy    AS SELECT * FROM foglalas WHERE 1 = 0;
CREATE TABLE foglalas_kozepes AS SELECT * FROM foglalas WHERE 1 = 0;
CREATE TABLE foglalas_kicsi   AS SELECT * FROM foglalas WHERE 1 = 0;
CREATE TABLE foglalas_cimke (
  foglalas_id  NUMBER        NOT NULL,
  cimke        VARCHAR2(20)  NOT NULL
);

-- a) FIRST: the first true WHEN wins
INSERT FIRST
  WHEN vegosszeg >= 35000 THEN INTO foglalas_nagy
  WHEN vegosszeg >= 30000 THEN INTO foglalas_kozepes
  ELSE                         INTO foglalas_kicsi
SELECT * FROM foglalas WHERE statusz <> 'TOROLT';

-- b) ALL: every true WHEN inserts a row
INSERT ALL
  WHEN vegosszeg >= 30000 THEN INTO foglalas_cimke (foglalas_id, cimke) VALUES (foglalas_id, 'NAGY')
  WHEN darabszam >= 3     THEN INTO foglalas_cimke (foglalas_id, cimke) VALUES (foglalas_id, 'CSOPORTOS')
  WHEN statusz = 'UJ'     THEN INTO foglalas_cimke (foglalas_id, cimke) VALUES (foglalas_id, 'UJ')
SELECT foglalas_id, darabszam, vegosszeg, statusz FROM foglalas;
COMMIT;
```

```sql
-- @tag:alt-dml  D1 test
SELECT 'nagy' AS tabla, foglalas_id, vegosszeg FROM foglalas_nagy
UNION ALL
SELECT 'kozepes', foglalas_id, vegosszeg FROM foglalas_kozepes
UNION ALL
SELECT 'kicsi', foglalas_id, vegosszeg FROM foglalas_kicsi
ORDER  BY foglalas_id;
SELECT foglalas_id, LISTAGG(cimke, ', ') WITHIN GROUP (ORDER BY cimke) AS cimkek
FROM   foglalas_cimke
GROUP  BY foglalas_id
ORDER  BY foglalas_id;
-- statement a) with ALL instead of FIRST: booking 1001 lands in two tables
BEGIN
  INSERT ALL
    WHEN vegosszeg >= 35000 THEN INTO foglalas_nagy
    WHEN vegosszeg >= 30000 THEN INTO foglalas_kozepes
    ELSE                         INTO foglalas_kicsi
  SELECT * FROM foglalas WHERE statusz <> 'TOROLT';
  dbms_output.put_line('INSERT ALL: ' || SQL%ROWCOUNT || ' sor 4 foglalásból');
  ROLLBACK;
END;
/
```

```text
TABLA   FOGLALAS_ID VEGOSSZEG
------- ----------- ---------
kozepes        1000     30000
nagy           1001     36000
kicsi          1002     15000
kozepes        1004     34000

FOGLALAS_ID CIMKEK
----------- ---------------
       1000 NAGY, UJ
       1001 CSOPORTOS, NAGY
       1002 UJ
       1004 CSOPORTOS, NAGY
       1005 CSOPORTOS, NAGY

INSERT ALL: 5 sor 4 foglalásból
```

- `ELSE` runs only when no `WHEN` is true; it applies to `INSERT ALL` too, but there it does not make the branches exclusive.
- CTAS copies column types and `NOT NULL`, not the primary key, foreign keys, checks or triggers.

</details>

<a id="alt-d2"></a>
#### D2 — `prc_megbizas_tukor` (ALT_INGATLAN, 6 pont)

Hozz létre egy `megbizas_tukor` nevű táblát az alábbi oszlopokkal: `megbizas_id` (elsődleges kulcs), `ugynok_id`, `leiras`, `statusz`, `iranyar`. Készíts egy `prc_megbizas_tukor` nevű tárolt eljárást, amely **egyetlen utasítással**, azonosító alapján szinkronizálja a `megbizas` tábla sorait:

- a még nem szereplő megbízást szúrja be, kivéve, ha a státusza `'ELADVA'`,
- a már szereplő megbízást csak akkor módosítsa, ha valamelyik adata ténylegesen eltér (a leírás NULL is lehet),
- ha a már szereplő megbízás időközben `'ELADVA'` státuszú lett, törölje a tükörtáblából.

Az eljárás írja ki a konzolra az érintett sorok számát; változás nélkül újrafuttatva ez 0 legyen. Önálló INSERT, UPDATE, DELETE és TRUNCATE nem használható. Váratlan hiba esetén írja ki a hibaüzenetet és az eljárás nevét, majd dobja tovább a hibát.

<details>
<summary><b>Solution D2</b></summary>

```sql
-- @tag:alt-dml  D2
CREATE TABLE megbizas_tukor (
  megbizas_id  NUMBER        NOT NULL,
  ugynok_id    NUMBER        NOT NULL,
  leiras       VARCHAR2(500),
  statusz      VARCHAR2(20)  NOT NULL,
  iranyar      NUMBER        NOT NULL
);
ALTER TABLE megbizas_tukor ADD CONSTRAINT megbizas_tukor_megbizas_id_pk PRIMARY KEY (megbizas_id);

CREATE OR REPLACE PROCEDURE prc_megbizas_tukor IS
BEGIN
  MERGE INTO megbizas_tukor t
  USING megbizas m
  ON (t.megbizas_id = m.megbizas_id)
  WHEN MATCHED THEN
    UPDATE SET t.ugynok_id = m.ugynok_id
              ,t.leiras    = m.leiras
              ,t.statusz   = m.statusz
              ,t.iranyar   = m.iranyar
    WHERE  t.ugynok_id <> m.ugynok_id
    OR     t.statusz   <> m.statusz
    OR     t.iranyar   <> m.iranyar
    OR     DECODE(t.leiras, m.leiras, 0, 1) = 1        -- DECODE treats NULL = NULL as equal
    DELETE WHERE t.statusz = 'ELADVA'
  WHEN NOT MATCHED THEN
    INSERT (megbizas_id, ugynok_id, leiras, statusz, iranyar)
    VALUES (m.megbizas_id, m.ugynok_id, m.leiras, m.statusz, m.iranyar)
    WHERE  m.statusz <> 'ELADVA';

  dbms_output.put_line('Érintett sorok: ' || SQL%ROWCOUNT);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_megbizas_tukor');
    RAISE;
END prc_megbizas_tukor;
/
```

```sql
-- @tag:alt-dml  D2 test
BEGIN
  prc_megbizas_tukor;                                               -- 4 inserts (2 is ELADVA)
  prc_megbizas_tukor;                                               -- nothing changed
  UPDATE megbizas SET statusz = 'ELADVA'  WHERE megbizas_id = 1;    -- will be deleted
  UPDATE megbizas SET leiras  = 'Panoráma' WHERE megbizas_id = 5;   -- NULL -> value
  prc_megbizas_tukor;
END;
/
SELECT * FROM megbizas_tukor ORDER BY megbizas_id;
-- error path: a temporary constraint rejects the new price
ALTER TABLE megbizas_tukor ADD CONSTRAINT teszt_ck CHECK (iranyar < 100000000);
BEGIN
  UPDATE megbizas SET iranyar = 100000000 WHERE megbizas_id = 3;
  prc_megbizas_tukor;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
    ROLLBACK;
END;
/
```

```text
Érintett sorok: 4
Érintett sorok: 0
Érintett sorok: 2

MEGBIZAS_ID UGYNOK_ID LEIRAS                         STATUSZ        IRANYAR
----------- --------- ------------------------------ ------------- --------
          3       200 Új építésű ikerház garázzsal   AKTIV         92000000
          4       202 Csendes utcai földszinti lakás FELFUGGESZTVE 32000000
          5       201 Panoráma                       TERVEZETT     52000000

Hiba: ORA-02290: check constraint (ALT_INGATLAN.TESZT_CK) violated | prc_megbizas_tukor
Hívó: SQLCODE=-2290
```

```sql
-- @tag:alt-dml  D2 cleanup   (the ALTER TABLE above committed the test updates)
UPDATE megbizas SET statusz = 'AKTIV' WHERE megbizas_id = 1;
UPDATE megbizas SET leiras  = NULL    WHERE megbizas_id = 5;
COMMIT;
ALTER TABLE megbizas_tukor DROP CONSTRAINT teszt_ck;
```

- `DELETE WHERE` only sees rows that the `UPDATE … WHERE` really updated, with their new values. The row that turned `ELADVA` differs in `statusz`, so it qualifies.
- `t.leiras <> m.leiras` is never true when one side is NULL: the change of assignment 5 would be missed.

</details>

<a id="alt-d3"></a>
#### D3 — összesítő oszlopok és jutalék (ALT_INGATLAN, 4 pont)

- a) Bővítsd az `ugynok` táblát `megbizas_db` és `ossz_iranyar` (szám) oszlopokkal, majd **egyetlen UPDATE utasítással** töltsd fel őket minden ügynöknél a hozzá tartozó megbízások darabszámával és irányárainak összegével (megbízás nélküli ügynöknél mindkettő 0).
- b) **Egyetlen UPDATE utasítással** növeld meg az ügynökök alapbérét az `'ELADVA'` státuszú megbízásaik irányár-összegének 0,1%-ával. Akinek nincs eladott megbízása, annak a sorát az utasítás ne érintse.

PL/SQL és MERGE nem használható.

<details>
<summary><b>Solution D3</b></summary>

```sql
-- @tag:alt-dml  D3
ALTER TABLE ugynok ADD (megbizas_db NUMBER, ossz_iranyar NUMBER);

-- a) aggregate without GROUP BY: always exactly one row, so no agent gets NULL
UPDATE ugynok u
SET    (u.megbizas_db, u.ossz_iranyar) = (SELECT COUNT(*), NVL(SUM(m.iranyar), 0)
                                          FROM   megbizas m
                                          WHERE  m.ugynok_id = u.ugynok_id);

-- b) the EXISTS condition repeats the condition of the subquery
UPDATE ugynok u
SET    u.alapber = u.alapber + (SELECT 0.001 * SUM(m.iranyar)
                                FROM   megbizas m
                                WHERE  m.ugynok_id = u.ugynok_id
                                AND    m.statusz   = 'ELADVA')
WHERE  EXISTS (SELECT 1
               FROM   megbizas m
               WHERE  m.ugynok_id = u.ugynok_id
               AND    m.statusz   = 'ELADVA');
```

```sql
-- @tag:alt-dml  D3 test
SELECT ugynok_id, ugynok_nev, alapber, megbizas_db, ossz_iranyar FROM ugynok ORDER BY ugynok_id;
-- b) without WHERE EXISTS
BEGIN
  UPDATE ugynok u
  SET    u.alapber = u.alapber + (SELECT 0.001 * SUM(m.iranyar)
                                  FROM   megbizas m
                                  WHERE  m.ugynok_id = u.ugynok_id AND m.statusz = 'ELADVA');
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line(SQLERRM);
END;
/
ROLLBACK;
ALTER TABLE ugynok DROP (megbizas_db, ossz_iranyar);
```

```text
UGYNOK_ID UGYNOK_NEV     ALAPBER MEGBIZAS_DB OSSZ_IRANYAR
--------- -------------- ------- ----------- ------------
      200 Kovács Gergely  450000           2    170000000
      201 Szabó Eszter    568000           2    100000000
      202 Tóth Barnabás   420000           1     32000000
      203 Horváth Lilla   480000           0            0

ORA-01407: cannot update ("ALT_INGATLAN"."UGYNOK"."ALAPBER") to NULL
```

- With `GROUP BY m.ugynok_id` in the subquery of a), Horváth Lilla gets no row, therefore NULL instead of 0.
- Without the outer `WHERE`, every agent is updated: the missing sum is NULL and `alapber + NULL` violates `NOT NULL`. On a nullable column the salaries would be wiped silently.

</details>

<a id="alt-d4"></a>
#### D4 — törölt foglalások archiválása (ALT_JEGY, 4 pont)

- a) Hozz létre egy `foglalas_archiv` nevű táblát **egyetlen utasítással, adatokkal együtt**, az oszlopok adattípusának megadása nélkül: a `'TOROLT'` státuszú foglalások minden oszlopa, az esemény neve (`esemeny_nev`) és az archiválás időpontja (`archivalva`).
- b) Töröld a `foglalas` táblából azokat a sorokat, amelyek az archív táblában azonos azonosítóval **és** azonos végösszeggel szerepelnek (EXISTS használatával).
- c) Töröld azokat a látogatókat, akiknek sem a `foglalas`, sem a `foglalas_archiv` táblában nincs foglalásuk.

<details>
<summary><b>Solution D4</b></summary>

```sql
-- @tag:alt-dml  D4
CREATE TABLE foglalas_archiv AS
SELECT f.*
      ,e.esemeny_nev
      ,SYSDATE AS archivalva
FROM   foglalas f
       JOIN esemeny e ON e.esemeny_id = f.esemeny_id
WHERE  f.statusz = 'TOROLT';

DELETE FROM foglalas f
WHERE  EXISTS (SELECT 1
               FROM   foglalas_archiv a
               WHERE  a.foglalas_id = f.foglalas_id
               AND    a.vegosszeg   = f.vegosszeg);

DELETE FROM latogato l
WHERE  NOT EXISTS (SELECT 1 FROM foglalas f        WHERE f.latogato_id = l.latogato_id)
AND    NOT EXISTS (SELECT 1 FROM foglalas_archiv a WHERE a.latogato_id = l.latogato_id);
```

```sql
-- @tag:alt-dml  D4 test
SELECT foglalas_id, latogato_id, vegosszeg, statusz, esemeny_nev FROM foglalas_archiv ORDER BY foglalas_id;
SELECT foglalas_id, latogato_id, statusz FROM foglalas ORDER BY foglalas_id;
SELECT latogato_id, nev FROM latogato ORDER BY latogato_id;
ROLLBACK;
```

```text
FOGLALAS_ID LATOGATO_ID VEGOSSZEG STATUSZ ESEMENY_NEV
----------- ----------- --------- ------- -------------
       1003       12501     17000 TOROLT  Hamlet
       1005       12502     36000 TOROLT  Stand-up Gála

FOGLALAS_ID LATOGATO_ID STATUSZ
----------- ----------- -------
       1000       12500 UJ
       1001       12500 FIZETVE
       1002       12501 UJ
       1004       12504 FIZETVE

LATOGATO_ID NEV
----------- ------------
      12500 Kovács Anna
      12501 Nagy Péter
      12502 Szabó Eszter
      12504 Varga Réka
```

- CTAS is DDL and commits; only the two `DELETE`s can be rolled back. An expression in CTAS must have an alias (ORA-00998).
- An uncorrelated subquery (`WHERE EXISTS (SELECT 1 FROM foglalas_archiv)`) is true for every row and empties the table.

</details>

### Cursor procedures

<a id="alt-c1"></a>
#### C1 — `prc_esemeny_ertekel` (ALT_JEGY, 9 pont)

Készíts egy `prc_esemeny_ertekel` nevű tárolt eljárást, amely egy esemény azonosítóját várja bemenő paraméterként, és három kimenő paramétere van: látogatók listája, bevétel, minősítés.

- Ha az esemény nem létezik, írj ki beszédes hibaüzenetet a konzolra (az eljárás nevével és a paraméterrel), a kimenő paraméterek értéke legyen `'-'`, 0 és `'Nem létező esemény'`, és az eljárás ne dobjon hibát.
- Egy explicit kurzor segítségével (a kurzor kezelését az Oracle végezze!) járd be az esemény nem `'TOROLT'` foglalásait, és tölts fel egy lokális asszociatív tömböt, amelynek szöveges indexe a látogató neve, értéke a látogató által **összesen** lefoglalt jegyek száma.
- A tömböt bejárva állítsd elő a listát `név (darab db)` formában, `'; '` elválasztóval (`'-'`, ha nincs foglalás).
- Többágú elágazással (ne IF szerkezettel) állítsd be a minősítést az eladott jegyek és az összes hely (eladott + szabad) aránya alapján: nincs eladott jegy → `'Nincs érdeklődés'`; legalább 50% → `'Népszerű'`; egyébként `'Átlagos'`.
- Váratlan hiba esetén írd ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobd tovább a hibát.

<details>
<summary><b>Solution C1</b></summary>

```sql
-- @tag:alt-cursor  C1
CREATE OR REPLACE PROCEDURE prc_esemeny_ertekel(p_esemeny_id IN  NUMBER
                                               ,p_lista      OUT VARCHAR2
                                               ,p_bevetel    OUT NUMBER
                                               ,p_minosites  OUT VARCHAR2) IS
  CURSOR cur_foglalas IS
    SELECT l.nev, f.darabszam, f.vegosszeg
    FROM   foglalas f
           JOIN latogato l ON l.latogato_id = f.latogato_id
    WHERE  f.esemeny_id = p_esemeny_id
    AND    f.statusz <> 'TOROLT';

  TYPE ty_jegy_tab IS TABLE OF PLS_INTEGER INDEX BY VARCHAR2(100);
  v_jegyek   ty_jegy_tab;
  v_nev      VARCHAR2(100);
  v_szabad   esemeny.szabad_hely%TYPE;
  v_eladott  PLS_INTEGER := 0;
BEGIN
  p_bevetel := 0;
  BEGIN
    SELECT e.szabad_hely INTO v_szabad FROM esemeny e WHERE e.esemeny_id = p_esemeny_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      dbms_output.put_line('Nem létező esemény | prc_esemeny_ertekel(p_esemeny_id=' || p_esemeny_id || ')');
      p_lista     := '-';
      p_minosites := 'Nem létező esemény';
      RETURN;
  END;

  FOR r IN cur_foglalas LOOP
    IF v_jegyek.EXISTS(r.nev) THEN
      v_jegyek(r.nev) := v_jegyek(r.nev) + r.darabszam;
    ELSE
      v_jegyek(r.nev) := r.darabszam;
    END IF;
    v_eladott := v_eladott + r.darabszam;
    p_bevetel := p_bevetel + r.vegosszeg;
  END LOOP;

  v_nev := v_jegyek.FIRST;
  WHILE v_nev IS NOT NULL LOOP
    p_lista := p_lista || CASE WHEN p_lista IS NOT NULL THEN '; ' END
                       || v_nev || ' (' || v_jegyek(v_nev) || ' db)';
    v_nev := v_jegyek.NEXT(v_nev);
  END LOOP;
  p_lista := NVL(p_lista, '-');

  CASE
    WHEN v_eladott = 0                                 THEN p_minosites := 'Nincs érdeklődés';
    WHEN v_eladott / (v_eladott + v_szabad) >= 0.5     THEN p_minosites := 'Népszerű';
    ELSE                                                    p_minosites := 'Átlagos';
  END CASE;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_esemeny_ertekel(p_esemeny_id=' || p_esemeny_id || ')');
    RAISE;
END prc_esemeny_ertekel;
/
```

```sql
-- @tag:alt-cursor  C1 test
DECLARE
  v_lista     VARCHAR2(4000);
  v_bevetel   NUMBER;
  v_minosites VARCHAR2(100);
  v_rovid     VARCHAR2(5);
BEGIN
  INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
  VALUES (12500, 2000, 1, 15000, 'UJ', DATE '2026-12-10');          -- second booking of Kovács Anna
  FOR r IN (SELECT 2000 AS id FROM dual UNION ALL SELECT 2001 FROM dual
            UNION ALL SELECT 2004 FROM dual UNION ALL SELECT 9999 FROM dual) LOOP
    prc_esemeny_ertekel(r.id, v_lista, v_bevetel, v_minosites);
    dbms_output.put_line(r.id || ': ' || v_lista || ' / ' || v_bevetel || ' / ' || v_minosites);
  END LOOP;
  BEGIN
    prc_esemeny_ertekel(2000, v_rovid, v_bevetel, v_minosites);     -- list does not fit
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
  ROLLBACK;
END;
/
```

```text
2000: Kovács Anna (3 db); Nagy Péter (1 db) / 60000 / Átlagos
2001: Varga Réka (4 db) / 34000 / Népszerű
2004: - / 0 / Nincs érdeklődés
Nem létező esemény | prc_esemeny_ertekel(p_esemeny_id=9999)
9999: - / 0 / Nem létező esemény
Hiba: ORA-06502: PL/SQL: numeric or value error: character string buffer too small | prc_esemeny_ertekel(p_esemeny_id=2000)
Hívó: SQLCODE=-6502
```

- `v_jegyek(r.nev) := v_jegyek(r.nev) + …` on a missing index raises NO_DATA_FOUND; guard with `EXISTS`.
- Two visitors with the same name share one element. If names can repeat, index by `nev || '#' || latogato_id` and store the name in a record.

</details>

<a id="alt-c2"></a>
#### C2 — `prc_keret_valogat` (ALT_INGATLAN, 9 pont)

Készíts egy `prc_keret_valogat(p_keret IN, p_lista OUT, p_maradek OUT, p_minosites OUT)` nevű tárolt eljárást, amely egy befektető keretösszegéből vásárolható ingatlanokat válogatja ki.

- Ha a keret NULL vagy nem pozitív, dobj saját kivételt (`ervenytelen_keret`, -20501).
- Egy explicit kurzort **kézzel** megnyitva, olvasva és lezárva járd be a nem `'ELADVA'` státuszú megbízásokat irányár szerint növekvő sorrendben. Amíg a soron következő irányár belefér a maradék keretbe, vedd fel a listára `helyrajzi szám (irányár M)` formában (millió Ft-ban), `' | '` elválasztóval, és csökkentsd a keretet; az első nem beleférő megbízásnál a beolvasás álljon le.
- `p_lista` értéke `'-'`, ha semmi nem fér bele; `p_maradek` a fel nem használt keret.
- Többágú elágazással állítsd be a minősítést a kiválasztott ingatlanok száma alapján: 0 → `'Kevés keret'`, 1 → `'Egyedi vétel'`, legalább 2 → `'Portfólió'`.
- Hiba esetén zárd le a kurzort, írd ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobd tovább a hibát.

<details>
<summary><b>Solution C2</b></summary>

```sql
-- @tag:alt-cursor  C2
CREATE OR REPLACE PROCEDURE prc_keret_valogat(p_keret     IN  NUMBER
                                             ,p_lista     OUT VARCHAR2
                                             ,p_maradek   OUT NUMBER
                                             ,p_minosites OUT VARCHAR2) IS
  ervenytelen_keret EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_keret, -20501);

  CURSOR cur_ajanlat IS
    SELECT i.helyrajzi_szam, m.iranyar
    FROM   megbizas m
           JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id
    WHERE  m.statusz <> 'ELADVA'
    ORDER  BY m.iranyar, m.megbizas_id;

  v_sor cur_ajanlat%ROWTYPE;
  v_db  PLS_INTEGER := 0;
BEGIN
  IF p_keret IS NULL OR p_keret <= 0 THEN
    raise_application_error(-20501, 'A keretnek pozitív számnak kell lennie');
  END IF;
  p_maradek := p_keret;

  OPEN cur_ajanlat;
  LOOP
    FETCH cur_ajanlat INTO v_sor;
    EXIT WHEN cur_ajanlat%NOTFOUND;                    -- directly after FETCH
    EXIT WHEN v_sor.iranyar > p_maradek;
    p_lista   := p_lista || CASE WHEN v_db > 0 THEN ' | ' END
                         || v_sor.helyrajzi_szam || ' (' || v_sor.iranyar / 1000000 || ' M)';
    p_maradek := p_maradek - v_sor.iranyar;
    v_db      := v_db + 1;
  END LOOP;
  CLOSE cur_ajanlat;

  p_lista := NVL(p_lista, '-');
  p_minosites := CASE v_db WHEN 0 THEN 'Kevés keret' WHEN 1 THEN 'Egyedi vétel' ELSE 'Portfólió' END;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_keret_valogat(p_keret=' || p_keret || ')');
    IF cur_ajanlat%ISOPEN THEN
      CLOSE cur_ajanlat;
      dbms_output.put_line('Kurzor lezárva');
    END IF;
    RAISE;
END prc_keret_valogat;
/
```

```sql
-- @tag:alt-cursor  C2 test
DECLARE
  v_rovid VARCHAR2(10);
  PROCEDURE teszt(p_keret NUMBER) IS
    v_lista VARCHAR2(4000); v_maradek NUMBER; v_minosites VARCHAR2(50);
  BEGIN
    prc_keret_valogat(p_keret, v_lista, v_maradek, v_minosites);
    dbms_output.put_line(p_keret || ': ' || v_lista || ' / ' || v_maradek || ' / ' || v_minosites);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt(10000000);
  teszt(50000000);
  teszt(100000000);
  teszt(999000000);
  teszt(0);                                            -- cursor not yet open
  DECLARE
    v_maradek NUMBER; v_minosites VARCHAR2(50);
  BEGIN
    prc_keret_valogat(100000000, v_rovid, v_maradek, v_minosites);   -- fails inside the loop
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
END;
/
```

```text
10000000: - / 10000000 / Kevés keret
50000000: 994/1 (32 M) / 18000000 / Egyedi vétel
100000000: 994/1 (32 M) | 1452/3 (52 M) / 16000000 / Portfólió
999000000: 994/1 (32 M) | 1452/3 (52 M) | 1452/3 (78 M) | 310/4 (92 M) / 745000000 / Portfólió
Hiba: ORA-20501: A keretnek pozitív számnak kell lennie | prc_keret_valogat(p_keret=0)
Hívó: SQLCODE=-20501
Hiba: ORA-06502: PL/SQL: numeric or value error: character string buffer too small | prc_keret_valogat(p_keret=100000000)
Kurzor lezárva
Hívó: SQLCODE=-6502
```

- `CLOSE` on a cursor that is not open raises ORA-01001 and hides the original error, therefore `%ISOPEN` first.
- `EXIT WHEN %NOTFOUND` placed at the end of the loop processes the last row twice.

</details>

<a id="alt-c3"></a>
#### C3 — `prc_kategoria_riport` (ALT_JEGY, 9 pont)

Készíts egy `prc_kategoria_riport(p_kategoria IN, p_min_osszeg IN, p_foglalas_db OUT)` nevű tárolt eljárást, amely a konzolra ír riportot.

- Egy külső kurzor járja be a megadott kategória eseményeit dátum szerint (ha a kategória NULL, az összes eseményt), egy belső, **paraméterezett** kurzor pedig az adott esemény legalább `p_min_osszeg` végösszegű, nem `'TOROLT'` foglalásait a látogatókkal együtt, végösszeg szerint csökkenően (NULL minimum esetén nincs alsó határ).
- Eseményenként írd ki: fejléc (dátum, név); a foglalások sorszámozva (látogató, darab, végösszeg) vagy `Nincs foglalás`; ha van foglalás, részösszeg. A riport végén jelenjen meg a teljes összeg.
- `p_foglalas_db`: a kiírt foglalások száma.
- Ha a kategóriához nem tartozik esemény, dobj saját kivételt (`nincs_esemeny`, -20502). Minden hibát írj ki a hibaüzenettel, az eljárás nevével és a paraméterekkel, majd dobd tovább.

<details>
<summary><b>Solution C3</b></summary>

```sql
-- @tag:alt-cursor  C3
CREATE OR REPLACE PROCEDURE prc_kategoria_riport(p_kategoria   IN  VARCHAR2
                                                ,p_min_osszeg  IN  NUMBER
                                                ,p_foglalas_db OUT NUMBER) IS
  nincs_esemeny EXCEPTION;
  PRAGMA EXCEPTION_INIT(nincs_esemeny, -20502);

  CURSOR cur_esemeny IS
    SELECT e.esemeny_id, e.esemeny_nev, e.esemeny_datum
    FROM   esemeny e
    WHERE  p_kategoria IS NULL OR e.kategoria = p_kategoria
    ORDER  BY e.esemeny_datum, e.esemeny_id;

  CURSOR cur_foglalas(cp_esemeny_id NUMBER, cp_min NUMBER) IS
    SELECT l.nev, f.darabszam, f.vegosszeg
    FROM   foglalas f
           JOIN latogato l ON l.latogato_id = f.latogato_id
    WHERE  f.esemeny_id = cp_esemeny_id
    AND    f.statusz <> 'TOROLT'
    AND    f.vegosszeg >= cp_min
    ORDER  BY f.vegosszeg DESC, f.foglalas_id;

  v_esemeny_db PLS_INTEGER := 0;
  v_sorszam    PLS_INTEGER;
  v_resz       NUMBER;
  v_teljes     NUMBER := 0;
BEGIN
  p_foglalas_db := 0;
  FOR e IN cur_esemeny LOOP
    v_esemeny_db := v_esemeny_db + 1;
    v_sorszam := 0;                                    -- reset for every outer row
    v_resz    := 0;
    dbms_output.put_line(TO_CHAR(e.esemeny_datum, 'YYYY-MM-DD') || ' ' || e.esemeny_nev);

    FOR f IN cur_foglalas(e.esemeny_id, NVL(p_min_osszeg, 0)) LOOP
      v_sorszam := v_sorszam + 1;
      v_resz    := v_resz + f.vegosszeg;
      dbms_output.put_line('  ' || v_sorszam || '. ' || RPAD(f.nev, 15) || f.darabszam || ' db'
                                || LPAD(f.vegosszeg, 8) || ' Ft');
    END LOOP;

    IF v_sorszam = 0 THEN
      dbms_output.put_line('  Nincs foglalás');
    ELSE
      dbms_output.put_line('  Részösszeg: ' || v_resz || ' Ft');
    END IF;
    p_foglalas_db := p_foglalas_db + v_sorszam;
    v_teljes      := v_teljes + v_resz;
  END LOOP;

  IF v_esemeny_db = 0 THEN
    raise_application_error(-20502, 'Nincs esemény ebben a kategóriában');
  END IF;
  dbms_output.put_line('Összesen: ' || v_teljes || ' Ft');
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_kategoria_riport(p_kategoria=' || p_kategoria
                         || ', p_min_osszeg=' || p_min_osszeg || ')');
    RAISE;
END prc_kategoria_riport;
/
```

```sql
-- @tag:alt-cursor  C3 test
DECLARE
  v_db NUMBER;
BEGIN
  prc_kategoria_riport(NULL, NULL, v_db);
  dbms_output.put_line('Foglalások: ' || v_db);
  dbms_output.put_line('===');
  prc_kategoria_riport('Koncert', 30000, v_db);
  dbms_output.put_line('Foglalások: ' || v_db);
  dbms_output.put_line('===');
  prc_kategoria_riport('Opera', 1, v_db);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
```

```text
2027-05-15 Tavaszi Szimfónia
  1. Kovács Anna    2 db   30000 Ft
  2. Nagy Péter     1 db   15000 Ft
  Részösszeg: 45000 Ft
2027-05-30 Stand-up Gála
  Nincs foglalás
2027-06-02 Hamlet
  1. Varga Réka     4 db   34000 Ft
  Részösszeg: 34000 Ft
2027-06-20 Jazz Est
  1. Kovács Anna    3 db   36000 Ft
  Részösszeg: 36000 Ft
2027-07-10 Modern Fotóművészet
  Nincs foglalás
Összesen: 115000 Ft
Foglalások: 4
===
2027-05-15 Tavaszi Szimfónia
  1. Kovács Anna    2 db   30000 Ft
  Részösszeg: 30000 Ft
2027-06-20 Jazz Est
  1. Kovács Anna    3 db   36000 Ft
  Részösszeg: 36000 Ft
Összesen: 66000 Ft
Foglalások: 2
===
Hiba: ORA-20502: Nincs esemény ebben a kategóriában | prc_kategoria_riport(p_kategoria=Opera, p_min_osszeg=1)
Hívó: SQLCODE=-20502
```

- A cursor `FOR` loop over zero rows raises nothing; "no such category" must be detected with a counter.
- Cursor parameters have no size (`NUMBER`, not `NUMBER(6)`) and must not share the name of a column used in the query: `WHERE f.esemeny_id = esemeny_id` compares the column to itself.

</details>

<a id="alt-c4"></a>
#### C4 — `prc_iranyar_csokkent` (ALT_INGATLAN, 10 pont)

Készíts egy `prc_iranyar_csokkent(p_szakterulet IN, p_szazalek IN, p_minimum IN, p_db OUT)` nevű tárolt eljárást, amely a megadott szakterületű ügynökök nem `'ELADVA'` státuszú megbízásainak irányárát csökkenti.

- Egy explicit kurzor zárolja a feldolgozandó megbízásokat (csak a `megbizas` tábla sorait), és a módosítás **a kurzor aktuális sorára hivatkozva** történjen.
- Az új irányár az eredeti `p_szazalek` százalékkal csökkentett, ezer Ft-ra kerekített értéke, de legfeljebb `p_minimum`-ig csökkenhet; az eleve a minimumon vagy az alatt lévő megbízást hagyd ki. `p_db` a módosított sorok száma.
- A százalék csak 0 és 100 közötti (a határokat kivéve) érték lehet, különben dobj `ervenytelen_szazalek` (-20503) kivételt. Minden hibát írj ki a hibaüzenettel, az eljárás nevével és a paraméterekkel, majd dobd tovább. Az eljárás ne véglegesítse a tranzakciót.

b) Készítsd el ugyanezt `prc_iranyar_csokkent_bulk` néven, további `p_limit` paraméterrel, kötegelt beolvasással és kötegelt módosítással.

<details>
<summary><b>Solution C4</b></summary>

```sql
-- @tag:alt-cursor  C4 a)
CREATE OR REPLACE PROCEDURE prc_iranyar_csokkent(p_szakterulet IN  VARCHAR2
                                                ,p_szazalek    IN  NUMBER
                                                ,p_minimum     IN  NUMBER
                                                ,p_db          OUT NUMBER) IS
  ervenytelen_szazalek EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_szazalek, -20503);

  CURSOR cur_megbizas IS
    SELECT m.megbizas_id, m.iranyar
    FROM   megbizas m
           JOIN ugynok u ON u.ugynok_id = m.ugynok_id
    WHERE  u.szakterulet = p_szakterulet
    AND    m.statusz <> 'ELADVA'
    ORDER  BY m.megbizas_id
    FOR UPDATE OF m.iranyar;                           -- locks megbizas only
BEGIN
  p_db := 0;
  IF p_szazalek IS NULL OR p_szazalek <= 0 OR p_szazalek >= 100 THEN
    raise_application_error(-20503, 'A százalék 0 és 100 közé kell essen');
  END IF;

  FOR r IN cur_megbizas LOOP
    CONTINUE WHEN r.iranyar <= p_minimum;
    UPDATE megbizas
    SET    iranyar = GREATEST(ROUND(r.iranyar * (1 - p_szazalek / 100), -3), p_minimum)
    WHERE  CURRENT OF cur_megbizas;
    p_db := p_db + SQL%ROWCOUNT;
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_iranyar_csokkent(p_szakterulet=' || p_szakterulet
                         || ', p_szazalek=' || p_szazalek || ', p_minimum=' || p_minimum || ')');
    RAISE;
END prc_iranyar_csokkent;
/
```

```sql
-- @tag:alt-cursor  C4 b)
CREATE OR REPLACE PROCEDURE prc_iranyar_csokkent_bulk(p_szakterulet IN  VARCHAR2
                                                     ,p_szazalek    IN  NUMBER
                                                     ,p_minimum     IN  NUMBER
                                                     ,p_limit       IN  PLS_INTEGER
                                                     ,p_db          OUT NUMBER) IS
  ervenytelen_szazalek EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_szazalek, -20503);

  CURSOR cur_megbizas IS
    SELECT m.megbizas_id
          ,GREATEST(ROUND(m.iranyar * (1 - p_szazalek / 100), -3), p_minimum) AS uj_ar
    FROM   megbizas m
           JOIN ugynok u ON u.ugynok_id = m.ugynok_id
    WHERE  u.szakterulet = p_szakterulet
    AND    m.statusz <> 'ELADVA'
    AND    m.iranyar > p_minimum
    ORDER  BY m.megbizas_id
    FOR UPDATE OF m.iranyar;

  TYPE ty_megbizas_tab IS TABLE OF cur_megbizas%ROWTYPE;
  v_tab ty_megbizas_tab;
BEGIN
  p_db := 0;
  IF p_szazalek IS NULL OR p_szazalek <= 0 OR p_szazalek >= 100 THEN
    raise_application_error(-20503, 'A százalék 0 és 100 közé kell essen');
  END IF;

  OPEN cur_megbizas;
  LOOP
    FETCH cur_megbizas BULK COLLECT INTO v_tab LIMIT p_limit;
    EXIT WHEN v_tab.COUNT = 0;                         -- not %NOTFOUND
    FORALL i IN 1 .. v_tab.COUNT
      UPDATE megbizas
      SET    iranyar = v_tab(i).uj_ar
      WHERE  megbizas_id = v_tab(i).megbizas_id;
    p_db := p_db + SQL%ROWCOUNT;                       -- total of the FORALL
    dbms_output.put_line('Köteg: ' || v_tab.COUNT || ' sor');
  END LOOP;
  CLOSE cur_megbizas;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_iranyar_csokkent_bulk(p_szakterulet=' || p_szakterulet
                         || ', p_szazalek=' || p_szazalek || ', p_minimum=' || p_minimum
                         || ', p_limit=' || p_limit || ')');
    IF cur_megbizas%ISOPEN THEN CLOSE cur_megbizas; END IF;
    RAISE;
END prc_iranyar_csokkent_bulk;
/
```

```sql
-- @tag:alt-cursor  C4 test   (both versions must give the same prices)
DECLARE
  v_db NUMBER;
  PROCEDURE kiir IS
  BEGIN
    FOR r IN (SELECT megbizas_id, iranyar FROM megbizas ORDER BY megbizas_id) LOOP
      dbms_output.put(r.megbizas_id || '=' || r.iranyar || '  ');
    END LOOP;
    dbms_output.new_line;
  END;
BEGIN
  kiir;
  prc_iranyar_csokkent('Lakossági', 12.5, 70000000, v_db);
  dbms_output.put_line('a) módosítva: ' || v_db);
  kiir;
  ROLLBACK;
  prc_iranyar_csokkent_bulk('Lakossági', 12.5, 10000000, 2, v_db);
  dbms_output.put_line('b) módosítva: ' || v_db);
  kiir;
  ROLLBACK;
  prc_iranyar_csokkent('Lakossági', 12.5, 10000000, v_db);
  dbms_output.put_line('a) módosítva: ' || v_db);
  kiir;
  ROLLBACK;
  BEGIN
    prc_iranyar_csokkent('Lakossági', 100, 1, v_db);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
  BEGIN
    prc_iranyar_csokkent_bulk('Lakossági', 10, 1, 0, v_db);         -- invalid LIMIT, cursor is open
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
END;
/
```

```text
1=78000000  2=48000000  3=92000000  4=32000000  5=52000000
a) módosítva: 2
1=70000000  2=48000000  3=80500000  4=32000000  5=52000000
Köteg: 2 sor
Köteg: 1 sor
b) módosítva: 3
1=68250000  2=48000000  3=80500000  4=28000000  5=52000000
a) módosítva: 3
1=68250000  2=48000000  3=80500000  4=28000000  5=52000000
Hiba: ORA-20503: A százalék 0 és 100 közé kell essen | prc_iranyar_csokkent(p_szakterulet=Lakossági, p_szazalek=100, p_minimum=1)
Hívó: SQLCODE=-20503
Hiba: ORA-06502: PL/SQL: numeric or value error | prc_iranyar_csokkent_bulk(p_szakterulet=Lakossági, p_szazalek=10, p_minimum=1, p_limit=0)
Hívó: SQLCODE=-6502
```

- `EXIT WHEN cur%NOTFOUND` after a `LIMIT` fetch drops the last, partially filled batch (3 rows with `LIMIT 2` → only 2 processed).
- `COMMIT` inside the loop releases the locks and the next `FETCH` raises ORA-01002. Without `OF m.iranyar` the `ugynok` rows are locked too.

</details>

### Dynamic SQL

Task wording common to S1–S8: the parameter values must not be concatenated into the SQL text; every error is printed with the message, the unit name and the parameters.

<a id="alt-s1"></a>
#### S1 — `fnc_megbizas_szuro` (ALT_INGATLAN, 10 pont)

Készíts egy `fnc_megbizas_szuro(p_statusz, p_telepules, p_min_iranyar, p_max_iranyar)` nevű függvényt, amely saját típuslistában (`ty_megbizas_szuro_type` objektumokat tároló `ty_megbizas_szuro_list`) adja vissza a megbízásokat: megbízás azonosító, helyrajzi szám, település, státusz, irányár; irányár szerint csökkenő sorrendben. Dinamikus SQL segítségével (`EXECUTE IMMEDIATE`) úgy állítsd össze a lekérdezést, hogy csak a ténylegesen megadott (nem null) feltételekre szűrjön; a függvényben **egyetlen** `EXECUTE IMMEDIATE` szerepelhet. A paramétereket ne szövegösszefűzéssel égesd bele az SQL-be! Váratlan hiba esetén írd ki a hibát, a függvény nevét és a paramétereket a konzolra, majd dobd tovább a hibát!

<details>
<summary><b>Solution S1</b></summary>

```sql
-- @tag:alt-dynsql  S1
CREATE OR REPLACE TYPE ty_megbizas_szuro_type AS OBJECT (
  megbizas_id     NUMBER,
  helyrajzi_szam  VARCHAR2(20),
  telepules       VARCHAR2(50),
  statusz         VARCHAR2(20),
  iranyar         NUMBER
);
/
CREATE OR REPLACE TYPE ty_megbizas_szuro_list AS TABLE OF ty_megbizas_szuro_type;
/
CREATE OR REPLACE FUNCTION fnc_megbizas_szuro(p_statusz     IN VARCHAR2
                                             ,p_telepules   IN VARCHAR2
                                             ,p_min_iranyar IN NUMBER
                                             ,p_max_iranyar IN NUMBER) RETURN ty_megbizas_szuro_list IS
  v_sql  VARCHAR2(4000);
  v_list ty_megbizas_szuro_list;
BEGIN
  v_sql := 'SELECT ty_megbizas_szuro_type(m.megbizas_id, i.helyrajzi_szam, i.telepules, m.statusz, m.iranyar)
            FROM   megbizas m
                   JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id
            WHERE  1 = 1';
  -- every branch contains its placeholder exactly once, so the USING list is constant
  v_sql := v_sql || CASE WHEN p_statusz     IS NOT NULL THEN ' AND m.statusz = :b_statusz'
                                                        ELSE ' AND :b_statusz IS NULL'   END;
  v_sql := v_sql || CASE WHEN p_telepules   IS NOT NULL THEN ' AND i.telepules = :b_telepules'
                                                        ELSE ' AND :b_telepules IS NULL' END;
  v_sql := v_sql || CASE WHEN p_min_iranyar IS NOT NULL THEN ' AND m.iranyar >= :b_min'
                                                        ELSE ' AND :b_min IS NULL'       END;
  v_sql := v_sql || CASE WHEN p_max_iranyar IS NOT NULL THEN ' AND m.iranyar <= :b_max'
                                                        ELSE ' AND :b_max IS NULL'       END;
  v_sql := v_sql || ' ORDER BY m.iranyar DESC, m.megbizas_id';

  EXECUTE IMMEDIATE v_sql BULK COLLECT INTO v_list
    USING p_statusz, p_telepules, p_min_iranyar, p_max_iranyar;      -- by position
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_megbizas_szuro(p_statusz=' || p_statusz || ', p_telepules=' || p_telepules
                         || ', p_min_iranyar=' || p_min_iranyar || ', p_max_iranyar=' || p_max_iranyar || ')');
    RAISE;
END fnc_megbizas_szuro;
/
```

```sql
-- @tag:alt-dynsql  S1 test
SELECT * FROM TABLE(fnc_megbizas_szuro(NULL, 'Pécs', 50000000, NULL));
DECLARE
  PROCEDURE teszt(p_s VARCHAR2, p_t VARCHAR2, p_min NUMBER, p_max NUMBER) IS
  BEGIN
    dbms_output.put_line(NVL(p_s, '-') || ', ' || NVL(p_t, '-') || ', ' || NVL(TO_CHAR(p_min), '-') || ', '
                         || NVL(TO_CHAR(p_max), '-') || ' -> ' || fnc_megbizas_szuro(p_s, p_t, p_min, p_max).COUNT);
  END;
BEGIN
  teszt(NULL, NULL, NULL, NULL);
  teszt('AKTIV', NULL, NULL, NULL);
  teszt('AKTIV', 'Pécs', 1, 80000000);
  teszt(NULL, NULL, 40000000, 60000000);
  teszt('x'' OR 1=1 --', NULL, NULL, NULL);            -- injection attempt is only a value
END;
/
-- error path: the column disappears, the function itself stays valid
ALTER TABLE ingatlan RENAME COLUMN telepules TO telepules_x;
DECLARE
  v_list ty_megbizas_szuro_list;
BEGIN
  v_list := fnc_megbizas_szuro('AKTIV', NULL, NULL, 80000000);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE ingatlan RENAME COLUMN telepules_x TO telepules;
```

```text
MEGBIZAS_ID HELYRAJZI_SZAM TELEPULES STATUSZ    IRANYAR
----------- -------------- --------- --------- --------
          1 1452/3         Pécs      AKTIV     78000000
          5 1452/3         Pécs      TERVEZETT 52000000

-, -, -, - -> 5
AKTIV, -, -, - -> 2
AKTIV, Pécs, 1, 80000000 -> 1
-, -, 40000000, 60000000 -> 2
x' OR 1=1 --, -, -, - -> 0

Hiba: ORA-00904: "I"."TELEPULES": invalid identifier
fnc_megbizas_szuro(p_statusz=AKTIV, p_telepules=, p_min_iranyar=, p_max_iranyar=80000000)
Hívó: SQLCODE=-904
```

- Leaving the placeholder out of the ELSE branch gives ORA-01006 (bind variable does not exist) as soon as one filter is NULL.
- `USING` binds by position: swapping `p_min_iranyar` and `p_max_iranyar` raises no error, only wrong results.

</details>

<a id="alt-s2"></a>
#### S2 — `fnc_foglalas_szuro` (ALT_JEGY, 11 pont)

Hozz létre egy `ty_foglalas_szuro_type` objektumtípust (foglalas_id, latogato_nev, esemeny_nev, foglalas_datum, vegosszeg) és egy hozzá tartozó `ty_foglalas_szuro_list` listát. Készíts egy `fnc_foglalas_szuro(p_kategoria, p_tagsag_kod, p_datum_tol, p_datum_ig)` függvényt, amely dinamikus SQL segítségével a feltételeknek megfelelő foglalásokat adja vissza azonosító szerint rendezve. Bármelyik paraméter lehet NULL; csak a megadott feltétel kerüljön be a lekérdezésbe (a dátumhatárok a teljes záró napot is tartalmazzák). Az értékeket **név szerint** kösd be (nem pozíció szerint, nem szövegösszefűzéssel), az eredményt soronként olvasd be. Hiba esetén írd ki a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, majd dobd tovább az eredeti kivételt.

<details>
<summary><b>Solution S2</b></summary>

```sql
-- @tag:alt-dynsql  S2
CREATE OR REPLACE TYPE ty_foglalas_szuro_type AS OBJECT (
  foglalas_id     NUMBER,
  latogato_nev    VARCHAR2(100),
  esemeny_nev     VARCHAR2(100),
  foglalas_datum  DATE,
  vegosszeg       NUMBER
);
/
CREATE OR REPLACE TYPE ty_foglalas_szuro_list AS TABLE OF ty_foglalas_szuro_type;
/
CREATE OR REPLACE FUNCTION fnc_foglalas_szuro(p_kategoria  IN VARCHAR2
                                             ,p_tagsag_kod IN VARCHAR2
                                             ,p_datum_tol  IN DATE
                                             ,p_datum_ig   IN DATE) RETURN ty_foglalas_szuro_list IS
  v_sql       VARCHAR2(4000);
  v_cur       INTEGER;
  v_rows      INTEGER;
  v_id        NUMBER;
  v_nev       VARCHAR2(100);
  v_esemeny   VARCHAR2(100);
  v_datum     DATE;
  v_vegosszeg NUMBER;
  v_list      ty_foglalas_szuro_list := ty_foglalas_szuro_list();
BEGIN
  v_sql := 'SELECT f.foglalas_id, l.nev, e.esemeny_nev, f.foglalas_datum, f.vegosszeg
            FROM   foglalas f
                   JOIN latogato l ON l.latogato_id = f.latogato_id
                   JOIN esemeny  e ON e.esemeny_id  = f.esemeny_id
            WHERE  1 = 1';
  IF p_kategoria  IS NOT NULL THEN v_sql := v_sql || ' AND e.kategoria = :b_kategoria';        END IF;
  IF p_tagsag_kod IS NOT NULL THEN v_sql := v_sql || ' AND l.tagsag_kod = :b_tagsag';          END IF;
  IF p_datum_tol  IS NOT NULL THEN v_sql := v_sql || ' AND f.foglalas_datum >= :b_tol';        END IF;
  IF p_datum_ig   IS NOT NULL THEN v_sql := v_sql || ' AND f.foglalas_datum < :b_ig + 1';      END IF;
  v_sql := v_sql || ' ORDER BY f.foglalas_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_kategoria  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_kategoria', p_kategoria);   END IF;
  IF p_tagsag_kod IS NOT NULL THEN dbms_sql.bind_variable_char(v_cur, 'b_tagsag', p_tagsag_kod); END IF;
  IF p_datum_tol  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_tol', TRUNC(p_datum_tol));  END IF;
  IF p_datum_ig   IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_ig',  TRUNC(p_datum_ig));   END IF;

  dbms_sql.define_column(v_cur, 1, v_id);
  dbms_sql.define_column(v_cur, 2, v_nev, 100);
  dbms_sql.define_column(v_cur, 3, v_esemeny, 100);
  dbms_sql.define_column(v_cur, 4, v_datum);
  dbms_sql.define_column(v_cur, 5, v_vegosszeg);

  v_rows := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_id);
    dbms_sql.column_value(v_cur, 2, v_nev);
    dbms_sql.column_value(v_cur, 3, v_esemeny);
    dbms_sql.column_value(v_cur, 4, v_datum);
    dbms_sql.column_value(v_cur, 5, v_vegosszeg);
    v_list.EXTEND;
    v_list(v_list.LAST) := ty_foglalas_szuro_type(v_id, v_nev, v_esemeny, v_datum, v_vegosszeg);
  END LOOP;
  dbms_sql.close_cursor(v_cur);
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_foglalas_szuro(p_kategoria=' || p_kategoria || ', p_tagsag_kod=' || p_tagsag_kod
                         || ', p_datum_tol=' || TO_CHAR(p_datum_tol, 'YYYY-MM-DD')
                         || ', p_datum_ig='  || TO_CHAR(p_datum_ig,  'YYYY-MM-DD') || ')');
    IF dbms_sql.is_open(v_cur) THEN dbms_sql.close_cursor(v_cur); END IF;
    RAISE;
END fnc_foglalas_szuro;
/
```

```sql
-- @tag:alt-dynsql  S2 test
SELECT * FROM TABLE(fnc_foglalas_szuro('Koncert', NULL, NULL, DATE '2026-12-02'));
SELECT * FROM TABLE(fnc_foglalas_szuro(NULL, 'N', DATE '2026-12-04', DATE '2026-12-05'));
BEGIN
  dbms_output.put_line('Szűrő nélkül: ' || fnc_foglalas_szuro(NULL, NULL, NULL, NULL).COUNT);
  dbms_output.put_line('Nincs találat: ' || fnc_foglalas_szuro('Opera', NULL, NULL, NULL).COUNT);
END;
/
ALTER TABLE latogato RENAME COLUMN tagsag_kod TO tagsag_x;
DECLARE
  v_list ty_foglalas_szuro_list;
BEGIN
  v_list := fnc_foglalas_szuro(NULL, 'V', DATE '2026-12-01', NULL);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
-- leak check: 1000 failing calls, the open_cursors limit is 300
DECLARE
  v_list ty_foglalas_szuro_list;
  v_kod  NUMBER;
BEGIN
  dbms_output.disable;
  FOR i IN 1 .. 1000 LOOP
    BEGIN
      v_list := fnc_foglalas_szuro(NULL, 'V', NULL, NULL);
    EXCEPTION
      WHEN OTHERS THEN v_kod := SQLCODE;
    END;
  END LOOP;
  dbms_output.enable;
  dbms_output.put_line('1000. hívás: SQLCODE=' || v_kod);
END;
/
ALTER TABLE latogato RENAME COLUMN tagsag_x TO tagsag_kod;
```

```text
FOGLALAS_ID LATOGATO_NEV ESEMENY_NEV       FOGLALAS_D VEGOSSZEG
----------- ------------ ----------------- ---------- ---------
       1000 Kovács Anna  Tavaszi Szimfónia 2026-12-01     30000
       1001 Kovács Anna  Jazz Est          2026-12-02     36000

FOGLALAS_ID LATOGATO_NEV ESEMENY_NEV FOGLALAS_D VEGOSSZEG
----------- ------------ ----------- ---------- ---------
       1003 Nagy Péter   Hamlet      2026-12-04     17000
       1004 Varga Réka   Hamlet      2026-12-05     34000

Szűrő nélkül: 6
Nincs találat: 0

Hiba: ORA-00904: "L"."TAGSAG_KOD": invalid identifier
fnc_foglalas_szuro(p_kategoria=, p_tagsag_kod=V, p_datum_tol=2026-12-01, p_datum_ig=)
Hívó: SQLCODE=-904

1000. hívás: SQLCODE=-904
```

- Without `close_cursor` in the handler, the leak check ends with ORA-01000 (maximum open cursors exceeded).
- Only bind names that are in the text (ORA-01006 otherwise); the `IF` conditions of the text and of the binds must be the same.

</details>

<a id="alt-s3"></a>
#### S3 — `fnc_ugynok_kereso` (ALT_INGATLAN, 11 pont)

Készíts egy `fnc_ugynok_kereso(p_szakterulet, p_statusz, p_min_db, p_max_talalat)` nevű függvényt, amely saját típuslistában (`ty_ugynok_talalat_type`: ügynök azonosító, név, megbízások darabszáma, irányárak összege; `ty_ugynok_talalat_list`) ügynökönként **csoportosítva** adja vissza a legalább egy megbízással rendelkező ügynököket. Dinamikus SQL-lel csak a megadott (nem null) feltételekre szűrj: szakterület, a megbízás státusza, illetve a (szűrt) megbízások darabszáma legalább `p_min_db`. Az értékeket név szerint kösd be; az eredményt **egyetlen lépésben**, tömegesen olvasd be a listába. Ha a találatok száma meghaladja a `p_max_talalat` értéket (alapértelmezés: 100), dobj `tul_sok_talalat` (-20509) kivételt. Hiba esetén írd ki a hibát, a függvény nevét és a paramétereket, minden megnyitott kurzort zárj le, majd dobd tovább az eredeti kivételt.

<details>
<summary><b>Solution S3</b></summary>

```sql
-- @tag:alt-dynsql  S3
CREATE OR REPLACE TYPE ty_ugynok_talalat_type AS OBJECT (
  ugynok_id     NUMBER,
  ugynok_nev    VARCHAR2(50),
  megbizas_db   NUMBER,
  ossz_iranyar  NUMBER
);
/
CREATE OR REPLACE TYPE ty_ugynok_talalat_list AS TABLE OF ty_ugynok_talalat_type;
/
CREATE OR REPLACE FUNCTION fnc_ugynok_kereso(p_szakterulet IN VARCHAR2
                                            ,p_statusz     IN VARCHAR2
                                            ,p_min_db      IN NUMBER
                                            ,p_max_talalat IN NUMBER DEFAULT 100) RETURN ty_ugynok_talalat_list IS
  tul_sok_talalat EXCEPTION;
  PRAGMA EXCEPTION_INIT(tul_sok_talalat, -20509);
  v_sql  VARCHAR2(4000);
  v_cur  INTEGER;
  v_rows INTEGER;
  v_ref  SYS_REFCURSOR;
  v_list ty_ugynok_talalat_list;
BEGIN
  v_sql := 'SELECT ty_ugynok_talalat_type(u.ugynok_id, u.ugynok_nev, COUNT(*), SUM(m.iranyar))
            FROM   ugynok u
                   JOIN megbizas m ON m.ugynok_id = u.ugynok_id
            WHERE  1 = 1';
  IF p_szakterulet IS NOT NULL THEN v_sql := v_sql || ' AND u.szakterulet = :b_szakterulet'; END IF;
  IF p_statusz     IS NOT NULL THEN v_sql := v_sql || ' AND m.statusz = :b_statusz';         END IF;
  v_sql := v_sql || ' GROUP BY u.ugynok_id, u.ugynok_nev';
  IF p_min_db      IS NOT NULL THEN v_sql := v_sql || ' HAVING COUNT(*) >= :b_min_db';       END IF;
  v_sql := v_sql || ' ORDER BY SUM(m.iranyar) DESC';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);
  IF p_szakterulet IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_szakterulet', p_szakterulet); END IF;
  IF p_statusz     IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_statusz', p_statusz);         END IF;
  IF p_min_db      IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_min_db', p_min_db);           END IF;
  v_rows := dbms_sql.execute(v_cur);

  v_ref := dbms_sql.to_refcursor(v_cur);               -- from here v_ref owns the cursor
  FETCH v_ref BULK COLLECT INTO v_list LIMIT p_max_talalat + 1;      -- one more than allowed
  IF v_list.COUNT > p_max_talalat THEN
    raise_application_error(-20509, 'Túl sok találat, szűkítse a feltételeket');
  END IF;
  CLOSE v_ref;
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_ugynok_kereso(p_szakterulet=' || p_szakterulet || ', p_statusz=' || p_statusz
                         || ', p_min_db=' || p_min_db || ', p_max_talalat=' || p_max_talalat || ')');
    IF v_ref%ISOPEN THEN                               -- error after the conversion
      CLOSE v_ref;
      dbms_output.put_line('Lezárva: ref cursor');
    ELSIF dbms_sql.is_open(v_cur) THEN                 -- error in parse / bind / execute
      dbms_sql.close_cursor(v_cur);
      dbms_output.put_line('Lezárva: DBMS_SQL kurzor');
    END IF;
    RAISE;
END fnc_ugynok_kereso;
/
```

```sql
-- @tag:alt-dynsql  S3 test
SELECT * FROM TABLE(fnc_ugynok_kereso(NULL, NULL, NULL));
SELECT * FROM TABLE(fnc_ugynok_kereso('Lakossági', 'AKTIV', 2));
DECLARE
  v_list ty_ugynok_talalat_list;
  PROCEDURE teszt(p_szakterulet VARCHAR2, p_max NUMBER) IS
  BEGIN
    v_list := fnc_ugynok_kereso(p_szakterulet, NULL, NULL, p_max);
    dbms_output.put_line('Találatok: ' || v_list.COUNT);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt('Ipari', 100);                                 -- no match: empty list
  teszt(NULL, 3);                                      -- exactly at the limit
  teszt(NULL, 2);                                      -- error 1: raised while the ref cursor is open
  -- error 2: FETCH itself fails, the name is longer than the 50 character attribute
  UPDATE ugynok SET ugynok_nev = RPAD(ugynok_nev, 60, '.') WHERE ugynok_id = 200;
  teszt('Lakossági', 100);
  ROLLBACK;
END;
/
-- error 3: missing column (raised by parse)
ALTER TABLE ugynok RENAME COLUMN szakterulet TO szakterulet_x;
DECLARE
  v_list ty_ugynok_talalat_list;
BEGIN
  v_list := fnc_ugynok_kereso('Lakossági', NULL, 1);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE ugynok RENAME COLUMN szakterulet_x TO szakterulet;
```

```text
UGYNOK_ID UGYNOK_NEV     MEGBIZAS_DB OSSZ_IRANYAR
--------- -------------- ----------- ------------
      200 Kovács Gergely           2    170000000
      201 Szabó Eszter             2    100000000
      202 Tóth Barnabás            1     32000000

UGYNOK_ID UGYNOK_NEV     MEGBIZAS_DB OSSZ_IRANYAR
--------- -------------- ----------- ------------
      200 Kovács Gergely           2    170000000

Találatok: 0
Találatok: 3
Hiba: ORA-20509: Túl sok találat, szűkítse a feltételeket
fnc_ugynok_kereso(p_szakterulet=, p_statusz=, p_min_db=, p_max_talalat=2)
Lezárva: ref cursor
Hívó: SQLCODE=-20509
Hiba: ORA-22814: attribute or element value is larger than specified in type
fnc_ugynok_kereso(p_szakterulet=Lakossági, p_statusz=, p_min_db=, p_max_talalat=100)
Hívó: SQLCODE=-22814

Hiba: ORA-00904: "U"."SZAKTERULET": invalid identifier
fnc_ugynok_kereso(p_szakterulet=Lakossági, p_statusz=, p_min_db=1, p_max_talalat=100)
Lezárva: DBMS_SQL kurzor
Hívó: SQLCODE=-904
```

- After `to_refcursor` the integer id is invalid, only `CLOSE v_ref` works; before it only `close_cursor`. The handler needs both branches. After a failed (error 2) or exhausted `FETCH` the `%ISOPEN` of the ref cursor is already FALSE on 11.2.0.2: neither branch runs, and no cursor leaks.
- The count filter is a condition on a group: in `WHERE` it raises ORA-00934. The `HAVING` text must come after `GROUP BY` and before `ORDER BY`.

</details>

<a id="alt-s4"></a>
#### S4 — `prc_esemeny_lista` (ALT_JEGY, 9 pont)

Készíts egy `prc_esemeny_lista(p_kategoria IN, p_max_ar IN, p_csak_szabad IN, p_eredmeny OUT SYS_REFCURSOR)` nevű tárolt eljárást, amely az eseményeket (azonosító, név, jegyár, szabad hely) nyitott kurzorként adja vissza a hívónak, dátum szerint rendezve. Dinamikus SQL-lel csak a megadott (nem null) feltételekre szűrj; `p_csak_szabad = 'I'` esetén csak a szabad hellyel rendelkező események jelenjenek meg, `'N'` esetén mind, más érték esetén dobj `ervenytelen_kapcsolo` (-20504) kivételt. Hiba esetén írd ki a hibát, az eljárás nevét és a paramétereket, a kurzor ne maradjon nyitva, majd dobd tovább a hibát. Írj a teszteléshez egy blokkot, amely bejárja és lezárja a kapott kurzort.

<details>
<summary><b>Solution S4</b></summary>

```sql
-- @tag:alt-dynsql  S4
CREATE OR REPLACE PROCEDURE prc_esemeny_lista(p_kategoria   IN  VARCHAR2
                                             ,p_max_ar      IN  NUMBER
                                             ,p_csak_szabad IN  VARCHAR2
                                             ,p_eredmeny    OUT SYS_REFCURSOR) IS
  ervenytelen_kapcsolo EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_kapcsolo, -20504);
  v_sql VARCHAR2(4000);
BEGIN
  IF p_csak_szabad IS NULL OR p_csak_szabad NOT IN ('I', 'N') THEN
    raise_application_error(-20504, 'A kapcsoló értéke csak I vagy N lehet');
  END IF;

  v_sql := 'SELECT e.esemeny_id, e.esemeny_nev, e.jegy_ar, e.szabad_hely FROM esemeny e WHERE 1 = 1'
           || CASE WHEN p_kategoria IS NOT NULL THEN ' AND e.kategoria = :b_kategoria'
                                                ELSE ' AND :b_kategoria IS NULL' END
           || CASE WHEN p_max_ar    IS NOT NULL THEN ' AND e.jegy_ar <= :b_max_ar'
                                                ELSE ' AND :b_max_ar IS NULL'    END
           || CASE WHEN p_csak_szabad = 'I'     THEN ' AND e.szabad_hely > 0'    END
           || ' ORDER BY e.esemeny_datum';

  OPEN p_eredmeny FOR v_sql USING p_kategoria, p_max_ar;             -- no CLOSE: the caller fetches
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_esemeny_lista(p_kategoria=' || p_kategoria || ', p_max_ar=' || p_max_ar
                         || ', p_csak_szabad=' || p_csak_szabad || ')');
    IF p_eredmeny%ISOPEN THEN CLOSE p_eredmeny; END IF;
    RAISE;
END prc_esemeny_lista;
/
```

```sql
-- @tag:alt-dynsql  S4 test
DECLARE
  PROCEDURE teszt(p_kategoria VARCHAR2, p_max_ar NUMBER, p_csak_szabad VARCHAR2) IS
    v_ref SYS_REFCURSOR;
    v_id  NUMBER; v_nev VARCHAR2(100); v_ar NUMBER; v_hely NUMBER;
  BEGIN
    dbms_output.put_line('[' || p_kategoria || ', ' || p_max_ar || ', ' || p_csak_szabad || ']');
    prc_esemeny_lista(p_kategoria, p_max_ar, p_csak_szabad, v_ref);
    LOOP
      FETCH v_ref INTO v_id, v_nev, v_ar, v_hely;
      EXIT WHEN v_ref%NOTFOUND;
      dbms_output.put_line('  ' || v_id || ' ' || v_nev || ', ' || v_ar || ' Ft, ' || v_hely || ' hely');
    END LOOP;
    dbms_output.put_line('  sorok: ' || v_ref%ROWCOUNT);
    CLOSE v_ref;
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt(NULL, 10000, 'N');
  teszt(NULL, 10000, 'I');
  teszt('Koncert', NULL, 'I');
  teszt('Opera', NULL, 'N');
  teszt('Koncert', 1, 'X');
END;
/
ALTER TABLE esemeny RENAME COLUMN jegy_ar TO jegy_ar_x;
DECLARE
  v_ref SYS_REFCURSOR;
BEGIN
  prc_esemeny_lista('Koncert', 1, 'N', v_ref);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE esemeny RENAME COLUMN jegy_ar_x TO jegy_ar;
```

```text
[, 10000, N]
  2004 Stand-up Gála, 9000 Ft, 0 hely
  2001 Hamlet, 8500 Ft, 3 hely
  2003 Modern Fotóművészet, 4500 Ft, 50 hely
  sorok: 3
[, 10000, I]
  2001 Hamlet, 8500 Ft, 3 hely
  2003 Modern Fotóművészet, 4500 Ft, 50 hely
  sorok: 2
[Koncert, , I]
  2000 Tavaszi Szimfónia, 15000 Ft, 10 hely
  2002 Jazz Est, 12000 Ft, 20 hely
  sorok: 2
[Opera, , N]
  sorok: 0
[Koncert, 1, X]
Hiba: ORA-20504: A kapcsoló értéke csak I vagy N lehet
prc_esemeny_lista(p_kategoria=Koncert, p_max_ar=1, p_csak_szabad=X)
Hívó: SQLCODE=-20504

Hiba: ORA-00904: "E"."JEGY_AR": invalid identifier
prc_esemeny_lista(p_kategoria=Koncert, p_max_ar=1, p_csak_szabad=N)
Hívó: SQLCODE=-904
```

- `OPEN … FOR` finds no "no data" error: an empty result is an open cursor whose first `FETCH` sets `%NOTFOUND`.
- Closing the cursor on the normal path (inside the procedure) makes the caller's `FETCH` fail with ORA-01001.

</details>

<a id="alt-s5"></a>
#### S5 — `fnc_megbizas_rendezo` (ALT_INGATLAN, 10 pont)

Készíts egy `fnc_megbizas_rendezo(p_operator, p_iranyar, p_oszlop, p_irany)` nevű függvényt, amely a megbízásokat (azonosító, helyrajzi szám, település, státusz, irányár – saját típuslistában) úgy adja vissza, hogy az irányárat a megadott operátorral (`=`, `<>`, `<`, `<=`, `>`, `>=`) hasonlítja a megadott értékhez, és a megadott oszlop (`IRANYAR`, `HATARIDO`, `TELEPULES`) szerint, a megadott irányban (`ASC` / `DESC`, NULL esetén `ASC`) rendezi. A kis- és nagybetű ne számítson. Az operátor, az oszlop és az irány csak a felsorolt értékek egyike lehet, különben dobj `ervenytelen_parameter` (-20505) kivételt. Az irányárat bindold. Hiba esetén írd ki a hibát, a függvény nevét és a paramétereket, majd dobd tovább a hibát.

<details>
<summary><b>Solution S5</b></summary>

```sql
-- @tag:alt-dynsql  S5
CREATE OR REPLACE TYPE ty_megbizas_rendezo_type AS OBJECT (
  megbizas_id     NUMBER,
  helyrajzi_szam  VARCHAR2(20),
  telepules       VARCHAR2(50),
  statusz         VARCHAR2(20),
  iranyar         NUMBER
);
/
CREATE OR REPLACE TYPE ty_megbizas_rendezo_list AS TABLE OF ty_megbizas_rendezo_type;
/
CREATE OR REPLACE FUNCTION fnc_megbizas_rendezo(p_operator IN VARCHAR2
                                               ,p_iranyar  IN NUMBER
                                               ,p_oszlop   IN VARCHAR2
                                               ,p_irany    IN VARCHAR2) RETURN ty_megbizas_rendezo_list IS
  ervenytelen_parameter EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_parameter, -20505);
  v_oszlop VARCHAR2(30);
  v_irany  VARCHAR2(4);
  v_sql    VARCHAR2(4000);
  v_list   ty_megbizas_rendezo_list;
BEGIN
  IF p_operator IS NULL OR p_operator NOT IN ('=', '<>', '<', '<=', '>', '>=') THEN
    raise_application_error(-20505, 'Nem engedélyezett operátor');
  END IF;

  -- only literals from the source get into the text, never the parameter itself
  v_oszlop := CASE UPPER(p_oszlop)
                WHEN 'IRANYAR'   THEN 'm.iranyar'
                WHEN 'HATARIDO'  THEN 'm.hatarido'
                WHEN 'TELEPULES' THEN 'i.telepules'
              END;
  IF v_oszlop IS NULL THEN
    raise_application_error(-20505, 'Nem engedélyezett oszlop');
  END IF;

  v_irany := CASE UPPER(NVL(p_irany, 'ASC')) WHEN 'ASC' THEN 'ASC' WHEN 'DESC' THEN 'DESC' END;
  IF v_irany IS NULL THEN
    raise_application_error(-20505, 'Nem engedélyezett rendezési irány');
  END IF;

  v_sql := 'SELECT ty_megbizas_rendezo_type(m.megbizas_id, i.helyrajzi_szam, i.telepules, m.statusz, m.iranyar)
            FROM   megbizas m
                   JOIN ingatlan i ON i.ingatlan_id = m.ingatlan_id
            WHERE  m.iranyar ' || p_operator || ' :b_iranyar
            ORDER  BY ' || v_oszlop || ' ' || v_irany || ', m.megbizas_id';
  EXECUTE IMMEDIATE v_sql BULK COLLECT INTO v_list USING p_iranyar;
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_megbizas_rendezo(p_operator=' || p_operator || ', p_iranyar=' || p_iranyar
                         || ', p_oszlop=' || p_oszlop || ', p_irany=' || p_irany || ')');
    RAISE;
END fnc_megbizas_rendezo;
/
```

```sql
-- @tag:alt-dynsql  S5 test
SELECT * FROM TABLE(fnc_megbizas_rendezo('>=', 48000000, 'telepules', NULL));
DECLARE
  PROCEDURE teszt(p_op VARCHAR2, p_ar NUMBER, p_oszlop VARCHAR2, p_irany VARCHAR2) IS
    v_list ty_megbizas_rendezo_list;
  BEGIN
    v_list := fnc_megbizas_rendezo(p_op, p_ar, p_oszlop, p_irany);
    dbms_output.put(p_op || ' ' || p_ar || ' ' || p_oszlop || ' ' || p_irany || ' ->');
    FOR i IN 1 .. v_list.COUNT LOOP
      dbms_output.put(' ' || v_list(i).megbizas_id);
    END LOOP;
    dbms_output.new_line;
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt('<>', 48000000, 'IRANYAR', 'DESC');
  teszt('<',  60000000, 'HATARIDO', 'asc');
  teszt('LIKE', 1, 'IRANYAR', 'ASC');
  teszt('>', 1, '(SELECT 1 FROM dual)', 'ASC');
  teszt('>', 1, 'IRANYAR', 'DESC, 1/0');
END;
/
```

```text
MEGBIZAS_ID HELYRAJZI_SZAM TELEPULES STATUSZ    IRANYAR
----------- -------------- --------- --------- --------
          2 8820/12        Budapest  ELADVA    48000000
          3 310/4          Győr      AKTIV     92000000
          1 1452/3         Pécs      AKTIV     78000000
          5 1452/3         Pécs      TERVEZETT 52000000

<> 48000000 IRANYAR DESC -> 3 1 5 4
< 60000000 HATARIDO asc -> 2 4 5
Hiba: ORA-20505: Nem engedélyezett operátor
fnc_megbizas_rendezo(p_operator=LIKE, p_iranyar=1, p_oszlop=IRANYAR, p_irany=ASC)
Hívó: SQLCODE=-20505
Hiba: ORA-20505: Nem engedélyezett oszlop
fnc_megbizas_rendezo(p_operator=>, p_iranyar=1, p_oszlop=(SELECT 1 FROM dual), p_irany=ASC)
Hívó: SQLCODE=-20505
Hiba: ORA-20505: Nem engedélyezett rendezési irány
fnc_megbizas_rendezo(p_operator=>, p_iranyar=1, p_oszlop=IRANYAR, p_irany=DESC, 1/0)
Hívó: SQLCODE=-20505
```

- `ORDER BY :b_oszlop` runs without error but sorts by a constant, so the order is unchanged. Identifiers and keywords cannot be bound.
- `p_operator NOT IN (…)` is NULL (not TRUE) for a NULL parameter: the check needs the explicit `IS NULL`.

</details>

<a id="alt-s6"></a>
#### S6 — `prc_esemeny_noveles` (ALT_JEGY, 10 pont)

Készíts egy `prc_esemeny_noveles(p_oszlop IN, p_valtozas IN, p_kategoria IN, p_lista OUT, p_db OUT)` nevű tárolt eljárást, amely egy kategória összes eseményénél a megadott oszlop (`JEGY_AR` vagy `SZABAD_HELY`) értékét `p_valtozas` értékkel növeli (negatív érték esetén csökkenti).

- A módosítást **egyetlen dinamikus UPDATE** végezze; az utasítás adja vissza a módosított események nevét és új értékét (utólagos lekérdezés nem használható). `p_lista`: `név=új érték` párok `'; '` elválasztóval; `p_db`: a módosított sorok száma.
- Nem engedélyezett oszlop → `ervenytelen_oszlop` (-20506); ha egyetlen sor sem módosult → `nincs_modositott_sor` (-20507) kivétel.
- Minden hibát írj ki a hibaüzenettel, az eljárás nevével és a paraméterekkel, majd dobd tovább az eredeti kivételt. Hiba esetén egyetlen sor se módosuljon.

<details>
<summary><b>Solution S6</b></summary>

```sql
-- @tag:alt-dynsql  S6
CREATE OR REPLACE PROCEDURE prc_esemeny_noveles(p_oszlop    IN  VARCHAR2
                                               ,p_valtozas  IN  NUMBER
                                               ,p_kategoria IN  VARCHAR2
                                               ,p_lista     OUT VARCHAR2
                                               ,p_db        OUT NUMBER) IS
  ervenytelen_oszlop   EXCEPTION;
  nincs_modositott_sor EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_oszlop,   -20506);
  PRAGMA EXCEPTION_INIT(nincs_modositott_sor, -20507);
  TYPE ty_nev_tab IS TABLE OF VARCHAR2(100);
  TYPE ty_szam_tab IS TABLE OF NUMBER;
  v_oszlop  VARCHAR2(30);
  v_nevek   ty_nev_tab;
  v_ertekek ty_szam_tab;
BEGIN
  v_oszlop := CASE UPPER(p_oszlop) WHEN 'JEGY_AR'     THEN 'jegy_ar'
                                   WHEN 'SZABAD_HELY' THEN 'szabad_hely' END;
  IF v_oszlop IS NULL THEN
    raise_application_error(-20506, 'Nem módosítható oszlop');
  END IF;

  EXECUTE IMMEDIATE 'UPDATE esemeny SET ' || v_oszlop || ' = ' || v_oszlop || ' + :b_valtozas'
                    || ' WHERE kategoria = :b_kategoria'
                    || ' RETURNING esemeny_nev, ' || v_oszlop || ' INTO :b_nev, :b_ertek'
    USING p_valtozas, p_kategoria
    RETURNING BULK COLLECT INTO v_nevek, v_ertekek;
  p_db := SQL%ROWCOUNT;                                -- directly after EXECUTE IMMEDIATE

  IF p_db = 0 THEN
    raise_application_error(-20507, 'Egyetlen esemény sem módosult');
  END IF;
  FOR i IN 1 .. v_nevek.COUNT LOOP
    p_lista := p_lista || CASE WHEN i > 1 THEN '; ' END || v_nevek(i) || '=' || v_ertekek(i);
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_esemeny_noveles(p_oszlop=' || p_oszlop || ', p_valtozas=' || p_valtozas
                         || ', p_kategoria=' || p_kategoria || ')');
    RAISE;
END prc_esemeny_noveles;
/
```

```sql
-- @tag:alt-dynsql  S6 test
DECLARE
  PROCEDURE teszt(p_oszlop VARCHAR2, p_valtozas NUMBER, p_kategoria VARCHAR2) IS
    v_lista VARCHAR2(4000); v_db NUMBER;
  BEGIN
    prc_esemeny_noveles(p_oszlop, p_valtozas, p_kategoria, v_lista, v_db);
    dbms_output.put_line(v_db || ' sor: ' || v_lista);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt('jegy_ar', 500, 'Koncert');
  teszt('SZABAD_HELY', -5, 'Koncert');
  teszt('SZABAD_HELY', -10, 'Koncert');                -- 5 - 10 < 0, the other row would be valid
  teszt('JEGY_AR', 1, 'Opera');
  teszt('esemeny_id', 1, 'Koncert');
END;
/
SELECT esemeny_nev, jegy_ar, szabad_hely FROM esemeny WHERE kategoria = 'Koncert' ORDER BY esemeny_id;
ROLLBACK;
```

```text
2 sor: Tavaszi Szimfónia=15500; Jazz Est=12500
2 sor: Tavaszi Szimfónia=5; Jazz Est=15
Hiba: ORA-02290: check constraint (ALT_JEGY.ESEMENY_SZABAD_HELY_CK) violated
prc_esemeny_noveles(p_oszlop=SZABAD_HELY, p_valtozas=-10, p_kategoria=Koncert)
Hívó: SQLCODE=-2290
Hiba: ORA-20507: Egyetlen esemény sem módosult
prc_esemeny_noveles(p_oszlop=JEGY_AR, p_valtozas=1, p_kategoria=Opera)
Hívó: SQLCODE=-20507
Hiba: ORA-20506: Nem módosítható oszlop
prc_esemeny_noveles(p_oszlop=esemeny_id, p_valtozas=1, p_kategoria=Koncert)
Hívó: SQLCODE=-20506

ESEMENY_NEV       JEGY_AR SZABAD_HELY
----------------- ------- -----------
Tavaszi Szimfónia   15500           5
Jazz Est            12500          15
```

- An `UPDATE` with no matching row is not an error; without the `SQL%ROWCOUNT` check the caller gets a NULL list. Any SQL executed in between overwrites `SQL%ROWCOUNT`.
- Statement-level atomicity: the check constraint error on one row undoes the whole `UPDATE`, no savepoint is needed for a single statement.

</details>

<a id="alt-s7"></a>
#### S7 — `prc_statusz_archival` (ALT_INGATLAN, 11 pont)

Készíts egy `prc_statusz_archival(p_statusz IN, p_hatarido IN, p_db OUT)` nevű tárolt eljárást, amely a megadott státuszú, `p_hatarido` napjáig lejáró megbízásokat az `arch_<státusz>` nevű táblába másolja.

- Ha a tábla még nem létezik (ellenőrzés a `user_tables` nézetből), az eljárás hozza létre a `megbizas` tábla szerkezete alapján, egy további `archivalva` (dátum) oszloppal.
- A sorokat egyetlen dinamikus INSERT … SELECT másolja; a már archivált megbízás ne kerüljön be még egyszer. Az értékeket bindold; az eljárás bármennyiszer futtatható legyen. `p_db`: a most archivált sorok száma.
- A státusz a tábla nevébe kerül: ellenőrizd, hogy szabályos SQL név legyen.
- Hiba esetén írd ki a hibát, az eljárás nevét és a paramétereket, majd dobd tovább a hibát.

<details>
<summary><b>Solution S7</b></summary>

```sql
-- @tag:alt-dynsql  S7
CREATE OR REPLACE PROCEDURE prc_statusz_archival(p_statusz  IN  VARCHAR2
                                                ,p_hatarido IN  DATE
                                                ,p_db       OUT NUMBER) IS
  v_tabla  VARCHAR2(30);
  v_letezo NUMBER;
BEGIN
  v_tabla := UPPER(dbms_assert.simple_sql_name('arch_' || p_statusz));     -- ORA-44003 if not a valid name

  SELECT COUNT(*) INTO v_letezo FROM user_tables t WHERE t.table_name = v_tabla;
  IF v_letezo = 0 THEN
    EXECUTE IMMEDIATE 'CREATE TABLE ' || v_tabla
                      || ' AS SELECT m.*, SYSDATE AS archivalva FROM megbizas m WHERE 1 = 0';
    dbms_output.put_line('Tábla létrehozva: ' || v_tabla);
  END IF;

  EXECUTE IMMEDIATE 'INSERT INTO ' || v_tabla
                    || ' SELECT m.*, :b_most FROM megbizas m'
                    || ' WHERE  m.statusz = :b_statusz AND m.hatarido < :b_hatarido'
                    || ' AND    NOT EXISTS (SELECT 1 FROM ' || v_tabla || ' a'
                    || '                    WHERE a.megbizas_id = m.megbizas_id)'
    USING SYSDATE, p_statusz, TRUNC(p_hatarido) + 1;
  p_db := SQL%ROWCOUNT;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_statusz_archival(p_statusz=' || p_statusz
                         || ', p_hatarido=' || TO_CHAR(p_hatarido, 'YYYY-MM-DD') || ')');
    RAISE;
END prc_statusz_archival;
/
```

```sql
-- @tag:alt-dynsql  S7 test
DECLARE
  PROCEDURE teszt(p_statusz VARCHAR2, p_hatarido DATE) IS
    v_db NUMBER;
  BEGIN
    prc_statusz_archival(p_statusz, p_hatarido, v_db);
    dbms_output.put_line(p_statusz || ' ' || TO_CHAR(p_hatarido, 'YYYY-MM-DD') || ': ' || v_db || ' sor');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt('AKTIV', DATE '2027-02-15');                   -- creates the table, copies 1
  teszt('AKTIV', DATE '2027-12-31');                   -- only the new one (3)
  teszt('AKTIV', DATE '2027-12-31');                   -- nothing new
  teszt('ELADVA', DATE '2026-01-01');                  -- table created, no rows
  teszt('X AS SELECT * FROM ugynok --', DATE '2027-01-01');
END;
/
SELECT megbizas_id, statusz, iranyar, hatarido FROM arch_aktiv ORDER BY megbizas_id;
SELECT table_name FROM user_tables WHERE table_name LIKE 'ARCH%' ORDER BY table_name;
DROP TABLE arch_aktiv PURGE;
DROP TABLE arch_eladva PURGE;
```

```text
Tábla létrehozva: ARCH_AKTIV
AKTIV 2027-02-15: 1 sor
AKTIV 2027-12-31: 1 sor
AKTIV 2027-12-31: 0 sor
Tábla létrehozva: ARCH_ELADVA
ELADVA 2026-01-01: 0 sor
Hiba: ORA-44003: invalid SQL name
prc_statusz_archival(p_statusz=X AS SELECT * FROM ugynok --, p_hatarido=2027-01-01)
Hívó: SQLCODE=-44003

MEGBIZAS_ID STATUSZ  IRANYAR HATARIDO
----------- ------- -------- ----------
          1 AKTIV   78000000 2027-02-15
          3 AKTIV   92000000 2027-04-10

TABLE_NAME
-----------
ARCH_AKTIV
ARCH_ELADVA
```

- DDL commits the caller's open transaction, also when the `CREATE` itself fails. `CREATE TABLE` inside a definer-rights procedure needs the privilege granted directly, not through a role (ORA-01031).
- A static `INSERT INTO arch_aktiv` in the same procedure would not compile before the first run (ORA-00942); object names cannot be bound, values in DDL neither (ORA-01027).

</details>

<a id="alt-s8"></a>
#### S8 — `prc_osszesito_futtat` (ALT_JEGY, 11 pont)

Hozz létre egy `ty_szam_list` nevű szám listatípust, majd:

- `prc_osszeg_latogato(p_idk IN ty_szam_list, p_db OUT, p_osszeg OUT)` és `prc_osszeg_esemeny(…)` ugyanezzel a szignatúrával: a listában szereplő látogatók, illetve események nem `'TOROLT'` foglalásainak darabszáma és végösszege, **dinamikus SQL-lel**; a lista tetszőleges hosszúságú lehet, az elemeit nem fűzheted a szöveghez.
- `prc_osszesito_futtat(p_tipus IN, p_idk IN, p_db OUT, p_osszeg OUT)`: a `p_tipus` (`LATOGATO` / `ESEMENY`) alapján a megfelelő eljárást egy **dinamikus PL/SQL blokkból** hívja meg, név szerinti paraméterátadással, bemenő és kimenő bind változókkal. Más típus esetén dobj `ervenytelen_tipus` (-20508) kivételt.
- Hiba esetén írd ki a hibát, az eljárás nevét és a paramétereket (a lista elemeit is), majd dobd tovább a hibát.

<details>
<summary><b>Solution S8</b></summary>

```sql
-- @tag:alt-dynsql  S8
CREATE OR REPLACE TYPE ty_szam_list AS TABLE OF NUMBER;
/
CREATE OR REPLACE PROCEDURE prc_osszeg_latogato(p_idk    IN  ty_szam_list
                                               ,p_db     OUT NUMBER
                                               ,p_osszeg OUT NUMBER) IS
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*), NVL(SUM(f.vegosszeg), 0) FROM foglalas f
                     WHERE  f.statusz <> :b_torolt
                     AND    f.latogato_id IN (SELECT t.column_value FROM TABLE(:b_idk) t)'
    INTO p_db, p_osszeg
    USING 'TOROLT', p_idk;
END prc_osszeg_latogato;
/
CREATE OR REPLACE PROCEDURE prc_osszeg_esemeny(p_idk    IN  ty_szam_list
                                              ,p_db     OUT NUMBER
                                              ,p_osszeg OUT NUMBER) IS
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*), NVL(SUM(f.vegosszeg), 0) FROM foglalas f
                     WHERE  f.statusz <> :b_torolt
                     AND    f.esemeny_id IN (SELECT t.column_value FROM TABLE(:b_idk) t)'
    INTO p_db, p_osszeg
    USING 'TOROLT', p_idk;
END prc_osszeg_esemeny;
/
CREATE OR REPLACE PROCEDURE prc_osszesito_futtat(p_tipus  IN  VARCHAR2
                                                ,p_idk    IN  ty_szam_list
                                                ,p_db     OUT NUMBER
                                                ,p_osszeg OUT NUMBER) IS
  ervenytelen_tipus EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_tipus, -20508);
  v_eljaras VARCHAR2(30);

  FUNCTION lista_szoveg RETURN VARCHAR2 IS
    v_szoveg VARCHAR2(4000);
  BEGIN
    IF p_idk IS NULL THEN RETURN 'NULL'; END IF;
    FOR i IN 1 .. LEAST(p_idk.COUNT, 20) LOOP
      v_szoveg := v_szoveg || CASE WHEN i > 1 THEN ',' END || p_idk(i);
    END LOOP;
    RETURN '[' || v_szoveg || ']';
  END;
BEGIN
  v_eljaras := CASE UPPER(p_tipus) WHEN 'LATOGATO' THEN 'prc_osszeg_latogato'
                                   WHEN 'ESEMENY'  THEN 'prc_osszeg_esemeny' END;
  IF v_eljaras IS NULL THEN
    raise_application_error(-20508, 'Ismeretlen összesítőtípus');
  END IF;

  EXECUTE IMMEDIATE 'BEGIN ' || v_eljaras
                    || '(p_idk => :b_idk, p_db => :b_db, p_osszeg => :b_osszeg); END;'
    USING IN p_idk, OUT p_db, OUT p_osszeg;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_osszesito_futtat(p_tipus=' || p_tipus || ', p_idk=' || lista_szoveg || ')');
    RAISE;
END prc_osszesito_futtat;
/
```

```sql
-- @tag:alt-dynsql  S8 test
DECLARE
  PROCEDURE teszt(p_tipus VARCHAR2, p_idk ty_szam_list) IS
    v_db NUMBER; v_osszeg NUMBER;
  BEGIN
    prc_osszesito_futtat(p_tipus, p_idk, v_db, v_osszeg);
    dbms_output.put_line(p_tipus || ': ' || v_db || ' db, ' || v_osszeg || ' Ft');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt('latogato', ty_szam_list(12500));
  teszt('LATOGATO', ty_szam_list(12500, 12501, 12502, 12503, 12504));
  teszt('ESEMENY',  ty_szam_list(2000, 2001, 2000));   -- duplicate id: rows are not doubled
  teszt('ESEMENY',  ty_szam_list());                   -- empty list
  teszt('HELYSZIN', ty_szam_list(1, 2));
END;
/
ALTER TABLE foglalas RENAME COLUMN vegosszeg TO vegosszeg_x;
DECLARE
  v_db NUMBER; v_osszeg NUMBER;
BEGIN
  prc_osszesito_futtat('ESEMENY', ty_szam_list(2000, 2001), v_db, v_osszeg);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE foglalas RENAME COLUMN vegosszeg_x TO vegosszeg;
```

```text
latogato: 2 db, 66000 Ft
LATOGATO: 4 db, 115000 Ft
ESEMENY: 3 db, 79000 Ft
ESEMENY: 0 db, 0 Ft
Hiba: ORA-20508: Ismeretlen összesítőtípus
prc_osszesito_futtat(p_tipus=HELYSZIN, p_idk=[1,2])
Hívó: SQLCODE=-20508

Hiba: ORA-00904: "F"."VEGOSSZEG": invalid identifier
prc_osszesito_futtat(p_tipus=ESEMENY, p_idk=[2000,2001])
Hívó: SQLCODE=-904
```

- Binding the string `'2000,2001'` to `IN (:b)` compares with one value and raises ORA-01722. The collection type must be created at schema level; a type declared in a block or package cannot be used in `TABLE()` in 11g.
- A PL/SQL block needs `BEGIN … END;` **with** the closing semicolon, a SQL statement must not have one (ORA-00911). `OUT` binds must be marked in `USING` (default is `IN`).

</details>

### Packages and triggers

<a id="alt-p1"></a>
#### P1 — `pkg_ar_kezelo` + trigger (ALT_INGATLAN, 11 pont)

Készíts egy `pkg_ar_kezelo` nevű csomagot egy `prc_iranyar_modosit(p_megbizas_id, p_uj_iranyar)` eljárással.

- Ellenőrizd, hogy az új irányár nem null és pozitív-e (`ervenytelen_iranyar`, -20510), majd kérdezd le a megbízást sor típusú változóba úgy, hogy más ne tudja közben módosítani; nem létező megbízás esetén dobd a `nem_letezo_megbizas` (-20511), `'ELADVA'` státuszú megbízás esetén a `lezart_megbizas` (-20512) kivételt. Ezután módosítsd az irányárat.
- Készíts triggert a `megbizas` táblára, amely megakadályozza, hogy az **irányárat vagy az ügynököt** közvetlen UPDATE utasítással módosítsák: ilyenkor dobjon `tiltott_modositas` (-20513) kivételt. Az irányár kizárólag a fenti eljáráson keresztül módosítható; a többi oszlop (pl. státusz) közvetlenül is.
- A kivételeket a csomag fejlécében deklaráld. Sikertelen eljáráshívás után a közvetlen módosítás továbbra is tiltott maradjon.
- Minden hibát írj ki a hibaüzenettel, a csomag.eljárás nevével és a paraméterekkel, majd dobd tovább a hibát!

<details>
<summary><b>Solution P1</b></summary>

```sql
-- @tag:alt-package  P1
CREATE OR REPLACE PACKAGE pkg_ar_kezelo AS
  ervenytelen_iranyar EXCEPTION;
  nem_letezo_megbizas EXCEPTION;
  lezart_megbizas     EXCEPTION;
  tiltott_modositas   EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_iranyar, -20510);
  PRAGMA EXCEPTION_INIT(nem_letezo_megbizas, -20511);
  PRAGMA EXCEPTION_INIT(lezart_megbizas,     -20512);
  PRAGMA EXCEPTION_INIT(tiltott_modositas,   -20513);

  FUNCTION  modositas_engedelyezett RETURN BOOLEAN;    -- read-only access for the trigger
  PROCEDURE prc_iranyar_modosit(p_megbizas_id IN NUMBER, p_uj_iranyar IN NUMBER);
END pkg_ar_kezelo;
/
CREATE OR REPLACE PACKAGE BODY pkg_ar_kezelo AS
  gv_engedelyezett BOOLEAN := FALSE;                   -- one value per session

  FUNCTION modositas_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_engedelyezett;
  END modositas_engedelyezett;

  PROCEDURE prc_iranyar_modosit(p_megbizas_id IN NUMBER, p_uj_iranyar IN NUMBER) IS
    v_megbizas megbizas%ROWTYPE;
  BEGIN
    IF p_uj_iranyar IS NULL OR p_uj_iranyar <= 0 THEN
      raise_application_error(-20510, 'Az új irányárnak pozitívnak kell lennie');
    END IF;
    BEGIN
      SELECT * INTO v_megbizas FROM megbizas m WHERE m.megbizas_id = p_megbizas_id FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20511, 'Nem létező megbízás');
    END;
    IF v_megbizas.statusz = 'ELADVA' THEN
      raise_application_error(-20512, 'Eladott ingatlan irányára nem módosítható');
    END IF;

    gv_engedelyezett := TRUE;
    UPDATE megbizas SET iranyar = p_uj_iranyar WHERE megbizas_id = p_megbizas_id;
    gv_engedelyezett := FALSE;
  EXCEPTION
    WHEN OTHERS THEN
      gv_engedelyezett := FALSE;
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_ar_kezelo.prc_iranyar_modosit(p_megbizas_id=' || p_megbizas_id
                           || ', p_uj_iranyar=' || p_uj_iranyar || ')');
      RAISE;
  END prc_iranyar_modosit;
END pkg_ar_kezelo;
/
CREATE OR REPLACE TRIGGER megbizas_ar_vedelem_trg
  BEFORE UPDATE OF iranyar, ugynok_id ON megbizas      -- statement level, column list
BEGIN
  IF NOT pkg_ar_kezelo.modositas_engedelyezett THEN
    raise_application_error(-20513, 'Az irányár és az ügynök közvetlenül nem módosítható');
  END IF;
END;
/
```

```sql
-- @tag:alt-package  P1 test
DECLARE
  PROCEDURE kozvetlen(p_lepes VARCHAR2, p_set VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE 'UPDATE megbizas SET ' || p_set || ' WHERE megbizas_id = 1';
    dbms_output.put_line(p_lepes || ' ' || p_set || ': ' || SQL%ROWCOUNT || ' sor');
  EXCEPTION
    WHEN pkg_ar_kezelo.tiltott_modositas THEN dbms_output.put_line(p_lepes || ' ' || p_set || ': tiltva');
  END;
  PROCEDURE eljarassal(p_lepes VARCHAR2, p_id NUMBER, p_ar NUMBER) IS
  BEGIN
    pkg_ar_kezelo.prc_iranyar_modosit(p_id, p_ar);
    dbms_output.put_line(p_lepes || ' eljárással: OK');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line(p_lepes || ' hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  kozvetlen('1.', 'iranyar = 1');
  kozvetlen('2.', 'ugynok_id = 203');
  kozvetlen('3.', 'statusz = ''TERVEZETT''');
  eljarassal('4.', 1, 75000000);
  kozvetlen('5.', 'iranyar = 1');                      -- flag reset after success
  eljarassal('6.', 1, 0);
  eljarassal('7.', 99, 1000);
  eljarassal('8.', 2, 1000);
END;
/
-- error while the flag is TRUE: a temporary constraint makes the UPDATE itself fail
ROLLBACK;
ALTER TABLE megbizas ADD CONSTRAINT teszt_ck CHECK (iranyar < 200000000);
BEGIN
  pkg_ar_kezelo.prc_iranyar_modosit(1, 200000000);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE || ', engedélyezett: '
                         || CASE WHEN pkg_ar_kezelo.modositas_engedelyezett THEN 'igen' ELSE 'nem' END);
END;
/
ALTER TABLE megbizas DROP CONSTRAINT teszt_ck;
DROP TRIGGER megbizas_ar_vedelem_trg;
```

```text
1. iranyar = 1: tiltva
2. ugynok_id = 203: tiltva
3. statusz = 'TERVEZETT': 1 sor
4. eljárással: OK
5. iranyar = 1: tiltva
Hiba: ORA-20510: Az új irányárnak pozitívnak kell lennie
pkg_ar_kezelo.prc_iranyar_modosit(p_megbizas_id=1, p_uj_iranyar=0)
6. hívó: SQLCODE=-20510
Hiba: ORA-20511: Nem létező megbízás
pkg_ar_kezelo.prc_iranyar_modosit(p_megbizas_id=99, p_uj_iranyar=1000)
7. hívó: SQLCODE=-20511
Hiba: ORA-20512: Eladott ingatlan irányára nem módosítható
pkg_ar_kezelo.prc_iranyar_modosit(p_megbizas_id=2, p_uj_iranyar=1000)
8. hívó: SQLCODE=-20512

Hiba: ORA-02290: check constraint (ALT_INGATLAN.TESZT_CK) violated
pkg_ar_kezelo.prc_iranyar_modosit(p_megbizas_id=1, p_uj_iranyar=200000000)
Hívó: SQLCODE=-2290, engedélyezett: nem
```

- `UPDATE OF` checks the column list of the `SET` clause, not the values: `SET iranyar = iranyar` is refused as well. `DELETE` and `INSERT` are not covered.
- If the handler does not reset the flag, one failed call switches the protection off for the rest of the session.

</details>

<a id="alt-p2"></a>
#### P2 — `pkg_foglalas_torles` (ALT_JEGY, 11 pont)

Készíts egy `hivas_naplo` táblát: azonosító (automatikus), hívás ideje (alapértelmezetten az aktuális időpont), eljárás neve, paraméterek, státusz (`'OK'` vagy `'HIBA'`) – mind kötelező –, hibaüzenet (opcionális). Készíts egy `pkg_foglalas_torles` csomagot egy `prc_foglalas_torol(p_foglalas_id)` eljárással, amely egy foglalást töröltre állít.

- A foglalást zárolva kérdezd le; nem létező foglalás → `nem_letezo_foglalas` (-20520), már törölt foglalás → `mar_torolt` (-20521) kivétel.
- Állítsd a státuszt `'TOROLT'` értékre, és add vissza a jegyeket az esemény szabad helyeihez.
- **Minden** hívásról készüljön naplóbejegyzés: siker esetén `'OK'`, hiba esetén `'HIBA'` a hibaüzenettel. A bejegyzés akkor is maradjon meg, ha a hívó visszagörgeti a tranzakcióját; a naplózás ne véglegesítse a hívó módosításait.
- Minden hibát írj ki a hibaüzenettel, a csomag.eljárás nevével és a paraméterrel, az eljárás addigi módosításait vond vissza (a hívó korábbi módosításait ne), majd dobd tovább a hibát.

<details>
<summary><b>Solution P2</b></summary>

```sql
-- @tag:alt-package  P2
CREATE TABLE hivas_naplo (
  naplo_id    NUMBER                         NOT NULL,
  hivas_ideje TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  eljaras     VARCHAR2(100)                  NOT NULL,
  parameterek VARCHAR2(500)                  NOT NULL,
  statusz     VARCHAR2(10)                   NOT NULL,
  hibauzenet  VARCHAR2(1000)
);
ALTER TABLE hivas_naplo ADD CONSTRAINT hivas_naplo_naplo_id_pk PRIMARY KEY (naplo_id);
ALTER TABLE hivas_naplo ADD CONSTRAINT hivas_naplo_statusz_ck  CHECK (statusz IN ('OK', 'HIBA'));
CREATE SEQUENCE hivas_naplo_seq START WITH 1 NOCACHE;

CREATE OR REPLACE TRIGGER hivas_naplo_bi_trg
  BEFORE INSERT ON hivas_naplo FOR EACH ROW WHEN (new.naplo_id IS NULL)
BEGIN
  :new.naplo_id := hivas_naplo_seq.NEXTVAL;
END;
/
CREATE OR REPLACE PACKAGE pkg_foglalas_torles AS
  nem_letezo_foglalas EXCEPTION;
  mar_torolt          EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_foglalas, -20520);
  PRAGMA EXCEPTION_INIT(mar_torolt,          -20521);
  PROCEDURE prc_foglalas_torol(p_foglalas_id IN NUMBER);
END pkg_foglalas_torles;
/
CREATE OR REPLACE PACKAGE BODY pkg_foglalas_torles AS
  PROCEDURE naploz(p_eljaras IN VARCHAR2, p_parameterek IN VARCHAR2
                  ,p_statusz IN VARCHAR2, p_hibauzenet IN VARCHAR2 DEFAULT NULL) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO hivas_naplo (eljaras, parameterek, statusz, hibauzenet)
    VALUES (p_eljaras, p_parameterek, p_statusz, SUBSTR(p_hibauzenet, 1, 1000));
    COMMIT;                                            -- ends only the autonomous transaction
  END naploz;

  PROCEDURE prc_foglalas_torol(p_foglalas_id IN NUMBER) IS
    gc_nev     CONSTANT VARCHAR2(60) := 'pkg_foglalas_torles.prc_foglalas_torol';
    v_param    VARCHAR2(100) := 'p_foglalas_id=' || NVL(TO_CHAR(p_foglalas_id), 'NULL');
    v_hiba     VARCHAR2(1000);
    v_foglalas foglalas%ROWTYPE;
  BEGIN
    SAVEPOINT sp_torles;
    BEGIN
      SELECT * INTO v_foglalas FROM foglalas f WHERE f.foglalas_id = p_foglalas_id FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20520, 'Nem létező foglalás');
    END;
    IF v_foglalas.statusz = 'TOROLT' THEN
      raise_application_error(-20521, 'A foglalás már törölt');
    END IF;

    UPDATE foglalas SET statusz = 'TOROLT' WHERE foglalas_id = p_foglalas_id;
    UPDATE esemeny  SET szabad_hely = szabad_hely + v_foglalas.darabszam
    WHERE  esemeny_id = v_foglalas.esemeny_id;
    naploz(gc_nev, v_param, 'OK');
  EXCEPTION
    WHEN OTHERS THEN
      v_hiba := SQLERRM;
      ROLLBACK TO sp_torles;
      dbms_output.put_line('Hiba: ' || v_hiba || ' | ' || gc_nev || '(' || v_param || ')');
      naploz(gc_nev, v_param, 'HIBA', v_hiba);
      RAISE;
  END prc_foglalas_torol;
END pkg_foglalas_torles;
/
```

```sql
-- @tag:alt-package  P2 test
DECLARE
  PROCEDURE teszt(p_id NUMBER) IS
  BEGIN
    pkg_foglalas_torles.prc_foglalas_torol(p_id);
    dbms_output.put_line(p_id || ': OK');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  UPDATE latogato SET telefonszam = '+3611' WHERE latogato_id = 12500;    -- earlier change of the caller
  teszt(1004);
  teszt(1004);
  teszt(9999);
END;
/
-- error between the two UPDATEs: a temporary constraint rejects the seat update (10 + 2)
ALTER TABLE esemeny ADD CONSTRAINT teszt_ck CHECK (szabad_hely <= 10) NOVALIDATE;
BEGIN
  UPDATE latogato SET telefonszam = '+3622' WHERE latogato_id = 12501;
  pkg_foglalas_torles.prc_foglalas_torol(1000);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
SELECT f.foglalas_id, f.statusz, e.szabad_hely, l.telefonszam
FROM   foglalas f
       JOIN esemeny  e ON e.esemeny_id = f.esemeny_id
       JOIN latogato l ON l.latogato_id = 12501
WHERE  f.foglalas_id = 1000;
ROLLBACK;
SELECT naplo_id, parameterek, statusz, hibauzenet FROM hivas_naplo ORDER BY naplo_id;
```

```text
1004: OK
Hiba: ORA-20521: A foglalás már törölt | pkg_foglalas_torles.prc_foglalas_torol(p_foglalas_id=1004)
Hívó: SQLCODE=-20521
Hiba: ORA-20520: Nem létező foglalás | pkg_foglalas_torles.prc_foglalas_torol(p_foglalas_id=9999)
Hívó: SQLCODE=-20520

Hiba: ORA-02290: check constraint (ALT_JEGY.TESZT_CK) violated | pkg_foglalas_torles.prc_foglalas_torol(p_foglalas_id=1000)
Hívó: SQLCODE=-2290

FOGLALAS_ID STATUSZ SZABAD_HELY TELEFONSZAM
----------- ------- ----------- -----------
       1000 UJ               10 +3622

NAPLO_ID PARAMETEREK        STATUSZ HIBAUZENET
-------- ------------------ ------- --------------------------------------------------------
       1 p_foglalas_id=1004 OK      (null)
       2 p_foglalas_id=1004 HIBA    ORA-20521: A foglalás már törölt
       3 p_foglalas_id=9999 HIBA    ORA-20520: Nem létező foglalás
       4 p_foglalas_id=1000 HIBA    ORA-02290: check constraint (ALT_JEGY.TESZT_CK) violated
```

```sql
-- @tag:alt-package  P2 cleanup   (the ALTER TABLE above committed the first test block)
ALTER TABLE esemeny DROP CONSTRAINT teszt_ck;
UPDATE foglalas SET statusz = 'FIZETVE'               WHERE foglalas_id = 1004;
UPDATE esemeny  SET szabad_hely = 3                   WHERE esemeny_id  = 2001;
UPDATE latogato SET telefonszam = '+36301112233'      WHERE latogato_id = 12500;
COMMIT;
```

- An autonomous procedure without `COMMIT` / `ROLLBACK` raises ORA-06519. It runs in a separate transaction: it does not see the caller's uncommitted rows, and updating a row locked by the caller deadlocks (ORA-00060).
- The `'OK'` entry also survives when the caller rolls back later, so it means "the call succeeded", not "the change was committed". Save `SQLERRM` before other statements in the handler.

</details>

<a id="alt-p3"></a>
#### P3 — `pkg_foglalas_athelyezes` (ALT_JEGY, 12 pont)

Készíts egy `pkg_foglalas_athelyezes` csomagot egy `prc_athelyez(p_foglalas_id, p_uj_esemeny_id)` eljárással, amely egy foglalást egy másik eseményre helyez át.

- Kérdezd le a foglalást és az új eseményt sor típusú változókba, a rekordok zárolásával. Ha bármelyik rekordot más tranzakció zárolja, az eljárás **ne várakozzon**, hanem dobja az `eroforras_foglalt` kivételt, amelyet az Oracle ORA-00054 hibájához rendelj.
- Nem létező foglalás → `nem_letezo_foglalas` (-20530), nem létező esemény → `nem_letezo_esemeny` (-20531), `'TOROLT'` foglalás → `torolt_foglalas` (-20532), kevés szabad hely az új eseményen → `nincs_eleg_hely` (-20533).
- Add vissza a helyeket a régi eseménynek, csökkentsd az új esemény szabad helyeit, majd módosítsd a foglalást (új esemény, új végösszeg: új jegyár * darabszám).
- Minden hibát írj ki a hibaüzenettel, a csomag.eljárás nevével és a paraméterekkel; az eljárás módosításai és zárolásai ne maradjanak meg, majd dobd tovább a hibát. Bizonyítsd két munkamenettel, hogy az eljárás nem várakozik.

<details>
<summary><b>Solution P3</b></summary>

```sql
-- @tag:alt-package  P3
CREATE OR REPLACE PACKAGE pkg_foglalas_athelyezes AS
  nem_letezo_foglalas EXCEPTION;
  nem_letezo_esemeny  EXCEPTION;
  torolt_foglalas     EXCEPTION;
  nincs_eleg_hely     EXCEPTION;
  eroforras_foglalt   EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_foglalas, -20530);
  PRAGMA EXCEPTION_INIT(nem_letezo_esemeny,  -20531);
  PRAGMA EXCEPTION_INIT(torolt_foglalas,     -20532);
  PRAGMA EXCEPTION_INIT(nincs_eleg_hely,     -20533);
  PRAGMA EXCEPTION_INIT(eroforras_foglalt,   -54);     -- ORA-00054
  PROCEDURE prc_athelyez(p_foglalas_id IN NUMBER, p_uj_esemeny_id IN NUMBER);
END pkg_foglalas_athelyezes;
/
CREATE OR REPLACE PACKAGE BODY pkg_foglalas_athelyezes AS
  PROCEDURE prc_athelyez(p_foglalas_id IN NUMBER, p_uj_esemeny_id IN NUMBER) IS
    v_foglalas foglalas%ROWTYPE;
    v_esemeny  esemeny%ROWTYPE;
  BEGIN
    SAVEPOINT sp_athelyez;
    BEGIN
      SELECT * INTO v_foglalas FROM foglalas f
      WHERE  f.foglalas_id = p_foglalas_id
      FOR UPDATE NOWAIT;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN raise_application_error(-20530, 'Nem létező foglalás');
    END;
    IF v_foglalas.statusz = 'TOROLT' THEN
      raise_application_error(-20532, 'Törölt foglalás nem helyezhető át');
    END IF;

    BEGIN
      SELECT * INTO v_esemeny FROM esemeny e
      WHERE  e.esemeny_id = p_uj_esemeny_id
      FOR UPDATE NOWAIT;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN raise_application_error(-20531, 'Nem létező esemény');
    END;
    -- lock the old event as well, otherwise its UPDATE below could wait
    FOR r IN (SELECT e.esemeny_id FROM esemeny e
              WHERE  e.esemeny_id = v_foglalas.esemeny_id FOR UPDATE NOWAIT) LOOP
      NULL;
    END LOOP;

    IF v_esemeny.szabad_hely < v_foglalas.darabszam THEN
      raise_application_error(-20533, 'Nincs elég szabad hely: ' || v_esemeny.szabad_hely);
    END IF;

    UPDATE esemeny SET szabad_hely = szabad_hely + v_foglalas.darabszam
    WHERE  esemeny_id = v_foglalas.esemeny_id;
    UPDATE esemeny SET szabad_hely = szabad_hely - v_foglalas.darabszam
    WHERE  esemeny_id = p_uj_esemeny_id;
    UPDATE foglalas
    SET    esemeny_id = p_uj_esemeny_id
          ,vegosszeg  = v_esemeny.jegy_ar * v_foglalas.darabszam
    WHERE  foglalas_id = p_foglalas_id;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=' || p_foglalas_id
                           || ', p_uj_esemeny_id=' || p_uj_esemeny_id || ')');
      ROLLBACK TO sp_athelyez;                         -- undoes changes and releases the locks taken here
      RAISE;
  END prc_athelyez;
END pkg_foglalas_athelyezes;
/
```

```sql
-- @tag:alt-package  P3 test, one session
DECLARE
  PROCEDURE teszt(p_foglalas NUMBER, p_esemeny NUMBER) IS
  BEGIN
    pkg_foglalas_athelyezes.prc_athelyez(p_foglalas, p_esemeny);
    dbms_output.put_line(p_foglalas || ' -> ' || p_esemeny || ': OK');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  teszt(9999, 2000);
  teszt(1003, 2000);
  teszt(1000, 9999);
  teszt(1000, 2004);
  teszt(1000, 2003);
END;
/
SELECT f.foglalas_id, f.esemeny_id, f.vegosszeg, e.esemeny_id AS esemeny, e.szabad_hely
FROM   foglalas f
       JOIN esemeny e ON e.esemeny_id IN (2000, 2003)
WHERE  f.foglalas_id = 1000
ORDER  BY e.esemeny_id;
ROLLBACK;
```

```text
Hiba: ORA-20530: Nem létező foglalás
pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=9999, p_uj_esemeny_id=2000)
Hívó: SQLCODE=-20530
Hiba: ORA-20532: Törölt foglalás nem helyezhető át
pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=1003, p_uj_esemeny_id=2000)
Hívó: SQLCODE=-20532
Hiba: ORA-20531: Nem létező esemény
pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=1000, p_uj_esemeny_id=9999)
Hívó: SQLCODE=-20531
Hiba: ORA-20533: Nincs elég szabad hely: 0
pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=1000, p_uj_esemeny_id=2004)
Hívó: SQLCODE=-20533
1000 -> 2003: OK

FOGLALAS_ID ESEMENY_ID VEGOSSZEG ESEMENY SZABAD_HELY
----------- ---------- --------- ------- -----------
       1000       2003      9000    2000          12
       1000       2003      9000    2003          48
```

Two sessions. Session 1 calls the procedure and leaves the transaction open:

```sql
-- @tag:alt-package  P3 test, session 1, step 1
EXEC pkg_foglalas_athelyezes.prc_athelyez(1000, 2003)
```

```sql
-- @tag:alt-package  P3 test, session 2, step 2
SET SERVEROUTPUT ON
DECLARE
  v_kezdet NUMBER := dbms_utility.get_time;
BEGIN
  pkg_foglalas_athelyezes.prc_athelyez(1001, 2003);    -- other booking, same target event
EXCEPTION
  WHEN pkg_foglalas_athelyezes.eroforras_foglalt THEN
    dbms_output.put_line('Foglalt, próbálja később. SQLCODE=' || SQLCODE || ', várakozás 1 mp alatt: '
                         || CASE WHEN dbms_utility.get_time - v_kezdet < 100 THEN 'igen' ELSE 'nem' END);
END;
/
```

```text
Hiba: ORA-00054: resource busy and acquire with NOWAIT specified or timeout expired
pkg_foglalas_athelyezes.prc_athelyez(p_foglalas_id=1001, p_uj_esemeny_id=2003)
Foglalt, próbálja később. SQLCODE=-54, várakozás 1 mp alatt: igen
```

```sql
-- @tag:alt-package  P3 test, session 1, step 3
ROLLBACK;
```

```sql
-- @tag:alt-package  P3 test, session 2, step 4
BEGIN
  pkg_foglalas_athelyezes.prc_athelyez(1001, 2003);
  dbms_output.put_line('Sikeres áthelyezés');
  ROLLBACK;
END;
/
```

```text
Sikeres áthelyezés
```

- `PRAGMA EXCEPTION_INIT` takes `-54` (negative, without leading zeros). `WAIT 5` instead of `NOWAIT` raises ORA-30006 after the timeout, which needs its own exception.
- Only locking reads fail: a plain `SELECT` in session 2 is never blocked and shows the old, committed seat count.

</details>

[↑ back to the guide](../README.md#toc)
