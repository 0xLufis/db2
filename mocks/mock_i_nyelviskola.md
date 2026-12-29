<a id="mock-i"></a>
# 18. Mock test I — Nyelviskola (`NYELVISKOLA`)

`-- @tag:mock-i`

Covers the same 8 tasks as the two real exams (schema, tables, auto ids, view, set-based DML, procedure, package, dynamic SQL).
Harder in five places: `ROLLUP` + `GROUPING` labels (4), three set-based statements in one script (5), nested cursors with a parameter (6), all-or-nothing enrolment into a list of courses (7), four optional filters bound by name (8).
Order of work: tasks 1–3, then `insert.sql`, then tasks 4–8 (the task 7 trigger blocks `insert.sql`).

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-i  insert
-- 1. Tanulók (várható azonosítók: 5000 .. 5005)
INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Kocsis Lilla', 'kocsis.lilla@pelda.hu', 'B');

INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Vadász Gergő', 'vadasz.gergo@pelda.hu', 'A');

INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Hajdu Petra', 'hajdu.petra@pelda.hu', 'C');

INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Erdős Tamás', 'erdos.tamas@pelda.hu', 'A');

INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Kelemen Nóra', 'kelemen.nora@pelda.hu', 'B');

INSERT INTO tanulo (nev, email, szint_kod)
VALUES ('Soós Ádám', 'soos.adam@pelda.hu', 'A');

-- 2. Tanfolyamok (várható azonosítók: 300 .. 306)
INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Angol', 'Miller Judit', 4500, 10, 8, DATE '2027-02-01');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Angol', 'Barta Zoltán', 5200.50, 2, 0, DATE '2027-02-08');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Angol', 'Miller Judit', 6000, 2, 1, DATE '2027-03-01');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Német', 'Weber Anna', 4800, 10, 7, DATE '2027-02-01');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Német', 'Gál Richárd', 5500, 5, 4, DATE '2027-02-15');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Olasz', 'Conti Márk', 5000, 12, 12, DATE '2027-03-08');

INSERT INTO tanfolyam (nyelv, tanar_nev, oradij, max_letszam, szabad_hely, kezdes)
VALUES ('Spanyol', 'Ruiz Elena', 4200, 8, 8, DATE '2027-02-22');

-- 3. Beiratkozások (várható azonosítók: 10000 .. 10010)
INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5000, 300, 40, 180000, 'FIZETVE', DATE '2026-11-05');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5001, 300, 40, 180000, 'UJ', DATE '2026-11-06');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5000, 302, 30, 180000, 'UJ', DATE '2026-11-20');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5002, 301, 60, 312030, 'FIZETVE', DATE '2026-11-10');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5002, 303, 40, 192000, 'FIZETVE', DATE '2026-11-12');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5003, 303, 40, 180000, 'UJ', DATE '2026-11-15');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5004, 304, 60, 330000, 'UJ', DATE '2026-11-18');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5001, 306, 30, 126000, 'LEMONDVA', DATE '2026-11-21');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5003, 300, 40, 160000, 'LEMONDVA', DATE '2026-11-22');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5001, 301, 30, 156015, 'FIZETVE', DATE '2026-12-01');

INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
VALUES (5004, 303, 40, 192000, 'FIZETVE', DATE '2026-12-03');

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `NYELVISKOLA` nevű sémát `nyelviskolaJelszo` jelszóval, és add meg a feladatok megoldásához szükséges fejlesztői jogokat (a `dbms_lock` csomag használatát is). Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. |
| 2 | 5 | **Táblák.** Hozd létre a `tanulo`, `tanfolyam` és `beiratkozas` táblákat; az oszlopok nevét az insert.sql alapján állapítsd meg, az azonosítók neve `<tábla>_id`. A `szint_kod` pontosan 1 karakter hosszú, fix hosszúságú típus; az `oradij` legfeljebb 7, a `fizetendo` legfeljebb 9 számjegyű, ebből 2 tizedesjegy. Minden oszlop kötelező. A NOT NULL kivételével minden megszorítást utólag, ALTER TABLE utasítással adj hozzá, beszédes, egyedi névvel: elsődleges kulcsok, idegen kulcsok; az e-mail egyedi; egy tanuló egy tanfolyamra csak egyszer iratkozhat be; a név legalább 5 karakter; a szint `A`, `B` vagy `C`; az óradíj, a maximális létszám, az óraszám és a fizetendő összeg pozitív; a szabad helyek száma 0 és a maximális létszám közé esik; a státusz `UJ`, `FIZETVE` vagy `LEMONDVA`. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: a `tanulo` tábláé 5000-től, a `tanfolyam` tábláé 300-tól, a `beiratkozas` tábláé 10000-től induljon. Az insert.sql módosítás nélkül fusson le. |
| 4 | 6 | **Nézet.** `vw_nyelv_statusz`: nyelvenként és azon belül státuszonként csoportosítva egy-egy sor; minden nyelv jelenjen meg (a beiratkozás nélküliek is, `'Nincs beiratkozás'` státusszal). Oszlopok: nyelv, státusz, a beiratkozások darabszáma (0, ha nincs), ebből külön oszlopban az `A`, a `B` és a `C` szintű tanulók beiratkozásainak száma, valamint a fizetendő összegek összege (0, ha nincs). A nézet nyelvenként részösszeg sort (`'Minden státusz'`) és egyetlen végösszeg sort (`'ÖSSZESEN'`, `'Minden státusz'`) is adjon, UNION használata nélkül. Az utolsó oszlop (`osszesites`) jelezze a sor fajtáját: 0 – részletező sor, 1 – részösszeg, 3 – végösszeg. |
| 5 | 6 | **Halmazműveletek.** Eljárás és ciklus nélkül, egyetlen szkriptben: **(a)** egyetlen UPDATE utasítással számold újra az `UJ` státuszú beiratkozások fizetendő összegét: a tanfolyam aktuális óradíja * óraszám, legalább 50 óra esetén 10% kedvezménnyel; csak az a sor módosuljon, amelynek az értéke ténylegesen eltér. **(b)** Hozd létre a `beiratkozas_fizetett` és a `beiratkozas_nagy` táblákat a `beiratkozas` szerkezetéből, üresen, oszlopfelsorolás nélkül, majd egyetlen SQL utasítással válogasd szét a sorokat: a `FIZETVE` státuszúak az elsőbe, a legalább 190000 Ft összegű, nem lemondott beiratkozások a másodikba kerüljenek; ha mindkettő igaz, mindkettőbe. **(c)** Hozd létre a `tanfolyam_osszesito` táblát (`tanfolyam_id` elsődleges kulcs, `letszam`, `bevetel`), vegyél fel bele egy elavult sort (300, 0, 0), majd egyetlen MERGE utasítással szinkronizáld: minden tanfolyam szerepeljen benne a nem lemondott beiratkozások számával és a `FIZETVE` státuszúak összegével; a meglévő sort frissítse, a hiányzót szúrja be. |
| 6 | 8 | **Eljárás.** `prc_nyelv_ertekel(p_nyelv IN, p_lista OUT, p_osszeg OUT, p_minosites OUT)`: ha a nyelvhez nincs tanfolyam, írjon beszédes üzenetet a konzolra (eljárásnév és paraméter), és adjon vissza `'-'`, 0 és `'Nem létező nyelv'` értékeket, kivételt ne dobjon. Egyébként egy explicit kurzorral járja be a nyelv tanfolyamait, és ezen belül egy második, **paraméteres** explicit kurzorral az adott tanfolyam nem lemondott beiratkozásait a tanulókkal együtt. Tanfolyamonként írja ki a konzolra az azonosítót, a tanár nevét és a tanulók számát. Közben töltsön fel egy lokális asszociatív tömböt: az index a tanuló e-mail-címe (szöveg), az érték a tanuló összes fizetendője az adott nyelven. A tömböt bejárva állítsa elő a listát `' \| '` elválasztóval, `e-mail: összeg Ft` formában (`'-'`, ha üres), és számolja ki a végösszeget. Minősítés többágú elágazással (CASE, nem IF): 0 → `'Nincs bevétel'`, legalább 1000000 → `'Kiemelt'`, egyébként `'Átlagos'`. Váratlan hiba esetén zárja le a kurzorokat, írja ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobja tovább. |
| 7 | 12 | **Csomag.** Hozz létre egy séma szintű `ty_szam_list` listatípust (számok). A `pkg_beiratkozas` csomag fejlécében deklaráld az `ervenytelen_oraszam` (-20701), `nem_letezo_tanfolyam` (-20702), `nincs_szabad_hely` (-20703), `tiltott_beszuras` (-20704) és `ures_lista` (-20705) kivételeket. **`beiratkoztat(p_tanulo_id, p_tanfolyam_id, p_oraszam)`**: NULL vagy nem pozitív óraszám → `ervenytelen_oraszam`; kérdezd le a tanfolyamot sor típusú változóba, a rekord zárolásával, nem létező tanfolyam → `nem_letezo_tanfolyam`; várj 5 másodpercet (párhuzamos hívás szimulálása); ha nincs szabad hely → `nincs_szabad_hely`; csökkentsd a szabad helyek számát, majd szúrd be a beiratkozást (óradíj * óraszám, `UJ`, aktuális dátum). **`beiratkoztat_lista(p_tanulo_id, p_tanfolyamok ty_szam_list, p_oraszam)`**: a tanulót a lista összes tanfolyamára beíratja a fenti eljárással, a tanfolyamok azonosítója szerint növekvő sorrendben; NULL vagy üres lista → `ures_lista`. Ha bármelyik beiratkozás sikertelen, a listából egyetlen módosítás se maradjon meg, de a hívó korábbi, még nem véglegesített módosításai igen. Mindkét eljárás minden hiba esetén írja ki a konzolra az üzenetet, a csomag.eljárás nevet és a paramétereket, majd dobja tovább az eredeti kivételt; COMMIT egyikben se legyen. Trigger: a `beiratkozas` táblába közvetlenül ne lehessen beszúrni (`tiltott_beszuras`), csak a csomagon keresztül (csomagváltozó). |
| 8 | 9 | **Dinamikus SQL.** `ty_beiratkozas_talalat` objektumtípus (beiratkozás azonosítója, tanuló neve, nyelv, státusz, fizetendő, dátum) és `ty_beiratkozas_talalat_list` listatípus. `fnc_beiratkozas_kereso(p_nyelv, p_statusz, p_min_fizetendo, p_datum_tol)`: a beiratkozásokat adja vissza listában, azonosító szerint rendezve. Bármelyik paraméter lehet NULL; a lekérdezés csak a ténylegesen megadott feltételekre szűrjön (nyelv egyezés, státusz egyezés, legalább `p_min_fizetendo` összeg, `p_datum_tol` napon vagy később). Az értékeket **név szerint** kösd be (DBMS_SQL; nem pozíció szerint, nem szövegösszefűzéssel). Hiba esetén írd ki a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, majd dobd tovább az eredeti kivételt. |
| 4B | 6 | **Nézet (alternatív).** `vw_beiratkozas_elemzes`: minden nem lemondott beiratkozás külön sorban, GROUP BY nélkül: beiratkozás azonosítója, nyelv, tanuló neve, dátum, fizetendő; a tanuló által az adott nyelven összesen **kifizetett** (`FIZETVE`) összeg minden sorban (0, ha nincs); a tanuló helyezése a nyelven belül e szerint csökkenően (azonos összeg azonos helyezés, a következő helyezés kihagyás nélkül folytatódik; a több sorral szereplő tanuló nem tolhatja el a többiek helyezését); a fizetendő összegek göngyölt összege nyelvenként dátum szerint; a tanuló előző (bármely nyelvű) beiratkozása óta eltelt napok száma (üres, ha ez az első). |
| 8B | 9 | **Dinamikus SQL (alternatív).** `prc_tanfolyam_lista(p_nyelv, p_max_oradij, p_kezdes_tol, p_rendezes, p_irany, p_eredmeny OUT SYS_REFCURSOR)`: a tanfolyamokat adja vissza (azonosító, nyelv, tanár, óradíj, létszám = maximális létszám – szabad hely, kezdés). Az első három paraméter lehet NULL; csak a megadottakra szűrjön (nyelv egyezés, óradíj legfeljebb, kezdés legkorábban). Natív dinamikus SQL-t használj **egyetlen** `OPEN … FOR … USING` utasítással, összefűzött értékek nélkül. A rendezés oszlopa `ORADIJ`, `KEZDES` vagy `LETSZAM`, iránya `ASC` vagy `DESC` lehet (kis- és nagybetű mindegy; NULL esetén `KEZDES`, illetve `ASC`); egyenlőség esetén azonosító szerint. Más érték → saját hiba (-20801 az oszlopra, -20802 az irányra). Minden hiba esetén írd ki a hibaüzenetet, az eljárás nevét és a paramétereket, majd dobd tovább. |

