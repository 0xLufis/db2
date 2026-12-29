<a id="mock-k"></a>
# 20. Mock test K — Légitársaság (`LEGITARSASAG`)

`-- @tag:mock-k`

Same shape as the pótpót ZH, each task one notch up.
Harder in six places: rank over grouped rows and a de-duplicated `LISTAGG` (4), `INSERT ALL` plus insert-only `MERGE` (5), a counting collection keyed by route (6), price rule and cancellation (7), a trigger that also guards `UPDATE OF statusz` (7), three optional filters bound by name (8).
Tasks 4B and 8B replace 4 and 8 for a second run of the test.

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-k  insert
-- 1. Utasok (várható azonosítók: 7000 .. 7005)
INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Kiss Júlia', 'BE1234567', 'A');

INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Molnár Ákos', 'BE2345678', 'E');

INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Balogh Tamás', 'BF3456789', 'N');

INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Fehér Nóra', 'BF4567890', 'N');

INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Pap Gergely', 'BG5678901', 'N');

INSERT INTO utas (nev, utlevel_szam, torzsutas_kod)
VALUES ('Vass Emese', 'BG6789012', 'E');

-- 2. Járatok (várható azonosítók: 300 .. 307)
INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT101', 'BUD', 'LHR', DATE '2027-05-10', 45000, 5);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT103', 'BUD', 'LHR', DATE '2027-05-12', 52500.50, 2);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT105', 'BUD', 'LHR', DATE '2027-05-17', 40500, 10);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT107', 'BUD', 'LHR', DATE '2027-05-24', 42000, 6);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT201', 'BUD', 'CDG', DATE '2027-06-01', 48000, 0);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT203', 'BUD', 'CDG', DATE '2027-06-08', 61000, 8);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT301', 'LHR', 'JFK', DATE '2027-06-15', 180000, 4);

INSERT INTO jarat (jaratszam, honnan, hova, indulas, alap_ar, szabad_hely)
VALUES ('LT401', 'VIE', 'BUD', DATE '2027-06-20', 25000, 3);

-- 3. Jegyek (várható azonosítók: 50000 .. 50008)
INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7000, 300, 'ECONOMY', 2, 81000, 'FIZETVE', DATE '2026-12-01');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7001, 301, 'BUSINESS', 1, 124688.69, 'UJ', DATE '2026-12-02');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7002, 302, 'ECONOMY', 2, 81000, 'FIZETVE', DATE '2026-12-03');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7000, 301, 'ECONOMY', 1, 47250.45, 'UJ', DATE '2026-12-04');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7000, 304, 'FIRST', 1, 172800, 'FIZETVE', DATE '2026-12-05');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7003, 304, 'ECONOMY', 1, 48000, 'UJ', DATE '2026-12-06');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7001, 307, 'ECONOMY', 1, 23750, 'TOROLT', DATE '2026-12-07');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7000, 301, 'BUSINESS', 1, 118126.13, 'UJ', DATE '2026-12-08');

INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
VALUES (7004, 305, 'BUSINESS', 1, 152500, 'TOROLT', DATE '2026-12-09');

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `LEGITARSASAG` nevű sémát `legiJelszo` jelszóval, és add meg a feladatok megoldásához szükséges fejlesztői jogokat. Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. |
| 2 | 5 | **Táblák.** Hozd létre az `utas`, `jarat` és `jegy` táblákat; az oszlopok nevét az insert.sql alapján állapítsd meg, az azonosítók neve `<tábla>_id`. A `torzsutas_kod` pontosan 1, a `honnan` és a `hova` pontosan 3 karakter hosszú, fix hosszúságú típus; az `alap_ar` legfeljebb 8, a `vegosszeg` legfeljebb 10 számjegyű, ebből 2 tizedesjegy. Minden oszlop kötelező. A NOT NULL kivételével minden megszorítást utólag, ALTER TABLE utasítással adj hozzá, beszédes, egyedi névvel: elsődleges kulcsok, idegen kulcsok; az útlevélszám és a járatszám egyedi; a törzsutas kód `A`, `E` vagy `N`; a repülőtérkód 3 nagybetű; a `honnan` és a `hova` nem lehet azonos; az alapár, a darabszám és a végösszeg pozitív; a szabad helyek száma nem lehet negatív; az osztály `ECONOMY`, `BUSINESS` vagy `FIRST`; a státusz `UJ`, `FIZETVE` vagy `TOROLT`. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: az `utas` tábláé 7000-től, a `jarat` tábláé 300-tól, a `jegy` tábláé 50000-től induljon. Az insert.sql módosítás nélkül fusson le. |
| 4 | 6 | **Nézet.** `vw_jarat_osszesito`: járatonként csoportosítva minden járat jelenjen meg (a jegy nélküliek is). A `TOROLT` jegyeket sehol ne vedd figyelembe. Oszlopok: azonosító, járatszám, honnan, hova, a jegyvásárlások darabszáma (0, ha nincs), az eladott helyek száma (a darabszámok összege, 0, ha nincs), az `UJ` státuszú jegyvásárlások száma, az utasok nevei `'; '` elválasztóval ABC sorrendben (egy utas járatonként csak egyszer szerepeljen; `'Nincs utas'`, ha nincs), a bevétel (végösszegek összege, 0, ha nincs), valamint a járat helyezése az azonos útvonalú (honnan, hova) járatok között bevétel szerint csökkenően (holtverseny esetén azonos helyezés, utána a sorszámozás kihagyással folytatódjon). |
| 5 | 6 | **Szétválogatás és archiválás.** a) Hozd létre a `jegy_kiemelt` és `jegy_uj` táblákat a `jegy` tábla szerkezetével, üresen, az oszlopok felsorolása nélkül. **Egyetlen SQL utasítással** töltsd fel őket: a legalább 100000 végösszegű, nem `TOROLT` jegyek a `jegy_kiemelt`, az `UJ` státuszúak a `jegy_uj` táblába kerüljenek; ha mindkét feltétel igaz, mindkettőbe. b) Hozd létre a `jegy_archivum` táblát (a `jegy` oszlopai, `jegy_id` elsődleges kulcs, valamint `archivalva` – alapértéke az aktuális idő), majd a `prc_jegy_archival` eljárást, amely egyetlen MERGE utasítással, azonosító alapján átmásolja a még nem archivált, lezárt (nem `UJ`) jegyeket. A már archivált sorok nem változhatnak. Az eljárás bármennyiszer futtatható legyen, és írja ki a beszúrt sorok számát. Váratlan hiba esetén írja ki a hibaüzenetet és az eljárás nevét a konzolra, majd dobja tovább. |
| 6 | 9 | **Eljárás.** `utas_statisztika(p_utas_id IN, p_osszes OUT, p_szint OUT, p_utvonalak OUT)`: ha az utas nem létezik, írjon beszédes üzenetet a konzolra (eljárásnév és paraméter), és adjon vissza 0, `'Nem létező utas'` és `'-'` értékeket, kivételt ne dobjon. Egyébként explicit kurzorral járja be az utas nem `TOROLT` jegyeit (a kurzor megnyitását, léptetését és lezárását az Oracle végezze), összegezze a végösszegeket, és egy lokális asszociatív tömbben számolja meg útvonalanként a jegyvásárlásokat (szöveges index: `BUD-LHR`, érték: darabszám). A tömböt bejárva állítsa elő az útvonalak listáját `BUD-CDG(1) \| BUD-LHR(3)` formában (`'-'`, ha nincs jegy). Szint többágú elágazással (CASE, nem IF): 0 → `'Inaktív'`, legalább 300000 → `'Platina'`, legalább 100000 → `'Ezüst'`, egyébként `'Bronz'`. Váratlan hiba esetén írja ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobja tovább. |
| 7 | 11 | **Csomag.** A `pkg_jegy` csomag fejlécében deklaráld az `ervenytelen_mennyiseg` (-20501), `ervenytelen_osztaly` (-20502), `nem_letezo_azonosito` (-20503), `nincs_eleg_hely` (-20504), `nem_sztornozhato` (-20505) és `tiltott_modositas` (-20506) kivételeket. `jegyvasarlas(p_utas_id, p_jarat_id, p_osztaly, p_darabszam)`: 1. ha a darabszám NULL vagy nem pozitív: `ervenytelen_mennyiseg`; 2. kérdezd le a járatot sor típusú változóba, a rekord zárolásával (nem létező járat: `nem_letezo_azonosito`); 3. várj 5 másodpercet (párhuzamos hívás szimulálása); 4. ha nincs elég szabad hely: `nincs_eleg_hely`; 5. csökkentsd a szabad helyek számát; 6. számítsd ki a végösszeget: alapár × darabszám × osztályszorzó (`ECONOMY` 1, `BUSINESS` 2.5, `FIRST` 4, más érték: `ervenytelen_osztaly`), ebből a törzsutas kedvezmény `A` esetén 10%, `E` esetén 5% (nem létező utas: `nem_letezo_azonosito`); 7. szúrd be a jegyet `UJ` státusszal, a mai dátummal. `sztorno(p_jegy_id)`: a jegy rekordjának zárolása után állítsa a státuszt `TOROLT` értékre, és adja vissza a helyeket a járatnak; nem létező jegy: `nem_letezo_azonosito`, már törölt jegy: `nem_sztornozhato`. Minden hiba esetén: a művelet egyetlen módosítása se maradjon meg, a konzolra kerüljön ki az üzenet, a csomag.eljárás név és a paraméterek, majd az eredeti kivétel jusson el a hívóhoz. A tranzakciót a hívó zárja le. Trigger: a `jegy` táblába közvetlenül ne lehessen beszúrni, és a `statusz` oszlopot se lehessen közvetlenül módosítani (`tiltott_modositas`), csak a csomag eljárásain keresztül. |
| 8 | 10 | **Dinamikus SQL.** `ty_jegy` objektumtípus (jegy azonosítója, utas neve, járatszám, hova, osztály, végösszeg) és `ty_jegy_list` listatípus. `jegy_keres(p_hova, p_osztaly, p_min_osszeg)`: a jegyeket adja vissza listában, azonosító szerint rendezve. Bármelyik paraméter lehet NULL; a lekérdezés csak a ténylegesen megadott feltételekre szűrjön (célállomás egyezés, osztály egyezés, végösszeg legalább `p_min_osszeg`). Az értékeket **név szerint** kösd be (nem pozíció szerint, nem szövegösszefűzéssel). Hiba esetén írd ki a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, majd dobd tovább az eredeti kivételt. |
| 4B | 6 | **Nézet (a 4. feladat helyett).** `vw_utas_jegyek`: csoportosítás nélkül, minden utas nem `TOROLT` jegyei soronként; a jegy nélküli utasok is jelenjenek meg egy sorral. Oszlopok: utas azonosítója, neve, járatszám (`'Nincs jegy'`, ha nincs), osztály (`'-'`, ha nincs), végösszeg (0, ha nincs), az utas jegyeinek összértéke minden sorban, az adott osztály jegyeinek összértéke minden sorban (0, ha nincs jegy), utasonként sorszám végösszeg szerint csökkenően, valamint a végösszeg eltérése az utas időben előző vásárlásától (az első vásárlásnál és jegy nélkül 0). |
| 8B | 10 | **Dinamikus SQL (a 8. feladat helyett).** a) `ty_jarat_talalat` objektumtípus (járat azonosítója, járatszám, alapár, szabad hely) és `ty_jarat_talalat_list` listatípus. `jarat_szuro(p_oszlop, p_operator, p_ertek)` pipelined függvény: a járatokat egyetlen, dinamikusan összeállított feltétellel szűri, azonosító szerint rendezve. Az oszlopkód `AR` (alapár) vagy `HELY` (szabad hely), az operátorkód `EQ`, `GT` vagy `LT` (=, >, <); más kód esetén -20520-as hiba beszédes üzenettel. A hívótól kapott szöveg nem kerülhet az SQL utasításba, az értéket bindolni kell. b) `utas_szint_din(p_utas_id IN, p_osszes OUT, p_szint OUT)`: dinamikus PL/SQL blokkal hívja meg a 6. feladat eljárását, a bemenő és kimenő paramétereket név szerint kötve. Mindkét rutin hiba esetén írja ki a hibaüzenetet, a rutin nevét és a paramétereket, zárja le a kurzort, majd dobja tovább az eredeti kivételt. |

