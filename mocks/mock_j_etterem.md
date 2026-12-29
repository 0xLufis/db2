<a id="mock-j"></a>
# 19. Mock test J — Étterem (`ETTEREM`)

`-- @tag:mock-j`

Same 8-task shape as the two real exams, about 20% harder: two-column CHECK and function-based UNIQUE index (2), analytic "next booking" (4), `INSERT FIRST` vs `INSERT ALL` (5), `BULK COLLECT LIMIT` (6), overlap check under a table lock (7), `dbms_sql.to_refcursor` (8).
Tasks 4B and 8B replace tasks 4 and 8 for a second run of the test.
Order: tasks 1–3, then `insert.sql`, then 4–8. Booking times are relative to `SYSDATE`; all outputs are from Oracle 11.2.0.2, run on 2026-12-29.

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-j  insert
-- 1. Vendégek (várható azonosítók: 5000 .. 5004)
INSERT INTO vendeg (nev, telefonszam, torzsvendeg_kod)
VALUES ('Kovács Anna', '+36301110001', 'A');

INSERT INTO vendeg (nev, telefonszam, torzsvendeg_kod)
VALUES ('Szűcs Gergő', '+36301110002', 'N');

INSERT INTO vendeg (nev, telefonszam, torzsvendeg_kod)
VALUES ('Bodnár Eszter', '+36201110003', 'E');

INSERT INTO vendeg (nev, telefonszam, torzsvendeg_kod)
VALUES ('Vörös Tamás', '+36701110004', 'N');

INSERT INTO vendeg (nev, telefonszam, torzsvendeg_kod)
VALUES ('Kovács Anna', '+36701110005', 'N');

-- 2. Asztalok (várható azonosítók: 10 .. 15)
INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('A1', 2, 'Nagyterem', 1500);

INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('A2', 4, 'Nagyterem', 2500.50);

INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('A3', 6, 'Nagyterem', 3500);

INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('T1', 4, 'Terasz', 3000);

INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('T2', 8, 'Terasz', 4800);

INSERT INTO asztal (asztal_szam, ferohely, terem, foglalasi_dij)
VALUES ('K1', 10, 'Különterem', 9500);

-- 3. Foglalások (várható azonosítók: 700 .. 710)
INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5000, 10, 2, TRUNC(SYSDATE) - 20 + 18/24, 1500, 'TELJESITVE', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5001, 11, 4, TRUNC(SYSDATE) - 12 + 19/24, 2500.50, 'TELJESITVE', 'Gyerekszék');

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5000, 11, 4, TRUNC(SYSDATE) + 3 + 18/24, 2500.50, 'FOGLALT', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5002, 12, 5, TRUNC(SYSDATE) + 5 + 19/24, 3500, 'FOGLALT', 'Születésnap');

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5001, 12, 6, TRUNC(SYSDATE) + 2 + 20/24, 3500, 'LEMONDVA', 'Betegség');

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5003, 13, 2, TRUNC(SYSDATE) - 7 + 12/24, 3000, 'TELJESITVE', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5002, 14, 8, TRUNC(SYSDATE) + 10 + 18/24, 4800, 'FOGLALT', 'Céges vacsora');

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5000, 14, 6, TRUNC(SYSDATE) + 4 + 19/24, 4800, 'FOGLALT', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5003, 13, 4, TRUNC(SYSDATE) + 2 + 20/24, 3000, 'LEMONDVA', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5001, 11, 2, TRUNC(SYSDATE) + 3 + 18/24, 2500.50, 'LEMONDVA', NULL);

INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz, megjegyzes)
VALUES (5002, 10, 2, TRUNC(SYSDATE) + 1 + 18/24, 1500, 'FOGLALT', NULL);

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `ETTEREM` nevű sémát `etteremJelszo` jelszóval, és add meg a feladatok megoldásához szükséges fejlesztői jogokat. Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. |
| 2 | 6 | **Táblák.** Hozd létre a `vendeg`, `asztal` és `asztalfoglalas` táblákat; az oszlopok nevét az insert.sql alapján állapítsd meg, az azonosítók neve `<tábla>_id`. A `torzsvendeg_kod` pontosan 1 karakter hosszú, fix hosszúságú típus; a `foglalasi_dij` legfeljebb 6 számjegyű, ebből 2 tizedesjegy; az `idopont` időrészt is tárol. A `megjegyzes` kivételével minden oszlop kötelező. A NOT NULL kivételével minden megszorítást utólag, ALTER TABLE utasítással adj hozzá, beszédes, egyedi névvel: elsődleges kulcsok, idegen kulcsok; a telefonszám és az asztalszám egyedi; a törzsvendég kód `A`, `E` vagy `N`; a férőhely és a létszám pozitív; a fizetendő összeg nem negatív; a státusz `FOGLALT`, `TELJESITVE` vagy `LEMONDVA`; az asztal foglalási díja férőhelyenként legalább 500 Ft. Biztosítsd egyedi indexszel, hogy egy asztalhoz egy időpontban legfeljebb egy nem lemondott foglalás tartozhasson; lemondott foglalásból bármennyi lehet. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: a `vendeg` tábláé 5000-től, az `asztal` tábláé 10-től, az `asztalfoglalas` tábláé 700-tól induljon. Az insert.sql módosítás nélkül fusson le. |
| 4 | 6 | **Nézet.** `vw_asztal_kihasznaltsag`: minden asztal pontosan egy sorban jelenjen meg (a soha nem foglaltak is): asztalszám, terem, férőhely; a legközelebbi jövőbeli `FOGLALT` státuszú foglalás időpontja (üres, ha nincs), a foglaló vendég neve (`'Nincs foglalás'`, ha nincs) és hogy hány nap múlva esedékes; a nem lemondott foglalások száma (0, ha nincs); a kihasználtság százalékban, 2 tizedesjegyre kerekítve (a nem lemondott foglalások összlétszáma osztva a férőhely és a nem lemondott foglalások számának szorzatával; 0, ha nincs); az asztal helyezése a saját termén belül kihasználtság szerint csökkenően (holtverseny esetén azonos helyezés, kihagyás nélkül). |
| 5 | 5 | **Szétválogatás.** Hozd létre a `foglalas_lemondott`, `foglalas_nagy` és `foglalas_egyeb` táblákat az `asztalfoglalas` szerkezetével, üresen, az oszlopok felsorolása nélkül. a) Egyetlen SQL utasítással válogasd szét a foglalásokat úgy, hogy minden foglalás **pontosan egy** táblába kerüljön, ebben a sorrendben: `LEMONDVA` státusz → lemondott; legalább 5 fő → nagy; minden más → egyéb. b) A táblák kiürítése után ismételd meg ugyanezekkel a feltételekkel úgy, hogy ha egy foglalás több feltételnek is megfelel, **mindegyik** táblába bekerüljön. c) Egyetlen DELETE utasítással, EXISTS használatával töröld a `foglalas_nagy` táblából azokat a foglalásokat, amelyek a `foglalas_lemondott` táblában is szerepelnek. |
| 6 | 9 | **Eljárás.** `prc_vendeg_ertekel(p_vendeg_id IN, p_lista OUT, p_osszeg OUT, p_kategoria OUT)`: ha a vendég nem létezik, írjon beszédes üzenetet a konzolra (eljárásnév és paraméter), és adjon vissza `'-'`, 0 és `'Nem létező vendég'` értékeket, kivételt ne dobjon. Egyébként explicit kurzorral (OPEN, FETCH, CLOSE) kérdezze le a vendég nem lemondott foglalásait időrendben: asztalszám, létszám, fizetendő, egy főre jutó összeg. A sorokat kettesével, `BULK COLLECT … LIMIT` használatával olvassa be, és gyűjtse egy rekordokból álló lokális beágyazott táblába. A kollekciót bejárva állítsa elő a listát `' \| '` elválasztóval, `asztalszám: létszám fő, összeg Ft/fő` formában (`'-'`, ha nincs foglalás), és összegezze a fizetendőt. Kategória többágú elágazással (CASE, nem IF): 0 → `'Új vendég'`, legalább 8000 → `'Kiemelt'`, egyébként `'Alkalmi'`. Váratlan hiba esetén zárja le a kurzort, írja ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobja tovább. |
| 7 | 11 | **Csomag.** Hozz létre egy `hivas_naplo` táblát (időpont – alapértéke az aktuális idő, eljárás neve, paraméterek, státusz – mind kötelező; hibaüzenet – opcionális) és egy zárolásra szolgáló `foglalas_zar` segédtáblát. A `pkg_foglalas` csomag fejlécében deklaráld a `nem_letezo_asztal` (-20510), `tul_nagy_letszam` (-20511), `asztal_foglalt` (-20512) és `tiltott_torles` (-20513) kivételeket. `uj_foglalas(p_vendeg_id, p_asztal_id, p_letszam, p_idopont)`: a művelet elején zárold táblaszinten a segédtáblát, hogy egyszerre csak egy foglalás futhasson; ellenőrizd, hogy az asztal létezik-e, a létszám elfér-e, és hogy nincs-e az asztalnak olyan nem lemondott foglalása, amely 2 óránál közelebb van a kért időponthoz (pontosan 2 óra különbség megengedett); hiba esetén dobd a megfelelő kivételt. Szúrd be a foglalást `FOGLALT` státusszal, az asztal foglalási díjával. Siker esetén `'OK'`, hiba esetén `'ERROR'` naplóbejegyzés készüljön; a napló akkor is maradjon meg, ha a hívó visszagörgeti a tranzakcióját. Minden hiba esetén a konzolra kerüljön ki az üzenet, a csomag.eljárás név és a paraméterek, a művelet módosítása ne maradjon meg, majd az eredeti kivétel jusson el a hívóhoz. Trigger: foglalást törölni nem lehet (`tiltott_torles`), csak a státusza módosítható. |
| 8 | 10 | **Dinamikus SQL.** `ty_foglalas_talalat` objektumtípus (foglalás azonosítója, vendég neve, asztalszám, időpont, létszám) és `ty_foglalas_talalat_list` listatípus. `fnc_foglalas_kereso(p_terem, p_datum_tol, p_datum_ig, p_min_letszam)`: a foglalásokat (státusztól függetlenül) adja vissza listában, időrendben. Bármelyik paraméter lehet NULL; a lekérdezés csak a ténylegesen megadott feltételekre szűrjön; a `p_datum_ig` napja teljes egészében beletartozik az intervallumba. Az értékeket **név szerint** kösd be (`DBMS_SQL`), majd a kurzort alakítsd `SYS_REFCURSOR` típusúvá, és az eredményt egyetlen `BULK COLLECT` utasítással olvasd be. Hiba esetén írd ki a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, majd dobd tovább az eredeti kivételt. |
| 4B | 6 | **Nézet (alternatív).** `vw_vendeg_osszesito`: vendégenként csoportosítva minden vendég jelenjen meg (a foglalás nélküliek is): azonosító, név; a `FOGLALT`, a `TELJESITVE` és a `LEMONDVA` státuszú foglalások száma külön oszlopban (0, ha nincs); a vendég foglalásaihoz tartozó asztalszámok felsorolása (státusztól függetlenül) ABC sorrendben, `', '` elválasztóval, ismétlődés nélkül (`'Nincs foglalás'`, ha nincs); az utolsó látogatás dátuma (a legkésőbbi `TELJESITVE` státuszú foglalás; üres, ha nincs); a bevétel (a nem lemondott foglalások fizetendő összege, 0, ha nincs); a bevétel aránya az étterem teljes bevételéhez képest százalékban, 2 tizedesjegyre kerekítve. |
| 8B | 10 | **Dinamikus SQL (alternatív).** `pkg_dinamikus` csomag. a) `fnc_sorok_szama(p_tabla, p_oszlop, p_ertek)`: visszaadja a megadott nevű tábla sorainak számát. A `p_oszlop` és a `p_ertek` opcionális: ha van oszlop, csak az adott értékű sorokat számolja (NULL érték esetén azokat, ahol az oszlop üres). b) `prc_mezo_modosit(p_tabla, p_oszlop, p_id, p_uj_ertek, p_tarolt_ertek OUT, p_db OUT)`: dinamikus UPDATE utasítással módosítja a `<tábla>_id` azonosítójú sor megadott oszlopát; visszaadja a ténylegesen eltárolt értéket (RETURNING INTO) és a módosított sorok számát. A tábla- és oszlopnevet mindkét esetben ellenőrizd (`DBMS_ASSERT` és adatszótár); nem létező tábla esetén `nem_letezo_tabla` (-20520), nem létező oszlop esetén `nem_letezo_oszlop` (-20521) kivételt dobj; az értékeket kötött változóval add át. Hiba esetén írd ki a hibaüzenetet, a csomag.alprogram nevét és a paramétereket, majd dobd tovább az eredeti kivételt. |