4B and 8B replace 4 and 8 for a second run of the test; everything else stays the same.

<a id="mock-i-solutions"></a>
### Mock I — solutions

<details>
<summary><b>Tasks 1–3 (schema, tables, auto ids)</b></summary>

```sql
-- @tag:mock-i  solution 1   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'NYELVISKOLA';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER nyelviskola CASCADE';
  END IF;
END;
/

CREATE USER nyelviskola IDENTIFIED BY "nyelviskolaJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO nyelviskola;
-- needed for dbms_lock.sleep in task 7
GRANT EXECUTE ON sys.dbms_lock TO nyelviskola;
```

- The `dbms_lock` grant must be direct: a privilege received through a role is not visible inside a definer-rights package (PLS-00201).
- Keep the comment on its own line: SQL*Plus does not treat a `;` followed by a comment as the end of the statement. The `GRANT` is then lost: without any message if a blank line follows, with ORA-00911 if another statement follows.
- `DROP USER` fails with ORA-01940 while `NYELVISKOLA` is still connected.

```sql
-- @tag:mock-i  solution 2   (from here on as NYELVISKOLA)
CREATE TABLE tanulo (
  tanulo_id  NUMBER         NOT NULL,
  nev        VARCHAR2(100)  NOT NULL,
  email      VARCHAR2(150)  NOT NULL,
  szint_kod  CHAR(1)        NOT NULL
);

CREATE TABLE tanfolyam (
  tanfolyam_id  NUMBER         NOT NULL,
  nyelv         VARCHAR2(50)   NOT NULL,
  tanar_nev     VARCHAR2(100)  NOT NULL,
  oradij        NUMBER(7,2)    NOT NULL,
  max_letszam   NUMBER         NOT NULL,
  szabad_hely   NUMBER         NOT NULL,
  kezdes        DATE           NOT NULL
);

CREATE TABLE beiratkozas (
  beiratkozas_id     NUMBER        NOT NULL,
  tanulo_id          NUMBER        NOT NULL,
  tanfolyam_id       NUMBER        NOT NULL,
  oraszam            NUMBER        NOT NULL,
  fizetendo          NUMBER(9,2)   NOT NULL,
  statusz            VARCHAR2(20)  NOT NULL,
  beiratkozas_datum  DATE          NOT NULL
);

ALTER TABLE tanulo ADD CONSTRAINT tanulo_tanulo_id_pk PRIMARY KEY (tanulo_id);
ALTER TABLE tanulo ADD CONSTRAINT tanulo_email_uk     UNIQUE (email);
ALTER TABLE tanulo ADD CONSTRAINT tanulo_nev_ck       CHECK (LENGTH(nev) >= 5);
ALTER TABLE tanulo ADD CONSTRAINT tanulo_szint_kod_ck CHECK (szint_kod IN ('A', 'B', 'C'));

ALTER TABLE tanfolyam ADD CONSTRAINT tanfolyam_tanfolyam_id_pk PRIMARY KEY (tanfolyam_id);
ALTER TABLE tanfolyam ADD CONSTRAINT tanfolyam_oradij_ck       CHECK (oradij > 0);
ALTER TABLE tanfolyam ADD CONSTRAINT tanfolyam_max_letszam_ck  CHECK (max_letszam > 0);
ALTER TABLE tanfolyam ADD CONSTRAINT tanfolyam_szabad_hely_ck  CHECK (szabad_hely BETWEEN 0 AND max_letszam);

ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_beiratkozas_id_pk PRIMARY KEY (beiratkozas_id);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_tanulo_id_fk      FOREIGN KEY (tanulo_id)    REFERENCES tanulo(tanulo_id);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_tanfolyam_id_fk   FOREIGN KEY (tanfolyam_id) REFERENCES tanfolyam(tanfolyam_id);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_tanulo_tanf_uk    UNIQUE (tanulo_id, tanfolyam_id);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_oraszam_ck        CHECK (oraszam > 0);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_fizetendo_ck      CHECK (fizetendo > 0);
ALTER TABLE beiratkozas ADD CONSTRAINT beiratkozas_statusz_ck        CHECK (statusz IN ('UJ', 'FIZETVE', 'LEMONDVA'));

-- @tag:mock-i  solution 3
CREATE SEQUENCE tanulo_seq      START WITH 5000  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE tanfolyam_seq   START WITH 300   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE beiratkozas_seq START WITH 10000 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER tanulo_bi_trg
  BEFORE INSERT ON tanulo FOR EACH ROW
BEGIN
  IF :new.tanulo_id IS NULL THEN :new.tanulo_id := tanulo_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER tanfolyam_bi_trg
  BEFORE INSERT ON tanfolyam FOR EACH ROW
BEGIN
  IF :new.tanfolyam_id IS NULL THEN :new.tanfolyam_id := tanfolyam_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER beiratkozas_bi_trg
  BEFORE INSERT ON beiratkozas FOR EACH ROW
BEGIN
  IF :new.beiratkozas_id IS NULL THEN :new.beiratkozas_id := beiratkozas_seq.NEXTVAL; END IF;
END;
/
```