<a id="mock-k-solutions"></a>
### Mock K — solutions

<details>
<summary><b>Tasks 1–3 (schema, tables, auto ids)</b></summary>

```sql
-- @tag:mock-k  solution 1   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'LEGITARSASAG';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER legitarsasag CASCADE';
  END IF;
END;
/

CREATE USER legitarsasag IDENTIFIED BY "legiJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO legitarsasag;
-- dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO legitarsasag;
```

- `DROP USER` fails with ORA-01940 while `LEGITARSASAG` is still connected: disconnect that session before re-running.
- Do not put a comment after the closing `;` on the same line: SQL*Plus then does not recognise the terminator, and the statement fails with ORA-00911 or is silently skipped at the end of the script.
- `dbms_lock` needs a direct grant: privileges received through a role are not visible inside a definer-rights package.

```sql
-- @tag:mock-k  solution 2   (from here on as LEGITARSASAG)
CREATE TABLE utas (
  utas_id        NUMBER         NOT NULL,
  nev            VARCHAR2(100)  NOT NULL,
  utlevel_szam   VARCHAR2(20)   NOT NULL,
  torzsutas_kod  CHAR(1)        NOT NULL
);

CREATE TABLE jarat (
  jarat_id     NUMBER        NOT NULL,
  jaratszam    VARCHAR2(10)  NOT NULL,
  honnan       CHAR(3)       NOT NULL,
  hova         CHAR(3)       NOT NULL,
  indulas      DATE          NOT NULL,
  alap_ar      NUMBER(8,2)   NOT NULL,
  szabad_hely  NUMBER        NOT NULL
);

CREATE TABLE jegy (
  jegy_id         NUMBER        NOT NULL,
  utas_id         NUMBER        NOT NULL,
  jarat_id        NUMBER        NOT NULL,
  osztaly         VARCHAR2(20)  NOT NULL,
  darabszam       NUMBER        NOT NULL,
  vegosszeg       NUMBER(10,2)  NOT NULL,
  statusz         VARCHAR2(20)  NOT NULL,
  vasarlas_datum  DATE          NOT NULL
);

ALTER TABLE utas ADD CONSTRAINT utas_utas_id_pk       PRIMARY KEY (utas_id);
ALTER TABLE utas ADD CONSTRAINT utas_utlevel_szam_uk  UNIQUE (utlevel_szam);
ALTER TABLE utas ADD CONSTRAINT utas_torzsutas_kod_ck CHECK (torzsutas_kod IN ('A', 'E', 'N'));

ALTER TABLE jarat ADD CONSTRAINT jarat_jarat_id_pk    PRIMARY KEY (jarat_id);
ALTER TABLE jarat ADD CONSTRAINT jarat_jaratszam_uk   UNIQUE (jaratszam);
ALTER TABLE jarat ADD CONSTRAINT jarat_honnan_ck      CHECK (REGEXP_LIKE(honnan, '^[A-Z]{3}$'));
ALTER TABLE jarat ADD CONSTRAINT jarat_hova_ck        CHECK (REGEXP_LIKE(hova, '^[A-Z]{3}$'));
ALTER TABLE jarat ADD CONSTRAINT jarat_honnan_hova_ck CHECK (honnan <> hova);
ALTER TABLE jarat ADD CONSTRAINT jarat_alap_ar_ck     CHECK (alap_ar > 0);
ALTER TABLE jarat ADD CONSTRAINT jarat_szabad_hely_ck CHECK (szabad_hely >= 0);

ALTER TABLE jegy ADD CONSTRAINT jegy_jegy_id_pk   PRIMARY KEY (jegy_id);
ALTER TABLE jegy ADD CONSTRAINT jegy_utas_id_fk   FOREIGN KEY (utas_id)  REFERENCES utas(utas_id);
ALTER TABLE jegy ADD CONSTRAINT jegy_jarat_id_fk  FOREIGN KEY (jarat_id) REFERENCES jarat(jarat_id);
ALTER TABLE jegy ADD CONSTRAINT jegy_osztaly_ck   CHECK (osztaly IN ('ECONOMY', 'BUSINESS', 'FIRST'));
ALTER TABLE jegy ADD CONSTRAINT jegy_darabszam_ck CHECK (darabszam > 0);
ALTER TABLE jegy ADD CONSTRAINT jegy_vegosszeg_ck CHECK (vegosszeg > 0);
ALTER TABLE jegy ADD CONSTRAINT jegy_statusz_ck   CHECK (statusz IN ('UJ', 'FIZETVE', 'TOROLT'));

-- @tag:mock-k  solution 3
CREATE SEQUENCE utas_seq  START WITH 7000  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE jarat_seq START WITH 300   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE jegy_seq  START WITH 50000 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER utas_bi_trg
  BEFORE INSERT ON utas FOR EACH ROW
BEGIN
  IF :new.utas_id IS NULL THEN :new.utas_id := utas_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER jarat_bi_trg
  BEFORE INSERT ON jarat FOR EACH ROW
BEGIN
  IF :new.jarat_id IS NULL THEN :new.jarat_id := jarat_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER jegy_bi_trg
  BEFORE INSERT ON jegy FOR EACH ROW
BEGIN
  IF :new.jegy_id IS NULL THEN :new.jegy_id := jegy_seq.NEXTVAL; END IF;
END;
/
```