<a id="mock-j-solutions"></a>
### Mock J — solutions

<details>
<summary><b>Tasks 1–3 (schema, tables, auto ids)</b></summary>

```sql
-- @tag:mock-j  solution 1   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'ETTEREM';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER etterem CASCADE';
  END IF;
END;
/

CREATE USER etterem IDENTIFIED BY "etteremJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO etterem;
-- dbms_lock.sleep in the task 7 test
GRANT EXECUTE ON sys.dbms_lock TO etterem;
```

- `DROP USER` fails with ORA-01940 while `ETTEREM` is still connected: disconnect that session before re-running.
- In SQL*Plus a comment after the closing `;` on the same line keeps the statement open, so it is not executed. Put comments on their own line.

```sql
-- @tag:mock-j  solution 2   (from here on as ETTEREM)
CREATE TABLE vendeg (
  vendeg_id        NUMBER         NOT NULL,
  nev              VARCHAR2(100)  NOT NULL,
  telefonszam      VARCHAR2(20)   NOT NULL,
  torzsvendeg_kod  CHAR(1)        NOT NULL
);

CREATE TABLE asztal (
  asztal_id      NUMBER         NOT NULL,
  asztal_szam    VARCHAR2(10)   NOT NULL,
  ferohely       NUMBER         NOT NULL,
  terem          VARCHAR2(50)   NOT NULL,
  foglalasi_dij  NUMBER(6,2)    NOT NULL
);

CREATE TABLE asztalfoglalas (
  asztalfoglalas_id  NUMBER         NOT NULL,
  vendeg_id          NUMBER         NOT NULL,
  asztal_id          NUMBER         NOT NULL,
  letszam            NUMBER         NOT NULL,
  idopont            DATE           NOT NULL,
  fizetendo          NUMBER(8,2)    NOT NULL,
  statusz            VARCHAR2(20)   NOT NULL,
  megjegyzes         VARCHAR2(500)
);

ALTER TABLE vendeg ADD CONSTRAINT vendeg_vendeg_id_pk       PRIMARY KEY (vendeg_id);
ALTER TABLE vendeg ADD CONSTRAINT vendeg_telefonszam_uk     UNIQUE (telefonszam);
ALTER TABLE vendeg ADD CONSTRAINT vendeg_torzsvendeg_kod_ck CHECK (torzsvendeg_kod IN ('A', 'E', 'N'));

ALTER TABLE asztal ADD CONSTRAINT asztal_asztal_id_pk     PRIMARY KEY (asztal_id);
ALTER TABLE asztal ADD CONSTRAINT asztal_asztal_szam_uk   UNIQUE (asztal_szam);
ALTER TABLE asztal ADD CONSTRAINT asztal_ferohely_ck      CHECK (ferohely > 0);
ALTER TABLE asztal ADD CONSTRAINT asztal_dij_ferohely_ck  CHECK (foglalasi_dij >= ferohely * 500);

ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_id_pk         PRIMARY KEY (asztalfoglalas_id);
ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_vendeg_id_fk  FOREIGN KEY (vendeg_id) REFERENCES vendeg(vendeg_id);
ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_asztal_id_fk  FOREIGN KEY (asztal_id) REFERENCES asztal(asztal_id);
ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_letszam_ck    CHECK (letszam > 0);
ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_fizetendo_ck  CHECK (fizetendo >= 0);
ALTER TABLE asztalfoglalas ADD CONSTRAINT asztalfoglalas_statusz_ck    CHECK (statusz IN ('FOGLALT', 'TELJESITVE', 'LEMONDVA'));

-- one active booking per table and time slot
CREATE UNIQUE INDEX asztalfoglalas_aktiv_uk ON asztalfoglalas (
  CASE WHEN statusz <> 'LEMONDVA' THEN asztal_id END,
  CASE WHEN statusz <> 'LEMONDVA' THEN idopont END
);

-- @tag:mock-j  solution 3
CREATE SEQUENCE vendeg_seq         START WITH 5000 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE asztal_seq         START WITH 10   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE asztalfoglalas_seq START WITH 700  INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER vendeg_bi_trg
  BEFORE INSERT ON vendeg FOR EACH ROW
BEGIN
  IF :new.vendeg_id IS NULL THEN :new.vendeg_id := vendeg_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER asztal_bi_trg
  BEFORE INSERT ON asztal FOR EACH ROW
BEGIN
  IF :new.asztal_id IS NULL THEN :new.asztal_id := asztal_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER asztalfoglalas_bi_trg
  BEFORE INSERT ON asztalfoglalas FOR EACH ROW
BEGIN
  IF :new.asztalfoglalas_id IS NULL THEN :new.asztalfoglalas_id := asztalfoglalas_seq.NEXTVAL; END IF;
END;
/
```