```sql
-- @tag:mock-i  test 1-3   (after running insert.sql)
SELECT 'tanulo' AS tabla, MIN(tanulo_id) AS min_id, MAX(tanulo_id) AS max_id, COUNT(*) AS db FROM tanulo
UNION ALL
SELECT 'tanfolyam', MIN(tanfolyam_id), MAX(tanfolyam_id), COUNT(*) FROM tanfolyam
UNION ALL
SELECT 'beiratkozas', MIN(beiratkozas_id), MAX(beiratkozas_id), COUNT(*) FROM beiratkozas;
--   TABLA           MIN_ID     MAX_ID   DB
--   ----------- ---------- ---------- ----
--   tanulo            5000       5005    6
--   tanfolyam          300        306    7
--   beiratkozas      10000      10010   11

-- constraint check: more free seats than the maximum
UPDATE tanfolyam SET szabad_hely = 11 WHERE tanfolyam_id = 300;
--   UPDATE tanfolyam SET szabad_hely = 11 WHERE tanfolyam_id = 300
--   *
--   ERROR at line 1:
--   ORA-02290: check constraint (NYELVISKOLA.TANFOLYAM_SZABAD_HELY_CK) violated
```

- A check that compares two columns (`szabad_hely BETWEEN 0 AND max_letszam`) cannot be a column-level constraint; `ALTER TABLE ... ADD CONSTRAINT` always creates a table-level one.

</details>

<details>
<summary><b>Task 4 (view, ROLLUP + GROUPING)</b></summary>

```sql
-- @tag:mock-i  solution 4
CREATE OR REPLACE VIEW vw_nyelv_statusz AS
SELECT CASE WHEN GROUPING(t.nyelv) = 1 THEN 'ÖSSZESEN' ELSE t.nyelv END  AS nyelv
      ,CASE WHEN GROUPING(b.statusz) = 1 THEN 'Minden státusz'
            ELSE NVL(b.statusz, 'Nincs beiratkozás') END                 AS statusz
      ,COUNT(b.beiratkozas_id)                                           AS db
      ,COUNT(CASE WHEN tn.szint_kod = 'A' THEN 1 END)                    AS a_db
      ,COUNT(CASE WHEN tn.szint_kod = 'B' THEN 1 END)                    AS b_db
      ,COUNT(CASE WHEN tn.szint_kod = 'C' THEN 1 END)                    AS c_db
      ,NVL(SUM(b.fizetendo), 0)                                          AS osszeg
      ,GROUPING_ID(t.nyelv, b.statusz)                                   AS osszesites
FROM   tanfolyam t
       LEFT JOIN beiratkozas b ON b.tanfolyam_id = t.tanfolyam_id
       LEFT JOIN tanulo tn     ON tn.tanulo_id = b.tanulo_id
GROUP  BY ROLLUP (t.nyelv, b.statusz);

-- @tag:mock-i  test 4
SELECT *
FROM   vw_nyelv_statusz
ORDER  BY CASE WHEN osszesites = 3 THEN 1 ELSE 0 END, nyelv, osszesites, statusz;
--   NYELV    STATUSZ             DB A_DB B_DB C_DB     OSSZEG OSSZESITES
--   -------- ----------------- ---- ---- ---- ---- ---------- ----------
--   Angol    FIZETVE              3    1    1    1     648045          0
--   Angol    LEMONDVA             1    1    0    0     160000          0
--   Angol    UJ                   2    1    1    0     360000          0
--   Angol    Minden státusz       6    3    2    1    1168045          1
--   Német    FIZETVE              2    0    1    1     384000          0
--   Német    UJ                   2    1    1    0     510000          0
--   Német    Minden státusz       4    1    2    1     894000          1
--   Olasz    Nincs beiratkozás    0    0    0    0          0          0
--   Olasz    Minden státusz       0    0    0    0          0          1
--   Spanyol  LEMONDVA             1    1    0    0     126000          0
--   Spanyol  Minden státusz       1    1    0    0     126000          1
--   ÖSSZESEN Minden státusz      11    5    4    2    2188045          3
```

- `GROUPING(x) = 1` marks a `NULL` produced by `ROLLUP`; `NVL` alone would label the subtotal rows as `'Nincs beiratkozás'` too, because the outer join also yields a `NULL` status.
- The second join must be a `LEFT JOIN` as well; an inner join to `tanulo` removes `Olasz`.
- `ROLLUP (a, b)` gives the levels (a, b), (a), (). `GROUPING_ID` is the bit vector of the `GROUPING` values: 0, 1, 3. The value 2 (total per status) appears only with `CUBE`.

</details>

<details>
<summary><b>Task 4B (alternative view, analytic functions)</b></summary>

```sql
-- @tag:mock-i  solution 4B
CREATE OR REPLACE VIEW vw_beiratkozas_elemzes AS
SELECT s.beiratkozas_id
      ,s.nyelv
      ,s.nev
      ,s.beiratkozas_datum
      ,s.fizetendo
      ,s.kifizetve
      ,DENSE_RANK() OVER (PARTITION BY s.nyelv ORDER BY s.kifizetve DESC)          AS helyezes
      ,SUM(s.fizetendo) OVER (PARTITION BY s.nyelv
                              ORDER BY s.beiratkozas_datum, s.beiratkozas_id
                              ROWS UNBOUNDED PRECEDING)                            AS gongyolt
      ,s.beiratkozas_datum
       - LAG(s.beiratkozas_datum) OVER (PARTITION BY s.tanulo_id
                                        ORDER BY s.beiratkozas_datum, s.beiratkozas_id) AS eltelt_nap
FROM   (SELECT b.beiratkozas_id
              ,b.tanulo_id
              ,t.nyelv
              ,tn.nev
              ,b.beiratkozas_datum
              ,b.fizetendo
              ,SUM(CASE WHEN b.statusz = 'FIZETVE' THEN b.fizetendo ELSE 0 END)
                 OVER (PARTITION BY t.nyelv, b.tanulo_id)                          AS kifizetve
        FROM   beiratkozas b
               JOIN tanfolyam t ON t.tanfolyam_id = b.tanfolyam_id
               JOIN tanulo tn   ON tn.tanulo_id = b.tanulo_id
        WHERE  b.statusz <> 'LEMONDVA') s;

-- @tag:mock-i  test 4B   (after insert.sql, before task 5)
SELECT * FROM vw_beiratkozas_elemzes ORDER BY nyelv, beiratkozas_datum, beiratkozas_id;
--   BEIRATKOZAS_ID NYELV    NEV           BEIRATKOZAS_DATUM  FIZETENDO  KIFIZETVE   HELYEZES   GONGYOLT  ELTELT_NAP
--   -------------- -------- ------------- ----------------- ---------- ---------- ---------- ---------- -----------
--            10000 Angol    Kocsis Lilla  2026-11-05            180000     180000          2     180000
--            10001 Angol    Vadász Gergő  2026-11-06            180000     156015          3     360000
--            10003 Angol    Hajdu Petra   2026-11-10            312030     312030          1     672030
--            10002 Angol    Kocsis Lilla  2026-11-20            180000     180000          2     852030          15
--            10009 Angol    Vadász Gergő  2026-12-01            156015     156015          3    1008045          25
--            10004 Német    Hajdu Petra   2026-11-12            192000     192000          1     192000           2
--            10005 Német    Erdős Tamás   2026-11-15            180000          0          2     372000
--            10006 Német    Kelemen Nóra  2026-11-18            330000     192000          1     702000
--            10010 Német    Kelemen Nóra  2026-12-03            192000     192000          1     894000          15

-- RANK on the same rows: counts rows, not students
SELECT DISTINCT nyelv, nev, helyezes, rank_hibas
FROM  (SELECT v.*, RANK() OVER (PARTITION BY nyelv ORDER BY kifizetve DESC) AS rank_hibas
       FROM   vw_beiratkozas_elemzes v)
ORDER  BY nyelv, helyezes, nev;
--   NYELV    NEV             HELYEZES RANK_HIBAS
--   -------- ------------- ---------- ----------
--   Angol    Hajdu Petra            1          1
--   Angol    Kocsis Lilla           2          2
--   Angol    Vadász Gergő           3          4
--   Német    Hajdu Petra            1          1
--   Német    Kelemen Nóra           1          1
--   Német    Erdős Tamás            2          4
```