```sql
-- @tag:mock-k  test 1-3   (after running insert.sql)
SELECT 'utas' AS tabla, MIN(utas_id) AS min_id, MAX(utas_id) AS max_id, COUNT(*) AS db FROM utas
UNION ALL
SELECT 'jarat', MIN(jarat_id), MAX(jarat_id), COUNT(*) FROM jarat
UNION ALL
SELECT 'jegy', MIN(jegy_id), MAX(jegy_id), COUNT(*) FROM jegy;
--   TABLA            MIN_ID     MAX_ID         DB
--   ------------ ---------- ---------- ----------
--   utas               7000       7005          6
--   jarat               300        307          8
--   jegy              50000      50008          9

-- rejected rows: same airport twice, lower-case airport code
SET SERVEROUTPUT ON
BEGIN
  UPDATE jarat SET hova = 'BUD' WHERE jarat_id = 300;
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line(SQLERRM);
END;
/
BEGIN
  UPDATE jarat SET hova = 'lhr' WHERE jarat_id = 300;
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line(SQLERRM);
END;
/
--   ORA-02290: check constraint (LEGITARSASAG.JARAT_HONNAN_HOVA_CK) violated
--   ORA-02290: check constraint (LEGITARSASAG.JARAT_HOVA_CK) violated
```

- `CHAR(3)` pads shorter values with spaces instead of rejecting them; the `REGEXP_LIKE` check is what enforces three letters.
- A check that compares two columns works only as a table-level constraint, which `ALTER TABLE ... ADD CONSTRAINT` always creates.
- A failed insert still consumes a sequence value, and the hard-coded ids then no longer match. Start again from task 1.

</details>

<details>
<summary><b>Tasks 4–5 (view, INSERT ALL, MERGE)</b></summary>

```sql
-- @tag:mock-k  solution 4
CREATE OR REPLACE VIEW vw_jarat_osszesito AS
SELECT s.jarat_id
      ,s.jaratszam
      ,s.honnan
      ,s.hova
      ,s.jegy_db
      ,s.eladott_hely
      ,s.uj_db
      ,s.utasok
      ,s.bevetel
      ,RANK() OVER (PARTITION BY s.honnan, s.hova ORDER BY s.bevetel DESC) AS helyezes
FROM   (SELECT j.jarat_id
              ,j.jaratszam
              ,j.honnan
              ,j.hova
              ,COUNT(t.jegy_id)                             AS jegy_db
              ,NVL(SUM(t.darabszam), 0)                     AS eladott_hely
              ,COUNT(CASE WHEN t.statusz = 'UJ' THEN 1 END) AS uj_db
              ,NVL(LISTAGG(CASE WHEN t.rn = 1 THEN t.nev END, '; ')
                     WITHIN GROUP (ORDER BY t.nev), 'Nincs utas') AS utasok
              ,NVL(SUM(t.vegosszeg), 0)                     AS bevetel
        FROM   jarat j
               LEFT JOIN (SELECT g.jegy_id, g.jarat_id, g.darabszam, g.statusz, g.vegosszeg, u.nev
                                ,ROW_NUMBER() OVER (PARTITION BY g.jarat_id, g.utas_id
                                                    ORDER BY g.jegy_id) AS rn
                          FROM   jegy g
                                 JOIN utas u ON u.utas_id = g.utas_id
                          WHERE  g.statusz <> 'TOROLT') t ON t.jarat_id = j.jarat_id
        GROUP  BY j.jarat_id, j.jaratszam, j.honnan, j.hova) s;

-- @tag:mock-k  test 4
SELECT * FROM vw_jarat_osszesito ORDER BY honnan, hova, helyezes, jarat_id;
--     JARAT_ID JARATSZAM  HONNAN HOVA  JEGY_DB ELADOTT_HELY  UJ_DB UTASOK                      BEVETEL HELYEZES
--   ---------- ---------- ------ ---- -------- ------------ ------ ------------------------ ---------- --------
--          304 LT201      BUD    CDG         2            2      1 Fehér Nóra; Kiss Júlia       220800        1
--          305 LT203      BUD    CDG         0            0      0 Nincs utas                        0        2
--          301 LT103      BUD    LHR         3            3      3 Kiss Júlia; Molnár Ákos   290065.27        1
--          300 LT101      BUD    LHR         1            2      0 Kiss Júlia                    81000        2
--          302 LT105      BUD    LHR         1            2      0 Balogh Tamás                  81000        2
--          303 LT107      BUD    LHR         0            0      0 Nincs utas                        0        4
--          306 LT301      LHR    JFK         0            0      0 Nincs utas                        0        1
--          307 LT401      VIE    BUD         0            0      0 Nincs utas                        0        1
```

- Kiss Júlia has two tickets on flight 301. `LISTAGG(DISTINCT ...)` does not exist in 11g; `LISTAGG` skips `NULL`, so keeping only the `rn = 1` name per passenger is enough.
- `WHERE t.statusz <> 'TOROLT'` in the outer query would drop the flights without tickets. The filter belongs in the inline view, before the outer join.
- `COUNT(*)` would return 1 for flights without tickets.
- `NVL` on the revenue is required before ranking: with `ORDER BY ... DESC` a `NULL` sorts first.