```sql
-- @tag:mock-j  test 1-3   (after running insert.sql)
SELECT 'vendeg' AS tabla, MIN(vendeg_id) AS min_id, MAX(vendeg_id) AS max_id, COUNT(*) AS db FROM vendeg
UNION ALL
SELECT 'asztal', MIN(asztal_id), MAX(asztal_id), COUNT(*) FROM asztal
UNION ALL
SELECT 'asztalfoglalas', MIN(asztalfoglalas_id), MAX(asztalfoglalas_id), COUNT(*) FROM asztalfoglalas;
--   TABLA              MIN_ID     MAX_ID         DB
--   -------------- ---------- ---------- ----------
--   vendeg               5000       5004          5
--   asztal                 10         15          6
--   asztalfoglalas        700        710         11

-- two-column CHECK: 6 seats need at least 3000
UPDATE asztal SET foglalasi_dij = 2999.99 WHERE asztal_id = 12;
--   ORA-02290: check constraint (ETTEREM.ASZTAL_DIJ_FEROHELY_CK) violated

-- 709 (cancelled) has the same table and time as 702 (booked): reactivating it violates the index
UPDATE asztalfoglalas SET statusz = 'FOGLALT' WHERE asztalfoglalas_id = 709;
--   ORA-00001: unique constraint (ETTEREM.ASZTALFOGLALAS_AKTIV_UK) violated
```

- A `UNIQUE` constraint accepts only plain columns; a conditional rule needs a unique index on expressions. It is an index, so the error names the index and nothing appears in `user_constraints`.
- For cancelled rows both expressions are `NULL`. Rows whose index key is entirely `NULL` are not stored, so any number of them is allowed. If only `idopont` were wrapped in `CASE`, the key would be `(asztal_id, NULL)` and the second cancelled booking of a table would fail.
- The index only blocks identical times; the ±2 hour rule needs the check in task 7.

</details>

<details>
<summary><b>Tasks 4–5 (view, INSERT FIRST / ALL, DELETE EXISTS)</b></summary>

```sql
-- @tag:mock-j  solution 4
CREATE OR REPLACE VIEW vw_asztal_kihasznaltsag AS
SELECT s.asztal_szam
      ,s.terem
      ,s.ferohely
      ,s.jovobeli                                 AS kov_idopont
      ,CASE WHEN s.jovobeli IS NOT NULL THEN s.nev
            ELSE 'Nincs foglalás' END             AS kov_vendeg
      ,TRUNC(s.jovobeli) - TRUNC(SYSDATE)         AS nap_mulva
      ,s.foglalas_db
      ,s.kihasznaltsag
      ,DENSE_RANK() OVER (PARTITION BY s.terem ORDER BY s.kihasznaltsag DESC) AS helyezes
FROM   (SELECT b.*
              ,ROW_NUMBER() OVER (PARTITION BY b.asztal_id
                                  ORDER BY b.jovobeli NULLS LAST, b.asztalfoglalas_id) AS sorszam
              ,COUNT(b.aktiv_letszam) OVER (PARTITION BY b.asztal_id)                  AS foglalas_db
              ,NVL(ROUND(100 * SUM(b.aktiv_letszam) OVER (PARTITION BY b.asztal_id)
                   / NULLIF(b.ferohely * COUNT(b.aktiv_letszam) OVER (PARTITION BY b.asztal_id), 0)
                  , 2), 0)                                                             AS kihasznaltsag
        FROM   (SELECT a.asztal_id
                      ,a.asztal_szam
                      ,a.terem
                      ,a.ferohely
                      ,v.nev
                      ,f.asztalfoglalas_id
                      ,CASE WHEN f.statusz = 'FOGLALT' AND f.idopont > SYSDATE THEN f.idopont END AS jovobeli
                      ,CASE WHEN f.statusz <> 'LEMONDVA' THEN f.letszam END                       AS aktiv_letszam
                FROM   asztal a
                       LEFT JOIN asztalfoglalas f ON f.asztal_id = a.asztal_id
                       LEFT JOIN vendeg v         ON v.vendeg_id = f.vendeg_id) b) s
WHERE  s.sorszam = 1;

-- @tag:mock-j  test 4
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI';
SELECT * FROM vw_asztal_kihasznaltsag ORDER BY terem, helyezes, asztal_szam;
--   ASZTAL_SZAM TEREM         FEROHELY KOV_IDOPONT      KOV_VENDEG       NAP_MULVA FOGLALAS_DB KIHASZNALTSAG   HELYEZES
--   ----------- ----------- ---------- ---------------- --------------- ---------- ----------- ------------- ----------
--   K1          Különterem          10                  Nincs foglalás                       0             0          1
--   A1          Nagyterem            2 2026-12-30 18:00 Bodnár Eszter            1           2           100          1
--   A2          Nagyterem            4 2027-01-01 18:00 Kovács Anna              3           2           100          1
--   A3          Nagyterem            6 2027-01-03 19:00 Bodnár Eszter            5           1         83.33          2
--   T2          Terasz               8 2027-01-02 19:00 Kovács Anna              4           2          87.5          1
--   T1          Terasz               4                  Nincs foglalás                       1            50          2
```

- `jovobeli` is `NULL` for past and cancelled bookings, and `NULLS LAST` moves them behind the real candidates. Table `A3` shows 703, not the earlier cancelled 704.
- The window functions in `s` are evaluated before `WHERE s.sorszam = 1`, so count and utilisation still cover every booking of the table. The rank is calculated after the filter, over one row per table.
- Filtering in the join (`ON … AND f.idopont > SYSDATE`) would keep all tables but lose past bookings from the count.
- `DATE - DATE` is a number of days with a fraction; `TRUNC` on both sides gives calendar days.
- `NULLIF(…, 0)` avoids ORA-01476 for tables without active bookings (`K1`).

```sql
-- @tag:mock-j  solution 5
CREATE TABLE foglalas_lemondott AS SELECT * FROM asztalfoglalas WHERE 1 = 0;
CREATE TABLE foglalas_nagy      AS SELECT * FROM asztalfoglalas WHERE 1 = 0;
CREATE TABLE foglalas_egyeb     AS SELECT * FROM asztalfoglalas WHERE 1 = 0;

-- a) first matching branch only
INSERT FIRST
  WHEN statusz = 'LEMONDVA' THEN INTO foglalas_lemondott
  WHEN letszam >= 5         THEN INTO foglalas_nagy
  ELSE                           INTO foglalas_egyeb
SELECT * FROM asztalfoglalas;

-- @tag:mock-j  test 5a
SELECT 'lemondott' AS tabla, COUNT(*) AS db, LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) AS idk FROM foglalas_lemondott
UNION ALL
SELECT 'nagy', COUNT(*), LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) FROM foglalas_nagy
UNION ALL
SELECT 'egyeb', COUNT(*), LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) FROM foglalas_egyeb;
--   TABLA             DB IDK
--   --------- ---------- -----------------------------------
--   lemondott          3 704, 708, 709
--   nagy               3 703, 706, 707
--   egyeb              5 700, 701, 702, 705, 710
```