- An analytic function cannot be nested in another one (ORA-30483), so the per-student total is computed in the inline view and ranked outside.
- `ROWS UNBOUNDED PRECEDING` plus the id as tie-breaker: the default frame is `RANGE`, which gives rows with the same sort key the same running total.
- Analytic functions run after `WHERE`: cancelled rows are excluded from `LAG` and from the running total too.

</details>

<details>
<summary><b>Task 5 (correlated UPDATE, INSERT ALL, MERGE)</b></summary>

```sql
-- @tag:mock-i  solution 5
-- (a)
UPDATE beiratkozas b
SET    b.fizetendo = (SELECT t.oradij * b.oraszam * CASE WHEN b.oraszam >= 50 THEN 0.9 ELSE 1 END
                      FROM   tanfolyam t
                      WHERE  t.tanfolyam_id = b.tanfolyam_id)
WHERE  b.statusz = 'UJ'
AND    b.fizetendo <> (SELECT t.oradij * b.oraszam * CASE WHEN b.oraszam >= 50 THEN 0.9 ELSE 1 END
                       FROM   tanfolyam t
                       WHERE  t.tanfolyam_id = b.tanfolyam_id);

-- (b)
CREATE TABLE beiratkozas_fizetett AS SELECT * FROM beiratkozas WHERE 1 = 0;
CREATE TABLE beiratkozas_nagy     AS SELECT * FROM beiratkozas WHERE 1 = 0;

INSERT ALL
  WHEN statusz = 'FIZETVE' THEN
    INTO beiratkozas_fizetett
  WHEN fizetendo >= 190000 AND statusz <> 'LEMONDVA' THEN
    INTO beiratkozas_nagy
SELECT * FROM beiratkozas;

-- (c)
CREATE TABLE tanfolyam_osszesito (
  tanfolyam_id  NUMBER        NOT NULL,
  letszam       NUMBER        NOT NULL,
  bevetel       NUMBER(12,2)  NOT NULL
);
ALTER TABLE tanfolyam_osszesito ADD CONSTRAINT tanf_osszesito_tanfolyam_id_pk PRIMARY KEY (tanfolyam_id);

INSERT INTO tanfolyam_osszesito (tanfolyam_id, letszam, bevetel) VALUES (300, 0, 0);

MERGE INTO tanfolyam_osszesito o
USING (SELECT t.tanfolyam_id
             ,COUNT(CASE WHEN b.statusz <> 'LEMONDVA' THEN 1 END)               AS letszam
             ,NVL(SUM(CASE WHEN b.statusz = 'FIZETVE' THEN b.fizetendo END), 0) AS bevetel
       FROM   tanfolyam t
              LEFT JOIN beiratkozas b ON b.tanfolyam_id = t.tanfolyam_id
       GROUP  BY t.tanfolyam_id) f
ON (o.tanfolyam_id = f.tanfolyam_id)
WHEN MATCHED THEN
  UPDATE SET o.letszam = f.letszam
            ,o.bevetel = f.bevetel
WHEN NOT MATCHED THEN
  INSERT (tanfolyam_id, letszam, bevetel)
  VALUES (f.tanfolyam_id, f.letszam, f.bevetel);

COMMIT;
```

```sql
-- @tag:mock-i  test 5
-- (a) 10005: 180000 -> 192000, 10006: 330000 -> 297000 (10% discount)
SELECT beiratkozas_id, oraszam, fizetendo FROM beiratkozas WHERE statusz = 'UJ' ORDER BY beiratkozas_id;
--   BEIRATKOZAS_ID    ORASZAM  FIZETENDO
--   -------------- ---------- ----------
--            10001         40     180000
--            10002         30     180000
--            10005         40     192000
--            10006         60     297000

-- (b)
SELECT 'fizetett' AS tabla, beiratkozas_id, fizetendo, statusz FROM beiratkozas_fizetett
UNION ALL
SELECT 'nagy', beiratkozas_id, fizetendo, statusz FROM beiratkozas_nagy
ORDER  BY tabla, beiratkozas_id;
--   TABLA       BEIRATKOZAS_ID  FIZETENDO STATUSZ
--   ----------- -------------- ---------- -----------------
--   fizetett             10000     180000 FIZETVE
--   fizetett             10003     312030 FIZETVE
--   fizetett             10004     192000 FIZETVE
--   fizetett             10009     156015 FIZETVE
--   fizetett             10010     192000 FIZETVE
--   nagy                 10003     312030 FIZETVE
--   nagy                 10004     192000 FIZETVE
--   nagy                 10005     192000 UJ
--   nagy                 10006     297000 UJ
--   nagy                 10010     192000 FIZETVE

-- (c)
SELECT * FROM tanfolyam_osszesito ORDER BY tanfolyam_id;
--   TANFOLYAM_ID    LETSZAM    BEVETEL
--   ------------ ---------- ----------
--            300          2     180000
--            301          2     468045
--            302          1          0
--            303          3     384000
--            304          1          0
--            305          0          0
--            306          0          0
```

- (a) Without the outer `WHERE b.statusz = 'UJ'` every row is rewritten, including paid ones. The `<>` condition is what makes the row count 2 instead of 4.
- (b) `INSERT ALL` evaluates every `WHEN`; `INSERT FIRST` stops at the first true one, so paid rows would never reach `beiratkozas_nagy`. `INTO` without `VALUES` takes the whole select list.
- (b) `WHERE 1 = 0` copies columns and `NOT NULL` only; primary key, foreign keys, checks and triggers are not copied. `CREATE TABLE` commits, so (a) is already permanent at that point.
- (c) The source starts from `tanfolyam` with an outer join. Grouping `beiratkozas` alone would omit course 305, and a course whose last enrolment disappears would keep its old numbers.

</details>

<details>
<summary><b>Task 6 (nested cursors, associative array)</b></summary>