```sql
-- @tag:mock-k  solution 5
CREATE TABLE jegy_kiemelt AS SELECT * FROM jegy WHERE 1 = 0;
CREATE TABLE jegy_uj      AS SELECT * FROM jegy WHERE 1 = 0;

INSERT ALL
  WHEN vegosszeg >= 100000 AND statusz <> 'TOROLT' THEN INTO jegy_kiemelt
  WHEN statusz = 'UJ'                              THEN INTO jegy_uj
SELECT * FROM jegy;
COMMIT;

CREATE TABLE jegy_archivum (
  jegy_id         NUMBER        NOT NULL,
  utas_id         NUMBER        NOT NULL,
  jarat_id        NUMBER        NOT NULL,
  osztaly         VARCHAR2(20)  NOT NULL,
  darabszam       NUMBER        NOT NULL,
  vegosszeg       NUMBER(10,2)  NOT NULL,
  statusz         VARCHAR2(20)  NOT NULL,
  vasarlas_datum  DATE          NOT NULL,
  archivalva      DATE          DEFAULT SYSDATE NOT NULL
);
ALTER TABLE jegy_archivum ADD CONSTRAINT jegy_archivum_jegy_id_pk PRIMARY KEY (jegy_id);

CREATE OR REPLACE PROCEDURE prc_jegy_archival IS
BEGIN
  MERGE INTO jegy_archivum a
  USING (SELECT * FROM jegy j WHERE j.statusz <> 'UJ') f
  ON (a.jegy_id = f.jegy_id)
  WHEN NOT MATCHED THEN
    INSERT (jegy_id, utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
    VALUES (f.jegy_id, f.utas_id, f.jarat_id, f.osztaly, f.darabszam, f.vegosszeg, f.statusz, f.vasarlas_datum);

  dbms_output.put_line('Archivált sorok: ' || SQL%ROWCOUNT);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_jegy_archival');
    RAISE;
END prc_jegy_archival;
/

-- @tag:mock-k  test 5
SELECT 'jegy_kiemelt' AS tabla, jegy_id, vegosszeg, statusz FROM jegy_kiemelt
UNION ALL
SELECT 'jegy_uj', jegy_id, vegosszeg, statusz FROM jegy_uj
ORDER BY 1, 2;
--   TABLA           JEGY_ID  VEGOSSZEG STATUSZ
--   ------------ ---------- ---------- --------
--   jegy_kiemelt      50001  124688.69 UJ
--   jegy_kiemelt      50004     172800 FIZETVE
--   jegy_kiemelt      50007  118126.13 UJ
--   jegy_uj           50001  124688.69 UJ
--   jegy_uj           50003   47250.45 UJ
--   jegy_uj           50005      48000 UJ
--   jegy_uj           50007  118126.13 UJ

SET SERVEROUTPUT ON
EXEC prc_jegy_archival
EXEC prc_jegy_archival
--   Archivált sorok: 5
--   Archivált sorok: 0

-- 50003 is closed, 50000 changes after archiving: only 50003 is added, 50000 keeps its old value
UPDATE jegy SET statusz = 'FIZETVE' WHERE jegy_id = 50003;
UPDATE jegy SET vegosszeg = 1       WHERE jegy_id = 50000;
EXEC prc_jegy_archival
SELECT jegy_id, vegosszeg, statusz FROM jegy_archivum ORDER BY jegy_id;
ROLLBACK;
--   Archivált sorok: 1
--      JEGY_ID  VEGOSSZEG STATUSZ
--   ---------- ---------- --------
--        50000      81000 FIZETVE
--        50002      81000 FIZETVE
--        50003   47250.45 FIZETVE
--        50004     172800 FIZETVE
--        50006      23750 TOROLT
--        50008     152500 TOROLT

-- error path: a temporary constraint rejects row 50004
ALTER TABLE jegy_archivum ADD CONSTRAINT teszt_ck CHECK (vegosszeg < 170000);
BEGIN
  prc_jegy_archival;
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
SELECT COUNT(*) AS db FROM jegy_archivum;
ALTER TABLE jegy_archivum DROP CONSTRAINT teszt_ck;
--   Hiba: ORA-02290: check constraint (LEGITARSASAG.TESZT_CK) violated | prc_jegy_archival
--   Hívó: SQLCODE=-2290
--           DB
--   ----------
--            0
```

- `INSERT ALL` evaluates every `WHEN` for every row; `INSERT FIRST` would stop at the first true condition and put 50001 and 50007 only into `jegy_kiemelt`.
- `CREATE TABLE ... AS SELECT` copies column types and `NOT NULL`, but no primary key, foreign key, check constraint, default or trigger.
- The `WHEN MATCHED` branch is optional. Without it, `MERGE` only inserts the missing rows, so a repeated run affects 0 rows.
- The procedure does not commit; the caller controls the transaction.

</details>

<details>
<summary><b>Task 6 (procedure, counting collection)</b></summary>

```sql
-- @tag:mock-k  solution 6
CREATE OR REPLACE PROCEDURE utas_statisztika(p_utas_id   IN  NUMBER
                                            ,p_osszes    OUT NUMBER
                                            ,p_szint     OUT VARCHAR2
                                            ,p_utvonalak OUT VARCHAR2) IS
  gc_nev CONSTANT VARCHAR2(30) := 'utas_statisztika';

  CURSOR cur_jegy IS
    SELECT j.honnan || '-' || j.hova AS utvonal, g.vegosszeg
    FROM   jegy g
           JOIN jarat j ON j.jarat_id = g.jarat_id
    WHERE  g.utas_id = p_utas_id
    AND    g.statusz <> 'TOROLT';

  TYPE ty_utvonal_tab IS TABLE OF PLS_INTEGER INDEX BY VARCHAR2(7);

  v_tab     ty_utvonal_tab;
  v_kulcs   VARCHAR2(7);
  v_letezik NUMBER;
BEGIN
  p_osszes    := 0;
  p_utvonalak := '-';

  SELECT COUNT(*) INTO v_letezik FROM utas u WHERE u.utas_id = p_utas_id;
  IF v_letezik = 0 THEN
    dbms_output.put_line('Nem létező utas | ' || gc_nev || ' | p_utas_id=' || p_utas_id);
    p_szint := 'Nem létező utas';
    RETURN;
  END IF;

  FOR r IN cur_jegy LOOP
    p_osszes := p_osszes + r.vegosszeg;
    IF v_tab.EXISTS(r.utvonal) THEN
      v_tab(r.utvonal) := v_tab(r.utvonal) + 1;
    ELSE
      v_tab(r.utvonal) := 1;
    END IF;
  END LOOP;

  v_kulcs := v_tab.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    p_utvonalak := CASE WHEN p_utvonalak = '-' THEN NULL ELSE p_utvonalak || ' | ' END
                   || v_kulcs || '(' || v_tab(v_kulcs) || ')';
    v_kulcs     := v_tab.NEXT(v_kulcs);
  END LOOP;

  p_szint := CASE
               WHEN p_osszes = 0       THEN 'Inaktív'
               WHEN p_osszes >= 300000 THEN 'Platina'
               WHEN p_osszes >= 100000 THEN 'Ezüst'
               ELSE 'Bronz'
             END;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | ' || gc_nev || ' | p_utas_id=' || p_utas_id);
    RAISE;
END utas_statisztika;
/

-- @tag:mock-k  test 6
SET SERVEROUTPUT ON
DECLARE
  v_osszes    NUMBER;
  v_szint     VARCHAR2(50);
  v_utvonalak VARCHAR2(4000);
BEGIN
  FOR r IN (SELECT COLUMN_VALUE AS id FROM TABLE(sys.odcinumberlist(7000, 7001, 7002, 7004, 9999))) LOOP
    utas_statisztika(r.id, v_osszes, v_szint, v_utvonalak);
    dbms_output.put_line(r.id || ' [' || v_szint || '] ' || v_osszes || ' ' || v_utvonalak);
  END LOOP;
END;
/
--   7000 [Platina] 419176.58 BUD-CDG(1) | BUD-LHR(3)
--   7001 [Ezüst] 124688.69 BUD-LHR(1)
--   7002 [Bronz] 81000 BUD-LHR(1)
--   7004 [Inaktív] 0 -
--   Nem létező utas | utas_statisztika | p_utas_id=9999
--   9999 [Nem létező utas] 0 -

-- error path: the caller's list variable is too short
DECLARE
  v_osszes    NUMBER;
  v_szint     VARCHAR2(50);
  v_utvonalak VARCHAR2(5);
BEGIN
  utas_statisztika(7000, v_osszes, v_szint, v_utvonalak);
EXCEPTION
  WHEN VALUE_ERROR THEN dbms_output.put_line('Hívó: VALUE_ERROR');
END;
/
--   Hiba: ORA-06502: PL/SQL: numeric or value error: character string buffer too small | utas_statisztika | p_utas_id=7000
--   Hívó: VALUE_ERROR
```

- A cursor `FOR` loop opens, fetches and closes the cursor, also when an exception leaves the loop. No `%ISOPEN` check is needed in the handler.
- `v_tab(k) := v_tab(k) + 1` on a missing key raises `NO_DATA_FOUND`; test with `EXISTS` first.
- A searched `CASE` returns the first true branch, so the 300000 limit must precede the 100000 limit.
- `SELECT COUNT(*)` never raises `NO_DATA_FOUND`, which makes it suitable for an existence check that must not raise.
- `FIRST`/`NEXT` follow the string order of the key, so `BUD-CDG` precedes `BUD-LHR` regardless of purchase order.

</details>

<details>
<summary><b>Task 7 (package, row lock, price rule, trigger)</b></summary>