```sql
-- @tag:mock-j  solution 5   (continued)
DELETE FROM foglalas_lemondott;
DELETE FROM foglalas_nagy;
DELETE FROM foglalas_egyeb;

-- b) every matching branch
INSERT ALL
  WHEN statusz = 'LEMONDVA' THEN INTO foglalas_lemondott
  WHEN letszam >= 5         THEN INTO foglalas_nagy
  ELSE                           INTO foglalas_egyeb
SELECT * FROM asztalfoglalas;

-- @tag:mock-j  test 5b
SELECT 'lemondott' AS tabla, COUNT(*) AS db, LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) AS idk FROM foglalas_lemondott
UNION ALL
SELECT 'nagy', COUNT(*), LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) FROM foglalas_nagy
UNION ALL
SELECT 'egyeb', COUNT(*), LISTAGG(asztalfoglalas_id, ', ') WITHIN GROUP (ORDER BY asztalfoglalas_id) FROM foglalas_egyeb;
--   TABLA             DB IDK
--   --------- ---------- -----------------------------------
--   lemondott          3 704, 708, 709
--   nagy               4 703, 704, 706, 707
--   egyeb              5 700, 701, 702, 705, 710

-- @tag:mock-j  solution 5c
DELETE FROM foglalas_nagy n
WHERE  EXISTS (SELECT 1
               FROM   foglalas_lemondott l
               WHERE  l.asztalfoglalas_id = n.asztalfoglalas_id);

-- @tag:mock-j  test 5c
SELECT asztalfoglalas_id, letszam, statusz FROM foglalas_nagy ORDER BY asztalfoglalas_id;
--   ASZTALFOGLALAS_ID    LETSZAM STATUSZ
--   ----------------- ---------- -----------
--                 703          5 FOGLALT
--                 706          8 FOGLALT
--                 707          6 FOGLALT
COMMIT;
```

- 704 is cancelled and has 6 guests: `INSERT FIRST` puts it only into `foglalas_lemondott`, `INSERT ALL` into both. After c) the content is the same as after a).
- `ELSE` runs in both forms only when no `WHEN` matched.
- With `INSERT FIRST` the order of the `WHEN` branches is part of the rule; with `INSERT ALL` it does not matter.
- CTAS copies column names, types and `NOT NULL`, but no primary/foreign keys, checks, indexes or triggers.

</details>

<details>
<summary><b>Task 6 (procedure, BULK COLLECT LIMIT, nested table of records)</b></summary>

```sql
-- @tag:mock-j  solution 6
CREATE OR REPLACE PROCEDURE prc_vendeg_ertekel(p_vendeg_id IN  NUMBER
                                              ,p_lista     OUT VARCHAR2
                                              ,p_osszeg    OUT NUMBER
                                              ,p_kategoria OUT VARCHAR2) IS
  gc_nev   CONSTANT VARCHAR2(30) := 'prc_vendeg_ertekel';
  gc_limit CONSTANT PLS_INTEGER  := 2;

  CURSOR cur_foglalas IS
    SELECT a.asztal_szam
          ,f.letszam
          ,f.fizetendo
          ,f.fizetendo / f.letszam AS fejenkent
    FROM   asztalfoglalas f
           JOIN asztal a ON a.asztal_id = f.asztal_id
    WHERE  f.vendeg_id = p_vendeg_id
    AND    f.statusz <> 'LEMONDVA'
    ORDER  BY f.idopont;

  TYPE ty_foglalas_rec IS RECORD (
    asztal_szam asztal.asztal_szam%TYPE
   ,letszam     asztalfoglalas.letszam%TYPE
   ,fizetendo   asztalfoglalas.fizetendo%TYPE
   ,fejenkent   NUMBER
  );
  TYPE ty_foglalas_tab IS TABLE OF ty_foglalas_rec;

  v_adag    ty_foglalas_tab;                       -- current batch, overwritten by every FETCH
  v_osszes  ty_foglalas_tab := ty_foglalas_tab();  -- all rows
  v_letezik NUMBER;
BEGIN
  p_lista  := '-';
  p_osszeg := 0;

  SELECT COUNT(*) INTO v_letezik FROM vendeg v WHERE v.vendeg_id = p_vendeg_id;
  IF v_letezik = 0 THEN
    dbms_output.put_line('Nem létező vendég | ' || gc_nev || ' | p_vendeg_id=' || p_vendeg_id);
    p_kategoria := 'Nem létező vendég';
    RETURN;
  END IF;

  OPEN cur_foglalas;
  LOOP
    FETCH cur_foglalas BULK COLLECT INTO v_adag LIMIT gc_limit;
    EXIT WHEN v_adag.COUNT = 0;
    FOR i IN 1 .. v_adag.COUNT LOOP
      v_osszes.EXTEND;
      v_osszes(v_osszes.LAST) := v_adag(i);
    END LOOP;
  END LOOP;
  CLOSE cur_foglalas;

  FOR i IN 1 .. v_osszes.COUNT LOOP
    p_osszeg := p_osszeg + v_osszes(i).fizetendo;
    p_lista  := CASE WHEN i > 1 THEN p_lista || ' | ' END
                || v_osszes(i).asztal_szam || ': ' || v_osszes(i).letszam || ' fő, '
                || TO_CHAR(v_osszes(i).fejenkent, 'FM999990.00') || ' Ft/fő';
  END LOOP;

  p_kategoria := CASE
                   WHEN p_osszeg = 0     THEN 'Új vendég'
                   WHEN p_osszeg >= 8000 THEN 'Kiemelt'
                   ELSE 'Alkalmi'
                 END;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | ' || gc_nev || ' | p_vendeg_id=' || p_vendeg_id);
    IF cur_foglalas%ISOPEN THEN
      CLOSE cur_foglalas;
      dbms_output.put_line('Kurzor lezárva a hibaágon');
    END IF;
    RAISE;
END prc_vendeg_ertekel;
/

-- @tag:mock-j  test 6
SET SERVEROUTPUT ON
DECLARE
  v_lista     VARCHAR2(4000);
  v_osszeg    NUMBER;
  v_kategoria VARCHAR2(50);
BEGIN
  FOR r IN (SELECT COLUMN_VALUE AS id FROM TABLE(sys.odcinumberlist(5000, 5001, 5004, 9999))) LOOP
    prc_vendeg_ertekel(r.id, v_lista, v_osszeg, v_kategoria);
    dbms_output.put_line(r.id || ' [' || v_kategoria || '] ' || v_osszeg || ' Ft: ' || v_lista);
  END LOOP;
END;
/
--   5000 [Kiemelt] 8800.5 Ft: A1: 2 fő, 750.00 Ft/fő | A2: 4 fő, 625.13 Ft/fő | T2: 6 fő, 800.00 Ft/fő
--   5001 [Alkalmi] 2500.5 Ft: A2: 4 fő, 625.13 Ft/fő
--   5004 [Új vendég] 0 Ft: -
--   Nem létező vendég | prc_vendeg_ertekel | p_vendeg_id=9999
--   9999 [Nem létező vendég] 0 Ft: -

-- error path: letszam = 0 makes the FETCH fail while the cursor is open
ALTER TABLE asztalfoglalas DISABLE CONSTRAINT asztalfoglalas_letszam_ck;
UPDATE asztalfoglalas SET letszam = 0 WHERE asztalfoglalas_id = 707;
DECLARE
  v_lista     VARCHAR2(4000);
  v_osszeg    NUMBER;
  v_kategoria VARCHAR2(50);
BEGIN
  prc_vendeg_ertekel(5000, v_lista, v_osszeg, v_kategoria);
EXCEPTION
  WHEN ZERO_DIVIDE THEN dbms_output.put_line('Hívó: ZERO_DIVIDE');
END;
/
ROLLBACK;
ALTER TABLE asztalfoglalas ENABLE CONSTRAINT asztalfoglalas_letszam_ck;
--   Hiba: ORA-01476: divisor is equal to zero | prc_vendeg_ertekel | p_vendeg_id=5000
--   Kurzor lezárva a hibaágon
--   Hívó: ZERO_DIVIDE
```

- `EXIT WHEN cur_foglalas%NOTFOUND` directly after a `LIMIT` fetch loses the last partial batch: guest 5000 has 3 rows, the second fetch returns 1 row and already sets `%NOTFOUND`. Test `v_adag.COUNT = 0`, or put the `%NOTFOUND` test at the end of the loop.
- `BULK COLLECT` replaces the content of the target and never raises `NO_DATA_FOUND`. A second collection is needed to keep all rows.
- `v_adag` needs no constructor because `BULK COLLECT` initialises it; `v_osszes` does, otherwise `EXTEND` raises ORA-06531.
- Without `ELSE`, a `CASE` expression returns `NULL`; a `CASE` statement raises `CASE_NOT_FOUND`.

</details>

<details>
<summary><b>Task 7 (package, table lock, overlap check, autonomous log, trigger)</b></summary>