```sql
-- @tag:mock-i  solution 6
CREATE OR REPLACE PROCEDURE prc_nyelv_ertekel(p_nyelv     IN  VARCHAR2
                                             ,p_lista     OUT VARCHAR2
                                             ,p_osszeg    OUT NUMBER
                                             ,p_minosites OUT VARCHAR2) IS
  gc_nev CONSTANT VARCHAR2(30) := 'prc_nyelv_ertekel';

  CURSOR cur_tanfolyam IS
    SELECT t.tanfolyam_id, t.tanar_nev
    FROM   tanfolyam t
    WHERE  t.nyelv = p_nyelv
    ORDER  BY t.tanfolyam_id;

  CURSOR cur_tanulo(p_tanfolyam_id NUMBER) IS
    SELECT tn.email, b.fizetendo
    FROM   beiratkozas b
           JOIN tanulo tn ON tn.tanulo_id = b.tanulo_id
    WHERE  b.tanfolyam_id = p_tanfolyam_id
    AND    b.statusz <> 'LEMONDVA';

  TYPE ty_osszeg_tab IS TABLE OF NUMBER INDEX BY VARCHAR2(150);

  v_tanfolyam cur_tanfolyam%ROWTYPE;
  v_tanulo    cur_tanulo%ROWTYPE;
  v_tab       ty_osszeg_tab;
  v_kulcs     VARCHAR2(150);
  v_letezik   NUMBER;
BEGIN
  p_lista  := '-';
  p_osszeg := 0;

  SELECT COUNT(*) INTO v_letezik FROM tanfolyam t WHERE t.nyelv = p_nyelv;
  IF v_letezik = 0 THEN
    dbms_output.put_line('Nem létező nyelv | ' || gc_nev || ' | p_nyelv=' || p_nyelv);
    p_minosites := 'Nem létező nyelv';
    RETURN;
  END IF;

  OPEN cur_tanfolyam;
  LOOP
    FETCH cur_tanfolyam INTO v_tanfolyam;
    EXIT WHEN cur_tanfolyam%NOTFOUND;

    OPEN cur_tanulo(v_tanfolyam.tanfolyam_id);
    LOOP
      FETCH cur_tanulo INTO v_tanulo;
      EXIT WHEN cur_tanulo%NOTFOUND;
      IF v_tab.EXISTS(v_tanulo.email) THEN
        v_tab(v_tanulo.email) := v_tab(v_tanulo.email) + v_tanulo.fizetendo;
      ELSE
        v_tab(v_tanulo.email) := v_tanulo.fizetendo;
      END IF;
    END LOOP;
    dbms_output.put_line(v_tanfolyam.tanfolyam_id || ' ' || v_tanfolyam.tanar_nev || ': '
                         || cur_tanulo%ROWCOUNT || ' tanuló');
    CLOSE cur_tanulo;
  END LOOP;
  CLOSE cur_tanfolyam;

  v_kulcs := v_tab.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    p_osszeg := p_osszeg + v_tab(v_kulcs);
    p_lista  := CASE WHEN p_lista = '-' THEN NULL ELSE p_lista || ' | ' END
                || v_kulcs || ': ' || TO_CHAR(v_tab(v_kulcs), 'FM99999990') || ' Ft';
    v_kulcs  := v_tab.NEXT(v_kulcs);
  END LOOP;

  p_minosites := CASE
                   WHEN p_osszeg = 0        THEN 'Nincs bevétel'
                   WHEN p_osszeg >= 1000000 THEN 'Kiemelt'
                   ELSE 'Átlagos'
                 END;
EXCEPTION
  WHEN OTHERS THEN
    IF cur_tanulo%ISOPEN THEN
      CLOSE cur_tanulo;
    END IF;
    IF cur_tanfolyam%ISOPEN THEN
      CLOSE cur_tanfolyam;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | ' || gc_nev || ' | p_nyelv=' || p_nyelv);
    RAISE;
END prc_nyelv_ertekel;
/

-- @tag:mock-i  test 6
SET SERVEROUTPUT ON
DECLARE
  v_lista     VARCHAR2(4000);
  v_osszeg    NUMBER;
  v_minosites VARCHAR2(50);
BEGIN
  FOR r IN (SELECT COLUMN_VALUE AS nyelv
            FROM   TABLE(sys.odcivarchar2list('Angol', 'Német', 'Olasz', 'Latin'))) LOOP
    prc_nyelv_ertekel(r.nyelv, v_lista, v_osszeg, v_minosites);
    dbms_output.put_line('=> ' || r.nyelv || ' [' || v_minosites || '] ' || v_osszeg);
    dbms_output.put_line(REPLACE(v_lista, ' | ', CHR(10) || ' | '));
  END LOOP;
END;
/
--   300 Miller Judit: 2 tanuló
--   301 Barta Zoltán: 2 tanuló
--   302 Miller Judit: 1 tanuló
--   => Angol [Kiemelt] 1008045
--   hajdu.petra@pelda.hu: 312030 Ft
--    | kocsis.lilla@pelda.hu: 360000 Ft
--    | vadasz.gergo@pelda.hu: 336015 Ft
--   303 Weber Anna: 3 tanuló
--   304 Gál Richárd: 1 tanuló
--   => Német [Átlagos] 873000
--   erdos.tamas@pelda.hu: 192000 Ft
--    | hajdu.petra@pelda.hu: 192000 Ft
--    | kelemen.nora@pelda.hu: 489000 Ft
--   305 Conti Márk: 0 tanuló
--   => Olasz [Nincs bevétel] 0
--   -
--   Nem létező nyelv | prc_nyelv_ertekel | p_nyelv=Latin
--   => Latin [Nem létező nyelv] 0
--   -

-- error path: the caller's list variable is too short
DECLARE
  v_lista     VARCHAR2(10);
  v_osszeg    NUMBER;
  v_minosites VARCHAR2(50);
BEGIN
  prc_nyelv_ertekel('Spanyol', v_lista, v_osszeg, v_minosites);
  dbms_output.put_line('Spanyol: ' || v_lista || ', ' || v_minosites);
  prc_nyelv_ertekel('Német', v_lista, v_osszeg, v_minosites);
EXCEPTION
  WHEN VALUE_ERROR THEN
    dbms_output.put_line('Hívó: VALUE_ERROR');
END;
/
--   306 Ruiz Elena: 0 tanuló
--   Spanyol: -, Nincs bevétel
--   303 Weber Anna: 3 tanuló
--   304 Gál Richárd: 1 tanuló
--   Hiba: ORA-06502: PL/SQL: numeric or value error: character string buffer too small | prc_nyelv_ertekel | p_nyelv=Német
--   Hívó: VALUE_ERROR
```

- The test only breaks the list into lines for readability; `p_lista` itself is one line.
- `cur_tanulo%ROWCOUNT` must be read before `CLOSE`; afterwards it raises `INVALID_CURSOR` (ORA-01001).
- The inner cursor must be closed in every outer iteration, otherwise the second `OPEN` raises `CURSOR_ALREADY_OPEN` (ORA-06511).
- `v_tab(k) := v_tab(k) + x` on a missing key raises `NO_DATA_FOUND`, hence the `EXISTS` branch.

</details>

<details>
<summary><b>Task 7 (package, row lock, list enrolment, guard trigger)</b></summary>

```sql
-- @tag:mock-i  solution 7
CREATE OR REPLACE TYPE ty_szam_list AS TABLE OF NUMBER;
/

CREATE OR REPLACE PACKAGE pkg_beiratkozas IS
  ervenytelen_oraszam  EXCEPTION;
  nem_letezo_tanfolyam EXCEPTION;
  nincs_szabad_hely    EXCEPTION;
  tiltott_beszuras     EXCEPTION;
  ures_lista           EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_oraszam,  -20701);
  PRAGMA EXCEPTION_INIT(nem_letezo_tanfolyam, -20702);
  PRAGMA EXCEPTION_INIT(nincs_szabad_hely,    -20703);
  PRAGMA EXCEPTION_INIT(tiltott_beszuras,     -20704);
  PRAGMA EXCEPTION_INIT(ures_lista,           -20705);

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN;

  PROCEDURE beiratkoztat(p_tanulo_id    IN NUMBER
                        ,p_tanfolyam_id IN NUMBER
                        ,p_oraszam      IN NUMBER);

  PROCEDURE beiratkoztat_lista(p_tanulo_id   IN NUMBER
                              ,p_tanfolyamok IN ty_szam_list
                              ,p_oraszam     IN NUMBER);
END pkg_beiratkozas;
/

CREATE OR REPLACE PACKAGE BODY pkg_beiratkozas IS
  gv_beszuras_ok BOOLEAN := FALSE;   -- private: only this package can set it

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_beszuras_ok;
  END beszuras_engedelyezett;

  PROCEDURE beiratkoztat(p_tanulo_id    IN NUMBER
                        ,p_tanfolyam_id IN NUMBER
                        ,p_oraszam      IN NUMBER) IS
    v_tanfolyam tanfolyam%ROWTYPE;
  BEGIN
    SAVEPOINT sp_beiratkoztat;

    IF p_oraszam IS NULL OR p_oraszam <= 0 THEN
      raise_application_error(-20701, 'Érvénytelen óraszám');
    END IF;

    BEGIN
      SELECT * INTO v_tanfolyam
      FROM   tanfolyam t
      WHERE  t.tanfolyam_id = p_tanfolyam_id
      FOR    UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20702, 'Nem létező tanfolyam: ' || p_tanfolyam_id);
    END;

    dbms_lock.sleep(5);

    IF v_tanfolyam.szabad_hely <= 0 THEN
      raise_application_error(-20703, 'Nincs szabad hely: ' || v_tanfolyam.nyelv
                                      || ', ' || v_tanfolyam.tanar_nev);
    END IF;

    UPDATE tanfolyam t
    SET    t.szabad_hely = t.szabad_hely - 1
    WHERE  t.tanfolyam_id = p_tanfolyam_id;

    gv_beszuras_ok := TRUE;
    INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
    VALUES (p_tanulo_id, p_tanfolyam_id, p_oraszam, v_tanfolyam.oradij * p_oraszam, 'UJ', SYSDATE);
    gv_beszuras_ok := FALSE;
  EXCEPTION
    WHEN OTHERS THEN
      gv_beszuras_ok := FALSE;
      ROLLBACK TO SAVEPOINT sp_beiratkoztat;
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_beiratkozas.beiratkoztat | p_tanulo_id=' || p_tanulo_id
                           || ', p_tanfolyam_id=' || p_tanfolyam_id || ', p_oraszam=' || p_oraszam);
      RAISE;
  END beiratkoztat;

  PROCEDURE beiratkoztat_lista(p_tanulo_id   IN NUMBER
                              ,p_tanfolyamok IN ty_szam_list
                              ,p_oraszam     IN NUMBER) IS
    v_lista VARCHAR2(4000);
  BEGIN
    SAVEPOINT sp_beiratkoztat_lista;

    IF p_tanfolyamok IS NULL OR p_tanfolyamok.COUNT = 0 THEN
      raise_application_error(-20705, 'Üres tanfolyamlista');
    END IF;

    SELECT LISTAGG(l.column_value, ',') WITHIN GROUP (ORDER BY l.column_value)
    INTO   v_lista
    FROM   TABLE(p_tanfolyamok) l;

    FOR r IN (SELECT l.column_value AS tanfolyam_id
              FROM   TABLE(p_tanfolyamok) l
              ORDER  BY l.column_value) LOOP
      beiratkoztat(p_tanulo_id, r.tanfolyam_id, p_oraszam);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO SAVEPOINT sp_beiratkoztat_lista;
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('pkg_beiratkozas.beiratkoztat_lista | p_tanulo_id=' || p_tanulo_id
                           || ', p_tanfolyamok=(' || v_lista || '), p_oraszam=' || p_oraszam);
      RAISE;
  END beiratkoztat_lista;
END pkg_beiratkozas;
/

CREATE OR REPLACE TRIGGER beiratkozas_vedelem_trg
  BEFORE INSERT ON beiratkozas
BEGIN
  IF NOT pkg_beiratkozas.beszuras_engedelyezett THEN
    raise_application_error(-20704, 'Közvetlen beszúrás tiltott, használd: pkg_beiratkozas.beiratkoztat');
  END IF;
END beiratkozas_vedelem_trg;
/
```