```sql
-- @tag:mock-k  solution 7
CREATE OR REPLACE PACKAGE pkg_jegy IS
  ervenytelen_mennyiseg EXCEPTION;
  ervenytelen_osztaly   EXCEPTION;
  nem_letezo_azonosito  EXCEPTION;
  nincs_eleg_hely       EXCEPTION;
  nem_sztornozhato      EXCEPTION;
  tiltott_modositas     EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_mennyiseg, -20501);
  PRAGMA EXCEPTION_INIT(ervenytelen_osztaly,   -20502);
  PRAGMA EXCEPTION_INIT(nem_letezo_azonosito,  -20503);
  PRAGMA EXCEPTION_INIT(nincs_eleg_hely,       -20504);
  PRAGMA EXCEPTION_INIT(nem_sztornozhato,      -20505);
  PRAGMA EXCEPTION_INIT(tiltott_modositas,     -20506);

  FUNCTION modositas_engedelyezett RETURN BOOLEAN;

  PROCEDURE jegyvasarlas(p_utas_id   IN NUMBER
                        ,p_jarat_id  IN NUMBER
                        ,p_osztaly   IN VARCHAR2
                        ,p_darabszam IN NUMBER);

  PROCEDURE sztorno(p_jegy_id IN NUMBER);
END pkg_jegy;
/

CREATE OR REPLACE PACKAGE BODY pkg_jegy IS
  gv_modositas_ok BOOLEAN := FALSE;   -- private: only this package can set it

  FUNCTION modositas_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_modositas_ok;
  END modositas_engedelyezett;

  -- common error branch: both procedures set the savepoint sp_pkg_jegy first
  PROCEDURE hiba_kezel(p_eljaras IN VARCHAR2, p_param IN VARCHAR2, p_uzenet IN VARCHAR2) IS
  BEGIN
    gv_modositas_ok := FALSE;
    ROLLBACK TO SAVEPOINT sp_pkg_jegy;
    dbms_output.put_line('Hiba: ' || p_uzenet);
    dbms_output.put_line(p_eljaras || ' | ' || p_param);
  END hiba_kezel;

  FUNCTION vegosszeg_szamol(p_utas_id   IN NUMBER
                           ,p_alap_ar   IN NUMBER
                           ,p_osztaly   IN VARCHAR2
                           ,p_darabszam IN NUMBER) RETURN NUMBER IS
    v_kod      utas.torzsutas_kod%TYPE;
    v_szorzo   NUMBER;
    v_kedv_szj NUMBER;
  BEGIN
    v_szorzo := CASE p_osztaly
                  WHEN 'ECONOMY'  THEN 1
                  WHEN 'BUSINESS' THEN 2.5
                  WHEN 'FIRST'    THEN 4
                END;
    IF v_szorzo IS NULL THEN
      raise_application_error(-20502, 'Érvénytelen osztály: ' || p_osztaly);
    END IF;

    BEGIN
      SELECT u.torzsutas_kod INTO v_kod FROM utas u WHERE u.utas_id = p_utas_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20503, 'Nem létező utas: ' || p_utas_id);
    END;
    v_kedv_szj := CASE v_kod WHEN 'A' THEN 10 WHEN 'E' THEN 5 ELSE 0 END;

    RETURN ROUND(p_alap_ar * p_darabszam * v_szorzo * (100 - v_kedv_szj) / 100, 2);
  END vegosszeg_szamol;

  PROCEDURE jegyvasarlas(p_utas_id   IN NUMBER
                        ,p_jarat_id  IN NUMBER
                        ,p_osztaly   IN VARCHAR2
                        ,p_darabszam IN NUMBER) IS
    gc_nev      CONSTANT VARCHAR2(50) := 'pkg_jegy.jegyvasarlas';
    v_param     VARCHAR2(1000);
    v_jarat     jarat%ROWTYPE;
    v_vegosszeg jegy.vegosszeg%TYPE;
  BEGIN
    SAVEPOINT sp_pkg_jegy;
    v_param := 'p_utas_id=' || p_utas_id || ', p_jarat_id=' || p_jarat_id
               || ', p_osztaly=' || p_osztaly || ', p_darabszam=' || p_darabszam;

    IF p_darabszam IS NULL OR p_darabszam <= 0 THEN
      raise_application_error(-20501, 'Érvénytelen mennyiség: ' || NVL(TO_CHAR(p_darabszam), 'NULL'));
    END IF;

    BEGIN
      SELECT * INTO v_jarat
      FROM   jarat j
      WHERE  j.jarat_id = p_jarat_id
      FOR    UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20503, 'Nem létező járat: ' || p_jarat_id);
    END;

    dbms_lock.sleep(5);

    IF v_jarat.szabad_hely < p_darabszam THEN
      raise_application_error(-20504, 'Nincs elég hely: ' || v_jarat.jaratszam
                                      || ', szabad: ' || v_jarat.szabad_hely);
    END IF;

    UPDATE jarat j
    SET    j.szabad_hely = j.szabad_hely - p_darabszam
    WHERE  j.jarat_id = p_jarat_id;

    v_vegosszeg := vegosszeg_szamol(p_utas_id, v_jarat.alap_ar, p_osztaly, p_darabszam);

    gv_modositas_ok := TRUE;
    INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
    VALUES (p_utas_id, p_jarat_id, p_osztaly, p_darabszam, v_vegosszeg, 'UJ', TRUNC(SYSDATE));
    gv_modositas_ok := FALSE;
  EXCEPTION
    WHEN OTHERS THEN
      hiba_kezel(gc_nev, v_param, SQLERRM);
      RAISE;
  END jegyvasarlas;

  PROCEDURE sztorno(p_jegy_id IN NUMBER) IS
    gc_nev  CONSTANT VARCHAR2(50) := 'pkg_jegy.sztorno';
    v_param VARCHAR2(1000);
    v_jegy  jegy%ROWTYPE;
  BEGIN
    SAVEPOINT sp_pkg_jegy;
    v_param := 'p_jegy_id=' || p_jegy_id;

    BEGIN
      SELECT * INTO v_jegy
      FROM   jegy g
      WHERE  g.jegy_id = p_jegy_id
      FOR    UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20503, 'Nem létező jegy: ' || p_jegy_id);
    END;

    IF v_jegy.statusz = 'TOROLT' THEN
      raise_application_error(-20505, 'A jegy már törölt: ' || p_jegy_id);
    END IF;

    gv_modositas_ok := TRUE;
    UPDATE jegy g SET g.statusz = 'TOROLT' WHERE g.jegy_id = p_jegy_id;
    gv_modositas_ok := FALSE;

    UPDATE jarat j
    SET    j.szabad_hely = j.szabad_hely + v_jegy.darabszam
    WHERE  j.jarat_id = v_jegy.jarat_id;
  EXCEPTION
    WHEN OTHERS THEN
      hiba_kezel(gc_nev, v_param, SQLERRM);
      RAISE;
  END sztorno;
END pkg_jegy;
/

CREATE OR REPLACE TRIGGER jegy_vedelem_trg
  BEFORE INSERT OR UPDATE OF statusz ON jegy
BEGIN
  IF NOT pkg_jegy.modositas_engedelyezett THEN
    raise_application_error(-20506, CASE WHEN INSERTING THEN 'Közvetlen beszúrás tiltott, használd: pkg_jegy.jegyvasarlas'
                                         ELSE 'Közvetlen státuszmódosítás tiltott, használd: pkg_jegy.sztorno' END);
  END IF;
END jegy_vedelem_trg;
/
```