```sql
-- @tag:mock-j  solution 7
CREATE TABLE hivas_naplo (
  idopont      TIMESTAMP       DEFAULT SYSTIMESTAMP NOT NULL,
  eljaras      VARCHAR2(100)   NOT NULL,
  parameterek  VARCHAR2(1000)  NOT NULL,
  statusz      VARCHAR2(10)    NOT NULL,
  hibauzenet   VARCHAR2(4000)
);
-- only locked, never filled
CREATE TABLE foglalas_zar (zar NUMBER);

CREATE OR REPLACE PACKAGE pkg_foglalas IS
  nem_letezo_asztal EXCEPTION;
  tul_nagy_letszam  EXCEPTION;
  asztal_foglalt    EXCEPTION;
  tiltott_torles    EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_asztal, -20510);
  PRAGMA EXCEPTION_INIT(tul_nagy_letszam,  -20511);
  PRAGMA EXCEPTION_INIT(asztal_foglalt,    -20512);
  PRAGMA EXCEPTION_INIT(tiltott_torles,    -20513);

  PROCEDURE uj_foglalas(p_vendeg_id IN NUMBER
                       ,p_asztal_id IN NUMBER
                       ,p_letszam   IN NUMBER
                       ,p_idopont   IN DATE);
END pkg_foglalas;
/

CREATE OR REPLACE PACKAGE BODY pkg_foglalas IS
  PROCEDURE naploz(p_eljaras     IN VARCHAR2
                  ,p_parameterek IN VARCHAR2
                  ,p_statusz     IN VARCHAR2
                  ,p_hibauzenet  IN VARCHAR2 DEFAULT NULL) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO hivas_naplo (eljaras, parameterek, statusz, hibauzenet)
    VALUES (p_eljaras, p_parameterek, p_statusz, p_hibauzenet);
    COMMIT;
  END naploz;

  PROCEDURE uj_foglalas(p_vendeg_id IN NUMBER
                       ,p_asztal_id IN NUMBER
                       ,p_letszam   IN NUMBER
                       ,p_idopont   IN DATE) IS
    gc_nev   CONSTANT VARCHAR2(50) := 'pkg_foglalas.uj_foglalas';
    v_param  VARCHAR2(1000);
    v_asztal asztal%ROWTYPE;
    v_utkozo NUMBER;
  BEGIN
    v_param := 'p_vendeg_id=' || p_vendeg_id || ', p_asztal_id=' || p_asztal_id
               || ', p_letszam=' || p_letszam || ', p_idopont=' || TO_CHAR(p_idopont, 'YYYY-MM-DD HH24:MI');
    SAVEPOINT sp_uj_foglalas;
    LOCK TABLE foglalas_zar IN EXCLUSIVE MODE;   -- waits until the other booking commits or rolls back

    BEGIN
      SELECT * INTO v_asztal FROM asztal a WHERE a.asztal_id = p_asztal_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20510, 'Nem létező asztal: ' || p_asztal_id);
    END;

    IF p_letszam > v_asztal.ferohely THEN
      raise_application_error(-20511, 'Túl nagy létszám: ' || p_letszam || ' fő, férőhely: ' || v_asztal.ferohely);
    END IF;

    SELECT COUNT(*)
    INTO   v_utkozo
    FROM   asztalfoglalas f
    WHERE  f.asztal_id = p_asztal_id
    AND    f.statusz <> 'LEMONDVA'
    AND    f.idopont > p_idopont - INTERVAL '2' HOUR
    AND    f.idopont < p_idopont + INTERVAL '2' HOUR;
    IF v_utkozo > 0 THEN
      raise_application_error(-20512, 'Az asztal foglalt 2 órán belül: ' || v_asztal.asztal_szam);
    END IF;

    INSERT INTO asztalfoglalas (vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz)
    VALUES (p_vendeg_id, p_asztal_id, p_letszam, p_idopont, v_asztal.foglalasi_dij, 'FOGLALT');

    naploz(gc_nev, v_param, 'OK');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO SAVEPOINT sp_uj_foglalas;
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line(gc_nev || ' | ' || v_param);
      naploz(gc_nev, v_param, 'ERROR', SQLERRM);
      RAISE;
  END uj_foglalas;
END pkg_foglalas;
/

CREATE OR REPLACE TRIGGER asztalfoglalas_bd_trg
  BEFORE DELETE ON asztalfoglalas
BEGIN
  raise_application_error(-20513, 'Foglalás nem törölhető, állítsd a státuszt LEMONDVA értékre');
END asztalfoglalas_bd_trg;
/
```

```sql
-- @tag:mock-j  test 7
SET SERVEROUTPUT ON
-- success: exactly 2 hours after booking 702 (same table, 18:00)
EXEC pkg_foglalas.uj_foglalas(5004, 11, 3, TRUNC(SYSDATE) + 3 + 20/24)
SELECT vendeg_id, asztal_id, letszam, idopont, fizetendo, statusz
FROM   asztalfoglalas
WHERE  vendeg_id = 5004;
--    VENDEG_ID  ASZTAL_ID    LETSZAM IDOPONT           FIZETENDO STATUSZ
--   ---------- ---------- ---------- ---------------- ---------- -----------
--         5004         11          3 2027-01-01 20:00     2500.5 FOGLALT

-- custom exceptions, caught by name
BEGIN
  pkg_foglalas.uj_foglalas(5004, 99, 2, TRUNC(SYSDATE) + 3 + 18/24);
EXCEPTION
  WHEN pkg_foglalas.nem_letezo_asztal THEN dbms_output.put_line('Hívó: nem_letezo_asztal');
END;
/
BEGIN
  pkg_foglalas.uj_foglalas(5004, 10, 3, TRUNC(SYSDATE) + 6 + 18/24);
EXCEPTION
  WHEN pkg_foglalas.tul_nagy_letszam THEN dbms_output.put_line('Hívó: tul_nagy_letszam');
END;
/
BEGIN
  pkg_foglalas.uj_foglalas(5004, 12, 4, TRUNC(SYSDATE) + 5 + 17.5/24);
EXCEPTION
  WHEN pkg_foglalas.asztal_foglalt THEN dbms_output.put_line('Hívó: asztal_foglalt');
END;
/
--   Hiba: ORA-20510: Nem létező asztal: 99
--   pkg_foglalas.uj_foglalas | p_vendeg_id=5004, p_asztal_id=99, p_letszam=2, p_idopont=2027-01-01 18:00
--   Hívó: nem_letezo_asztal
--   Hiba: ORA-20511: Túl nagy létszám: 3 fő, férőhely: 2
--   pkg_foglalas.uj_foglalas | p_vendeg_id=5004, p_asztal_id=10, p_letszam=3, p_idopont=2027-01-04 18:00
--   Hívó: tul_nagy_letszam
--   Hiba: ORA-20512: Az asztal foglalt 2 órán belül: A3
--   pkg_foglalas.uj_foglalas | p_vendeg_id=5004, p_asztal_id=12, p_letszam=4, p_idopont=2027-01-03 17:30
--   Hívó: asztal_foglalt

-- unexpected error: missing guest
BEGIN
  pkg_foglalas.uj_foglalas(9999, 15, 4, TRUNC(SYSDATE) + 5 + 18/24);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
--   Hiba: ORA-02291: integrity constraint (ETTEREM.ASZTALFOGLALAS_VENDEG_ID_FK) violated - parent key not found
--   pkg_foglalas.uj_foglalas | p_vendeg_id=9999, p_asztal_id=15, p_letszam=4, p_idopont=2027-01-03 18:00
--   Hívó: SQLCODE=-2291

-- trigger: DELETE is refused, a status change is allowed
BEGIN
  DELETE FROM asztalfoglalas WHERE asztalfoglalas_id = 700;
EXCEPTION
  WHEN pkg_foglalas.tiltott_torles THEN dbms_output.put_line('Hívó: ' || SQLERRM);
END;
/
UPDATE asztalfoglalas SET statusz = 'LEMONDVA' WHERE asztalfoglalas_id = 703;
SELECT statusz FROM asztalfoglalas WHERE asztalfoglalas_id = 703;
--   Hívó: ORA-20513: Foglalás nem törölhető, állítsd a státuszt LEMONDVA értékre
--   ORA-06512: at "ETTEREM.ASZTALFOGLALAS_BD_TRG", line 2
--   ORA-04088: error during execution of trigger 'ETTEREM.ASZTALFOGLALAS_BD_TRG'
--   STATUSZ
--   -----------
--   LEMONDVA

-- the log survives the caller's rollback, the booking and the status change do not
ROLLBACK;
SELECT COUNT(*) AS foglalas_db FROM asztalfoglalas;
SELECT statusz, parameterek, SUBSTR(hibauzenet, 1, 9) AS hibakod FROM hivas_naplo ORDER BY idopont;
--   FOGLALAS_DB
--   -----------
--            11
--   STATUSZ     PARAMETEREK                                                                 HIBAKOD
--   ----------- --------------------------------------------------------------------------- ---------
--   OK          p_vendeg_id=5004, p_asztal_id=11, p_letszam=3, p_idopont=2027-01-01 20:00
--   ERROR       p_vendeg_id=5004, p_asztal_id=99, p_letszam=2, p_idopont=2027-01-01 18:00   ORA-20510
--   ERROR       p_vendeg_id=5004, p_asztal_id=10, p_letszam=3, p_idopont=2027-01-04 18:00   ORA-20511
--   ERROR       p_vendeg_id=5004, p_asztal_id=12, p_letszam=4, p_idopont=2027-01-03 17:30   ORA-20512
--   ERROR       p_vendeg_id=9999, p_asztal_id=15, p_letszam=4, p_idopont=2027-01-03 18:00   ORA-02291
```