```sql
-- @tag:mock-i  test 7
SET SERVEROUTPUT ON
-- success, single course
EXEC pkg_beiratkozas.beiratkoztat(5005, 305, 20)
SELECT t.szabad_hely, b.tanulo_id, b.oraszam, b.fizetendo, b.statusz
FROM   tanfolyam t JOIN beiratkozas b ON b.tanfolyam_id = t.tanfolyam_id
WHERE  t.tanfolyam_id = 305;
--   SZABAD_HELY  TANULO_ID    ORASZAM  FIZETENDO STATUSZ
--   ----------- ---------- ---------- ---------- -----------------
--            11       5005         20     100000 UJ
ROLLBACK;

-- custom exceptions, caught by name
BEGIN
  pkg_beiratkozas.beiratkoztat(5005, 305, 0);
EXCEPTION
  WHEN pkg_beiratkozas.ervenytelen_oraszam THEN dbms_output.put_line('Hívó: ervenytelen_oraszam');
END;
/
BEGIN
  pkg_beiratkozas.beiratkoztat(5005, 999, 20);
EXCEPTION
  WHEN pkg_beiratkozas.nem_letezo_tanfolyam THEN dbms_output.put_line('Hívó: nem_letezo_tanfolyam');
END;
/
BEGIN
  pkg_beiratkozas.beiratkoztat(5005, 301, 20);
EXCEPTION
  WHEN pkg_beiratkozas.nincs_szabad_hely THEN dbms_output.put_line('Hívó: nincs_szabad_hely');
END;
/
BEGIN
  INSERT INTO beiratkozas (tanulo_id, tanfolyam_id, oraszam, fizetendo, statusz, beiratkozas_datum)
  VALUES (5005, 305, 20, 100000, 'UJ', SYSDATE);
EXCEPTION
  WHEN pkg_beiratkozas.tiltott_beszuras THEN dbms_output.put_line('Hívó: ' || SQLERRM);
END;
/
--   Hiba: ORA-20701: Érvénytelen óraszám
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=305, p_oraszam=0
--   Hívó: ervenytelen_oraszam
--   Hiba: ORA-20702: Nem létező tanfolyam: 999
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=999, p_oraszam=20
--   Hívó: nem_letezo_tanfolyam
--   Hiba: ORA-20703: Nincs szabad hely: Angol, Barta Zoltán
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=301, p_oraszam=20
--   Hívó: nincs_szabad_hely
--   Hívó: ORA-20704: Közvetlen beszúrás tiltott, használd: pkg_beiratkozas.beiratkoztat
--   ORA-06512: at "NYELVISKOLA.BEIRATKOZAS_VEDELEM_TRG", line 3
--   ORA-04088: error during execution of
--   trigger 'NYELVISKOLA.BEIRATKOZAS_VEDELEM_TRG'

-- unexpected error after the UPDATE: missing student; free seats stay 12, the flag is reset
BEGIN
  pkg_beiratkozas.beiratkoztat(9999, 305, 20);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE || ', flag: '
      || CASE WHEN pkg_beiratkozas.beszuras_engedelyezett THEN 'TRUE' ELSE 'FALSE' END);
END;
/
SELECT szabad_hely FROM tanfolyam WHERE tanfolyam_id = 305;
--   Hiba: ORA-02291: integrity constraint (NYELVISKOLA.BEIRATKOZAS_TANULO_ID_FK) violated - parent key not found
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=9999, p_tanfolyam_id=305, p_oraszam=20
--   Hívó: SQLCODE=-2291, flag: FALSE
--   SZABAD_HELY
--   -----------
--            12
```

```sql
-- @tag:mock-i  test 7 — list: all or nothing
SET SERVEROUTPUT ON
-- success: three courses, 3 x 5 seconds
EXEC pkg_beiratkozas.beiratkoztat_lista(5005, ty_szam_list(306, 303, 305), 20)
SELECT b.tanfolyam_id, b.fizetendo, t.szabad_hely
FROM   beiratkozas b JOIN tanfolyam t ON t.tanfolyam_id = b.tanfolyam_id
WHERE  b.tanulo_id = 5005
ORDER  BY b.tanfolyam_id;
--   TANFOLYAM_ID  FIZETENDO SZABAD_HELY
--   ------------ ---------- -----------
--            303      96000           6
--            305     100000          11
--            306      84000           7
ROLLBACK;

-- failure at the 2nd course (301 is full): 300 is undone, the caller's own UPDATE stays
UPDATE tanulo SET szint_kod = 'B' WHERE tanulo_id = 5005;
BEGIN
  pkg_beiratkozas.beiratkoztat_lista(5005, ty_szam_list(303, 301, 300), 20);
EXCEPTION
  WHEN pkg_beiratkozas.nincs_szabad_hely THEN dbms_output.put_line('Hívó: nincs_szabad_hely');
END;
/
SELECT (SELECT COUNT(*) FROM beiratkozas WHERE tanulo_id = 5005)         AS uj_sor
      ,(SELECT szabad_hely FROM tanfolyam WHERE tanfolyam_id = 300)      AS szabad_300
      ,(SELECT szint_kod FROM tanulo WHERE tanulo_id = 5005)             AS szint
FROM   dual;
--   Hiba: ORA-20703: Nincs szabad hely: Angol, Barta Zoltán
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=301, p_oraszam=20
--   Hiba: ORA-20703: Nincs szabad hely: Angol, Barta Zoltán
--   pkg_beiratkozas.beiratkoztat_lista | p_tanulo_id=5005, p_tanfolyamok=(300,301,303), p_oraszam=20
--   Hívó: nincs_szabad_hely
--       UJ_SOR SZABAD_300 SZINT
--   ---------- ---------- -----
--            0          8 B
ROLLBACK;

-- the same course twice in the list, then an empty and a NULL list
BEGIN
  pkg_beiratkozas.beiratkoztat_lista(5005, ty_szam_list(305, 305), 20);
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN dbms_output.put_line('Hívó: DUP_VAL_ON_INDEX');
END;
/
BEGIN
  pkg_beiratkozas.beiratkoztat_lista(5005, ty_szam_list(), 20);
EXCEPTION
  WHEN pkg_beiratkozas.ures_lista THEN dbms_output.put_line('Hívó: ures_lista');
END;
/
BEGIN
  pkg_beiratkozas.beiratkoztat_lista(5005, NULL, 20);
EXCEPTION
  WHEN pkg_beiratkozas.ures_lista THEN dbms_output.put_line('Hívó: ures_lista');
END;
/
SELECT COUNT(*) AS uj_sor FROM beiratkozas WHERE tanulo_id = 5005;
--   Hiba: ORA-00001: unique constraint (NYELVISKOLA.BEIRATKOZAS_TANULO_TANF_UK) violated
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=305, p_oraszam=20
--   Hiba: ORA-00001: unique constraint (NYELVISKOLA.BEIRATKOZAS_TANULO_TANF_UK) violated
--   pkg_beiratkozas.beiratkoztat_lista | p_tanulo_id=5005, p_tanfolyamok=(305,305), p_oraszam=20
--   Hívó: DUP_VAL_ON_INDEX
--   Hiba: ORA-20705: Üres tanfolyamlista
--   pkg_beiratkozas.beiratkoztat_lista | p_tanulo_id=5005, p_tanfolyamok=(), p_oraszam=20
--   Hívó: ures_lista
--   Hiba: ORA-20705: Üres tanfolyamlista
--   pkg_beiratkozas.beiratkoztat_lista | p_tanulo_id=5005, p_tanfolyamok=(), p_oraszam=20
--   Hívó: ures_lista
--       UJ_SOR
--   ----------
--            0
```