```sql
-- @tag:mock-k  test 7
SET SERVEROUTPUT ON
-- success: 45000 * 2 * 2.5, minus 5%
EXEC pkg_jegy.jegyvasarlas(7005, 300, 'BUSINESS', 2)
SELECT j.szabad_hely, g.osztaly, g.darabszam, g.vegosszeg, g.statusz
FROM   jarat j JOIN jegy g ON g.jarat_id = j.jarat_id
WHERE  g.utas_id = 7005;
ROLLBACK;
--   SZABAD_HELY OSZTALY   DARABSZAM  VEGOSSZEG STATUSZ
--   ----------- -------- ---------- ---------- --------
--             3 BUSINESS          2     213750 UJ

-- custom exceptions, caught by name
BEGIN
  pkg_jegy.jegyvasarlas(7005, 300, 'ECONOMY', 0);
EXCEPTION
  WHEN pkg_jegy.ervenytelen_mennyiseg THEN dbms_output.put_line('Hívó: ervenytelen_mennyiseg');
END;
/
BEGIN
  pkg_jegy.jegyvasarlas(7005, 999, 'ECONOMY', 1);
EXCEPTION
  WHEN pkg_jegy.nem_letezo_azonosito THEN dbms_output.put_line('Hívó: nem_letezo_azonosito');
END;
/
BEGIN
  pkg_jegy.jegyvasarlas(7005, 304, 'ECONOMY', 1);
EXCEPTION
  WHEN pkg_jegy.nincs_eleg_hely THEN dbms_output.put_line('Hívó: nincs_eleg_hely');
END;
/
--   Hiba: ORA-20501: Érvénytelen mennyiség: 0
--   pkg_jegy.jegyvasarlas | p_utas_id=7005, p_jarat_id=300, p_osztaly=ECONOMY, p_darabszam=0
--   Hívó: ervenytelen_mennyiseg
--   Hiba: ORA-20503: Nem létező járat: 999
--   pkg_jegy.jegyvasarlas | p_utas_id=7005, p_jarat_id=999, p_osztaly=ECONOMY, p_darabszam=1
--   Hívó: nem_letezo_azonosito
--   Hiba: ORA-20504: Nincs elég hely: LT201, szabad: 0
--   pkg_jegy.jegyvasarlas | p_utas_id=7005, p_jarat_id=304, p_osztaly=ECONOMY, p_darabszam=1
--   Hívó: nincs_eleg_hely

-- errors raised after the UPDATE: szabad_hely must stay 5
BEGIN
  pkg_jegy.jegyvasarlas(7005, 300, 'PREMIUM', 1);
EXCEPTION
  WHEN pkg_jegy.ervenytelen_osztaly THEN dbms_output.put_line('Hívó: ervenytelen_osztaly');
END;
/
BEGIN
  pkg_jegy.jegyvasarlas(9999, 300, 'ECONOMY', 1);
EXCEPTION
  WHEN pkg_jegy.nem_letezo_azonosito THEN dbms_output.put_line('Hívó: nem_letezo_azonosito');
END;
/
SELECT szabad_hely FROM jarat WHERE jarat_id = 300;
--   Hiba: ORA-20502: Érvénytelen osztály: PREMIUM
--   pkg_jegy.jegyvasarlas | p_utas_id=7005, p_jarat_id=300, p_osztaly=PREMIUM, p_darabszam=1
--   Hívó: ervenytelen_osztaly
--   Hiba: ORA-20503: Nem létező utas: 9999
--   pkg_jegy.jegyvasarlas | p_utas_id=9999, p_jarat_id=300, p_osztaly=ECONOMY, p_darabszam=1
--   Hívó: nem_letezo_azonosito
--   SZABAD_HELY
--   -----------
--             5

-- cancellation: the seat of ticket 50001 goes back to flight 301 (2 -> 3)
EXEC pkg_jegy.sztorno(50001)
SELECT g.statusz, j.szabad_hely
FROM   jegy g JOIN jarat j ON j.jarat_id = g.jarat_id
WHERE  g.jegy_id = 50001;
BEGIN
  pkg_jegy.sztorno(50001);
EXCEPTION
  WHEN pkg_jegy.nem_sztornozhato THEN dbms_output.put_line('Hívó: nem_sztornozhato');
END;
/
BEGIN
  pkg_jegy.sztorno(1);
EXCEPTION
  WHEN pkg_jegy.nem_letezo_azonosito THEN dbms_output.put_line('Hívó: nem_letezo_azonosito');
END;
/
ROLLBACK;
--   STATUSZ  SZABAD_HELY
--   -------- -----------
--   TOROLT             3
--   Hiba: ORA-20505: A jegy már törölt: 50001
--   pkg_jegy.sztorno | p_jegy_id=50001
--   Hívó: nem_sztornozhato
--   Hiba: ORA-20503: Nem létező jegy: 1
--   pkg_jegy.sztorno | p_jegy_id=1
--   Hívó: nem_letezo_azonosito

-- direct DML is blocked, also after the package calls and errors above
BEGIN
  INSERT INTO jegy (utas_id, jarat_id, osztaly, darabszam, vegosszeg, statusz, vasarlas_datum)
  VALUES (7005, 300, 'ECONOMY', 1, 45000, 'UJ', SYSDATE);
EXCEPTION
  WHEN pkg_jegy.tiltott_modositas THEN dbms_output.put_line('Hívó: ' || SQLERRM);
END;
/
BEGIN
  UPDATE jegy SET statusz = 'FIZETVE' WHERE jegy_id = 50001;
EXCEPTION
  WHEN pkg_jegy.tiltott_modositas THEN dbms_output.put_line('Hívó: ' || SQLERRM);
END;
/
-- other columns are not guarded
UPDATE jegy SET vasarlas_datum = vasarlas_datum WHERE jegy_id = 50001;
EXEC dbms_output.put_line('Módosítható oszlop: rendben')
ROLLBACK;
--   Hívó: ORA-20506: Közvetlen beszúrás tiltott, használd: pkg_jegy.jegyvasarlas
--   ORA-06512: at "LEGITARSASAG.JEGY_VEDELEM_TRG", line 3
--   ORA-04088: error during execution of trigger 'LEGITARSASAG.JEGY_VEDELEM_TRG'
--   Hívó: ORA-20506: Közvetlen státuszmódosítás tiltott, használd: pkg_jegy.sztorno
--   ORA-06512: at "LEGITARSASAG.JEGY_VEDELEM_TRG", line 3
--   ORA-04088: error during execution of trigger 'LEGITARSASAG.JEGY_VEDELEM_TRG'
--   Módosítható oszlop: rendben
```

```sql
-- @tag:mock-k  test 7 — row lock with two sessions (flight 301 has 2 free seats)
-- session A: buys both seats
EXEC pkg_jegy.jegyvasarlas(7002, 301, 'ECONOMY', 2)
COMMIT;

-- session B: started 1-2 seconds after A
SET SERVEROUTPUT ON
DECLARE
  v_kezdet NUMBER := dbms_utility.get_time;
BEGIN
  pkg_jegy.jegyvasarlas(7003, 301, 'ECONOMY', 1);
EXCEPTION
  WHEN pkg_jegy.nincs_eleg_hely THEN
    dbms_output.put_line('Hívó: nincs_eleg_hely, eltelt: '
      || ROUND((dbms_utility.get_time - v_kezdet) / 100) || ' mp, ebből saját várakozás: 5 mp');
END;
/
--   Hiba: ORA-20504: Nincs elég hely: LT103, szabad: 0
--   pkg_jegy.jegyvasarlas | p_utas_id=7003, p_jarat_id=301, p_osztaly=ECONOMY, p_darabszam=1
--   Hívó: nincs_eleg_hely, eltelt: 9 mp, ebből saját várakozás: 5 mp

-- cleanup: restore the state after insert.sql
DELETE FROM jegy WHERE jegy_id > 50008;
UPDATE jarat SET szabad_hely = 2 WHERE jarat_id = 301;
COMMIT;
```

- Session B waits in `SELECT ... FOR UPDATE` until A commits, then reads the committed value (0). Without `FOR UPDATE` both sessions would read 2 free seats and both would pass the check.
- `RAISE nincs_eleg_hely` would also work, but without a message text. `raise_application_error` with the code from `EXCEPTION_INIT` gives both the text and a catchable name.
- `ROLLBACK TO SAVEPOINT` is needed because the caller may catch the exception: the seat decrement would then stay in the open transaction.
- A simple `CASE` expression without `ELSE` returns `NULL` for an unknown class; a `CASE` *statement* would raise `CASE_NOT_FOUND` (ORA-06592).
- The flag must be reset on the error path too; otherwise direct DML stays enabled for the rest of the session.
- Give the guard trigger its own name: `CREATE OR REPLACE TRIGGER jegy_bi_trg` would silently replace the id trigger of task 3. Create it only after insert.sql has run.

</details>

<details>
<summary><b>Task 8 (object type, DBMS_SQL search)</b></summary>