```sql
-- @tag:mock-j  test 7 — table lock with two sessions
-- session A: books K1 for 18:00, commits 8 seconds later
EXEC pkg_foglalas.uj_foglalas(5003, 15, 8, TRUNC(SYSDATE) + 7 + 18/24)
EXEC dbms_lock.sleep(8)
COMMIT;

-- session B: started while A is sleeping, wants K1 for 19:00
SET SERVEROUTPUT ON
DECLARE
  v_kezdet NUMBER := dbms_utility.get_time;
BEGIN
  pkg_foglalas.uj_foglalas(5004, 15, 6, TRUNC(SYSDATE) + 7 + 19/24);
EXCEPTION
  WHEN pkg_foglalas.asztal_foglalt THEN
    dbms_output.put_line('Hívó: asztal_foglalt, várakozás legalább 3 mp: '
      || CASE WHEN dbms_utility.get_time - v_kezdet >= 300 THEN 'igen' ELSE 'nem' END);
END;
/
--   Hiba: ORA-20512: Az asztal foglalt 2 órán belül: K1
--   pkg_foglalas.uj_foglalas | p_vendeg_id=5004, p_asztal_id=15, p_letszam=6, p_idopont=2027-01-05 19:00
--   Hívó: asztal_foglalt, várakozás legalább 3 mp: igen

-- cleanup, so that the later outputs match
ALTER TRIGGER asztalfoglalas_bd_trg DISABLE;
DELETE FROM asztalfoglalas WHERE asztal_id = 15;
COMMIT;
ALTER TRIGGER asztalfoglalas_bd_trg ENABLE;
SELECT COUNT(*) AS foglalas_db FROM asztalfoglalas;
--   FOGLALAS_DB
--   -----------
--            11
```

- `SELECT … FOR UPDATE` on the bookings cannot prevent two overlapping inserts, because the conflicting row does not exist yet. The table lock on `foglalas_zar` runs the check and the insert of one session after the other.
- `LOCK TABLE` waits by default; `NOWAIT` raises ORA-00054 at once. The lock is released only by `COMMIT` or `ROLLBACK`, so the caller must end the transaction. `ROLLBACK TO SAVEPOINT` also releases it here, because it was acquired after the savepoint.
- Session B sees A's booking because the check is a new statement that starts after the lock is granted (`READ COMMITTED`).
- `idopont BETWEEN p_idopont - 2/24 AND p_idopont + 2/24` would reject a booking exactly 2 hours later; the rule needs strict `<` and `>`.
- `naploz` must not write to a table locked by the caller: the autonomous transaction would wait for its own parent and fail with ORA-00060.
- `SQLERRM` must not be used directly in the `VALUES` list of an `INSERT` (PLS-00231); pass it as a parameter or copy it to a variable.
- The delete trigger is statement-level: it fires even if the `DELETE` matches no row. `TRUNCATE` does not fire it.

</details>

<details>
<summary><b>Task 8 (object type, DBMS_SQL named binds, to_refcursor)</b></summary>

```sql
-- @tag:mock-j  solution 8
CREATE OR REPLACE TYPE ty_foglalas_talalat AS OBJECT (
  asztalfoglalas_id NUMBER,
  vendeg_nev        VARCHAR2(100),
  asztal_szam       VARCHAR2(10),
  idopont           DATE,
  letszam           NUMBER
);
/
CREATE OR REPLACE TYPE ty_foglalas_talalat_list AS TABLE OF ty_foglalas_talalat;
/

CREATE OR REPLACE FUNCTION fnc_foglalas_kereso(p_terem       IN VARCHAR2
                                              ,p_datum_tol   IN DATE
                                              ,p_datum_ig    IN DATE
                                              ,p_min_letszam IN NUMBER) RETURN ty_foglalas_talalat_list IS
  v_sql   VARCHAR2(4000);
  v_cur   INTEGER;
  v_dummy INTEGER;
  v_ref   SYS_REFCURSOR;
  v_lista ty_foglalas_talalat_list;
BEGIN
  v_sql := 'SELECT ty_foglalas_talalat(f.asztalfoglalas_id, v.nev, a.asztal_szam, f.idopont, f.letszam)'
        || ' FROM asztalfoglalas f'
        || ' JOIN vendeg v ON v.vendeg_id = f.vendeg_id'
        || ' JOIN asztal a ON a.asztal_id = f.asztal_id'
        || ' WHERE 1 = 1';
  IF p_terem IS NOT NULL THEN
    v_sql := v_sql || ' AND a.terem = :b_terem';
  END IF;
  IF p_datum_tol IS NOT NULL THEN
    v_sql := v_sql || ' AND f.idopont >= :b_datum_tol';
  END IF;
  IF p_datum_ig IS NOT NULL THEN
    v_sql := v_sql || ' AND f.idopont < TRUNC(:b_datum_ig) + 1';
  END IF;
  IF p_min_letszam IS NOT NULL THEN
    v_sql := v_sql || ' AND f.letszam >= :b_min_letszam';
  END IF;
  v_sql := v_sql || ' ORDER BY f.idopont, f.asztalfoglalas_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_terem IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_terem', p_terem);
  END IF;
  IF p_datum_tol IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_datum_tol', p_datum_tol);
  END IF;
  IF p_datum_ig IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_datum_ig', p_datum_ig);
  END IF;
  IF p_min_letszam IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_min_letszam', p_min_letszam);
  END IF;

  v_dummy := dbms_sql.execute(v_cur);
  v_ref   := dbms_sql.to_refcursor(v_cur);
  v_cur   := NULL;                           -- the DBMS_SQL number is no longer usable

  FETCH v_ref BULK COLLECT INTO v_lista;
  CLOSE v_ref;
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_foglalas_kereso | p_terem=' || p_terem
                         || ', p_datum_tol=' || TO_CHAR(p_datum_tol, 'YYYY-MM-DD HH24:MI')
                         || ', p_datum_ig=' || TO_CHAR(p_datum_ig, 'YYYY-MM-DD HH24:MI')
                         || ', p_min_letszam=' || p_min_letszam);
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    IF v_ref%ISOPEN THEN
      CLOSE v_ref;
    END IF;
    RAISE;
END fnc_foglalas_kereso;
/

-- @tag:mock-j  test 8
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI';
-- all four filters
SELECT * FROM TABLE(fnc_foglalas_kereso('Terasz', TRUNC(SYSDATE), TRUNC(SYSDATE) + 10, 5));
--   ASZTALFOGLALAS_ID VENDEG_NEV     ASZTAL_SZAM IDOPONT             LETSZAM
--   ----------------- -------------- ----------- ---------------- ----------
--                 707 Kovács Anna    T2          2027-01-02 19:00          6
--                 706 Bodnár Eszter  T2          2027-01-08 18:00          8

-- date range only; the last day counts in full (booking 702 is at 18:00)
SELECT * FROM TABLE(fnc_foglalas_kereso(NULL, TRUNC(SYSDATE) + 2, TRUNC(SYSDATE) + 3, NULL));
--   ASZTALFOGLALAS_ID VENDEG_NEV     ASZTAL_SZAM IDOPONT             LETSZAM
--   ----------------- -------------- ----------- ---------------- ----------
--                 704 Szűcs Gergő    A3          2026-12-31 20:00          6
--                 708 Vörös Tamás    T1          2026-12-31 20:00          4
--                 702 Kovács Anna    A2          2027-01-01 18:00          4
--                 709 Szűcs Gergő    A2          2027-01-01 18:00          2

-- no filter; injection attempt is only a value
SELECT COUNT(*) AS osszes   FROM TABLE(fnc_foglalas_kereso(NULL, NULL, NULL, NULL));
SELECT COUNT(*) AS injekcio FROM TABLE(fnc_foglalas_kereso('x'' OR ''1''=''1', NULL, NULL, NULL));
--       OSSZES
--   ----------
--           11
--     INJEKCIO
--   ----------
--            0

-- error path: a renamed column makes the dynamic statement fail at parse
SET SERVEROUTPUT ON
ALTER TABLE asztalfoglalas RENAME COLUMN letszam TO letszam_x;
DECLARE
  v_lista ty_foglalas_talalat_list;
BEGIN
  v_lista := fnc_foglalas_kereso('Terasz', NULL, DATE '2027-01-31', 2);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
--   Hiba: ORA-00904: "F"."LETSZAM": invalid identifier
--   fnc_foglalas_kereso | p_terem=Terasz, p_datum_tol=, p_datum_ig=2027-01-31 00:00, p_min_letszam=2
--   Hívó: SQLCODE=-904

-- 1000 failing calls in one session (open_cursors = 300): a leaked cursor would give ORA-01000
DECLARE
  v_lista ty_foglalas_talalat_list;
  v_904   PLS_INTEGER := 0;
  v_egyeb PLS_INTEGER := 0;
BEGIN
  dbms_output.disable;
  FOR i IN 1 .. 1000 LOOP
    BEGIN
      v_lista := fnc_foglalas_kereso(NULL, NULL, NULL, 2);
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -904 THEN v_904 := v_904 + 1; ELSE v_egyeb := v_egyeb + 1; END IF;
    END;
  END LOOP;
  dbms_output.enable;
  dbms_output.put_line('ORA-00904: ' || v_904 || ', egyéb: ' || v_egyeb);
END;
/
ALTER TABLE asztalfoglalas RENAME COLUMN letszam_x TO letszam;
--   ORA-00904: 1000, egyéb: 0
```