```sql
-- @tag:mock-i  test 7 — row lock with two sessions, course 302 has 1 free seat
-- session A: takes the last seat
SET SERVEROUTPUT ON
EXEC pkg_beiratkozas.beiratkoztat(5004, 302, 20)
COMMIT;

-- session B: started 2 seconds after A
SET SERVEROUTPUT ON
DECLARE
  v_kezdet NUMBER := dbms_utility.get_time;
BEGIN
  pkg_beiratkozas.beiratkoztat(5005, 302, 20);
EXCEPTION
  WHEN pkg_beiratkozas.nincs_szabad_hely THEN
    dbms_output.put_line('Hívó: nincs_szabad_hely, futási idő 7 mp felett: '
      || CASE WHEN dbms_utility.get_time - v_kezdet > 700 THEN 'igen' ELSE 'nem' END);
END;
/
--   Hiba: ORA-20703: Nincs szabad hely: Angol, Miller Judit
--   pkg_beiratkozas.beiratkoztat | p_tanulo_id=5005, p_tanfolyam_id=302, p_oraszam=20
--   Hívó: nincs_szabad_hely, futási idő 7 mp felett: igen

-- after both sessions: one new row, 0 free seats; then clean up
SELECT t.szabad_hely, b.tanulo_id, b.fizetendo
FROM   tanfolyam t JOIN beiratkozas b ON b.tanfolyam_id = t.tanfolyam_id
WHERE  t.tanfolyam_id = 302
ORDER  BY b.beiratkozas_id;
--   SZABAD_HELY  TANULO_ID  FIZETENDO
--   ----------- ---------- ----------
--             0       5000     180000
--             0       5004     120000
DELETE FROM beiratkozas WHERE tanulo_id = 5004 AND tanfolyam_id = 302;
UPDATE tanfolyam SET szabad_hely = szabad_hely + 1 WHERE tanfolyam_id = 302;
COMMIT;
```

- Session B waits about 3 seconds for the row lock, then sleeps its own 5. `SELECT ... FOR UPDATE` returns the row as committed by A, so B sees 0 free seats. Without `FOR UPDATE` both sessions would read 1 and the second `UPDATE` would fail on `tanfolyam_szabad_hely_ck`.
- `ROLLBACK TO SAVEPOINT` in the list procedure undoes the courses already enrolled. A plain `ROLLBACK` would also discard the caller's `szint_kod` change.
- The fixed ascending order prevents deadlocks (ORA-00060) between two calls whose lists contain the same courses in different order.
- `TABLE(p_tanfolyamok)` in SQL needs a schema-level type on 11g; a type declared in the package raises PLS-00642.
- The guard trigger needs its own name: `CREATE OR REPLACE TRIGGER beiratkozas_bi_trg` would replace the id trigger from task 3. It is a statement-level trigger, so it fires once, before the row trigger.

</details>

<details>
<summary><b>Task 8 (object type, DBMS_SQL search)</b></summary>

```sql
-- @tag:mock-i  solution 8
CREATE OR REPLACE TYPE ty_beiratkozas_talalat AS OBJECT (
  beiratkozas_id  NUMBER,
  tanulo_nev      VARCHAR2(100),
  nyelv           VARCHAR2(50),
  statusz         VARCHAR2(20),
  fizetendo       NUMBER,
  datum           DATE
);
/
CREATE OR REPLACE TYPE ty_beiratkozas_talalat_list AS TABLE OF ty_beiratkozas_talalat;
/

CREATE OR REPLACE FUNCTION fnc_beiratkozas_kereso(p_nyelv         IN VARCHAR2
                                                 ,p_statusz       IN VARCHAR2
                                                 ,p_min_fizetendo IN NUMBER
                                                 ,p_datum_tol     IN DATE) RETURN ty_beiratkozas_talalat_list IS
  v_sql   VARCHAR2(4000);
  v_cur   INTEGER;
  v_dummy INTEGER;
  v_rc    SYS_REFCURSOR;
  v_lista ty_beiratkozas_talalat_list;
BEGIN
  v_sql := 'SELECT ty_beiratkozas_talalat(b.beiratkozas_id, tn.nev, t.nyelv, b.statusz, b.fizetendo, b.beiratkozas_datum)'
        || ' FROM beiratkozas b'
        || ' JOIN tanulo tn ON tn.tanulo_id = b.tanulo_id'
        || ' JOIN tanfolyam t ON t.tanfolyam_id = b.tanfolyam_id'
        || ' WHERE 1 = 1';
  IF p_nyelv IS NOT NULL THEN
    v_sql := v_sql || ' AND t.nyelv = :b_nyelv';
  END IF;
  IF p_statusz IS NOT NULL THEN
    v_sql := v_sql || ' AND b.statusz = :b_statusz';
  END IF;
  IF p_min_fizetendo IS NOT NULL THEN
    v_sql := v_sql || ' AND b.fizetendo >= :b_min_fizetendo';
  END IF;
  IF p_datum_tol IS NOT NULL THEN
    v_sql := v_sql || ' AND b.beiratkozas_datum >= :b_datum_tol';
  END IF;
  v_sql := v_sql || ' ORDER BY b.beiratkozas_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_nyelv IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_nyelv', p_nyelv);
  END IF;
  IF p_statusz IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_statusz', p_statusz);
  END IF;
  IF p_min_fizetendo IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_min_fizetendo', p_min_fizetendo);
  END IF;
  IF p_datum_tol IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_datum_tol', p_datum_tol);
  END IF;

  v_dummy := dbms_sql.execute(v_cur);
  v_rc    := dbms_sql.to_refcursor(v_cur);   -- from here on only v_rc may be used
  v_cur   := NULL;

  FETCH v_rc BULK COLLECT INTO v_lista;
  CLOSE v_rc;
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_beiratkozas_kereso | p_nyelv=' || p_nyelv || ', p_statusz=' || p_statusz
                         || ', p_min_fizetendo=' || p_min_fizetendo
                         || ', p_datum_tol=' || TO_CHAR(p_datum_tol, 'YYYY-MM-DD'));
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    IF v_rc%ISOPEN THEN
      CLOSE v_rc;
    END IF;
    RAISE;
END fnc_beiratkozas_kereso;
/

-- @tag:mock-i  test 8
-- all four filters
SELECT * FROM TABLE(fnc_beiratkozas_kereso('Német', 'FIZETVE', 190000, DATE '2026-11-12'));
--   BEIRATKOZAS_ID TANULO_NEV    NYELV    STATUSZ            FIZETENDO DATUM
--   -------------- ------------- -------- ----------------- ---------- ----------
--            10004 Hajdu Petra   Német    FIZETVE               192000 2026-11-12
--            10010 Kelemen Nóra  Német    FIZETVE               192000 2026-12-03

-- two filters
SELECT * FROM TABLE(fnc_beiratkozas_kereso(NULL, 'UJ', NULL, DATE '2026-11-15'));
--   BEIRATKOZAS_ID TANULO_NEV    NYELV    STATUSZ            FIZETENDO DATUM
--   -------------- ------------- -------- ----------------- ---------- ----------
--            10002 Kocsis Lilla  Angol    UJ                    180000 2026-11-20
--            10005 Erdős Tamás   Német    UJ                    192000 2026-11-15
--            10006 Kelemen Nóra  Német    UJ                    297000 2026-11-18

-- no filter; injection attempt is only a value
SELECT COUNT(*) AS osszes FROM TABLE(fnc_beiratkozas_kereso(NULL, NULL, NULL, NULL));
SELECT COUNT(*) AS injekcio FROM TABLE(fnc_beiratkozas_kereso('x'' OR ''1''=''1', NULL, NULL, NULL));
--       OSSZES
--   ----------
--           11
--     INJEKCIO
--   ----------
--            0

-- error path: a renamed column makes the dynamic statement fail at parse
SET SERVEROUTPUT ON
ALTER TABLE beiratkozas RENAME COLUMN fizetendo TO fizetendo_x;
DECLARE
  v_lista ty_beiratkozas_talalat_list;
BEGIN
  v_lista := fnc_beiratkozas_kereso('Angol', NULL, 1000, NULL);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE beiratkozas RENAME COLUMN fizetendo_x TO fizetendo;
--   Hiba: ORA-00904: "B"."FIZETENDO": invalid identifier
--   fnc_beiratkozas_kereso | p_nyelv=Angol, p_statusz=, p_min_fizetendo=1000, p_datum_tol=
--   Hívó: SQLCODE=-904
```