```sql
-- @tag:mock-k  solution 8
CREATE OR REPLACE TYPE ty_jegy AS OBJECT (
  jegy_id    NUMBER,
  utas_nev   VARCHAR2(100),
  jaratszam  VARCHAR2(10),
  hova       VARCHAR2(3),
  osztaly    VARCHAR2(20),
  vegosszeg  NUMBER
);
/
CREATE OR REPLACE TYPE ty_jegy_list AS TABLE OF ty_jegy;
/

CREATE OR REPLACE FUNCTION jegy_keres(p_hova       IN VARCHAR2
                                     ,p_osztaly    IN VARCHAR2
                                     ,p_min_osszeg IN NUMBER) RETURN ty_jegy_list IS
  v_sql   VARCHAR2(4000);
  v_cur   INTEGER;
  v_dummy INTEGER;
  v_ref   SYS_REFCURSOR;
  v_lista ty_jegy_list;
BEGIN
  v_sql := 'SELECT ty_jegy(g.jegy_id, u.nev, j.jaratszam, j.hova, g.osztaly, g.vegosszeg)'
        || ' FROM jegy g'
        || ' JOIN utas u ON u.utas_id = g.utas_id'
        || ' JOIN jarat j ON j.jarat_id = g.jarat_id'
        || ' WHERE 1 = 1';
  IF p_hova IS NOT NULL THEN
    v_sql := v_sql || ' AND j.hova = :b_hova';
  END IF;
  IF p_osztaly IS NOT NULL THEN
    v_sql := v_sql || ' AND g.osztaly = :b_osztaly';
  END IF;
  IF p_min_osszeg IS NOT NULL THEN
    v_sql := v_sql || ' AND g.vegosszeg >= :b_min_osszeg';
  END IF;
  v_sql := v_sql || ' ORDER BY g.jegy_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_hova IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_hova', p_hova);
  END IF;
  IF p_osztaly IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_osztaly', p_osztaly);
  END IF;
  IF p_min_osszeg IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_min_osszeg', p_min_osszeg);
  END IF;

  v_dummy := dbms_sql.execute(v_cur);
  v_ref   := dbms_sql.to_refcursor(v_cur);
  v_cur   := NULL;                          -- from here on only v_ref is valid
  FETCH v_ref BULK COLLECT INTO v_lista;
  CLOSE v_ref;
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('jegy_keres | p_hova=' || p_hova || ', p_osztaly=' || p_osztaly
                         || ', p_min_osszeg=' || p_min_osszeg);
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    IF v_ref%ISOPEN THEN
      CLOSE v_ref;
    END IF;
    RAISE;
END jegy_keres;
/

-- @tag:mock-k  test 8
-- all three filters
SELECT * FROM TABLE(jegy_keres('LHR', 'BUSINESS', 120000));
--      JEGY_ID UTAS_NEV      JARATSZAM  HOVA OSZTALY   VEGOSSZEG
--   ---------- ------------- ---------- ---- -------- ----------
--        50001 Molnár Ákos   LT103      LHR  BUSINESS  124688.69

-- one filter
SELECT * FROM TABLE(jegy_keres('CDG', NULL, NULL));
--      JEGY_ID UTAS_NEV      JARATSZAM  HOVA OSZTALY   VEGOSSZEG
--   ---------- ------------- ---------- ---- -------- ----------
--        50004 Kiss Júlia    LT201      CDG  FIRST        172800
--        50005 Fehér Nóra    LT201      CDG  ECONOMY       48000
--        50008 Pap Gergely   LT203      CDG  BUSINESS     152500

-- no filter; injection attempt is only a value
SELECT COUNT(*) AS osszes FROM TABLE(jegy_keres(NULL, NULL, NULL));
SELECT COUNT(*) AS injekcio FROM TABLE(jegy_keres('x'' OR ''1''=''1', NULL, NULL));
--       OSSZES
--   ----------
--            9
--     INJEKCIO
--   ----------
--            0

-- error path: a renamed column makes the dynamic statement fail at parse
SET SERVEROUTPUT ON
ALTER TABLE utas RENAME COLUMN nev TO nev_x;
DECLARE
  v_lista ty_jegy_list;
BEGIN
  v_lista := jegy_keres('LHR', NULL, 1000);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE utas RENAME COLUMN nev_x TO nev;
--   Hiba: ORA-00904: "U"."NEV": invalid identifier
--   jegy_keres | p_hova=LHR, p_osztaly=, p_min_osszeg=1000
--   Hívó: SQLCODE=-904
```

- `dbms_sql.to_refcursor` (11g) replaces the `define_column` / `column_value` calls. It requires an executed cursor, and afterwards the `DBMS_SQL` handle can no longer be used.
- Each `bind_variable` needs the same `IF` as its condition: binding a name that is not in the statement raises ORA-01006.
- `BULK COLLECT` without matching rows returns an empty list, not `NULL`, and does not raise `NO_DATA_FOUND`.

</details>

<details>
<summary><b>Task 4B (alternate view: analytic functions without grouping)</b></summary>

```sql
-- @tag:mock-k  solution 4B
CREATE OR REPLACE VIEW vw_utas_jegyek AS
SELECT u.utas_id
      ,u.nev
      ,NVL(j.jaratszam, 'Nincs jegy')                               AS jaratszam
      ,NVL(g.osztaly, '-')                                          AS osztaly
      ,NVL(g.vegosszeg, 0)                                          AS vegosszeg
      ,NVL(SUM(g.vegosszeg) OVER (PARTITION BY u.utas_id), 0)       AS utas_osszesen
      ,NVL(SUM(g.vegosszeg) OVER (PARTITION BY g.osztaly), 0)       AS osztaly_osszesen
      ,ROW_NUMBER() OVER (PARTITION BY u.utas_id
                          ORDER BY g.vegosszeg DESC, g.jegy_id)     AS sorszam
      ,NVL(g.vegosszeg - LAG(g.vegosszeg) OVER (PARTITION BY u.utas_id
                          ORDER BY g.vasarlas_datum, g.jegy_id), 0) AS elteres
FROM   utas u
       LEFT JOIN jegy g  ON g.utas_id = u.utas_id AND g.statusz <> 'TOROLT'
       LEFT JOIN jarat j ON j.jarat_id = g.jarat_id;

-- @tag:mock-k  test 4B
SELECT * FROM vw_utas_jegyek ORDER BY utas_id, sorszam;
--      UTAS_ID NEV           JARATSZAM  OSZTALY   VEGOSSZEG UTAS_OSSZESEN OSZTALY_OSSZESEN SORSZAM    ELTERES
--   ---------- ------------- ---------- -------- ---------- ------------- ---------------- ------- ----------
--         7000 Kiss Júlia    LT201      FIRST        172800     419176.58           172800       1  125549.55
--         7000 Kiss Júlia    LT103      BUSINESS  118126.13     419176.58        242814.82       2  -54673.87
--         7000 Kiss Júlia    LT101      ECONOMY       81000     419176.58        257250.45       3          0
--         7000 Kiss Júlia    LT103      ECONOMY    47250.45     419176.58        257250.45       4  -33749.55
--         7001 Molnár Ákos   LT103      BUSINESS  124688.69     124688.69        242814.82       1          0
--         7002 Balogh Tamás  LT105      ECONOMY       81000         81000        257250.45       1          0
--         7003 Fehér Nóra    LT201      ECONOMY       48000         48000        257250.45       1          0
--         7004 Pap Gergely   Nincs jegy -                 0             0                0       1          0
--         7005 Vass Emese    Nincs jegy -                 0             0                0       1          0
```

- The status filter must be in the `ON` clause. In `WHERE` it would remove Pap Gergely (only a cancelled ticket) and Vass Emese (no ticket).
- `jarat` needs `LEFT JOIN` as well: an inner join on `g.jarat_id` would drop the passengers without tickets again.
- Each analytic function has its own window. `sorszam` is ordered by amount, `elteres` by purchase date, so the previous purchase is usually not the row above.
- Passengers without tickets form the `NULL` partition of `osztaly`; its sum is `NULL`, hence the outer `NVL`.

</details>

<details>
<summary><b>Task 8B (alternate dynamic SQL: whitelist, pipelined function, OUT bind)</b></summary>