- `to_refcursor` (11g+) accepts only an opened, parsed and executed cursor. It removes the need for `define_column` and `column_value`; after the call only the ref cursor may be fetched and closed.
- The two handles need two checks on the error path: before the conversion `dbms_sql.close_cursor`, after it `CLOSE v_ref`.
- The `SELECT` list builds the object (`ty_foglalas_talalat(…)`), so one row is one collection element. With plain columns the fetch into a collection of objects fails.
- `f.idopont <= :b_datum_ig` with a date at midnight would drop every booking of the last day. Do not write `TRUNC(f.idopont) <= …` either: a plain index on `idopont` could not be used.
- Bind dates as `DATE`. Converting them to text would depend on `NLS_DATE_FORMAT`.

</details>

<details>
<summary><b>Task 4B (alternate view: guest summary)</b></summary>

```sql
-- @tag:mock-j  solution 4B
CREATE OR REPLACE VIEW vw_vendeg_osszesito AS
SELECT s.vendeg_id
      ,s.nev
      ,COUNT(CASE WHEN s.statusz = 'FOGLALT'    THEN 1 END) AS foglalt_db
      ,COUNT(CASE WHEN s.statusz = 'TELJESITVE' THEN 1 END) AS teljesitve_db
      ,COUNT(CASE WHEN s.statusz = 'LEMONDVA'   THEN 1 END) AS lemondva_db
      ,NVL(LISTAGG(CASE WHEN s.elso = 1 THEN s.asztal_szam END, ', ')
             WITHIN GROUP (ORDER BY s.asztal_szam), 'Nincs foglalás')           AS asztalok
      ,MAX(CASE WHEN s.statusz = 'TELJESITVE' THEN s.idopont END)               AS utolso_latogatas
      ,NVL(SUM(CASE WHEN s.statusz <> 'LEMONDVA' THEN s.fizetendo END), 0)      AS bevetel
      ,NVL(ROUND(100 * RATIO_TO_REPORT(SUM(CASE WHEN s.statusz <> 'LEMONDVA'
                                                THEN s.fizetendo END)) OVER (), 2), 0) AS szazalek
FROM   (SELECT v.vendeg_id
              ,v.nev
              ,a.asztal_szam
              ,f.statusz
              ,f.idopont
              ,f.fizetendo
              ,ROW_NUMBER() OVER (PARTITION BY v.vendeg_id, f.asztal_id ORDER BY f.idopont) AS elso
        FROM   vendeg v
               LEFT JOIN asztalfoglalas f ON f.vendeg_id = v.vendeg_id
               LEFT JOIN asztal a         ON a.asztal_id = f.asztal_id) s
GROUP  BY s.vendeg_id, s.nev;

-- @tag:mock-j  test 4B
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI';
SELECT * FROM vw_vendeg_osszesito ORDER BY vendeg_id;
--    VENDEG_ID NEV            FOGLALT_DB TELJESITVE_DB LEMONDVA_DB ASZTALOK        UTOLSO_LATOGATAS    BEVETEL   SZAZALEK
--   ---------- -------------- ---------- ------------- ----------- --------------- ---------------- ---------- ----------
--         5000 Kovács Anna             2             1           0 A1, A2, T2      2026-12-09 18:00     8800.5      36.52
--         5001 Szűcs Gergő             0             1           2 A2, A3          2026-12-17 19:00     2500.5      10.38
--         5002 Bodnár Eszter           3             0           0 A1, A3, T2                             9800      40.66
--         5003 Vörös Tamás             0             1           1 T1              2026-12-22 12:00       3000      12.45
--         5004 Kovács Anna             0             0           0 Nincs foglalás                            0          0

SELECT SUM(bevetel) AS osszes, SUM(szazalek) AS szazalek FROM vw_vendeg_osszesito;
--       OSSZES   SZAZALEK
--   ---------- ----------
--        24101     100.01
```

- `LISTAGG(DISTINCT …)` does not exist in 11g. `ROW_NUMBER` marks the first row of each guest–table pair and `LISTAGG` skips the `NULL` of the others. Guest 5003 booked `T1` twice, it is listed once.
- Two guests are called `Kovács Anna`: grouping by `nev` alone would merge them.
- `RATIO_TO_REPORT(SUM(…)) OVER ()` works in the grouped query because analytic functions run after `GROUP BY`.
- An inner join to `asztal` after the outer join would drop guest 5004 again; both joins must be `LEFT JOIN`.
- The percentages are rounded per row, so their sum can differ from 100 by a few hundredths.

</details>

<details>
<summary><b>Task 8B (alternate dynamic SQL: validated identifiers, RETURNING INTO)</b></summary>