- `dbms_sql.to_refcursor` (11g+) turns the executed cursor into a `SYS_REFCURSOR`: `BULK COLLECT` replaces the `define_column` / `column_value` calls. Mock D task 8 shows the longer form. The select list must build the object, otherwise the fetch into an object collection fails.
- The statement must be executed before the conversion.
- The same `IF` conditions must guard the SQL text and the binds. Binding a name that is not in the statement raises ORA-01006.
- `BULK COLLECT` never raises `NO_DATA_FOUND`; no match gives an empty, initialised list.

</details>

<details>
<summary><b>Task 8B (alternative dynamic SQL: REF CURSOR, fixed USING, ORDER BY whitelist)</b></summary>

```sql
-- @tag:mock-i  solution 8B
CREATE OR REPLACE PROCEDURE prc_tanfolyam_lista(p_nyelv      IN  VARCHAR2
                                               ,p_max_oradij IN  NUMBER
                                               ,p_kezdes_tol IN  DATE
                                               ,p_rendezes   IN  VARCHAR2
                                               ,p_irany      IN  VARCHAR2
                                               ,p_eredmeny   OUT SYS_REFCURSOR) IS
  v_sql    VARCHAR2(4000);
  v_oszlop VARCHAR2(50);
  v_irany  VARCHAR2(4);
BEGIN
  v_oszlop := CASE UPPER(NVL(p_rendezes, 'KEZDES'))
                WHEN 'ORADIJ'  THEN 't.oradij'
                WHEN 'KEZDES'  THEN 't.kezdes'
                WHEN 'LETSZAM' THEN 't.max_letszam - t.szabad_hely'
              END;
  IF v_oszlop IS NULL THEN
    raise_application_error(-20801, 'Érvénytelen rendezési oszlop: ' || p_rendezes);
  END IF;

  v_irany := CASE UPPER(NVL(p_irany, 'ASC')) WHEN 'ASC' THEN 'ASC' WHEN 'DESC' THEN 'DESC' END;
  IF v_irany IS NULL THEN
    raise_application_error(-20802, 'Érvénytelen rendezési irány: ' || p_irany);
  END IF;

  v_sql := 'SELECT t.tanfolyam_id, t.nyelv, t.tanar_nev, t.oradij'
        || ', t.max_letszam - t.szabad_hely AS letszam, t.kezdes'
        || ' FROM tanfolyam t WHERE'
        || CASE WHEN p_nyelv      IS NULL THEN ' :b1 IS NULL'     ELSE ' t.nyelv = :b1'       END
        || CASE WHEN p_max_oradij IS NULL THEN ' AND :b2 IS NULL' ELSE ' AND t.oradij <= :b2' END
        || CASE WHEN p_kezdes_tol IS NULL THEN ' AND :b3 IS NULL' ELSE ' AND t.kezdes >= :b3' END
        || ' ORDER BY ' || v_oszlop || ' ' || v_irany || ', t.tanfolyam_id';

  OPEN p_eredmeny FOR v_sql USING p_nyelv, p_max_oradij, p_kezdes_tol;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_tanfolyam_lista | p_nyelv=' || p_nyelv || ', p_max_oradij=' || p_max_oradij
                         || ', p_kezdes_tol=' || TO_CHAR(p_kezdes_tol, 'YYYY-MM-DD')
                         || ', p_rendezes=' || p_rendezes || ', p_irany=' || p_irany);
    RAISE;
END prc_tanfolyam_lista;
/

-- @tag:mock-i  test 8B   (VARIABLE / PRINT: SQL*Plus or SQL Developer "Run Script")
SET SERVEROUTPUT ON
VARIABLE rc REFCURSOR
-- two filters, by fee, descending
EXEC prc_tanfolyam_lista('Angol', 5500, NULL, 'oradij', 'desc', :rc)
PRINT rc
--   TANFOLYAM_ID NYELV    TANAR_NEV         ORADIJ    LETSZAM KEZDES
--   ------------ -------- ------------- ---------- ---------- ----------
--            301 Angol    Barta Zoltán      5200.5          2 2027-02-08
--            300 Angol    Miller Judit        4500          2 2027-02-01

-- one filter, computed sort column
EXEC prc_tanfolyam_lista(NULL, NULL, DATE '2027-02-15', 'LETSZAM', 'DESC', :rc)
PRINT rc
--   TANFOLYAM_ID NYELV    TANAR_NEV         ORADIJ    LETSZAM KEZDES
--   ------------ -------- ------------- ---------- ---------- ----------
--            302 Angol    Miller Judit        6000          1 2027-03-01
--            304 Német    Gál Richárd         5500          1 2027-02-15
--            305 Olasz    Conti Márk          5000          0 2027-03-08
--            306 Spanyol  Ruiz Elena          4200          0 2027-02-22

-- no filter, default order (kezdes ASC, then id)
EXEC prc_tanfolyam_lista(NULL, NULL, NULL, NULL, NULL, :rc)
PRINT rc
--   TANFOLYAM_ID NYELV    TANAR_NEV         ORADIJ    LETSZAM KEZDES
--   ------------ -------- ------------- ---------- ---------- ----------
--            300 Angol    Miller Judit        4500          2 2027-02-01
--            303 Német    Weber Anna          4800          3 2027-02-01
--            301 Angol    Barta Zoltán      5200.5          2 2027-02-08
--            304 Német    Gál Richárd         5500          1 2027-02-15
--            306 Spanyol  Ruiz Elena          4200          0 2027-02-22
--            302 Angol    Miller Judit        6000          1 2027-03-01
--            305 Olasz    Conti Márk          5000          0 2027-03-08

-- error paths: column and direction outside the whitelist, broken statement
DECLARE
  v_rc SYS_REFCURSOR;
BEGIN
  prc_tanfolyam_lista('Angol', NULL, NULL, 'oradij; DROP TABLE tanulo', 'ASC', v_rc);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
DECLARE
  v_rc SYS_REFCURSOR;
BEGIN
  prc_tanfolyam_lista(NULL, 5000, DATE '2027-02-01', 'KEZDES', 'FEL', v_rc);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE tanfolyam RENAME COLUMN kezdes TO kezdes_x;
DECLARE
  v_rc SYS_REFCURSOR;
BEGIN
  prc_tanfolyam_lista(NULL, NULL, NULL, 'KEZDES', 'ASC', v_rc);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE tanfolyam RENAME COLUMN kezdes_x TO kezdes;
--   Hiba: ORA-20801: Érvénytelen rendezési oszlop: oradij; DROP TABLE tanulo
--   prc_tanfolyam_lista | p_nyelv=Angol, p_max_oradij=, p_kezdes_tol=, p_rendezes=oradij; DROP TABLE tanulo, p_irany=ASC
--   Hívó: SQLCODE=-20801
--   Hiba: ORA-20802: Érvénytelen rendezési irány: FEL
--   prc_tanfolyam_lista | p_nyelv=, p_max_oradij=5000, p_kezdes_tol=2027-02-01, p_rendezes=KEZDES, p_irany=FEL
--   Hívó: SQLCODE=-20802
--   Hiba: ORA-00904: "T"."KEZDES": invalid identifier
--   prc_tanfolyam_lista | p_nyelv=, p_max_oradij=, p_kezdes_tol=, p_rendezes=KEZDES, p_irany=ASC
--   Hívó: SQLCODE=-904
```

- Native `USING` binds by position and count. Each `CASE` therefore keeps its placeholder in the text in both branches (`:b1 IS NULL` is always true there), so one `OPEN` covers all 8 filter combinations.
- A column name or `ASC`/`DESC` cannot be a bind variable: `ORDER BY :b` sorts by a constant. The whitelist maps the parameter to a fixed text; the parameter itself never enters the statement.
- `CASE` without `ELSE` returns `NULL` in an expression; only the `CASE` *statement* raises `CASE_NOT_FOUND` (ORA-06592).
- The caller closes the cursor (`PRINT` does it automatically). The procedure must not close it on success.

</details>

[↑ back to the guide](../README.md#toc)