```sql
-- @tag:mock-k  solution 8B
CREATE OR REPLACE TYPE ty_jarat_talalat AS OBJECT (
  jarat_id     NUMBER,
  jaratszam    VARCHAR2(10),
  alap_ar      NUMBER,
  szabad_hely  NUMBER
);
/
CREATE OR REPLACE TYPE ty_jarat_talalat_list AS TABLE OF ty_jarat_talalat;
/

CREATE OR REPLACE FUNCTION jarat_szuro(p_oszlop   IN VARCHAR2
                                      ,p_operator IN VARCHAR2
                                      ,p_ertek    IN NUMBER) RETURN ty_jarat_talalat_list PIPELINED IS
  v_oszlop   VARCHAR2(30);
  v_operator VARCHAR2(1);
  v_ref      SYS_REFCURSOR;
  v_id       jarat.jarat_id%TYPE;
  v_szam     jarat.jaratszam%TYPE;
  v_ar       jarat.alap_ar%TYPE;
  v_hely     jarat.szabad_hely%TYPE;
BEGIN
  v_oszlop   := CASE p_oszlop   WHEN 'AR' THEN 'alap_ar' WHEN 'HELY' THEN 'szabad_hely' END;
  v_operator := CASE p_operator WHEN 'EQ' THEN '=' WHEN 'GT' THEN '>' WHEN 'LT' THEN '<' END;
  IF v_oszlop IS NULL THEN
    raise_application_error(-20520, 'Érvénytelen oszlopkód: ' || p_oszlop);
  END IF;
  IF v_operator IS NULL THEN
    raise_application_error(-20520, 'Érvénytelen operátorkód: ' || p_operator);
  END IF;

  OPEN v_ref FOR 'SELECT j.jarat_id, j.jaratszam, j.alap_ar, j.szabad_hely FROM jarat j'
              || ' WHERE j.' || v_oszlop || ' ' || v_operator || ' :b_ertek ORDER BY j.jarat_id'
    USING p_ertek;
  LOOP
    FETCH v_ref INTO v_id, v_szam, v_ar, v_hely;
    EXIT WHEN v_ref%NOTFOUND;
    PIPE ROW (ty_jarat_talalat(v_id, v_szam, v_ar, v_hely));
  END LOOP;
  CLOSE v_ref;
  RETURN;
EXCEPTION
  WHEN NO_DATA_NEEDED THEN      -- the caller stopped fetching: not an error
    IF v_ref%ISOPEN THEN
      CLOSE v_ref;
    END IF;
    RETURN;
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('jarat_szuro | p_oszlop=' || p_oszlop || ', p_operator=' || p_operator
                         || ', p_ertek=' || p_ertek);
    IF v_ref%ISOPEN THEN
      CLOSE v_ref;
    END IF;
    RAISE;
END jarat_szuro;
/

CREATE OR REPLACE PROCEDURE utas_szint_din(p_utas_id IN  NUMBER
                                          ,p_osszes  OUT NUMBER
                                          ,p_szint   OUT VARCHAR2) IS
  v_blokk VARCHAR2(1000);
  v_cur   INTEGER;
  v_dummy INTEGER;
BEGIN
  v_blokk := 'DECLARE v_utvonalak VARCHAR2(4000); '
          || 'BEGIN utas_statisztika(p_utas_id => :b_utas_id, p_osszes => :b_osszes'
          || ', p_szint => :b_szint, p_utvonalak => v_utvonalak); END;';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_blokk, dbms_sql.native);
  dbms_sql.bind_variable(v_cur, ':b_utas_id', p_utas_id);
  dbms_sql.bind_variable(v_cur, ':b_osszes', p_osszes);
  dbms_sql.bind_variable(v_cur, ':b_szint', p_szint, 50);   -- OUT VARCHAR2: maximum length required
  v_dummy := dbms_sql.execute(v_cur);
  dbms_sql.variable_value(v_cur, ':b_osszes', p_osszes);
  dbms_sql.variable_value(v_cur, ':b_szint', p_szint);
  dbms_sql.close_cursor(v_cur);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('utas_szint_din | p_utas_id=' || p_utas_id);
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    RAISE;
END utas_szint_din;
/

-- @tag:mock-k  test 8B
SET SERVEROUTPUT ON
SELECT * FROM TABLE(jarat_szuro('AR', 'GT', 50000));
--     JARAT_ID JARATSZAM     ALAP_AR SZABAD_HELY
--   ---------- ---------- ---------- -----------
--          301 LT103         52500.5           2
--          305 LT203           61000           8
--          306 LT301          180000           4
SELECT * FROM TABLE(jarat_szuro('HELY', 'EQ', 0));
--     JARAT_ID JARATSZAM     ALAP_AR SZABAD_HELY
--   ---------- ---------- ---------- -----------
--          304 LT201           48000           0
-- the caller stops after one row: NO_DATA_NEEDED branch, no error message
SELECT * FROM TABLE(jarat_szuro('HELY', 'LT', 5)) WHERE ROWNUM = 1;
--     JARAT_ID JARATSZAM     ALAP_AR SZABAD_HELY
--   ---------- ---------- ---------- -----------
--          301 LT103         52500.5           2

-- codes outside the whitelist
DECLARE
  v_db NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_db FROM TABLE(jarat_szuro('AR', '> 0 OR 1 =', 1));
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
DECLARE
  v_db NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_db FROM TABLE(jarat_szuro('INDULAS', 'EQ', 1));
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
--   Hiba: ORA-20520: Érvénytelen operátorkód: > 0 OR 1 =
--   jarat_szuro | p_oszlop=AR, p_operator=> 0 OR 1 =, p_ertek=1
--   Hívó: SQLCODE=-20520
--   Hiba: ORA-20520: Érvénytelen oszlopkód: INDULAS
--   jarat_szuro | p_oszlop=INDULAS, p_operator=EQ, p_ertek=1
--   Hívó: SQLCODE=-20520

-- dynamic PL/SQL block with OUT binds
DECLARE
  v_osszes NUMBER;
  v_szint  VARCHAR2(50);
BEGIN
  FOR r IN (SELECT COLUMN_VALUE AS id FROM TABLE(sys.odcinumberlist(7000, 7003, 9999))) LOOP
    utas_szint_din(r.id, v_osszes, v_szint);
    dbms_output.put_line(r.id || ' [' || v_szint || '] ' || v_osszes);
  END LOOP;
END;
/
--   7000 [Platina] 419176.58
--   7003 [Bronz] 48000
--   Nem létező utas | utas_statisztika | p_utas_id=9999
--   9999 [Nem létező utas] 0

-- error path: the called procedure becomes invalid, so the block does not compile
ALTER TABLE jegy RENAME COLUMN vegosszeg TO vegosszeg_x;
DECLARE
  v_osszes NUMBER;
  v_szint  VARCHAR2(50);
BEGIN
  utas_szint_din(7000, v_osszes, v_szint);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE jegy RENAME COLUMN vegosszeg_x TO vegosszeg;
--   Hiba: ORA-06550: line 1, column 43:
--   PLS-00905: object LEGITARSASAG.UTAS_STATISZTIKA is invalid
--   ORA-06550: line 1, column 43:
--   PL/SQL: Statement ignored
--   utas_szint_din | p_utas_id=7000
--   Hívó: SQLCODE=-6550
```

- Identifiers and operators cannot be bound. Map the caller's code to a literal written in the function, and never put the parameter itself into the statement.
- `NO_DATA_NEEDED` is raised at `PIPE ROW` when the consumer stops early. `WHEN OTHERS` would catch it and report a false error, so it needs its own handler.
- `EXECUTE IMMEDIATE ... USING IN ..., OUT ...` also returns OUT values, but matches the binds by position. Binding by name requires `DBMS_SQL.bind_variable` and `variable_value`.
- `bind_variable` for an OUT `VARCHAR2` needs the maximum length as fourth argument; without it the length of the current (`NULL`) value applies and the assignment fails with ORA-06502.
- Renaming a column in the tests leaves dependent objects `INVALID`. Oracle recompiles them on next use.

</details>

[↑ back to the guide](../README.md#toc)