```sql
-- @tag:mock-j  solution 8B
CREATE OR REPLACE PACKAGE pkg_dinamikus IS
  nem_letezo_tabla  EXCEPTION;
  nem_letezo_oszlop EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_tabla,  -20520);
  PRAGMA EXCEPTION_INIT(nem_letezo_oszlop, -20521);

  FUNCTION fnc_sorok_szama(p_tabla  IN VARCHAR2
                          ,p_oszlop IN VARCHAR2 DEFAULT NULL
                          ,p_ertek  IN VARCHAR2 DEFAULT NULL) RETURN NUMBER;

  PROCEDURE prc_mezo_modosit(p_tabla        IN  VARCHAR2
                            ,p_oszlop       IN  VARCHAR2
                            ,p_id           IN  NUMBER
                            ,p_uj_ertek     IN  VARCHAR2
                            ,p_tarolt_ertek OUT VARCHAR2
                            ,p_db           OUT NUMBER);
END pkg_dinamikus;
/

CREATE OR REPLACE PACKAGE BODY pkg_dinamikus IS
  -- returns the validated, quoted table name
  FUNCTION ell_tabla(p_tabla IN VARCHAR2) RETURN VARCHAR2 IS
    v_nev VARCHAR2(100);
    v_db  NUMBER;
  BEGIN
    v_nev := UPPER(dbms_assert.simple_sql_name(p_tabla));       -- ORA-44003 if not an identifier
    SELECT COUNT(*) INTO v_db FROM user_tables t WHERE t.table_name = v_nev;
    IF v_db = 0 THEN
      raise_application_error(-20520, 'Nem létező tábla: ' || p_tabla);
    END IF;
    RETURN dbms_assert.enquote_name(v_nev);
  END ell_tabla;

  FUNCTION ell_oszlop(p_tabla IN VARCHAR2, p_oszlop IN VARCHAR2) RETURN VARCHAR2 IS
    v_nev VARCHAR2(100);
    v_db  NUMBER;
  BEGIN
    v_nev := UPPER(dbms_assert.simple_sql_name(p_oszlop));
    SELECT COUNT(*)
    INTO   v_db
    FROM   user_tab_columns c
    WHERE  c.table_name  = UPPER(p_tabla)
    AND    c.column_name = v_nev;
    IF v_db = 0 THEN
      raise_application_error(-20521, 'Nem létező oszlop: ' || p_tabla || '.' || p_oszlop);
    END IF;
    RETURN dbms_assert.enquote_name(v_nev);
  END ell_oszlop;

  FUNCTION fnc_sorok_szama(p_tabla  IN VARCHAR2
                          ,p_oszlop IN VARCHAR2 DEFAULT NULL
                          ,p_ertek  IN VARCHAR2 DEFAULT NULL) RETURN NUMBER IS
    v_sql VARCHAR2(1000);
    v_db  NUMBER;
  BEGIN
    v_sql := 'SELECT COUNT(*) FROM ' || ell_tabla(p_tabla);
    CASE
      WHEN p_oszlop IS NULL THEN
        EXECUTE IMMEDIATE v_sql INTO v_db;
      WHEN p_ertek IS NULL THEN
        EXECUTE IMMEDIATE v_sql || ' WHERE ' || ell_oszlop(p_tabla, p_oszlop) || ' IS NULL' INTO v_db;
      ELSE
        EXECUTE IMMEDIATE v_sql || ' WHERE ' || ell_oszlop(p_tabla, p_oszlop) || ' = :b_ertek'
          INTO v_db USING p_ertek;
    END CASE;
    RETURN v_db;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_dinamikus.fnc_sorok_szama | p_tabla=' || p_tabla
                           || ', p_oszlop=' || p_oszlop || ', p_ertek=' || p_ertek);
      RAISE;
  END fnc_sorok_szama;

  PROCEDURE prc_mezo_modosit(p_tabla        IN  VARCHAR2
                            ,p_oszlop       IN  VARCHAR2
                            ,p_id           IN  NUMBER
                            ,p_uj_ertek     IN  VARCHAR2
                            ,p_tarolt_ertek OUT VARCHAR2
                            ,p_db           OUT NUMBER) IS
    v_tabla  VARCHAR2(100);
    v_oszlop VARCHAR2(100);
    v_kulcs  VARCHAR2(100);
    v_tarolt VARCHAR2(4000);
  BEGIN
    v_tabla  := ell_tabla(p_tabla);
    v_oszlop := ell_oszlop(p_tabla, p_oszlop);
    v_kulcs  := ell_oszlop(p_tabla, p_tabla || '_id');

    EXECUTE IMMEDIATE 'UPDATE ' || v_tabla
                   || ' SET '   || v_oszlop || ' = :b_uj'
                   || ' WHERE ' || v_kulcs  || ' = :b_id'
                   || ' RETURNING ' || v_oszlop || ' INTO :b_tarolt'
      USING p_uj_ertek, p_id
      RETURNING INTO v_tarolt;
    p_db           := SQL%ROWCOUNT;
    p_tarolt_ertek := v_tarolt;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_dinamikus.prc_mezo_modosit | p_tabla=' || p_tabla || ', p_oszlop=' || p_oszlop
                           || ', p_id=' || p_id || ', p_uj_ertek=' || p_uj_ertek);
      RAISE;
  END prc_mezo_modosit;
END pkg_dinamikus;
/

-- @tag:mock-j  test 8B
SET SERVEROUTPUT ON
-- a) whole table, text value, number value, NULL value, injection attempt as a value
SELECT pkg_dinamikus.fnc_sorok_szama('asztalfoglalas')                        AS osszes
      ,pkg_dinamikus.fnc_sorok_szama('asztalfoglalas', 'statusz', 'LEMONDVA') AS lemondva
      ,pkg_dinamikus.fnc_sorok_szama('asztalfoglalas', 'vendeg_id', '5000')   AS vendeg_5000
      ,pkg_dinamikus.fnc_sorok_szama('asztalfoglalas', 'megjegyzes')          AS ures
      ,pkg_dinamikus.fnc_sorok_szama('vendeg', 'nev', 'x'' OR ''1''=''1')     AS injekcio
FROM   dual;
--       OSSZES   LEMONDVA VENDEG_5000       URES   INJEKCIO
--   ---------- ---------- ----------- ---------- ----------
--           11          3           3          7          0

-- b) RETURNING gives the stored (rounded) value; no matching row: p_db = 0
DECLARE
  v_tarolt VARCHAR2(4000);
  v_db     NUMBER;
BEGIN
  pkg_dinamikus.prc_mezo_modosit('asztal', 'foglalasi_dij', 11, '2750.126', v_tarolt, v_db);
  dbms_output.put_line('tárolt=' || v_tarolt || ', db=' || v_db);
  pkg_dinamikus.prc_mezo_modosit('asztal', 'foglalasi_dij', 99, '3000', v_tarolt, v_db);
  dbms_output.put_line('tárolt=' || NVL(v_tarolt, 'NULL') || ', db=' || v_db);
  ROLLBACK;
END;
/
--   tárolt=2750.13, db=1
--   tárolt=NULL, db=0

-- error paths: unknown table, unknown column, injection attempt as identifier, violated constraint
DECLARE
  v_tarolt VARCHAR2(4000);
  v_db     NUMBER;
BEGIN
  BEGIN
    v_db := pkg_dinamikus.fnc_sorok_szama('etlap');
  EXCEPTION
    WHEN pkg_dinamikus.nem_letezo_tabla THEN dbms_output.put_line('Hívó: nem_letezo_tabla');
  END;
  BEGIN
    v_db := pkg_dinamikus.fnc_sorok_szama('vendeg', 'email', 'a@b.hu');
  EXCEPTION
    WHEN pkg_dinamikus.nem_letezo_oszlop THEN dbms_output.put_line('Hívó: nem_letezo_oszlop');
  END;
  BEGIN
    v_db := pkg_dinamikus.fnc_sorok_szama('vendeg WHERE 1=0 --');
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
  BEGIN
    pkg_dinamikus.prc_mezo_modosit('asztal', 'foglalasi_dij', 14, '3999', v_tarolt, v_db);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
  END;
END;
/
--   Hiba: ORA-20520: Nem létező tábla: etlap
--   pkg_dinamikus.fnc_sorok_szama | p_tabla=etlap, p_oszlop=, p_ertek=
--   Hívó: nem_letezo_tabla
--   Hiba: ORA-20521: Nem létező oszlop: vendeg.email
--   pkg_dinamikus.fnc_sorok_szama | p_tabla=vendeg, p_oszlop=email, p_ertek=a@b.hu
--   Hívó: nem_letezo_oszlop
--   Hiba: ORA-44003: invalid SQL name
--   pkg_dinamikus.fnc_sorok_szama | p_tabla=vendeg WHERE 1=0 --, p_oszlop=, p_ertek=
--   Hívó: SQLCODE=-44003
--   Hiba: ORA-02290: check constraint (ETTEREM.ASZTAL_DIJ_FEROHELY_CK) violated
--   pkg_dinamikus.prc_mezo_modosit | p_tabla=asztal, p_oszlop=foglalasi_dij, p_id=14, p_uj_ertek=3999
--   Hívó: SQLCODE=-2290
```

- Identifiers cannot be bound: `FROM :b_tabla` fails with ORA-00903. They must be concatenated, so they are checked first: `simple_sql_name` checks only the form, the data dictionary query checks existence.
- `enquote_name` adds the double quotes. The name must already be upper case, because a quoted identifier is case-sensitive.
- `= :b_ertek` with a `NULL` value is never true, therefore the separate `IS NULL` branch.
- The value is bound as `VARCHAR2`: for `NUMBER` columns Oracle converts it implicitly (ORA-01722 if it is not a number), for `DATE` columns the result depends on `NLS_DATE_FORMAT`.
- In `EXECUTE IMMEDIATE` the `RETURNING … INTO` appears twice: in the SQL text with a placeholder and after `USING` with the variable. `SQL%ROWCOUNT` must be read before the next SQL statement.
- `RETURNING INTO` does not raise `NO_DATA_FOUND` when no row was updated; check `SQL%ROWCOUNT`. More than one updated row raises ORA-01422, then `RETURNING BULK COLLECT INTO` is needed.

</details>

[↑ back to the guide](../README.md#toc)
