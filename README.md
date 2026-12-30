# Adatbázisok 2 (Oracle SQL + PL/SQL) — Study Guide, Cheat Sheet & Mock Tests

> Built from the three test blocks in this repo: **ZH1** (`ZH1/EXAMPLES` — tables, constraints, views, indexes, analytic functions), **ZH2** (`zh2_próba` — object types, functions, packages, cursors, exceptions) and **ZH3** (`zh3_próba` — sequences/auto IDs, error packages, row locking, dynamic SQL, scheduled jobs).
>
> Sections 2.7, 2.8, 3.7, 3.9, 4.4a, 4.6, 4.8 and mock tests D–H are modelled on the pót / pótpót ZH (`ZH_POT/`) and were executed on Oracle 23ai Free; shown outputs are real. Error texts and a few codes differ on 19c/21c (noted inline).
>
> **Target version: Oracle 11gR2 (class database).** Post-11g syntax is avoided in solutions or marked `12c+` / `18c+`: no identity columns or sequence `DEFAULT` (use sequence + trigger), no `FETCH FIRST`, no `LISTAGG(DISTINCT)`, `dbms_lock.sleep` instead of `dbms_session.sleep`, identifiers at most 30 characters. Mock tests I–K and the alternate task bank (`mocks/`) were executed on Oracle XE 11.2.0.2. The 11g rewrites inside mock tests B and D–H (id triggers, `dbms_lock.sleep`) were not re-run on 11g.
>
> **Not executed:** the remaining sections, the ZH2/ZH3 próba solutions and mock tests A–C. If something fails there, check [Debugging compile errors](#debug).

---

<a id="toc"></a>
## Table of contents

- [0. How to use this document (tags)](#how-to)
- [1. Setup & privileges](#setup)
- **ZH1 — DDL, constraints, views, indexes**
  - [2.1 CREATE TABLE & data types](#zh1-create-table)
  - [2.2 Constraints (PK / FK / UK / CK)](#zh1-constraints)
  - [2.3 ALTER TABLE, DROP, COMMENT](#zh1-alter)
  - [2.4 DML: INSERT / UPDATE / DELETE / MERGE](#zh1-dml)
  - [2.5 Views](#zh1-views)
  - [2.6 Indexes](#zh1-indexes)
  - [2.7 Joins, GROUP BY, LISTAGG](#zh1-select)
  - [2.8 Analytic (window) functions](#zh1-analytic)
  - [2.9 Data dictionary](#zh1-dictionary)
- **ZH2 — PL/SQL basics, types, functions, packages**
  - [3.1 Anonymous block, variables, %TYPE](#zh2-block)
  - [3.2 Control flow](#zh2-control)
  - [3.3 SELECT INTO & exceptions](#zh2-exceptions)
  - [3.4 Object types & constructors](#zh2-types)
  - [3.5 Functions](#zh2-functions)
  - [3.6 Procedures](#zh2-procedures)
  - [3.7 Cursors](#zh2-cursors)
  - [3.8 Packages](#zh2-packages)
  - [3.9 Collections](#zh2-collections)
- **ZH3 — sequences, triggers, errors, locking, dynamic SQL, jobs**
  - [4.1 Sequences & auto-filled IDs](#zh3-sequences)
  - [4.2 Triggers](#zh3-triggers)
  - [4.3 Custom error package](#zh3-error-package)
  - [4.4 Raising, logging and re-raising errors](#zh3-raise)
  - [4.4a Exception handling in depth](#zh3-exc-deep)
  - [4.5 Transactions & row locking (FOR UPDATE)](#zh3-locking)
  - [4.6 Dynamic SQL](#zh3-dynamic-sql)
  - [4.7 Scheduled jobs (DBMS_SCHEDULER)](#zh3-jobs)
  - [4.8 DBMS_* packages you actually need](#zh3-dbms)
- [5. Debugging compile errors](#debug)
- [6. Common pitfalls checklist](#pitfalls)
- [7. Hungarian task wording → what to write](#glossary)
- **Worked solutions of the practice tests**
  - [8. ZH2 próba — full solution](#sol-zh2)
  - [9. ZH3 próba — full solution](#sol-zh3)
- **Combined mock tests (ZH1 + ZH2 + ZH3, 90 minutes each)**
  - [10. Mock test A — Könyvtár](#mock-a) · [solutions](#mock-a-solutions)
  - [11. Mock test B — Autószerviz](#mock-b) · [solutions](#mock-b-solutions)
  - [12. Mock test C — Szálloda](#mock-c) · [solutions](#mock-c-solutions)
- **Exam-style mock tests (pót / pótpót ZH format, ~20% harder, 8 tasks)**
  - [13. Mock test D — Orvosi rendelő](#mock-d) · [solutions](#mock-d-solutions)
  - [14. Mock test E — Webshop](#mock-e) · [solutions](#mock-e-solutions)
  - [15. Mock test F — Edzőterem](#mock-f) · [solutions](#mock-f-solutions)
  - [16. Mock test G — Autókölcsönző](#mock-g) · [solutions](#mock-g-solutions)
  - [17. Mock test H — Futárszolgálat](#mock-h) · [solutions](#mock-h-solutions)
- **More mock tests and alternate tasks (separate files, validated on Oracle 11gR2)**
  - [18. Mock test I — Nyelviskola](mocks/mock_i_nyelviskola.md) (+ alternates 4B, 8B)
  - [19. Mock test J — Étterem](mocks/mock_j_etterem.md) (+ alternates 4B, 8B)
  - [20. Mock test K — Légitársaság](mocks/mock_k_legitarsasag.md) (+ alternates 4B, 8B)
  - [21. Alternate task bank](mocks/alternate_task_bank.md) — 27 single-task variants on the real exam schemas: 8 views, 4 set-based DML, 4 cursor procedures, 8 dynamic SQL, 3 package/trigger

---

<a id="how-to"></a>
## 0. How to use this document

Every code snippet starts with a comment tag of the form `-- @tag:name`. Press **Ctrl+F** and type `@tag:` plus the keyword to jump straight to a pattern.

| Tag | What it finds | Section |
|---|---|---|
| `@tag:grant` | user creation, privileges | [1](#setup) |
| `@tag:drop-user` | drop the schema if it exists | [1](#setup) |
| `@tag:create-table` | table definitions | [2.1](#zh1-create-table) |
| `@tag:pk` `@tag:fk` `@tag:uk` `@tag:ck` | constraints | [2.2](#zh1-constraints) |
| `@tag:alter` | add / rename / modify / drop column | [2.3](#zh1-alter) |
| `@tag:dml` `@tag:merge` | insert, update, delete, merge | [2.4](#zh1-dml) |
| `@tag:view` | views | [2.5](#zh1-views) |
| `@tag:index` | indexes | [2.6](#zh1-indexes) |
| `@tag:join` `@tag:group-by` `@tag:listagg` | queries | [2.7](#zh1-select) |
| `@tag:analytic` | `OVER (PARTITION BY …)` | [2.8](#zh1-analytic) |
| `@tag:left-join` `@tag:anti-join` `@tag:on-vs-where` `@tag:join-fanout` `@tag:conditional-aggregation` | join diagrams and traps | [2.7](#zh1-select) |
| `@tag:running-total` `@tag:rows-vs-range` `@tag:lag-lead` `@tag:top-n-per-group` `@tag:dedup` `@tag:gaps-islands` | window patterns | [2.8](#zh1-analytic) |
| `@tag:cursor-for-update` `@tag:where-current-of` `@tag:bulk-limit` `@tag:forall` `@tag:assoc-array` | cursor / collection depth | [3.7](#zh2-cursors), [3.9](#zh2-collections) |
| `@tag:pattern-swallow` `@tag:pattern-reraise` `@tag:pattern-translate` `@tag:pattern-cleanup` `@tag:backtrace` | exception templates | [4.4a](#zh3-exc-deep) |
| `@tag:dbms-sql` `@tag:optional-filter` `@tag:to-refcursor` `@tag:whitelist` `@tag:dbms-assert` | named binds, optional filters | [4.6](#zh3-dynamic-sql) |
| `@tag:sleep` `@tag:lock-table` `@tag:trigger-guard` `@tag:unit-name` `@tag:dbms-output` | DBMS_* helpers | [4.8](#zh3-dbms) |
| `@tag:mock-i` `@tag:mock-j` `@tag:mock-k` `@tag:alt-view` `@tag:alt-dml` `@tag:alt-cursor` `@tag:alt-dynsql` `@tag:alt-package` | more mock tests, alternate task bank | [`mocks/`](mocks/) |
| `@tag:exam-potzh6` … `@tag:exam-potpotzh8` | worked solutions of real exam tasks | 2.8, 3.7, 4.6, 4.8 |
| `@tag:dictionary` | `user_*` views | [2.9](#zh1-dictionary) |
| `@tag:block` `@tag:rowtype` | anonymous block, variables | [3.1](#zh2-block) |
| `@tag:if` `@tag:case` `@tag:loop` | control flow | [3.2](#zh2-control) |
| `@tag:select-into` `@tag:exception` | single-row select + handlers | [3.3](#zh2-exceptions) |
| `@tag:type` `@tag:constructor` | object type + body | [3.4](#zh2-types) |
| `@tag:function` | functions | [3.5](#zh2-functions) |
| `@tag:procedure` | procedures | [3.6](#zh2-procedures) |
| `@tag:cursor` `@tag:cursor-param` | explicit / FOR / parameterised cursors | [3.7](#zh2-cursors) |
| `@tag:package` `@tag:package-init` | spec, body, init block | [3.8](#zh2-packages) |
| `@tag:collection` `@tag:bulk-collect` | nested tables | [3.9](#zh2-collections) |
| `@tag:sequence` `@tag:auto-id` | sequences, ID generation | [4.1](#zh3-sequences) |
| `@tag:trigger` `@tag:history` | triggers, audit tables | [4.2](#zh3-triggers) |
| `@tag:error-package` `@tag:exception-init` | named custom errors | [4.3](#zh3-error-package) |
| `@tag:raise` `@tag:error-log` | `RAISE`, `raise_application_error`, logging | [4.4](#zh3-raise) |
| `@tag:lock` `@tag:transaction` | `FOR UPDATE`, commit/rollback | [4.5](#zh3-locking) |
| `@tag:dynamic-sql` `@tag:bind` `@tag:ref-cursor` | `EXECUTE IMMEDIATE`, `OPEN … FOR … USING` | [4.6](#zh3-dynamic-sql) |
| `@tag:job` | `DBMS_SCHEDULER` | [4.7](#zh3-jobs) |
| `@tag:debug` | compile errors | [5](#debug) |
| `@tag:solution-zh2` `@tag:solution-zh3` | practice-test solutions | [8](#sol-zh2), [9](#sol-zh3) |
| `@tag:mock-a` `@tag:mock-b` `@tag:mock-c` | mock tests | [10](#mock-a), [11](#mock-b), [12](#mock-c) |
| `@tag:mock-d` … `@tag:mock-h` | exam-style mock tests | [13](#mock-d), [14](#mock-e), [15](#mock-f), [16](#mock-g), [17](#mock-h) |

**Naming conventions used in the course material** (follow them in the test):

| Thing | Convention | Example |
|---|---|---|
| Parameter | `p_` | `p_termek_id` |
| Local variable | `v_` | `v_count` |
| Package global variable | `gv_` | `gv_alap_keszlet` |
| Constant | `gc_` / `c_` | `gc_projekt_not_found_code` |
| Object type | `ty_…` | `ty_termek_type` |
| Package | `pkg_…` | `pkg_raktar` |
| View | `vw_…` | `vw_dog_vacc` |
| Constraints | `…_pk`, `…_fk`, `…_uk`, `…_ck` | `dog_reg_no_uk` |
| Index | `…_ix_01` | `dog_ix_01` |
| Sequence / trigger | `…_seq`, `…_trg` | `brigad_seq`, `brigad_bi_trg` |

[↑ back to top](#toc)

---

<a id="setup"></a>
## 1. Setup & privileges

The init scripts are run as **SYS** and create a schema user. The granted privileges are often *incomplete on purpose* — "ha szükséges, adj megfelelő jogot a sémának" means: find the missing grant and add it.

```sql
-- @tag:drop-user  (run as SYS / a DBA user)
-- re-runnable setup for study / dev: drop the schema with everything in it if it already exists
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'DOG_MANAGER';  -- upper case!
  IF v_count != 0 THEN
    EXECUTE IMMEDIATE 'DROP USER dog_manager CASCADE';   -- ORA-01940 if the user is still connected
  END IF;
END;
/

-- @tag:grant  (run as SYS / a DBA user)
CREATE USER dog_manager
  IDENTIFIED BY "12345678"
  DEFAULT TABLESPACE users
  QUOTA UNLIMITED ON users;

GRANT CREATE SESSION   TO dog_manager;  -- log in
GRANT CREATE TABLE     TO dog_manager;
GRANT CREATE VIEW      TO dog_manager;
GRANT CREATE SEQUENCE  TO dog_manager;
GRANT CREATE PROCEDURE TO dog_manager;  -- procedures, functions AND packages
GRANT CREATE TYPE      TO dog_manager;  -- object types      (missing in the ZH2 init!)
GRANT CREATE TRIGGER   TO dog_manager;  -- triggers          (missing in the ZH3 init!)
GRANT CREATE JOB       TO dog_manager;  -- DBMS_SCHEDULER    (missing in the ZH3 init!)

-- work inside the schema without prefixing every object:
ALTER SESSION SET CURRENT_SCHEMA = dog_manager;
```

| You want to create… | Privilege needed | Error if missing |
|---|---|---|
| table / view / sequence | `CREATE TABLE` / `VIEW` / `SEQUENCE` | ORA-01031 insufficient privileges |
| function, procedure, package | `CREATE PROCEDURE` | ORA-01031 |
| object type | `CREATE TYPE` | ORA-01031 |
| trigger | `CREATE TRIGGER` | ORA-01031 |
| scheduler job | `CREATE JOB` | ORA-27486 insufficient privileges |

### Local Oracle 11gR2 in Docker

[`docker-compose.yml`](docker-compose.yml) runs Oracle XE 11.2.0.2 from [`oracleinanutshell/oracle-xe-11g`](https://hub.docker.com/r/oracleinanutshell/oracle-xe-11g) as container `adatb2-oracle11g`. Run from the repo folder; the container then shows up in Docker Desktop under the project `db2`, where it can be started and stopped.

```bash
docker compose up -d
```

```bash
docker compose down
```

| Setting | Value |
|---|---|
| Host / port | `localhost` / `1521` |
| SID / service name | `XE` |
| SYS, SYSTEM password | `oracle` (fixed by the image; connect SYS **as SYSDBA**) |
| JDBC URL | `jdbc:oracle:thin:@localhost:1521:XE` |
| Web console (APEX) | `http://localhost:8080/apex` — workspace `INTERNAL`, user `ADMIN`, password `oracle` |

```bash
docker exec -it -e ORACLE_HOME=/u01/app/oracle/product/11.2.0/xe adatb2-oracle11g /u01/app/oracle/product/11.2.0/xe/bin/sqlplus sys/oracle@//localhost:1521/XE as sysdba
```

- Ready when `docker ps` (or Docker Desktop) shows `healthy`, about 15-30 seconds.
- Data persists in two named volumes (data files and redo logs; both are required). `docker compose down -v` wipes the database.
- The image is amd64 only: on Apple Silicon enable Rosetta emulation in Docker Desktop; it runs slowly there.
- XE limits: 11 GB data, 1 GB RAM, 1 CPU. No PDBs — one plain database.
- `dbms_lock.sleep` needs `GRANT EXECUTE ON sys.dbms_lock TO <schema>;` as SYS.

**Alternative — own image (course instructions).** Built with Oracle's official [`buildContainerImage.sh`](https://github.com/oracle/docker-images/tree/6a8129a1540baa292da85fb0cc94f9d402ffb53b/OracleDatabase/SingleInstance). Oracle removed the 11.2.0.2 build files from the `main` branch in October 2026, so [`docker/build-11g-image.sh`](docker/build-11g-image.sh) checks out the last commit that has them. Needs `oracle-xe-11.2.0-1.0.x86_64.rpm.zip` from Oracle (account required, MD5 `dd7881a55569d890241f11cd0eeb7d48`). SYS/SYSTEM password here is `12345678`. Stop the default container first (same name and ports).

```bash
docker/build-11g-image.sh path/to/oracle-xe-11.2.0-1.0.x86_64.rpm.zip
```

```bash
docker compose --profile own-image up -d oracle11g-own
```

Seeing output from `dbms_output.put_line`:

```sql
-- @tag:serveroutput
SET SERVEROUTPUT ON;          -- SQL*Plus / SQL Developer / SQLcl
-- PL/SQL Developer: use a Test Window or the "Output" tab of the SQL window
```

**SQL\*Plus trap:** a comment after the `;` on the same line (`GRANT … TO x;  -- why`) stops the `;` from ending the statement — it fails with ORA-00911 or is silently merged into the next one. SQL Developer and PL/SQL Developer accept it. Snippets in this guide use such trailing comments for brevity; in a script run with SQL\*Plus put the comment on its own line. Inside PL/SQL blocks trailing comments are always fine.

Script-file basics: `PROMPT text` prints a message; a lone `/` on its own line **executes** the preceding PL/SQL block or `CREATE … TYPE/FUNCTION/PROCEDURE/PACKAGE/TRIGGER`. Forgetting `/` between two PL/SQL units is the #1 script error.

[↑ back to top](#toc)

---

# ZH1 — DDL, constraints, views, indexes

<a id="zh1-create-table"></a>
## 2.1 CREATE TABLE & data types

```sql
-- @tag:create-table
CREATE TABLE person(
  person_id      NUMBER         NOT NULL
 ,first_name     VARCHAR2(40)   NOT NULL
 ,last_name      VARCHAR2(40)   NOT NULL
 ,birth_date     DATE
 ,email          VARCHAR2(100)
 ,last_modified  DATE           DEFAULT SYSDATE NOT NULL
 ,created        DATE           DEFAULT SYSDATE NOT NULL
)
TABLESPACE users;
```

| Type | Notes |
|---|---|
| `NUMBER` / `NUMBER(5,2)` | (precision, scale) → max 999.99 |
| `VARCHAR2(n)` | variable-length string; `CHAR(n)` is fixed-length (blank padded) |
| `DATE` | date **and** time down to seconds |
| `TIMESTAMP` | fractional seconds; `SYSTIMESTAMP` |
| `CLOB` | long text |

Date handling:

```sql
-- @tag:date
DATE '2026-12-05'                                  -- ANSI date literal (no time)
TO_DATE('21-09-2016 15:03:53', 'dd-mm-yyyy hh24:mi:ss')
TO_CHAR(SYSDATE, 'yyyy.mm.dd hh24:mi')
TRUNC(SYSDATE)                                     -- today 00:00:00
SYSDATE + 7                                        -- + 7 days
ADD_MONTHS(SYSDATE, 3)
date2 - date1                                      -- difference in days (NUMBER)
MONTHS_BETWEEN(d2, d1)
EXTRACT(YEAR FROM SYSDATE)
```

[↑ back to top](#toc)

<a id="zh1-constraints"></a>
## 2.2 Constraints

**Always name your constraints.** If you don't, Oracle generates names like `SYS_C007064`, and the backing index gets the same unreadable name.

```sql
-- @tag:pk  primary key (creates a UNIQUE index with the same name)
ALTER TABLE person
  ADD CONSTRAINT person_pk PRIMARY KEY (person_id);

-- @tag:fk  foreign key
ALTER TABLE vacc
  ADD CONSTRAINT vacc_dog_fk FOREIGN KEY (dog_id) REFERENCES dog(dog_id);

ALTER TABLE vacc
  ADD CONSTRAINT vacc_doctor_fk FOREIGN KEY (doctor_id)
      REFERENCES person(person_id) ON DELETE CASCADE;   -- or ON DELETE SET NULL

-- @tag:uk  unique (several NULLs are allowed)
ALTER TABLE dog
  ADD CONSTRAINT dog_reg_no_uk UNIQUE (registration_number);

ALTER TABLE bolt_termek
  ADD CONSTRAINT bt_uk UNIQUE (bolt_id, termek_id);     -- composite

-- @tag:ck  check
ALTER TABLE dog
  ADD CONSTRAINT dog_reg_no_ck CHECK (LENGTH(registration_number) >= 5);

ALTER TABLE projekt
  ADD CONSTRAINT projekt_statusz_ck
      CHECK (statusz IN ('TERVEZETT', 'FOLYAMATBAN', 'LEZART'));

-- NOT NULL afterwards
ALTER TABLE dog MODIFY (dog_name NOT NULL);
```

Inline variants inside `CREATE TABLE` (as in the ZH3 init):

```sql
-- @tag:pk @tag:fk  inline / out-of-line in CREATE TABLE
CREATE TABLE projekt (
  projekt_id     NUMBER        CONSTRAINT pk_projekt PRIMARY KEY,
  megrendelo_id  NUMBER        NOT NULL,
  koltseg        NUMBER        NOT NULL CONSTRAINT projekt_koltseg_ck CHECK (koltseg > 0),
  CONSTRAINT fk_projekt_megrendelo FOREIGN KEY (megrendelo_id)
    REFERENCES megrendelo (megrendelo_id)
);
```

Managing constraints:

```sql
-- @tag:constraint-manage
ALTER TABLE dog MODIFY CONSTRAINT dog_reg_no_ck DISABLE;
ALTER TABLE dog MODIFY CONSTRAINT dog_reg_no_ck ENABLE;
ALTER TABLE dog DROP CONSTRAINT dog_reg_no_ck;

-- replacing an unnamed (SYS_C…) constraint: look the name up first
SELECT constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  table_name = 'DOG';          -- P = primary, R = foreign, U = unique, C = check / not null

ALTER TABLE dog DROP CONSTRAINT SYS_C007064;
ALTER TABLE dog ADD CONSTRAINT dog_pk PRIMARY KEY (dog_id);
```

Order matters: the referenced table's PK/UK must exist **before** you add an FK pointing at it.

[↑ back to top](#toc)

<a id="zh1-alter"></a>
## 2.3 ALTER TABLE, DROP, COMMENT

```sql
-- @tag:alter
ALTER TABLE vacc ADD (note VARCHAR2(200));
ALTER TABLE vacc ADD (active CHAR(1) DEFAULT 'Y' NOT NULL);
ALTER TABLE vacc MODIFY (note VARCHAR2(500));
ALTER TABLE vacc RENAME COLUMN type_of_vacc TO vacc_type_id;
ALTER TABLE vacc DROP COLUMN note;
ALTER TABLE vacc RENAME TO vaccination;

-- @tag:drop
DROP TABLE person;                       -- goes to the recycle bin
DROP TABLE person PURGE;                 -- gone for good
DROP TABLE person CASCADE CONSTRAINTS;   -- also drops FKs pointing here
TRUNCATE TABLE vacc;                     -- empties the table, DDL (no rollback!)

-- @tag:comment
COMMENT ON TABLE  vacc_type              IS 'Oltások típusai';
COMMENT ON COLUMN vacc_type.vacc_type_id IS 'Oltás típuskódja';
```

[↑ back to top](#toc)

<a id="zh1-dml"></a>
## 2.4 DML

```sql
-- @tag:dml
INSERT INTO bolt (id, nev, cim) VALUES (12300, 'Szuper Diszkont', 'Budapest, Fő utca 1.');

-- INSERT … SELECT (fill a dictionary table from existing data)
INSERT INTO vacc_type (vacc_type_id)
SELECT DISTINCT vacc_type_id FROM vacc;

UPDATE vacc_type t
SET    t.vacc_name = 'Veszettség elleni oltás'
WHERE  t.vacc_type_id = 'A01';

-- correlated update
UPDATE projekt p
SET    p.statusz = 'ELLENORZESRE_VAR'
WHERE  p.statusz = 'FOLYAMATBAN'
AND    EXISTS (SELECT 1 FROM projekt_brigad pb
               WHERE  pb.projekt_id = p.projekt_id
               AND    pb.tervezett_vegdatum < SYSDATE);

DELETE FROM vacc WHERE date_of_vacc < DATE '2010-01-01';

COMMIT;      -- DML is NOT saved until you commit
ROLLBACK;

-- @tag:merge  upsert
MERGE INTO vacc_type t
USING (SELECT 'D01' AS id, 'Parvovírus elleni oltás' AS name FROM dual) s
ON (t.vacc_type_id = s.id)
WHEN MATCHED THEN UPDATE SET t.vacc_name = s.name
WHEN NOT MATCHED THEN INSERT (vacc_type_id, vacc_name) VALUES (s.id, s.name);
```

[↑ back to top](#toc)

<a id="zh1-views"></a>
## 2.5 Views

```sql
-- @tag:view  (from 02_view.sql)
CREATE OR REPLACE VIEW vw_dog_vacc AS
SELECT d.dog_id
      ,d.dog_name
      ,d.registration_number
      ,v.date_of_vacc
      ,vt.vacc_name
      ,'Dr. ' || p.first_name || ' ' || p.last_name AS doctor_name
FROM   dog d
       JOIN vacc v       ON d.dog_id = v.dog_id
       JOIN vacc_type vt ON v.vacc_type_id = vt.vacc_type_id
       JOIN person p     ON v.doctor_id = p.person_id
WHERE  v.date_of_vacc >= DATE '2016-01-01';

SELECT * FROM vw_dog_vacc ORDER BY dog_id, date_of_vacc;
```

- Plain `CREATE VIEW` on an existing name → `ORA-00955: name is already used`. Use `CREATE OR REPLACE VIEW`.
- Every computed column **needs an alias** (`AS doctor_name`).
- `DROP VIEW vw_dog_vacc;`
- `WITH READ ONLY` at the end blocks DML through the view; `WITH CHECK OPTION` blocks rows that would fall outside the view's `WHERE`.

```sql
-- @tag:view  aggregated view example
CREATE OR REPLACE VIEW vw_owner_stats AS
SELECT p.person_id
      ,p.first_name || ' ' || p.last_name AS owner_name
      ,COUNT(d.dog_id)                    AS dog_count      -- counts 0 for owners without dogs
      ,MIN(d.birth_date)                  AS oldest_dog_born
FROM   person p
       LEFT JOIN dog d ON d.owner_id = p.person_id
GROUP BY p.person_id, p.first_name, p.last_name
WITH READ ONLY;
```

[↑ back to top](#toc)

<a id="zh1-indexes"></a>
## 2.6 Indexes

```sql
-- @tag:index
CREATE INDEX dog_ix_01 ON dog(dog_name, birth_date);   -- composite
CREATE INDEX dog_ix_02 ON dog(birth_date);
CREATE UNIQUE INDEX person_email_uix ON person(email);
CREATE INDEX person_ix_upper ON person(UPPER(last_name));   -- function-based
DROP INDEX dog_ix_02;

SELECT index_name, table_name, uniqueness FROM user_indexes;
SELECT index_name, column_name, column_position FROM user_ind_columns WHERE table_name = 'DOG';
```

- PK and UNIQUE constraints create their index automatically (named after the constraint).
- A composite index on `(dog_name, birth_date)` already serves searches on `dog_name` alone (leading column), so a separate index on `dog_name` is redundant. It does **not** help searches on `birth_date` alone.
- Index FK columns and columns used often in `WHERE` / `JOIN`.

[↑ back to top](#toc)

<a id="zh1-select"></a>
## 2.7 Joins, GROUP BY, LISTAGG

Demo data for 2.7 and 2.8: the pót ZH tables (`ingatlan`, `ugynok`, `megbizas`) loaded with the exam's insert script, plus the rows below. `iranyar` is nullable here. In outputs `(null)` marks NULL and dates are `YYYY-MM-DD`.

```sql
-- @tag:demo-ingatlan  extra rows: agent without assignment, price ties, NULL price
INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet) VALUES ('77/5', 'Eger', 'B', 40);
INSERT INTO ingatlan (helyrajzi_szam, telepules, energia_kod, alapterulet) VALUES ('1203/7', 'Vác', 'D', 91.3);
INSERT INTO ugynok (ugynok_nev, telefonszam, szakterulet, alapber) VALUES ('Varga Kristóf', '+36301234567', 'Üzleti', 400000);
INSERT INTO megbizas (ingatlan_id, ugynok_id, statusz, iranyar, hatarido) VALUES (10102, 202, 'AKTIV',     52000000, DATE '2027-03-01');
INSERT INTO megbizas (ingatlan_id, ugynok_id, statusz, iranyar, hatarido) VALUES (10101, 202, 'TERVEZETT', 32000000, DATE '2027-03-20');
INSERT INTO megbizas (ingatlan_id, ugynok_id, statusz, iranyar, hatarido) VALUES (10104, 200, 'TERVEZETT', NULL,     DATE '2027-06-15');
```

```text
UGYNOK                               MEGBIZAS
 ID  UGYNOK_NEV      SZAKTERULET     ID  INGATLAN_ID  UGYNOK_ID  STATUSZ        IRANYAR   HATARIDO
---  --------------  -----------     --  -----------  ---------  -------------  --------  ----------
200  Kovács Gergely  Lakossági        1        10100        200  AKTIV          78000000  2027-02-15
201  Szabó Eszter    Üzleti           2        10101        201  ELADVA         48000000  2026-11-20
202  Tóth Barnabás   Lakossági        3        10102        200  AKTIV          92000000  2027-04-10
203  Horváth Lilla   Ipari            4        10103        202  FELFUGGESZTVE  32000000  2027-01-30
204  Varga Kristóf   Üzleti           5        10100        201  TERVEZETT      52000000  2027-05-01
                                      6        10102        202  AKTIV          52000000  2027-03-01
203, 204: no assignment               7        10101        202  TERVEZETT      32000000  2027-03-20
ingatlan 10105: no assignment         8        10104        200  TERVEZETT        (null)  2027-06-15
```

### Join types

```text
 U (agent)        M (assignment)            join condition: m.u_id = u.id
 id  nev          id  u_id  ar
 --  -----        --  ----  --
  1  Anna   <---- 10     1  80
            <---- 11     1  50              Anna : 2 matches -> 2 rows
  2  Béla   <---- 12     2  30              Béla : 1 match   -> 1 row
  3  Csaba        13     -  60              Csaba, 13: no match      ("-" = NULL)

 INNER JOIN       LEFT JOIN        RIGHT JOIN       FULL OUTER JOIN
 U ∩ M            all U            all M            all U + all M
 nev    id  ar    nev    id  ar    nev    id  ar    nev    id  ar
 -----  --  --    -----  --  --    -----  --  --    -----  --  --
 Anna   10  80    Anna   10  80    Anna   10  80    Anna   10  80
 Anna   11  50    Anna   11  50    Anna   11  50    Anna   11  50
 Béla   12  30    Béla   12  30    Béla   12  30    Béla   12  30
                  Csaba   -   -                     Csaba   -   -    <- M columns NULL
                                   -      13  60    -      13  60    <- U columns NULL
 3 rows           4 rows           4 rows           5 rows

 CROSS JOIN              SELF JOIN  m a JOIN m b           ANTI-JOIN              SEMI-JOIN
 no condition            ON  a.u_id = b.u_id               U without any M        U with some M
                         AND a.id < b.id
 Anna  x 10,11,12,13     a.id  b.id  u_id                  nev                    nev
 Béla  x 10,11,12,13     ----  ----  ----                  -----                  -----
 Csaba x 10,11,12,13       10    11     1                  Csaba                  Anna (once)
                                                                                  Béla
 3 * 4 = 12 rows         "<" drops (x,x) and (y,x)         1 row                  2 rows
```

`A RIGHT JOIN B` = `B LEFT JOIN A`. A NULL join key never matches (`NULL = NULL` is not true). Old Oracle syntax: `WHERE m.ugynok_id(+) = u.id` is `u LEFT JOIN m`.

```sql
-- @tag:join  inner, 3 tables: only agents with an assignment
SELECT u.ugynok_nev, i.helyrajzi_szam, m.iranyar
FROM   ugynok u
       JOIN megbizas m ON m.ugynok_id = u.id
       JOIN ingatlan i ON i.id = m.ingatlan_id
ORDER BY m.id;

-- @tag:left-join  every agent; the 2nd join must be LEFT too, an inner join would drop the NULL rows
SELECT u.ugynok_nev, m.id AS megbizas_id, i.helyrajzi_szam
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id = u.id
       LEFT JOIN ingatlan i ON i.id = m.ingatlan_id
ORDER BY u.id, m.id;

-- @tag:self-join  pairs of agents with the same specialty
SELECT a.ugynok_nev AS a_nev, b.ugynok_nev AS b_nev, a.szakterulet
FROM   ugynok a JOIN ugynok b ON b.szakterulet = a.szakterulet AND a.id < b.id;
```

```sql
-- @tag:anti-join  agents without assignment, two equivalent forms
SELECT u.id, u.ugynok_nev
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
WHERE  m.id IS NULL                                  -- test the PK (never NULL in a matched row)
ORDER BY u.id;

SELECT u.id, u.ugynok_nev
FROM   ugynok u
WHERE  NOT EXISTS (SELECT 1 FROM megbizas m WHERE m.ugynok_id = u.id)
ORDER BY u.id;                                       -- both: 203 Horváth Lilla, 204 Varga Kristóf
```

`NOT IN (subquery)` returns **no rows** if the subquery yields a single NULL (`x <> NULL` is unknown); use `NOT EXISTS` or add `WHERE col IS NOT NULL` inside.

### Outer-join traps

**1. Filter in ON vs WHERE.** `ON` decides what matches, unmatched left rows are kept. `WHERE` runs after the join and removes the NULL-extended rows (`NULL = 'AKTIV'` is not true), so LEFT degrades to INNER.

```sql
-- @tag:on-vs-where  1st: filter in ON (all agents), 2nd: filter in WHERE (agents lost)
SELECT u.ugynok_nev, m.id AS megbizas_id, m.statusz
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id AND m.statusz = 'AKTIV'
ORDER BY u.id, m.id;

SELECT u.ugynok_nev, m.id AS megbizas_id, m.statusz
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
WHERE  m.statusz = 'AKTIV'
ORDER BY u.id, m.id;
```

```text
UGYNOK_NEV      MEGBIZAS_ID  STATUSZ
--------------  -----------  -------
Kovács Gergely            1  AKTIV
Kovács Gergely            3  AKTIV
Szabó Eszter         (null)  (null)
Tóth Barnabás             6  AKTIV
Horváth Lilla        (null)  (null)
Varga Kristóf        (null)  (null)

UGYNOK_NEV      MEGBIZAS_ID  STATUSZ
--------------  -----------  -------
Kovács Gergely            1  AKTIV
Kovács Gergely            3  AKTIV
Tóth Barnabás             6  AKTIV
```

Rule: conditions on the optional (right) table go in `ON`, conditions on the preserved (left) table go in `WHERE`. A left-table condition in `ON` does not filter; it only makes those rows unmatched.

**2. COUNT(\*) vs COUNT(col), NVL.** The NULL-extended row is still a row: `COUNT(*)` = 1, `COUNT(m.id)` = 0. `SUM` over only NULLs is NULL, not 0.

```sql
-- @tag:left-join-count
SELECT u.ugynok_nev
      ,COUNT(*)                AS cnt_star
      ,COUNT(m.id)             AS cnt_id          -- correct number of assignments
      ,COUNT(m.iranyar)        AS cnt_ar          -- also skips the NULL price
      ,SUM(m.iranyar)          AS sum_raw
      ,NVL(SUM(m.iranyar), 0)  AS sum_nvl
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
GROUP BY u.id, u.ugynok_nev
ORDER BY u.id;
```

```text
UGYNOK_NEV      CNT_STAR  CNT_ID  CNT_AR    SUM_RAW    SUM_NVL
--------------  --------  ------  ------  ---------  ---------
Kovács Gergely         3       3       2  170000000  170000000
Szabó Eszter           2       2       2  100000000  100000000
Tóth Barnabás          3       3       3  116000000  116000000
Horváth Lilla          1       0       0     (null)          0
Varga Kristóf          1       0       0     (null)          0
```

`NVL(a, b)`: 2 arguments, always evaluates both. `COALESCE(a, b, c, …)`: first non-NULL, stops there, arguments must have the same type. For a text default of a number use `NVL(TO_CHAR(n), 'nincs')`; `NVL(n, 'nincs')` raises ORA-01722.

**3. Fan-out.** Joining two child tables to the same parent pairs every row of one child with every row of the other; `SUM` and `COUNT` are multiplied.

```text
 ugynok 200 --+-- megbizas:  1 (78M), 3 (92M), 8 (NULL)      3 rows
              |                                               x     = 6 rows: each payment 3x,
              +-- kifizetes: 100, 50                          2 rows          each price 2x
```

```sql
-- @tag:join-fanout  wrong: both children joined directly
WITH kifizetes AS (SELECT 200 AS ugynok_id, 100 AS osszeg FROM dual UNION ALL
                   SELECT 200, 50 FROM dual UNION ALL
                   SELECT 201, 70 FROM dual)
SELECT u.id, COUNT(*) AS sorok, SUM(m.iranyar) AS ar_ossz, SUM(k.osszeg) AS kif_ossz
FROM   ugynok u
       LEFT JOIN megbizas  m ON m.ugynok_id = u.id
       LEFT JOIN kifizetes k ON k.ugynok_id = u.id
WHERE  u.id IN (200, 201)
GROUP BY u.id
ORDER BY u.id;

-- correct: aggregate each child to one row per parent first, then join
WITH kifizetes AS (SELECT 200 AS ugynok_id, 100 AS osszeg FROM dual UNION ALL
                   SELECT 200, 50 FROM dual UNION ALL
                   SELECT 201, 70 FROM dual)
SELECT u.id, m.db AS megb_db, m.ar_ossz, k.kif_ossz
FROM   ugynok u
       LEFT JOIN (SELECT ugynok_id, COUNT(*) AS db, SUM(iranyar) AS ar_ossz
                  FROM megbizas GROUP BY ugynok_id) m ON m.ugynok_id = u.id
       LEFT JOIN (SELECT ugynok_id, SUM(osszeg) AS kif_ossz
                  FROM kifizetes GROUP BY ugynok_id) k ON k.ugynok_id = u.id
WHERE  u.id IN (200, 201)
ORDER BY u.id;
```

```text
 ID  SOROK    AR_OSSZ  KIF_OSSZ
---  -----  ---------  --------
200      6  340000000       450
201      2  100000000       140

 ID  MEGB_DB    AR_OSSZ  KIF_OSSZ
---  -------  ---------  --------
200        3  170000000       150
201        2  100000000        70
```

`COUNT(DISTINCT m.id)` repairs a count, but `SUM(DISTINCT x)` does not repair a sum (it drops legitimate equal values).

### GROUP BY, HAVING, conditional aggregation

- Every selected column that is not inside an aggregate must be in `GROUP BY` (otherwise ORA-00979). Group by the key plus the displayed columns: `GROUP BY u.id, u.ugynok_nev`; grouping by name only merges namesakes.
- `WHERE` filters rows before grouping, `HAVING` filters groups after it and may use aggregates.
- Aggregates skip NULLs: `AVG(iranyar)` divides by the non-NULL count, `AVG(NVL(iranyar, 0))` by all rows.
- Without `GROUP BY` an aggregate query always returns exactly one row; with `GROUP BY` on empty input it returns none.

```sql
-- @tag:group-by @tag:conditional-aggregation
SELECT u.szakterulet
      ,COUNT(m.id)                                              AS db
      ,COUNT(CASE WHEN m.statusz = 'AKTIV' THEN 1 END)          AS aktiv_db     -- no ELSE
      ,SUM(CASE WHEN m.statusz = 'AKTIV' THEN m.iranyar ELSE 0 END) AS aktiv_ar
      ,MAX(m.iranyar)                                           AS max_ar
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
GROUP BY u.szakterulet
ORDER BY db DESC;

SELECT u.ugynok_nev, COUNT(*) AS db, SUM(m.iranyar) AS ossz
FROM   ugynok u JOIN megbizas m ON m.ugynok_id = u.id
WHERE  m.iranyar IS NOT NULL                        -- row filter
GROUP BY u.id, u.ugynok_nev
HAVING SUM(m.iranyar) > 100000000                   -- group filter
ORDER BY ossz DESC;
```

```text
SZAKTERULET  DB  AKTIV_DB   AKTIV_AR    MAX_AR
-----------  --  --------  ---------  --------
Lakossági     6         3  222000000  92000000
Üzleti        2         0          0  52000000
Ipari         0         0          0    (null)

UGYNOK_NEV      DB       OSSZ
--------------  --  ---------
Kovács Gergely   2  170000000
Tóth Barnabás    3  116000000
```

`COUNT(CASE WHEN … THEN 1 ELSE 0 END)` counts every row, because 0 is not NULL: omit `ELSE` in `COUNT`, or use `SUM(CASE … THEN 1 ELSE 0 END)`.

### LISTAGG

Concatenates the group's values into one string; NULL values are skipped, an all-NULL group gives NULL.

```sql
-- @tag:listagg  separator + order + default for empty groups
SELECT u.ugynok_nev
      ,NVL(LISTAGG(i.helyrajzi_szam, '; ') WITHIN GROUP (ORDER BY i.helyrajzi_szam)
          ,'Nincs ingatlan') AS ingatlanok
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id = u.id
       LEFT JOIN ingatlan i ON i.id = m.ingatlan_id
GROUP BY u.id, u.ugynok_nev
ORDER BY u.id;

-- @tag:listagg-distinct  duplicates: LISTAGG keeps them; 11g fix = DISTINCT in an inline view
SELECT (SELECT LISTAGG(statusz, ',') WITHIN GROUP (ORDER BY statusz)
        FROM   megbizas WHERE ugynok_id = 200)                                  AS mind
      ,(SELECT LISTAGG(statusz, ',') WITHIN GROUP (ORDER BY statusz)
        FROM  (SELECT DISTINCT statusz FROM megbizas WHERE ugynok_id = 200))    AS egyedi
FROM   dual;
```

```text
UGYNOK_NEV      INGATLANOK
--------------  ---------------------
Kovács Gergely  1452/3; 310/4; 77/5
Szabó Eszter    1452/3; 8820/12
Tóth Barnabás   310/4; 8820/12; 994/1
Horváth Lilla   Nincs ingatlan
Varga Kristóf   Nincs ingatlan

MIND                   EGYEDI
---------------------  ---------------
AKTIV,AKTIV,TERVEZETT  AKTIV,TERVEZETT
```

- `LISTAGG(DISTINCT x, ',')` exists only from 19c; `LISTAGG` itself needs 11gR2.
- Result over 4000 bytes: ORA-01489 (`ON OVERFLOW TRUNCATE` exists only from 12.2).
- Order of accented letters follows `NLS_SORT`; for Hungarian order: `ORDER BY NLSSORT(x, 'NLS_SORT=HUNGARIAN')`.

### Logical evaluation order

```text
 written order                evaluated order
 -------------                ---------------
 SELECT    (6)                1  FROM / JOIN / ON     build row set, add NULL-extended rows
 FROM      (1)                2  WHERE                filter rows            (ROWNUM assigned here)
 WHERE     (2)                3  GROUP BY             collapse to groups
 GROUP BY  (3)                4  HAVING               filter groups
 HAVING    (4)                5  analytic  OVER ()    compute on the remaining rows/groups
 ORDER BY  (8)                6  SELECT list          expressions, aliases created
 FETCH     (9)                7  DISTINCT             remove duplicates
                              8  ORDER BY             sort; aliases and analytics visible
                              9  FETCH FIRST n (12c+) cut
```

| Not allowed / surprising | Reason | Fix |
|---|---|---|
| Column alias in `WHERE`, `GROUP BY`, `HAVING` | alias created in step 6 (23ai allows it in `GROUP BY`/`HAVING`, 19c/21c do not) | repeat the expression, or inline view |
| Aggregate in `WHERE` (ORA-00934) | groups do not exist in step 2 | `HAVING` |
| Analytic in `WHERE`, `HAVING` (ORA-30483) | computed in step 5 | inline view, filter outside |
| `ROWNUM <= 3 … ORDER BY` returns arbitrary 3 rows | ROWNUM assigned before the sort | sort in a subquery first |
| `WHERE` changes an analytic's result | rows are gone before step 5 | compute inside, filter outside |

```sql
-- @tag:alias-where  "… FROM megbizas WHERE brutto > 60000000" raises ORA-00904: "BRUTTO": invalid identifier
SELECT id, brutto
FROM  (SELECT id, iranyar * 1.27 AS brutto FROM megbizas)
WHERE  brutto > 60000000
ORDER BY brutto DESC;
```

### Handy functions, Top-N

Handy functions: `NVL(x, default)`, `COALESCE(a, b, c)`, `DECODE(x, 1,'a', 2,'b', 'else')`, `CASE WHEN … THEN … ELSE … END`, `UPPER/LOWER/INITCAP`, `SUBSTR(s, pos, len)`, `INSTR`, `LENGTH`, `TRIM`, `LPAD`, `REPLACE`, `ROUND/TRUNC/MOD`, `GREATEST/LEAST`, string concat `||`.

Top-N on 11g: `WHERE ROWNUM <= 3` around an ordered subquery (`ROWNUM` is assigned before `ORDER BY`, so the subquery is required), or `ROW_NUMBER()` / `RANK()` in an inline view. `FETCH FIRST 3 ROWS ONLY` is 12c+ only. In a descending sort NULLs come first by default: add `NULLS LAST`.

```sql
-- @tag:top-n
SELECT id, iranyar
FROM  (SELECT id, iranyar FROM megbizas ORDER BY iranyar DESC NULLS LAST, id)
WHERE  ROWNUM <= 3;

-- 12c+ only:
-- SELECT id, iranyar FROM megbizas ORDER BY iranyar DESC NULLS LAST, id FETCH FIRST 3 ROWS ONLY;
```

[↑ back to top](#toc)

<a id="zh1-analytic"></a>
## 2.8 Analytic (window) functions

`PARTITION BY` groups like `GROUP BY` but **does not collapse the rows**: every row stays and gets the group's value next to it. Demo data: see [2.7](#zh1-select).

### Anatomy

```text
 SUM(iranyar) OVER (PARTITION BY ugynok_id  ORDER BY hatarido  ROWS BETWEEN 1 PRECEDING
                                                                        AND CURRENT ROW)
 -----+------       ----------+-----------  --------+--------  ------------+-------------
      |                       |                     |                      |
 function(args)     1. split rows into      2. sort inside     3. frame: which rows around
                       independent sets        each partition     the current row are used
```

Every part inside `OVER ()` is optional; `OVER ()` = one partition containing the whole result set.

```text
 1. PARTITION BY ugynok_id   2. ORDER BY hatarido    3. frame at each row              SUM (M)
                                                        (1 PRECEDING .. CURRENT ROW)
 +- partition 200 --------------------------------+
 |  id 1   2027-02-15   78                        |  [78]                              78
 |  id 3   2027-04-10   92                        |  [78  92]                         170
 |  id 8   2027-06-15   NULL                      |      [92  NULL]                    92
 +------------------------------------------------+
 +- partition 202 --------------------------------+  frame never crosses a partition border
 |  id 4   2027-01-30   32                        |  [32]                              32
 |  id 6   2027-03-01   52                        |  [32  52]                          84
 |  id 7   2027-03-20   32                        |      [52  32]                      84
 +------------------------------------------------+
```

| Clause | Omitted means | Required by |
|---|---|---|
| `PARTITION BY` | whole result set is one partition | - |
| `ORDER BY` | no order, frame = whole partition | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `PERCENT_RANK`, `LAG`, `LEAD` |
| frame (`ROWS` / `RANGE`) | with `ORDER BY`: `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` | needs `ORDER BY`; only for aggregates and `FIRST_/LAST_/NTH_VALUE` |

### GROUP BY vs PARTITION BY

```text
 GROUP BY ugynok_id                    SUM(iranyar) OVER (PARTITION BY ugynok_id)
 1 row per group, detail lost          all rows kept, group value repeated

 UGYNOK_ID        OSSZ                 UGYNOK_ID  ID   IRANYAR        OSSZ
 ---------  ----------                 ---------  --  --------  ----------
       200   170000000   <---------+         200   1  78000000   170000000
                                   +---      200   3  92000000   170000000
                                   |         200   8    (null)   170000000
       201   100000000   <---------+         201   2  48000000   100000000
                                   +---      201   5  52000000   100000000
       202   116000000   <---------+         202   4  32000000   116000000
                                   +---      202   6  52000000   116000000
                                   |         202   7  32000000   116000000
 3 rows                                8 rows
```

```sql
-- @tag:analytic  (from 04_select_view.sql)
CREATE OR REPLACE VIEW vw_dogs_with_owners AS
SELECT p.first_name
      ,p.last_name
      ,d.dog_name
      ,COUNT(*)     OVER (PARTITION BY p.person_id)                          AS dog_count
      ,ROW_NUMBER() OVER (PARTITION BY p.person_id ORDER BY d.dog_name DESC) AS rownumber
FROM   person p
       JOIN dog d ON p.person_id = d.owner_id;
```

### Ranking functions

| Function | Meaning |
|---|---|
| `ROW_NUMBER()` | 1,2,3,…, no ties; order among equal rows is arbitrary without a tiebreaker |
| `RANK()` | ties share a rank, gaps after (1,1,3) |
| `DENSE_RANK()` | ties share a rank, no gaps (1,1,2) |
| `NTILE(n)` | splits the rows into n buckets of near-equal size; first buckets get the extra rows |
| `PERCENT_RANK()` | (rank - 1) / (rows - 1), 0..1 |
| `CUME_DIST()` | share of rows with value <= current, >0..1 |

```sql
-- @tag:analytic-rank
SELECT id, iranyar
      ,ROW_NUMBER()   OVER (ORDER BY iranyar DESC, id)        AS row_num
      ,RANK()         OVER (ORDER BY iranyar DESC)            AS rnk
      ,DENSE_RANK()   OVER (ORDER BY iranyar DESC)            AS dense_rnk
      ,NTILE(3)       OVER (ORDER BY iranyar DESC, id)        AS ntile3
      ,ROUND(PERCENT_RANK() OVER (ORDER BY iranyar DESC), 2)  AS pct_rank
FROM   megbizas
WHERE  iranyar IS NOT NULL
ORDER BY row_num;
```

```text
ID   IRANYAR  ROW_NUM  RNK  DENSE_RNK  NTILE3  PCT_RANK
--  --------  -------  ---  ---------  ------  --------
 3  92000000        1    1          1       1         0
 1  78000000        2    2          2       1      0.17
 5  52000000        3    3          3       1      0.33
 6  52000000        4    3          3       2      0.33
 2  48000000        5    5          4       2      0.67
 4  32000000        6    6          5       3      0.83
 7  32000000        7    6          5       3      0.83
```

`ORDER BY x DESC` puts NULLs first, so a NULL would get rank 1; write `ORDER BY x DESC NULLS LAST`.

### Aggregates over a window

`COUNT/SUM/AVG/MIN/MAX(...) OVER (...)`. Adding `ORDER BY` turns a whole-partition total into a running total, because it activates the default frame.

```sql
-- @tag:running-total  whole partition vs running
SELECT ugynok_id, id, hatarido, iranyar
      ,SUM(iranyar) OVER (PARTITION BY ugynok_id)                       AS ossz
      ,SUM(iranyar) OVER (PARTITION BY ugynok_id ORDER BY hatarido, id) AS gongyolt
FROM   megbizas
ORDER BY ugynok_id, hatarido;
```

```text
UGYNOK_ID  ID  HATARIDO     IRANYAR       OSSZ   GONGYOLT
---------  --  ----------  --------  ---------  ---------
      200   1  2027-02-15  78000000  170000000   78000000
      200   3  2027-04-10  92000000  170000000  170000000
      200   8  2027-06-15    (null)  170000000  170000000
      201   2  2026-11-20  48000000  100000000   48000000
      201   5  2027-05-01  52000000  100000000  100000000
      202   4  2027-01-30  32000000  116000000   32000000
      202   6  2027-03-01  52000000  116000000   84000000
      202   7  2027-03-20  32000000  116000000  116000000
```

**Frame syntax**

```text
 { ROWS | RANGE } BETWEEN start AND end          short form  ROWS 2 PRECEDING = .. AND CURRENT ROW

 UNBOUNDED PRECEDING     2 PRECEDING    CURRENT ROW    1 FOLLOWING     UNBOUNDED FOLLOWING
 |                             |             |              |                            |
 row1 ... ... ... ... ... ... row5  row6   >row7<          row8  ... ... ... ... ... ... rowN
 |<------------------- running total ------->|                       UNB. PREC. .. CURRENT
                               |<- moving 3 >|                       2 PREC. .. CURRENT
                                             |<-------------- remaining --------------->|
 |<----------------------------------- whole partition ---------------------------------->|
```

**ROWS vs RANGE.** `ROWS` counts physical rows. `RANGE` works on the ORDER BY value: `CURRENT ROW` includes all peers (rows with an equal value). With `UNBOUNDED`/`CURRENT ROW` bounds they differ only on ties; `n PRECEDING` means n rows vs a value distance of n.

```sql
-- @tag:rows-vs-range
SELECT id, iranyar
      ,SUM(iranyar) OVER (ORDER BY iranyar
                          ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS s_rows
      ,SUM(iranyar) OVER (ORDER BY iranyar
                          RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS s_range
      ,SUM(iranyar) OVER (ORDER BY iranyar)                                  AS s_default
      ,SUM(iranyar) OVER (ORDER BY iranyar, id)                              AS s_tiebreak
FROM   megbizas
WHERE  iranyar IS NOT NULL
ORDER BY iranyar, id;
```

```text
ID   IRANYAR     S_ROWS    S_RANGE  S_DEFAULT  S_TIEBREAK
--  --------  ---------  ---------  ---------  ----------
 4  32000000   32000000   64000000   64000000    32000000
 7  32000000   64000000   64000000   64000000    64000000
 2  48000000  112000000  112000000  112000000   112000000
 5  52000000  164000000  216000000  216000000   164000000
 6  52000000  216000000  216000000  216000000   216000000
 1  78000000  294000000  294000000  294000000   294000000
 3  92000000  386000000  386000000  386000000   386000000
```

Tied rows (32M, 52M): `RANGE` gives both peers the same total, already including both. `ROWS` advances one row at a time, but which peer comes first is arbitrary. For a proper running total make the ORDER BY unique (`s_tiebreak`).

```sql
-- @tag:moving-average  last 3 rows; last 30 days (value-based RANGE, single ORDER BY column)
SELECT id, hatarido, iranyar
      ,ROUND(AVG(iranyar) OVER (ORDER BY hatarido
                                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW))                    AS avg3
      ,COUNT(*)           OVER (ORDER BY hatarido
                                RANGE BETWEEN INTERVAL '30' DAY PRECEDING AND CURRENT ROW)    AS db_30nap
FROM   megbizas
ORDER BY hatarido;
```

```text
ID  HATARIDO     IRANYAR      AVG3  DB_30NAP
--  ----------  --------  --------  --------
 2  2026-11-20  48000000  48000000         1
 4  2027-01-30  32000000  40000000         1
 1  2027-02-15  78000000  52666667         2
 6  2027-03-01  52000000  54000000         3
 7  2027-03-20  32000000  54000000         2
 3  2027-04-10  92000000  58666667         2
 5  2027-05-01  52000000  58666667         2
 8  2027-06-15    (null)  72000000         1
```

The first rows have a shorter frame (1, then 2 rows). `AVG` ignores the NULL price: the last row averages 2 values.

```sql
-- @tag:ratio-to-report  share of total and share inside the group
SELECT ugynok_id, id, iranyar
      ,ROUND(100 * RATIO_TO_REPORT(iranyar) OVER (), 1)                              AS pct_total
      ,ROUND(100 * iranyar / SUM(iranyar) OVER (), 1)                                AS pct_total2    -- same
      ,ROUND(100 * RATIO_TO_REPORT(iranyar) OVER (PARTITION BY ugynok_id), 1)        AS pct_ugynok
FROM   megbizas
ORDER BY ugynok_id, id;
```

```text
UGYNOK_ID  ID   IRANYAR  PCT_TOTAL  PCT_TOTAL2  PCT_UGYNOK
---------  --  --------  ---------  ----------  ----------
      200   1  78000000       20.2        20.2        45.9
      200   3  92000000       23.8        23.8        54.1
      200   8    (null)     (null)      (null)      (null)
      201   2  48000000       12.4        12.4          48
      201   5  52000000       13.5        13.5          52
      202   4  32000000        8.3         8.3        27.6
      202   6  52000000       13.5        13.5        44.8
      202   7  32000000        8.3         8.3        27.6
```

`RATIO_TO_REPORT` accepts only `PARTITION BY` (no `ORDER BY`). It returns NULL when the total is 0; the division form raises ORA-01476, so use `NULLIF(SUM(x) OVER (), 0)`.

### Row access: LAG, LEAD, FIRST_VALUE, LAST_VALUE, NTH_VALUE

`LAG(expr [, offset = 1 [, default = NULL]]) OVER ([PARTITION BY …] ORDER BY …)`: value from `offset` rows before; `LEAD`: after. The default applies only when no such row exists, not when the found value is NULL.

```sql
-- @tag:lag-lead  difference from previous row
SELECT ugynok_id, id, iranyar
      ,LAG(iranyar)            OVER (PARTITION BY ugynok_id ORDER BY hatarido) AS elozo
      ,LAG(iranyar, 1, 0)      OVER (PARTITION BY ugynok_id ORDER BY hatarido) AS elozo_def
      ,LEAD(id, 2, -1)         OVER (PARTITION BY ugynok_id ORDER BY hatarido) AS lead2
      ,iranyar - LAG(iranyar)  OVER (PARTITION BY ugynok_id ORDER BY hatarido) AS valtozas
FROM   megbizas
ORDER BY ugynok_id, hatarido;
```

```text
UGYNOK_ID  ID   IRANYAR     ELOZO  ELOZO_DEF  LEAD2   VALTOZAS
---------  --  --------  --------  ---------  -----  ---------
      200   1  78000000    (null)          0      8     (null)
      200   3  92000000  78000000   78000000     -1   14000000
      200   8    (null)  92000000   92000000     -1     (null)
      201   2  48000000    (null)          0     -1     (null)
      201   5  52000000  48000000   48000000     -1    4000000
      202   4  32000000    (null)          0      7     (null)
      202   6  52000000  32000000   32000000     -1   20000000
      202   7  32000000  52000000   52000000     -1  -20000000
```

**LAST_VALUE trap.** The default frame ends at the current row, so `LAST_VALUE` returns the current row's own value (or its last peer's). Extend the frame, or use `FIRST_VALUE` with reversed order. `NTH_VALUE` has the same problem: NULL until the frame reaches row n.

```sql
-- @tag:first-last-value
SELECT ugynok_id, id
      ,FIRST_VALUE(id)  OVER (PARTITION BY ugynok_id ORDER BY hatarido)      AS elso
      ,LAST_VALUE(id)   OVER (PARTITION BY ugynok_id ORDER BY hatarido)      AS utolso_rossz
      ,LAST_VALUE(id)   OVER (PARTITION BY ugynok_id ORDER BY hatarido
                              ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS utolso_jo
      ,FIRST_VALUE(id)  OVER (PARTITION BY ugynok_id ORDER BY hatarido DESC) AS utolso_jo2
      ,NTH_VALUE(id, 2) OVER (PARTITION BY ugynok_id ORDER BY hatarido
                              ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS masodik
FROM   megbizas
ORDER BY ugynok_id, hatarido;
```

```text
UGYNOK_ID  ID  ELSO  UTOLSO_ROSSZ  UTOLSO_JO  UTOLSO_JO2  MASODIK
---------  --  ----  ------------  ---------  ----------  -------
      200   1     1             1          8           8        3
      200   3     1             3          8           8        3
      200   8     1             8          8           8        3
      201   2     2             2          5           5        5
      201   5     2             5          5           5        5
      202   4     4             4          7           7        6
      202   6     4             6          7           7        6
      202   7     4             7          7           7        6
```

`IGNORE NULLS` skips NULL values: `LAST_VALUE(x IGNORE NULLS) OVER (ORDER BY d)` carries the last non-NULL value forward (here the default frame is the wanted one). Also valid for `LAG`, `LEAD`, `FIRST_VALUE`, `NTH_VALUE`.

### LISTAGG OVER, KEEP (DENSE_RANK FIRST / LAST)

`LISTAGG … OVER` takes only `PARTITION BY`; the order goes in `WITHIN GROUP`.

`KEEP`: aggregate only the rows ranked first/last by another column. It answers "the id of the most expensive assignment" in a plain `GROUP BY`, without a subquery. The outer aggregate (`MIN`/`MAX`) resolves ties. `KEEP` also accepts `OVER (PARTITION BY …)`.

```sql
-- @tag:listagg-over
SELECT id, ugynok_id
      ,LISTAGG(id, ',') WITHIN GROUP (ORDER BY id) OVER (PARTITION BY ugynok_id) AS ugynok_osszes
FROM   megbizas
WHERE  ugynok_id IN (200, 201)
ORDER BY id;

-- @tag:keep-dense-rank
SELECT ugynok_id
      ,MAX(iranyar)                                                         AS max_ar
      ,MIN(id) KEEP (DENSE_RANK FIRST ORDER BY iranyar DESC NULLS LAST)     AS legdragabb_id
      ,MIN(id) KEEP (DENSE_RANK LAST  ORDER BY hatarido)                    AS legkesobbi_id
      ,MAX(statusz) KEEP (DENSE_RANK LAST ORDER BY hatarido)                AS legkesobbi_statusz
FROM   megbizas
GROUP BY ugynok_id
ORDER BY ugynok_id;
```

```text
ID  UGYNOK_ID  UGYNOK_OSSZES
--  ---------  -------------
 1        200  1,3,8
 2        201  2,5
 3        200  1,3,8
 5        201  2,5
 8        200  1,3,8

UGYNOK_ID    MAX_AR  LEGDRAGABB_ID  LEGKESOBBI_ID  LEGKESOBBI_STATUSZ
---------  --------  -------------  -------------  ------------------
      200  92000000              3              8  TERVEZETT
      201  52000000              5              5  TERVEZETT
      202  52000000              6              7  TERVEZETT
```

### Patterns

**Top-N per group / latest row per group.** Number the rows inside, filter outside.

```sql
-- @tag:top-n-per-group  2 most expensive per agent
SELECT ugynok_id, id, iranyar, rn
FROM  (SELECT m.*
             ,ROW_NUMBER() OVER (PARTITION BY m.ugynok_id
                                 ORDER BY m.iranyar DESC NULLS LAST, m.id) AS rn
       FROM   megbizas m)
WHERE  rn <= 2
ORDER BY ugynok_id, rn;

-- @tag:latest-per-group
SELECT ugynok_id, id, hatarido
FROM  (SELECT m.*, ROW_NUMBER() OVER (PARTITION BY m.ugynok_id ORDER BY m.hatarido DESC, m.id DESC) AS rn
       FROM   megbizas m)
WHERE  rn = 1
ORDER BY ugynok_id;
```

```text
UGYNOK_ID  ID   IRANYAR  RN
---------  --  --------  --
      200   3  92000000   1
      200   1  78000000   2
      201   5  52000000   1
      201   2  48000000   2
      202   6  52000000   1
      202   4  32000000   2

UGYNOK_ID  ID  HATARIDO
---------  --  ----------
      200   8  2027-06-15
      201   5  2027-05-01
      202   7  2027-03-20
```

`ROW_NUMBER` = exactly N rows; `RANK` = N plus ties at the border; `DENSE_RANK` = rows with the N highest distinct values.

**Dedup.** Partition by the columns that define "same", keep `rn = 1`.

```sql
-- @tag:dedup
CREATE TABLE megbizas_imp AS
SELECT * FROM megbizas UNION ALL SELECT * FROM megbizas WHERE id <= 2;     -- 10 rows, 2 duplicates

DELETE FROM megbizas_imp
WHERE  rowid IN (SELECT rid
                 FROM  (SELECT rowid AS rid
                              ,ROW_NUMBER() OVER (PARTITION BY ingatlan_id, ugynok_id ORDER BY id) AS rn
                        FROM   megbizas_imp)
                 WHERE  rn > 1);
```

```text
2 rows deleted.
```

**Gaps and islands.** For consecutive dates, `date - ROW_NUMBER()` is constant; the constant identifies the island.

```sql
-- @tag:gaps-islands
WITH munkanap AS (SELECT DATE '2027-01-04' AS nap FROM dual UNION ALL
                  SELECT DATE '2027-01-05' FROM dual UNION ALL
                  SELECT DATE '2027-01-06' FROM dual UNION ALL
                  SELECT DATE '2027-01-09' FROM dual UNION ALL
                  SELECT DATE '2027-01-10' FROM dual)
SELECT MIN(nap) AS tol, MAX(nap) AS ig, COUNT(*) AS napok
FROM  (SELECT nap, nap - ROW_NUMBER() OVER (ORDER BY nap) AS sziget FROM munkanap)
GROUP BY sziget
ORDER BY tol;
```

```text
TOL         IG          NAPOK
----------  ----------  -----
2027-01-04  2027-01-06      3
2027-01-09  2027-01-10      2
```

```text
 nap          rn   nap - rn
 2027-01-04    1   2027-01-03  \
 2027-01-05    2   2027-01-03   > island 1        Dates must be unique (else DISTINCT first)
 2027-01-06    3   2027-01-03  /                  and without time part (TRUNC).
 2027-01-09    4   2027-01-05  \  island 2        Several subjects: PARTITION BY subject,
 2027-01-10    5   2027-01-05  /                  GROUP BY subject, sziget.
```

Further patterns above: running total (`@tag:running-total`), difference from previous row (`@tag:lag-lead`), percent of group total (`@tag:ratio-to-report`).

**Analytic after GROUP BY.** Analytics run on the grouped rows, so an aggregate may be nested in an analytic.

```sql
-- @tag:analytic-group-by  group total, grand total, share, rank in one query
SELECT ugynok_id
      ,SUM(iranyar)                                                 AS ossz
      ,SUM(SUM(iranyar)) OVER ()                                    AS mindossz
      ,ROUND(100 * SUM(iranyar) / SUM(SUM(iranyar)) OVER (), 1)     AS pct
      ,RANK() OVER (ORDER BY SUM(iranyar) DESC)                     AS helyezes
FROM   megbizas
GROUP BY ugynok_id
ORDER BY helyezes;
```

```text
UGYNOK_ID       OSSZ   MINDOSSZ   PCT  HELYEZES
---------  ---------  ---------  ----  --------
      200  170000000  386000000    44         1
      202  116000000  386000000  30.1         2
      201  100000000  386000000  25.9         3
```

### Analytic over an outer join

The NULL-extended row takes part in the window: `COUNT(*)` counts it, `COUNT(m.id)` does not, `SUM` of only NULLs is NULL.

```sql
-- @tag:analytic-outer-join
SELECT u.id AS ugynok_id, u.szakterulet, m.id AS megb_id
      ,COUNT(*)               OVER (PARTITION BY u.id)          AS cnt_star
      ,COUNT(m.id)            OVER (PARTITION BY u.id)          AS cnt_id
      ,SUM(m.iranyar)         OVER (PARTITION BY u.szakterulet) AS sum_raw
      ,SUM(NVL(m.iranyar, 0)) OVER (PARTITION BY u.szakterulet) AS sum_nvl
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
WHERE  u.szakterulet <> 'Lakossági'
ORDER BY u.id, m.id;
```

```text
UGYNOK_ID  SZAKTERULET  MEGB_ID  CNT_STAR  CNT_ID    SUM_RAW    SUM_NVL
---------  -----------  -------  --------  ------  ---------  ---------
      201  Üzleti             2         2       2  100000000  100000000
      201  Üzleti             5         2       2  100000000  100000000
      203  Ipari         (null)         1       0     (null)          0
      204  Üzleti        (null)         1       0  100000000  100000000
```

**Worked example: pót ZH task 4, `vw_ugynok_statisztika`.** Every agent (also without assignment); name, specialty, helyrajzi szám (`'Nincs ingatlan'`), price (0), total price of the agent's specialty on every row, sequence number per agent by descending price.

```sql
-- @tag:vw-ugynok-statisztika
CREATE OR REPLACE VIEW vw_ugynok_statisztika AS
SELECT u.ugynok_nev
      ,u.szakterulet
      ,NVL(i.helyrajzi_szam, 'Nincs ingatlan')                        AS helyrajzi_szam
      ,NVL(m.iranyar, 0)                                              AS iranyar
      ,SUM(NVL(m.iranyar, 0)) OVER (PARTITION BY u.szakterulet)       AS szakterulet_osszeg
      ,ROW_NUMBER() OVER (PARTITION BY u.id
                          ORDER BY m.iranyar DESC NULLS LAST, m.id)   AS sorszam
FROM   ugynok u
       LEFT JOIN megbizas m ON m.ugynok_id = u.id
       LEFT JOIN ingatlan i ON i.id = m.ingatlan_id;

SELECT * FROM vw_ugynok_statisztika ORDER BY szakterulet, ugynok_nev, sorszam;
```

```text
UGYNOK_NEV      SZAKTERULET  HELYRAJZI_SZAM   IRANYAR  SZAKTERULET_OSSZEG  SORSZAM
--------------  -----------  --------------  --------  ------------------  -------
Horváth Lilla   Ipari        Nincs ingatlan         0                   0        1
Kovács Gergely  Lakossági    310/4           92000000           286000000        1
Kovács Gergely  Lakossági    1452/3          78000000           286000000        2
Kovács Gergely  Lakossági    77/5                   0           286000000        3
Tóth Barnabás   Lakossági    310/4           52000000           286000000        1
Tóth Barnabás   Lakossági    994/1           32000000           286000000        2
Tóth Barnabás   Lakossági    8820/12         32000000           286000000        3
Szabó Eszter    Üzleti       1452/3          52000000           100000000        1
Szabó Eszter    Üzleti       8820/12         48000000           100000000        2
Varga Kristóf   Üzleti       Nincs ingatlan         0           100000000        1
```

- **Both joins are LEFT.** An inner join to `ingatlan` drops the agents without assignment (their `m.ingatlan_id` is NULL).
- **Partition key `u.id`.** `u.ugynok_nev` merges namesakes. `m.ugynok_id` is NULL for every agent without assignment, and NULLs form one common partition:

```sql
-- @tag:analytic-partition-key  wrong key: 2nd agent without assignment gets 2 instead of 1
SELECT u.ugynok_nev
      ,ROW_NUMBER() OVER (PARTITION BY u.id        ORDER BY m.iranyar DESC NULLS LAST, u.id) AS jo
      ,ROW_NUMBER() OVER (PARTITION BY m.ugynok_id ORDER BY m.iranyar DESC NULLS LAST, u.id) AS rossz
FROM   ugynok u LEFT JOIN megbizas m ON m.ugynok_id = u.id
WHERE  m.id IS NULL
ORDER BY u.id;
```

```text
UGYNOK_NEV     JO  ROSSZ
-------------  --  -----
Horváth Lilla   1      1
Varga Kristóf   1      2
```

- **`NULLS LAST`.** `DESC` defaults to `NULLS FIRST`: without it the unpriced assignment of Kovács Gergely (77/5) would be number 1, before the 92M one. If `iranyar` is NOT NULL it changes nothing (an agent without assignment has a single row), but it is harmless.
- **`m.id` tiebreaker** makes equal prices (Tóth Barnabás, 2 × 32M) numbered the same way on every run.
- Two different partitions in one query are fine; each `OVER` is independent. No `GROUP BY` is needed.
- `ORDER BY` in the view definition is not a guarantee for callers; order in the query that reads the view.

### Rules and pitfalls

- Allowed only in the `SELECT` list and the final `ORDER BY`; in `WHERE`, `GROUP BY` or `HAVING`: ORA-30483. To filter, group or nest it, wrap the query in an inline view or `WITH`. An analytic cannot contain another analytic.
- `WHERE` runs before the analytic: `WHERE statusz = 'AKTIV'` also shrinks the window. To show active rows with the total of all rows, compute inside and filter outside.
- `GROUP BY` runs before the analytic: after grouping only grouped columns and aggregates are available inside `OVER`; `SUM(SUM(x)) OVER ()` is legal.
- `ORDER BY` inside `OVER` does not order the result. Add a query-level `ORDER BY`.
- `ROW_NUMBER` on ties is non-deterministic: add a unique tiebreaker (PK).
- `ORDER BY` in an aggregate's `OVER` silently changes it to a running value: `COUNT(*) OVER (PARTITION BY g ORDER BY d)` is not the group size.
- `DISTINCT` runs after the analytic: `SELECT DISTINCT g, SUM(x) OVER (PARTITION BY g)` works (like `GROUP BY`), but with `ROW_NUMBER()` every row is unique and nothing is removed.
- `COUNT(DISTINCT x) OVER (PARTITION BY g)` is valid; with `ORDER BY` in the same `OVER` it raises ORA-30487.
- `RANGE n PRECEDING` needs exactly one numeric or date ORDER BY column.
- Named windows, `SUM(x) OVER w … WINDOW w AS (PARTITION BY g)`, and `GROUPS` / `EXCLUDE` frames exist only from 21c; on 11g repeat the `OVER` clause.

[↑ back to top](#toc)

<a id="zh1-dictionary"></a>
## 2.9 Data dictionary

```sql
-- @tag:dictionary
SELECT * FROM user_tables;
SELECT * FROM user_tab_columns  WHERE table_name = 'DOG';
SELECT * FROM user_constraints  WHERE table_name = 'DOG';
SELECT * FROM user_cons_columns WHERE table_name = 'DOG';
SELECT * FROM user_indexes;
SELECT * FROM user_views;
SELECT * FROM user_sequences;
SELECT * FROM user_triggers;
SELECT object_name, object_type, status FROM user_objects ORDER BY object_type;  -- status INVALID = compile error
SELECT * FROM user_source WHERE name = 'PKG_RAKTAR' ORDER BY type, line;
SELECT * FROM user_errors;
SELECT * FROM user_scheduler_jobs;
SELECT * FROM user_scheduler_job_run_details ORDER BY log_date DESC;
```

Names in the dictionary are stored in **UPPERCASE**: `WHERE table_name = 'DOG'`, not `'dog'`.

[↑ back to top](#toc)

---

# ZH2 — PL/SQL basics, types, functions, packages

<a id="zh2-block"></a>
## 3.1 Anonymous block, variables, %TYPE

```sql
-- @tag:block
DECLARE
  v_count   NUMBER := 0;
  v_name    VARCHAR2(250);
  c_limit   CONSTANT NUMBER := 100;
  v_ar      bolt_termek.egysegar%TYPE;      -- same type as the column
  v_termek  termek%ROWTYPE;                 -- @tag:rowtype  one whole row
BEGIN
  SELECT COUNT(*) INTO v_count FROM termek;

  SELECT * INTO v_termek FROM termek t WHERE t.id = 9000;

  dbms_output.put_line('Darab: ' || v_count || ', elso: ' || v_termek.megnevezes);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
END;
/
```

Structure: `DECLARE` (optional) → `BEGIN` → `EXCEPTION` (optional) → `END;` then `/`. Assignment is `:=`, comparison is `=`.

[↑ back to top](#toc)

<a id="zh2-control"></a>
## 3.2 Control flow

```sql
-- @tag:if
IF v_count = 0 THEN
  v_result := 'Nincs termek!';
ELSIF v_count = 1 THEN            -- ELSIF, not ELSEIF / ELSE IF
  v_result := 'egy';
ELSE
  v_result := 'tobb';
END IF;

-- @tag:case
v_text := CASE v_statusz
            WHEN 'LEZART' THEN 'kesz'
            WHEN 'TERVEZETT' THEN 'jovobeli'
            ELSE 'egyeb'
          END;

CASE
  WHEN v_keszlet < 10  THEN dbms_output.put_line('keves');
  WHEN v_keszlet < 100 THEN dbms_output.put_line('kozepes');
  ELSE                      dbms_output.put_line('sok');
END CASE;

-- @tag:loop
FOR i IN 1 .. 10 LOOP                 -- REVERSE 1 .. 10 counts down
  dbms_output.put_line(i);
END LOOP;

WHILE v_count < 5 LOOP
  v_count := v_count + 1;
END LOOP;

LOOP
  v_count := v_count - 1;
  EXIT WHEN v_count = 0;              -- CONTINUE WHEN … skips an iteration
END LOOP;
```

`NULL` logic: `x = NULL` is never true — use `IS NULL` / `IS NOT NULL`. `NULL;` is a valid empty statement.

[↑ back to top](#toc)

<a id="zh2-exceptions"></a>
## 3.3 SELECT INTO & exceptions

`SELECT … INTO` must return **exactly one row**. 0 rows → `NO_DATA_FOUND`, 2+ rows → `TOO_MANY_ROWS`. Aggregates without `GROUP BY` (`COUNT(*)`, `MAX`, `LISTAGG`) always return exactly one row, so they never raise `NO_DATA_FOUND`.

```sql
-- @tag:select-into @tag:exception
BEGIN
  SELECT bt.keszlet, bt.egysegar
  INTO   v_keszlet, v_egysegar
  FROM   bolt_termek bt
  WHERE  bt.id = p_bolt_termek_id;

  RETURN v_keszlet * v_egysegar;
EXCEPTION
  WHEN no_data_found THEN
    RETURN -1;
  WHEN too_many_rows THEN
    RETURN -2;
  WHEN OTHERS THEN                    -- must be the LAST handler
    dbms_output.put_line(SQLCODE || ' - ' || SQLERRM);
    RAISE;                            -- re-raise the same error
END;
```

| Predefined exception | ORA code | When |
|---|---|---|
| `NO_DATA_FOUND` | ORA-01403 | `SELECT INTO` found nothing |
| `TOO_MANY_ROWS` | ORA-01422 | `SELECT INTO` found several rows |
| `DUP_VAL_ON_INDEX` | ORA-00001 | PK / UNIQUE violated |
| `ZERO_DIVIDE` | ORA-01476 | division by zero |
| `VALUE_ERROR` | ORA-06502 | conversion / too-small variable |
| `INVALID_NUMBER` | ORA-01722 | `TO_NUMBER('abc')` in SQL |
| `CURSOR_ALREADY_OPEN` | ORA-06511 | `OPEN` on an open cursor |
| `INVALID_CURSOR` | ORA-01001 | `FETCH`/`CLOSE` on a closed cursor |

- `SQLCODE` = error number, `SQLERRM` = message, `dbms_utility.format_error_backtrace` = line where it happened.
- `UPDATE` / `DELETE` hitting 0 rows is **not** an error: check `SQL%ROWCOUNT` or `SQL%NOTFOUND` right after.
- A nested `BEGIN … EXCEPTION … END;` block lets you handle an error locally and keep going.

Custom exceptions are in [4.3](#zh3-error-package).

[↑ back to top](#toc)

<a id="zh2-types"></a>
## 3.4 Object types & constructors

Needs `GRANT CREATE TYPE`. A type has a **spec** and (when it declares methods/constructors) a **body** — each closed with `/`.

```sql
-- @tag:type @tag:constructor
CREATE OR REPLACE TYPE ty_termek_type AS OBJECT
(
  termek_id   NUMBER,
  megnevezes  VARCHAR2(250),

  -- parameterless constructor: same name as the type
  CONSTRUCTOR FUNCTION ty_termek_type RETURN SELF AS RESULT,

  -- optional: member method
  MEMBER FUNCTION to_string RETURN VARCHAR2
);
/

CREATE OR REPLACE TYPE BODY ty_termek_type AS

  CONSTRUCTOR FUNCTION ty_termek_type RETURN SELF AS RESULT IS
  BEGIN
    -- attributes start as NULL; set defaults here if you want
    RETURN;                           -- plain RETURN, no value!
  END;

  MEMBER FUNCTION to_string RETURN VARCHAR2 IS
  BEGIN
    RETURN SELF.termek_id || ' - ' || SELF.megnevezes;
  END;

END;
/
```

Using it:

```sql
-- @tag:type  usage
DECLARE
  v_a ty_termek_type := ty_termek_type();            -- your parameterless constructor
  v_b ty_termek_type := ty_termek_type(9000, 'Tej'); -- built-in attribute constructor (always exists)
BEGIN
  v_a.megnevezes := 'Kenyér';
  dbms_output.put_line(v_b.to_string());
END;
/

-- build an object directly inside a query
SELECT ty_termek_type(t.id, t.megnevezes) FROM termek t WHERE t.id = 9000;
```

- An uninitialised object variable is `NULL` — assigning to its attribute raises `ORA-06530`. Initialise it with a constructor first.
- You cannot `CREATE OR REPLACE` a type that other types/tables depend on; use `DROP TYPE x FORCE;`.

[↑ back to top](#toc)

<a id="zh2-functions"></a>
## 3.5 Functions

```sql
-- @tag:function
CREATE OR REPLACE FUNCTION get_bolt_nev(p_bolt_id IN NUMBER) RETURN VARCHAR2 IS
  v_nev bolt.nev%TYPE;
BEGIN
  SELECT b.nev INTO v_nev FROM bolt b WHERE b.id = p_bolt_id;
  RETURN v_nev;
EXCEPTION
  WHEN no_data_found THEN
    RETURN NULL;
END get_bolt_nev;
/

-- call from SQL
SELECT get_bolt_nev(12300) FROM dual;
-- call from PL/SQL
BEGIN dbms_output.put_line(get_bolt_nev(12300)); END;
/
```

- No length in the signature: `p_nev IN VARCHAR2`, `RETURN VARCHAR2` (never `VARCHAR2(250)`).
- **Every path must `RETURN`**, including each exception handler, otherwise `ORA-06503`.
- Functions called from SQL must not do DML (unless autonomous).

The "count first, then branch" pattern (ZH2 task 3):

```sql
-- @tag:function @tag:listagg  count → branch
SELECT COUNT(*) INTO v_count FROM bolt_termek bt WHERE bt.bolt_id = p_bolt_id;

IF v_count = 0 THEN
  RETURN 'Nincs termek!';
ELSIF v_count > 1 THEN
  SELECT LISTAGG(t.megnevezes, ',') WITHIN GROUP (ORDER BY t.megnevezes)
  INTO   v_result
  FROM   termek t JOIN bolt_termek bt ON bt.termek_id = t.id
  WHERE  bt.bolt_id = p_bolt_id;
ELSE
  SELECT t.megnevezes INTO v_result
  FROM   termek t JOIN bolt_termek bt ON bt.termek_id = t.id
  WHERE  bt.bolt_id = p_bolt_id;
END IF;
RETURN v_result;
```

[↑ back to top](#toc)

<a id="zh2-procedures"></a>
## 3.6 Procedures

```sql
-- @tag:procedure
CREATE OR REPLACE PROCEDURE ar_emeles(
  p_bolt_termek_id IN  NUMBER,
  p_szazalek       IN  NUMBER DEFAULT 10,     -- default value
  p_uj_ar          OUT NUMBER                 -- output parameter
) IS
BEGIN
  UPDATE bolt_termek bt
  SET    bt.egysegar = bt.egysegar * (1 + p_szazalek / 100)
  WHERE  bt.id = p_bolt_termek_id
  RETURNING bt.egysegar INTO p_uj_ar;

  IF SQL%ROWCOUNT = 0 THEN
    dbms_output.put_line('Nincs ilyen rekord: ' || p_bolt_termek_id);
  END IF;
END ar_emeles;
/

-- calling
DECLARE
  v_ar NUMBER;
BEGIN
  ar_emeles(10000, 5, v_ar);                                     -- positional
  ar_emeles(p_bolt_termek_id => 10001, p_uj_ar => v_ar);         -- named
END;
/
EXEC some_proc_without_out_params(1);     -- SQL*Plus shorthand
```

Parameter modes: `IN` (read-only, default), `OUT` (write), `IN OUT` (both). A procedure without parameters is declared and called **without** parentheses.

[↑ back to top](#toc)

<a id="zh2-cursors"></a>
## 3.7 Cursors

A cursor is a handle to the private memory area of one executing SQL statement. Examples in 3.7 and 3.9 use the JEGYIRODA exam tables (`latogato`, `esemeny`, `foglalas`).

### Lifecycle and attributes

```text
 DECLARE            OPEN                    FETCH … INTO                CLOSE
┌──────────┐   ┌────────────────┐   ┌──────────────────────┐   ┌──────────────────┐
│ query is │   │ binds read,    │   │ row found → next row │   │ memory + result  │
│ only text│──►│ query executed,│──►│ no row    → no error,│──►│ set released,    │
│          │   │ result set is  │ ┌►│ INTO vars unchanged  │   │ can be re-OPENed │
└──────────┘   │ fixed (SCN)    │ │ └──────────┬───────────┘   └──────────────────┘
               └────────────────┘ └── LOOP ────┘
```

| Stage | `%ISOPEN` | `%FOUND` | `%NOTFOUND` | `%ROWCOUNT` |
|---|---|---|---|---|
| before `OPEN` | FALSE | ORA-01001 | ORA-01001 | ORA-01001 |
| after `OPEN`, before first `FETCH` | TRUE | **NULL** | **NULL** | 0 |
| after a successful `FETCH` | TRUE | TRUE | FALSE | rows fetched so far |
| after a `FETCH` past the last row | TRUE | FALSE | TRUE | total rows |
| after `CLOSE` | FALSE | ORA-01001 | ORA-01001 | ORA-01001 |

ORA-01001 = `INVALID_CURSOR`. The result set is fixed at `OPEN` (read consistency): later changes, even your own, are not visible to the open cursor. A failed `FETCH` is not an error.

### Implicit cursor (`SQL%…`)

Every DML and `SELECT INTO` runs in an implicit cursor. `SQL%` refers to the **most recent** SQL statement, so copy the value into a variable before running another one (`ROLLBACK` counts too).

```sql
-- @tag:cursor-implicit
DECLARE
  v_db  PLS_INTEGER;
  v_nev esemeny.esemeny_nev%TYPE;
BEGIN
  UPDATE foglalas SET statusz = 'FIZETVE' WHERE statusz = 'UJ';
  v_db := SQL%ROWCOUNT;                                -- save it first
  ROLLBACK;
  dbms_output.put_line('UPDATE: ' || v_db || ', after ROLLBACK: ' || SQL%ROWCOUNT);

  DELETE FROM foglalas WHERE foglalas_id = -1;         -- 0 rows is not an error
  IF SQL%NOTFOUND THEN dbms_output.put_line('DELETE: nincs ilyen foglalas'); END IF;

  SELECT e.esemeny_nev INTO v_nev FROM esemeny e WHERE e.esemeny_id = -1;
EXCEPTION
  WHEN no_data_found THEN                              -- SELECT INTO raises; %NOTFOUND test is too late
    dbms_output.put_line('SELECT INTO: ROWCOUNT=' || SQL%ROWCOUNT);
END;
/
```

```text
UPDATE: 2, after ROLLBACK: 0
DELETE: nincs ilyen foglalas
SELECT INTO: ROWCOUNT=0
```

`SQL%ISOPEN` is always FALSE. For `MERGE`, `SQL%ROWCOUNT` = all merged rows.

### Which form to use

| Form | OPEN/FETCH/CLOSE | Use when | On exception inside the loop |
|---|---|---|---|
| `SELECT … INTO` | automatic | exactly one row expected | nothing to clean up |
| `FOR r IN (SELECT …) LOOP` | automatic | one-off loop | closed automatically |
| `FOR r IN cur LOOP` | automatic | named/parameterised/reused query; "a kurzor kezelését az Oracle végezze" | closed automatically |
| `OPEN / FETCH / CLOSE` | manual | conditional stop, attributes after the loop, `BULK COLLECT … LIMIT` | **stays open** until the variable goes out of scope; close in the handler |
| Package-level cursor, manual | manual | state shared between calls | **stays open for the whole session**, next `OPEN` → ORA-06511 |
| `SYS_REFCURSOR` | manual | dynamic SQL, handing a result set to a caller | stays open; close in the handler |
| `BULK COLLECT INTO` | automatic | need the whole (small) set in memory | nothing to clean up |

### Cursor FOR loop

```sql
-- @tag:cursor-for  explicit cursor, managed by Oracle (preferred)
DECLARE
  CURSOR cur_foglalasok IS
    SELECT f.foglalas_id, f.vegosszeg
    FROM   foglalas f
    WHERE  f.latogato_id = 12500 AND f.statusz <> 'TOROLT'
    ORDER BY f.foglalas_id;
  v_osszeg NUMBER := 0;
BEGIN
  FOR r IN cur_foglalasok LOOP                         -- r is implicitly cur_foglalasok%ROWTYPE
    v_osszeg := v_osszeg + r.vegosszeg;
    dbms_output.put_line(cur_foglalasok%ROWCOUNT || '. ' || r.foglalas_id || ': ' || r.vegosszeg);
  END LOOP;                                            -- 0 rows: body is skipped, no exception
  dbms_output.put_line('Osszesen: ' || v_osszeg);      -- cur%ROWCOUNT here would raise INVALID_CURSOR
END;
/

-- @tag:cursor-for  inline query, no declaration at all; expressions need an alias
BEGIN
  FOR r IN (SELECT e.kategoria, COUNT(*) AS db FROM esemeny e GROUP BY e.kategoria ORDER BY 1) LOOP
    dbms_output.put_line(r.kategoria || ': ' || r.db);
  END LOOP;
END;
/
```

```text
1. 1000: 30000
2. 1001: 36000
Osszesen: 66000
Humor: 1
Kiállítás: 1
Koncert: 2
Színház: 1
```

`r` exists only inside the loop and does not need declaring. Do not `OPEN`/`FETCH`/`CLOSE` the cursor of a FOR loop. To stop early use `EXIT WHEN …;` (still closes it).

### Parameterised cursor, `%ROWTYPE`, master-detail

```sql
-- @tag:cursor-param @tag:cursor-nested  outer loop feeds the inner cursor's parameter
DECLARE
  CURSOR cur_esemenyek IS
    SELECT e.esemeny_id, e.esemeny_nev FROM esemeny e WHERE e.kategoria = 'Koncert' ORDER BY 1;

  CURSOR cur_foglalasok(cp_esemeny_id esemeny.esemeny_id%TYPE,
                        cp_statusz    foglalas.statusz%TYPE DEFAULT NULL) IS   -- type without size
    SELECT l.nev, f.darabszam, f.statusz
    FROM   foglalas f JOIN latogato l ON l.latogato_id = f.latogato_id
    WHERE  f.esemeny_id = cp_esemeny_id
    AND    (cp_statusz IS NULL OR f.statusz = cp_statusz)
    ORDER BY l.nev;

  v_sor cur_foglalasok%ROWTYPE;                        -- record with nev, darabszam, statusz
BEGIN
  FOR r_e IN cur_esemenyek LOOP
    dbms_output.put_line(r_e.esemeny_nev);
    FOR r_f IN cur_foglalasok(r_e.esemeny_id) LOOP     -- default used for cp_statusz
      dbms_output.put_line('  - ' || r_f.nev || ' x' || r_f.darabszam || ' ' || r_f.statusz);
    END LOOP;
  END LOOP;

  OPEN cur_foglalasok(cp_esemeny_id => 2000, cp_statusz => 'UJ');   -- manual form, named notation
  FETCH cur_foglalasok INTO v_sor;
  CLOSE cur_foglalasok;
  dbms_output.put_line('Elso UJ: ' || v_sor.nev);
END;
/
```

```text
Tavaszi Szimfónia
  - Kovács Anna x2 UJ
  - Nagy Péter x1 UJ
Jazz Est
  - Kovács Anna x3 FIZETVE
Elso UJ: Kovács Anna
```

Name cursor parameters differently from the columns (`cp_`): inside the query a column name wins over a parameter with the same name, so `WHERE esemeny_id = esemeny_id` is always true.

`FETCH` target options: one variable per column, `cur%ROWTYPE`, `table%ROWTYPE` (only if `SELECT *` or same column order), or an own `TYPE ty_sor IS RECORD (nev latogato.nev%TYPE, db NUMBER);`.

### Cursor in a package spec (`RETURN` clause)

```sql
-- @tag:cursor-package  spec shows only the row type, the query is hidden in the body
CREATE OR REPLACE PACKAGE pkg_kurzor AS
  TYPE ty_sor IS RECORD (nev latogato.nev%TYPE, osszeg NUMBER);
  CURSOR cur_koltesek(cp_min NUMBER DEFAULT 0) RETURN ty_sor;     -- or RETURN foglalas%ROWTYPE
END pkg_kurzor;
/
CREATE OR REPLACE PACKAGE BODY pkg_kurzor AS
  CURSOR cur_koltesek(cp_min NUMBER DEFAULT 0) RETURN ty_sor IS
    SELECT l.nev, SUM(f.vegosszeg)
    FROM   latogato l JOIN foglalas f ON f.latogato_id = l.latogato_id
    WHERE  f.statusz <> 'TOROLT'
    GROUP BY l.nev
    HAVING SUM(f.vegosszeg) >= cp_min
    ORDER BY l.nev;
END pkg_kurzor;
/
BEGIN
  FOR r IN pkg_kurzor.cur_koltesek(20000) LOOP
    dbms_output.put_line(r.nev || ': ' || r.osszeg);
  END LOOP;
END;
/
```

```text
Kovács Anna: 66000
Varga Réka: 34000
```

### Manual loop and the classic bugs

```sql
-- @tag:cursor-manual  LOOP form: FETCH → EXIT → process
DECLARE
  CURSOR cur IS SELECT l.latogato_id, l.nev FROM latogato l ORDER BY l.nev;
  v_row cur%ROWTYPE;
BEGIN
  OPEN cur;
  LOOP
    FETCH cur INTO v_row;
    EXIT WHEN cur%NOTFOUND;                            -- right after FETCH
    dbms_output.put_line(v_row.nev);
  END LOOP;
  dbms_output.put_line('Sorok: ' || cur%ROWCOUNT);     -- before CLOSE
  CLOSE cur;
EXCEPTION
  WHEN OTHERS THEN
    IF cur%ISOPEN THEN CLOSE cur; END IF;              -- always release it
    RAISE;
END;
/

-- @tag:cursor-while  WHILE form: priming FETCH before the loop, next FETCH as the LAST statement
DECLARE
  CURSOR cur IS SELECT e.esemeny_nev FROM esemeny e WHERE e.szabad_hely > 0 ORDER BY 1;
  v_nev esemeny.esemeny_nev%TYPE;
BEGIN
  OPEN cur;
  FETCH cur INTO v_nev;
  WHILE cur%FOUND LOOP
    dbms_output.put_line(v_nev);
    FETCH cur INTO v_nev;
  END LOOP;
  CLOSE cur;
END;
/
```

| Bug | Effect |
|---|---|
| processing between `FETCH` and `EXIT WHEN cur%NOTFOUND` | last row processed twice (a failed `FETCH` leaves the variables unchanged) |
| `EXIT WHEN cur%NOTFOUND` before the first `FETCH` | condition is NULL → no exit; from the 2nd round on it tests the previous fetch → last row twice |
| `WHILE cur%FOUND` without a priming `FETCH` | NULL → loop body never runs |
| `WHILE cur%FOUND` without `FETCH` at the end of the body | infinite loop |
| `RETURN` / exception between `OPEN` and `CLOSE` | package-level cursor stays open → ORA-06511 at the next call |
| `EXIT WHEN cur%NOTFOUND` with `BULK COLLECT … LIMIT` | last partial batch lost (see below) |

### FOR UPDATE and WHERE CURRENT OF

`FOR UPDATE` locks **all** rows of the result set at `OPEN`, not row by row at `FETCH`. Locks last until `COMMIT` / `ROLLBACK`; `CLOSE` does not release them.

| Clause | If a row is locked by another session |
|---|---|
| `FOR UPDATE` | waits without limit |
| `FOR UPDATE NOWAIT` | ORA-00054 immediately |
| `FOR UPDATE WAIT 5` | ORA-30006 after 5 seconds (23ai: ORA-00054) |
| `FOR UPDATE SKIP LOCKED` | row silently left out of the result |
| `FOR UPDATE OF f.statusz` | in a join: only the table owning the column (`foglalas`) is locked |

```sql
-- @tag:cursor-for-update @tag:where-current-of
DECLARE
  CURSOR cur_uj IS
    SELECT f.foglalas_id, f.vegosszeg, l.tagsag_kod
    FROM   foglalas f JOIN latogato l ON l.latogato_id = f.latogato_id
    WHERE  f.statusz = 'UJ'
    ORDER BY f.foglalas_id
    FOR UPDATE OF f.vegosszeg NOWAIT;                  -- latogato rows stay unlocked
BEGIN
  FOR r IN cur_uj LOOP
    IF r.tagsag_kod = 'V' THEN
      UPDATE foglalas SET vegosszeg = r.vegosszeg * 0.9
      WHERE  CURRENT OF cur_uj;                        -- the row just fetched, by ROWID
      dbms_output.put_line(r.foglalas_id || ' modositva: ' || SQL%ROWCOUNT);
    END IF;
  END LOOP;
  ROLLBACK;                                            -- demo only; COMMIT belongs after the loop
END;
/
```

```text
1000 modositva: 1
```

- `WHERE CURRENT OF` needs a `FOR UPDATE` cursor, works only on the locked table (else ORA-01410) and not with a `SYS_REFCURSOR` (PLS-00413).
- `FOR UPDATE` is not allowed with `DISTINCT`, `GROUP BY`, aggregates or set operators (ORA-01786).
- `COMMIT` or `ROLLBACK` inside the loop releases the locks and invalidates the cursor → next `FETCH` raises **ORA-01002**:

```sql
-- @tag:cursor-for-update  fetch across commit
BEGIN
  FOR r IN (SELECT foglalas_id FROM foglalas ORDER BY 1 FOR UPDATE) LOOP
    dbms_output.put_line('feldolgozva: ' || r.foglalas_id);
    COMMIT;                                            -- WRONG: move it after END LOOP
  END LOOP;
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line(SQLERRM);
END;
/
```

```text
feldolgozva: 1000
ORA-01002: fetch out of sequence
```

### REF CURSOR

A cursor **variable**: the query is attached at `OPEN … FOR`, and the open result set can be passed between subprograms and to the client.

| | `SYS_REFCURSOR` (weak) | `TYPE t IS REF CURSOR RETURN x%ROWTYPE` (strong) |
|---|---|---|
| Declaration needed | no, predefined | yes, in a package or block |
| Query shape | any | must match the `RETURN` type, checked at compile time |
| `OPEN FOR 'string'` | yes | no (PLS-00455) |
| Cursor FOR loop, `WHERE CURRENT OF` | no (fetch manually) | no |

```sql
-- @tag:ref-cursor  producer: OUT param (static) and function return (dynamic)
CREATE OR REPLACE PACKAGE pkg_refcur AS
  TYPE ty_esemeny_cur IS REF CURSOR RETURN esemeny%ROWTYPE;
  PROCEDURE get_esemenyek(p_kategoria IN VARCHAR2, p_cur OUT ty_esemeny_cur);
  FUNCTION  get_foglalasok(p_statusz IN VARCHAR2) RETURN SYS_REFCURSOR;
END pkg_refcur;
/
CREATE OR REPLACE PACKAGE BODY pkg_refcur AS
  PROCEDURE get_esemenyek(p_kategoria IN VARCHAR2, p_cur OUT ty_esemeny_cur) IS
  BEGIN
    OPEN p_cur FOR SELECT * FROM esemeny e WHERE e.kategoria = p_kategoria ORDER BY e.esemeny_id;
  END;                                                 -- do NOT close: the caller fetches

  FUNCTION get_foglalasok(p_statusz IN VARCHAR2) RETURN SYS_REFCURSOR IS
    v_cur SYS_REFCURSOR;
  BEGIN
    OPEN v_cur FOR 'SELECT f.foglalas_id, f.vegosszeg FROM foglalas f
                    WHERE f.statusz = :b_statusz ORDER BY 1' USING p_statusz;
    RETURN v_cur;
  END;
END pkg_refcur;
/

-- @tag:ref-cursor  consumer: fetches and closes
DECLARE
  v_ecur pkg_refcur.ty_esemeny_cur;
  v_e    esemeny%ROWTYPE;
  v_fcur SYS_REFCURSOR;
  v_id   foglalas.foglalas_id%TYPE;
  v_ossz foglalas.vegosszeg%TYPE;
BEGIN
  pkg_refcur.get_esemenyek('Koncert', v_ecur);
  LOOP
    FETCH v_ecur INTO v_e;
    EXIT WHEN v_ecur%NOTFOUND;
    dbms_output.put_line(v_e.esemeny_nev || ' - ' || v_e.jegy_ar);
  END LOOP;
  CLOSE v_ecur;

  v_fcur := pkg_refcur.get_foglalasok('FIZETVE');
  LOOP
    FETCH v_fcur INTO v_id, v_ossz;                    -- count and types must match the SELECT list
    EXIT WHEN v_fcur%NOTFOUND;
    dbms_output.put_line(v_id || ' - ' || v_ossz);
  END LOOP;
  CLOSE v_fcur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_ecur%ISOPEN THEN CLOSE v_ecur; END IF;        -- safe even if it was never opened
    IF v_fcur%ISOPEN THEN CLOSE v_fcur; END IF;
    RAISE;
END;
/
```

```text
Tavaszi Szimfónia - 15000
Jazz Est - 12000
1001 - 36000
1004 - 34000
```

SQL*Plus / SQL Developer display: `VARIABLE rc REFCURSOR`, `EXEC :rc := pkg_refcur.get_foglalasok('UJ')`, `PRINT rc`. Wrong `FETCH` column list → ORA-06504 / ORA-00932.

### BULK COLLECT and FORALL

```sql
-- @tag:bulk-collect @tag:bulk-limit
DECLARE
  TYPE ty_foglalas_tab IS TABLE OF foglalas%ROWTYPE;
  v_tab ty_foglalas_tab;
  CURSOR cur IS SELECT * FROM foglalas ORDER BY foglalas_id;
BEGIN
  SELECT * BULK COLLECT INTO v_tab FROM foglalas WHERE statusz = 'NINCS ILYEN';
  dbms_output.put_line('Teljes halmaz, 0 sor: COUNT=' || v_tab.COUNT);     -- no NO_DATA_FOUND

  OPEN cur;
  LOOP
    FETCH cur BULK COLLECT INTO v_tab LIMIT 4;         -- replaces the content of v_tab each time
    EXIT WHEN v_tab.COUNT = 0;                         -- correct; NOT cur%NOTFOUND
    dbms_output.put_line('Koteg: ' || v_tab.COUNT || CASE WHEN cur%NOTFOUND THEN ' (NOTFOUND=TRUE)' END);
    FOR i IN 1 .. v_tab.COUNT LOOP                     -- 1 .. COUNT, not FIRST .. LAST (NULL if empty)
      NULL;
    END LOOP;
  END LOOP;
  CLOSE cur;
END;
/
```

```text
Teljes halmaz, 0 sor: COUNT=0
Koteg: 4
Koteg: 2 (NOTFOUND=TRUE)
```

`%NOTFOUND` is already TRUE for a batch smaller than `LIMIT`: exiting on it right after the `FETCH` drops the last 2 rows here.

```sql
-- @tag:forall  one context switch for the whole collection; not a loop, exactly one DML inside
DECLARE
  TYPE ty_id_tab IS TABLE OF NUMBER;
  v_ids ty_id_tab := ty_id_tab(2000, 2001, 9999);
BEGIN
  FORALL i IN 1 .. v_ids.COUNT
    UPDATE foglalas SET statusz = 'LEZART' WHERE esemeny_id = v_ids(i);
  dbms_output.put_line('Osszesen: ' || SQL%ROWCOUNT);
  FOR i IN 1 .. v_ids.COUNT LOOP
    dbms_output.put_line(v_ids(i) || ': ' || SQL%BULK_ROWCOUNT(i));       -- rows per element
  END LOOP;
  ROLLBACK;
END;
/

-- @tag:save-exceptions  continue after failing elements, report them at the end
DECLARE
  TYPE ty_num_tab IS TABLE OF NUMBER;
  v_ids   ty_num_tab := ty_num_tab(2000, 2001, 2002);
  v_arak  ty_num_tab := ty_num_tab(16000, -5, NULL);
  bulk_errors_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(bulk_errors_exc, -24381);
BEGIN
  FORALL i IN 1 .. v_ids.COUNT SAVE EXCEPTIONS
    UPDATE esemeny SET jegy_ar = v_arak(i) WHERE esemeny_id = v_ids(i);
EXCEPTION
  WHEN bulk_errors_exc THEN
    dbms_output.put_line('Sikeres sorok: ' || SQL%ROWCOUNT);
    FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT LOOP
      dbms_output.put_line('elem ' || SQL%BULK_EXCEPTIONS(j).error_index || ': '
        || SQLERRM(-SQL%BULK_EXCEPTIONS(j).error_code));                  -- code is stored positive
    END LOOP;
    ROLLBACK;
END;
/
```

```text
Osszesen: 4
2000: 2
2001: 2
9999: 0
Sikeres sorok: 1
elem 2: ORA-02290: check constraint (.) violated
elem 3: ORA-01407: cannot update () to NULL
```

The bulk error text has no constraint name, only the code. The `FORALL` index may be used only as a collection subscript (PLS-00430). Without `SAVE EXCEPTIONS` the first error stops the `FORALL`; elements already processed stay modified until rollback.

### Filling collections from a cursor

Nested table: initialise with `ty_x()`, then `v.EXTEND; v(v.LAST) := r.nev;` in the loop (without `EXTEND`: ORA-06533).

Exam pattern (pót ZH task 6): explicit cursor → associative array with a **text index** → traversal with `FIRST` / `NEXT` → joined string → `CASE`.

```sql
-- @tag:assoc-array @tag:exam-potzh6
CREATE OR REPLACE PROCEDURE prc_latogato_ertekel(
  p_id        IN  latogato.latogato_id%TYPE,
  p_lista     OUT VARCHAR2,
  p_minosites OUT VARCHAR2)
IS
  CURSOR cur_foglalasok IS
    SELECT f.foglalas_id, e.esemeny_nev
    FROM   foglalas f JOIN esemeny e ON e.esemeny_id = f.esemeny_id
    WHERE  f.latogato_id = p_id;

  TYPE ty_esemeny_tab IS TABLE OF esemeny.esemeny_nev%TYPE INDEX BY VARCHAR2(20);
  v_tab ty_esemeny_tab;                                -- no constructor, no EXTEND
  v_idx VARCHAR2(20);
BEGIN
  FOR r IN cur_foglalasok LOOP
    v_tab(TO_CHAR(r.foglalas_id)) := r.esemeny_nev;    -- assignment creates (or overwrites) the key
  END LOOP;

  v_idx := v_tab.FIRST;                                -- NULL if empty
  WHILE v_idx IS NOT NULL LOOP
    p_lista := p_lista || CASE WHEN p_lista IS NOT NULL THEN ' | ' END || v_tab(v_idx);
    v_idx   := v_tab.NEXT(v_idx);                      -- NULL after the last key
  END LOOP;
  p_lista := NVL(p_lista, '-');

  p_minosites := CASE v_tab.COUNT
                   WHEN 0 THEN 'Nincs foglalás'
                   WHEN 1 THEN 'Kezdő'
                   ELSE 'Tapasztalt'
                 END;
END prc_latogato_ertekel;
/
DECLARE
  v_lista VARCHAR2(4000);
  v_min   VARCHAR2(50);
BEGIN
  FOR r IN (SELECT latogato_id FROM latogato ORDER BY 1) LOOP
    prc_latogato_ertekel(r.latogato_id, v_lista, v_min);
    dbms_output.put_line(r.latogato_id || ': ' || v_lista || ' [' || v_min || ']');
  END LOOP;
END;
/
```

```text
12500: Tavaszi Szimfónia | Jazz Est [Tapasztalt]
12501: Tavaszi Szimfónia | Hamlet [Tapasztalt]
12502: Stand-up Gála [Kezdő]
12503: - [Nincs foglalás]
12504: Hamlet [Kezdő]
```

`FOR i IN 1 .. v_tab.COUNT` does not work on a text index. String keys are traversed in character order (`'1000'` before `'999'`).

[↑ back to top](#toc)

<a id="zh2-packages"></a>
## 3.8 Packages

A package = **specification** (public interface) + **body** (implementation). Anything only in the body is private. The optional `BEGIN` section at the very end of the body is the **initialisation block** — it runs once per session, the first time the package is touched.

```sql
-- @tag:package  specification (fejléc)
CREATE OR REPLACE PACKAGE pkg_demo AS

  gv_alap_keszlet NUMBER;                         -- public package variable
  gc_max          CONSTANT NUMBER := 1000;        -- public constant

  FUNCTION  get_keszlet_ertek(p_bolt_termek_id IN NUMBER) RETURN NUMBER;
  PROCEDURE print_boltok;

END pkg_demo;
/

-- @tag:package  body (törzs)
CREATE OR REPLACE PACKAGE BODY pkg_demo AS

  gv_private_counter NUMBER := 0;                 -- private: not in the spec

  FUNCTION get_keszlet_ertek(p_bolt_termek_id IN NUMBER) RETURN NUMBER IS
    v_ertek NUMBER;
  BEGIN
    SELECT bt.keszlet * bt.egysegar INTO v_ertek
    FROM   bolt_termek bt
    WHERE  bt.id = p_bolt_termek_id;
    RETURN v_ertek;
  EXCEPTION
    WHEN no_data_found THEN RETURN -1;
    WHEN too_many_rows THEN RETURN -2;
  END get_keszlet_ertek;

  PROCEDURE print_boltok IS
  BEGIN
    FOR r IN (SELECT nev FROM bolt ORDER BY nev) LOOP
      dbms_output.put_line(r.nev);
    END LOOP;
  END print_boltok;

-- @tag:package-init  initialisation block: after the last subprogram, no DECLARE, no own END
BEGIN
  gv_alap_keszlet := 100;
END pkg_demo;
/
```

Usage: `pkg_demo.get_keszlet_ertek(10000)`, `pkg_demo.gv_alap_keszlet := 50;`, `EXEC pkg_demo.print_boltok`.

- Signatures in the body must match the spec **exactly** (names, types, modes, defaults).
- Compile the spec first, then the body. `PLS-00323: subprogram is declared in a package specification and must be defined in the package body` = you forgot one or the signature differs.
- Package variables cannot be referenced from plain SQL (`SELECT pkg.gv FROM dual` fails) — expose a getter function.
- A package can be spec-only (constants, exceptions, types) — see the [error package](#zh3-error-package).

[↑ back to top](#toc)

<a id="zh2-collections"></a>
## 3.9 Collections

| | Associative array | Nested table | Varray |
|---|---|---|---|
| Declaration | `TABLE OF x INDEX BY PLS_INTEGER` or `VARCHAR2(n)` | `TABLE OF x` | `VARRAY(10) OF x` |
| Index | any integer (also negative) or string | 1 … n | 1 … n, max. = limit |
| Sparse | yes | dense at first, sparse after `DELETE(i)` | never |
| Initialisation | not needed (empty, never NULL) | constructor `ty_x()` or `BULK COLLECT` | constructor or `BULK COLLECT` |
| Adding an element | `v(key) := …` | `v.EXTEND; v(v.LAST) := …` | `EXTEND`, up to the limit |
| `CREATE TYPE` (schema level) | no | yes | yes |
| Table column / `TABLE()` with a schema type | no / no | yes / yes | yes / yes |
| Typical use | lookup by key, cache | function result list, `BULK COLLECT` | small fixed-size list |

### Methods

| Method | Meaning |
|---|---|
| `COUNT` | number of existing elements |
| `FIRST`, `LAST` | smallest / largest existing index; NULL if empty |
| `NEXT(i)`, `PRIOR(i)` | next / previous existing index, skips gaps; NULL at the end |
| `EXISTS(i)` | TRUE/FALSE; the only method that is safe on an uninitialised (NULL) collection |
| `EXTEND`, `EXTEND(n)`, `EXTEND(n, i)` | add 1 / n NULL elements / n copies of element i (nested table, varray) |
| `TRIM`, `TRIM(n)` | remove from the end (nested table, varray) |
| `DELETE`, `DELETE(i)`, `DELETE(i, j)` | all / one / range; varray supports only `DELETE` |
| `LIMIT` | varray maximum; NULL for the other two |

### Schema-level nested table of objects

```sql
-- @tag:collection  usable in SQL and as a function return type
CREATE OR REPLACE TYPE ty_termek_list AS TABLE OF ty_termek_type;
/

-- @tag:bulk-collect
CREATE OR REPLACE FUNCTION get_termekek RETURN ty_termek_list IS
  v_list ty_termek_list;
BEGIN
  SELECT ty_termek_type(t.id, t.megnevezes)
  BULK COLLECT INTO v_list                  -- never raises NO_DATA_FOUND; empty list instead
  FROM   termek t;
  RETURN v_list;
END;
/

-- query the collection like a table
SELECT * FROM TABLE(get_termekek);

-- looping a collection
DECLARE
  v_list ty_termek_list := get_termekek;
BEGIN
  FOR i IN 1 .. v_list.COUNT LOOP
    dbms_output.put_line(v_list(i).megnevezes);
  END LOOP;
END;
/
```

### Traversal and lookup

```sql
-- @tag:collection-loop  dense: 1 .. COUNT; sparse or text index: FIRST / NEXT
DECLARE
  TYPE ty_szam_tab IS TABLE OF NUMBER;
  v_tab ty_szam_tab := ty_szam_tab(10, 20, 30);
  i     PLS_INTEGER;
BEGIN
  v_tab.DELETE(2);                                     -- gap: reading v_tab(2) raises NO_DATA_FOUND
  i := v_tab.FIRST;
  WHILE i IS NOT NULL LOOP
    dbms_output.put_line(i || ' -> ' || v_tab(i));
    i := v_tab.NEXT(i);
  END LOOP;
  IF NOT v_tab.EXISTS(2) THEN dbms_output.put_line('COUNT=' || v_tab.COUNT || ' LAST=' || v_tab.LAST); END IF;
END;
/
```

```text
1 -> 10
3 -> 30
COUNT=2 LAST=3
```

### Collection exceptions

```sql
-- @tag:collection-exception
DECLARE
  TYPE ty_nt IS TABLE OF NUMBER;
  TYPE ty_va IS VARRAY(2) OF NUMBER;
  TYPE ty_aa IS TABLE OF NUMBER INDEX BY VARCHAR2(10);
  v_null ty_nt;
  v_nt   ty_nt := ty_nt(1, 2);
  v_va   ty_va := ty_va(1, 2);
  v_aa   ty_aa;
  v      NUMBER;
BEGIN
  BEGIN v := v_null.COUNT; EXCEPTION WHEN collection_is_null      THEN dbms_output.put_line(SQLERRM); END;
  BEGIN v := v_nt(3);      EXCEPTION WHEN subscript_beyond_count  THEN dbms_output.put_line(SQLERRM); END;
  BEGIN v := v_nt(-1);     EXCEPTION WHEN subscript_outside_limit THEN dbms_output.put_line(SQLERRM); END;
  BEGIN v_va.EXTEND;       EXCEPTION WHEN subscript_outside_limit THEN dbms_output.put_line(SQLERRM); END;
  BEGIN v := v_aa('x');    EXCEPTION WHEN no_data_found           THEN dbms_output.put_line(SQLERRM); END;
END;
/
```

```text
ORA-06531: Reference to uninitialized collection
ORA-06533: Subscript beyond count
ORA-06532: subscript outside of limit
ORA-06532: subscript outside of limit
ORA-01403: no data found
```

| Exception | Cause | Fix |
|---|---|---|
| `COLLECTION_IS_NULL` | nested table / varray without constructor | `v := ty_x();` |
| `SUBSCRIPT_BEYOND_COUNT` | index > number of elements | `EXTEND` first |
| `SUBSCRIPT_OUTSIDE_LIMIT` | index < 1, or beyond the varray limit | check `LIMIT` |
| `NO_DATA_FOUND` | missing key in an associative array, deleted element | `EXISTS(i)` first |

### TABLE(), MEMBER OF, CAST(MULTISET)

```sql
-- @tag:table-function @tag:multiset  schema-level type required in SQL
CREATE OR REPLACE TYPE ty_szam_list AS TABLE OF NUMBER;
/
DECLARE
  v_ids ty_szam_list := ty_szam_list(12500, 12504);
BEGIN
  FOR r IN (SELECT l.nev FROM latogato l
            WHERE  l.latogato_id IN (SELECT column_value FROM TABLE(v_ids))   -- dynamic IN-list
            ORDER BY 1) LOOP
    dbms_output.put_line(r.nev);
  END LOOP;
  IF 12500 MEMBER OF v_ids THEN dbms_output.put_line('benne van'); END IF;
END;
/

-- subquery result as a collection value in one column
SELECT l.nev,
       CARDINALITY(CAST(MULTISET(SELECT f.foglalas_id FROM foglalas f
                                 WHERE  f.latogato_id = l.latogato_id) AS ty_szam_list)) AS id_db
FROM   latogato l
ORDER BY l.nev;
```

```text
Kovács Anna
Varga Réka
benne van

NEV              ID_DB
--------------- ------
Kovács Anna          2
Nagy Péter           2
Szabó Eszter         1
Tóth Gábor           0
Varga Réka           1
```

The column of a scalar collection is called `column_value`; for a list of objects the attribute names are the columns. Set operators on nested tables: `a MULTISET UNION [DISTINCT] b`, `MULTISET INTERSECT`, `MULTISET EXCEPT`, `SET(a)`.

### Pipelined function

Rows are returned one by one as they are produced; the list is never built in memory.

```sql
-- @tag:pipelined
CREATE OR REPLACE FUNCTION get_termekek_pipe(p_min_id NUMBER) RETURN ty_termek_list PIPELINED IS
BEGIN
  FOR r IN (SELECT t.id, t.megnevezes FROM termek t WHERE t.id >= p_min_id ORDER BY t.id) LOOP
    PIPE ROW (ty_termek_type(r.id, UPPER(r.megnevezes)));
  END LOOP;
  RETURN;                                              -- no expression
END;
/
SELECT * FROM TABLE(get_termekek_pipe(9001));
```

```text
        ID MEGNEVEZES
---------- ---------------
      9001 FOGÓ
```

Callable only from SQL (`TABLE(…)`), not by assignment (PLS-00653).

[↑ back to top](#toc)

---

# ZH3 — sequences, triggers, errors, locking, dynamic SQL, jobs

<a id="zh3-sequences"></a>
## 4.1 Sequences & auto-filled IDs

```sql
-- @tag:sequence
CREATE SEQUENCE brigad_seq START WITH 13500 INCREMENT BY 1 NOCACHE;

SELECT brigad_seq.NEXTVAL FROM dual;   -- consumes a value!
SELECT brigad_seq.CURRVAL FROM dual;   -- last value in THIS session (only after a NEXTVAL)
DROP SEQUENCE brigad_seq;
```

Three ways to make the ID fill itself ("ne kelljen azonosítót kézzel beszúrni"):

```sql
-- @tag:auto-id  (A) sequence + BEFORE INSERT trigger — the classic; needs CREATE TRIGGER
CREATE OR REPLACE TRIGGER brigad_bi_trg
  BEFORE INSERT ON brigad
  FOR EACH ROW
BEGIN
  IF :new.brigad_id IS NULL THEN
    :new.brigad_id := brigad_seq.NEXTVAL;
  END IF;
END;
/

-- @tag:auto-id  (B) sequence as column DEFAULT — 12c+ ONLY, fails on 11g (ORA-00984); use (A) in class
ALTER TABLE brigad MODIFY (brigad_id DEFAULT brigad_seq.NEXTVAL);

-- @tag:auto-id  (C) identity column — 12c+ ONLY, not on 11g
CREATE TABLE pelda (
  id  NUMBER GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH 1) PRIMARY KEY,
  nev VARCHAR2(50)
);
```

Notes:

- An existing column cannot be converted into an identity column, so for init-script tables use (A) or (B).
- Testing with `SELECT seq.NEXTVAL FROM dual` **burns a value** — the first inserted ID will then be off by one. If that happens: `DROP SEQUENCE` and create it again before running the insert script.
- On some Oracle versions, the very first insert into a freshly created, never-used table can consume two sequence values (deferred segment creation), so IDs start one too high. If you see that, drop/recreate the sequence, or delete the rows and re-create the sequence, and check again with `SELECT MIN(id) FROM …`.
- `NOCACHE` avoids gaps after a restart; gaps after `ROLLBACK` are normal — sequences are not transactional.

[↑ back to top](#toc)

<a id="zh3-triggers"></a>
## 4.2 Triggers

```sql
-- @tag:trigger  row-level trigger maintaining audit columns
CREATE OR REPLACE TRIGGER dog_biu_trg
  BEFORE INSERT OR UPDATE ON dog
  FOR EACH ROW
BEGIN
  IF INSERTING THEN
    :new.created := SYSDATE;
  END IF;
  :new.last_modified := SYSDATE;
END;
/
```

| | `:old` | `:new` |
|---|---|---|
| INSERT | NULL | new values (writable in BEFORE) |
| UPDATE | values before | values after (writable in BEFORE) |
| DELETE | deleted values | NULL |

```sql
-- @tag:history  history / audit table filled by an AFTER trigger
CREATE TABLE projekt_h AS SELECT * FROM projekt WHERE 1 = 0;        -- same columns, no rows
ALTER TABLE projekt_h ADD (dml_flag CHAR(1), mod_user VARCHAR2(100), mod_time DATE);

CREATE OR REPLACE TRIGGER projekt_h_trg
  AFTER INSERT OR UPDATE OR DELETE ON projekt
  FOR EACH ROW
BEGIN
  IF DELETING THEN
    INSERT INTO projekt_h (projekt_id, megrendelo_id, munkavegzes_cim, statusz, koltseg, dml_flag, mod_user, mod_time)
    VALUES (:old.projekt_id, :old.megrendelo_id, :old.munkavegzes_cim, :old.statusz, :old.koltseg, 'D', USER, SYSDATE);
  ELSE
    INSERT INTO projekt_h (projekt_id, megrendelo_id, munkavegzes_cim, statusz, koltseg, dml_flag, mod_user, mod_time)
    VALUES (:new.projekt_id, :new.megrendelo_id, :new.munkavegzes_cim, :new.statusz, :new.koltseg,
            CASE WHEN INSERTING THEN 'I' ELSE 'U' END, USER, SYSDATE);
  END IF;
END;
/

-- @tag:trigger  validation trigger with a WHEN clause (no colon before new/old inside WHEN)
CREATE OR REPLACE TRIGGER projekt_koltseg_trg
  BEFORE UPDATE OF koltseg ON projekt
  FOR EACH ROW
  WHEN (new.koltseg < old.koltseg)
BEGIN
  raise_application_error(-20102, 'A koltseg nem csokkenhet!');
END;
/

ALTER TRIGGER projekt_koltseg_trg DISABLE;   -- ENABLE
DROP TRIGGER projekt_koltseg_trg;
```

- Without `FOR EACH ROW` it is a statement-level trigger (fires once, no `:new`/`:old`).
- No `COMMIT`/`ROLLBACK` inside a trigger.
- A row trigger must not query its own table (`ORA-04091` mutating table).

[↑ back to top](#toc)

<a id="zh3-error-package"></a>
## 4.3 Custom error package

One spec-only package holds every application error: the **exception**, its **code** as a constant, and the `PRAGMA EXCEPTION_INIT` binding the two together. No body is needed.

```sql
-- @tag:error-package @tag:exception-init
CREATE OR REPLACE PACKAGE pkg_exception AS

  gc_general_error_code     CONSTANT NUMBER := -20000;
  gc_projekt_not_found_code CONSTANT NUMBER := -20100;
  gc_invalid_koltseg_code   CONSTANT NUMBER := -20101;

  general_error_exc     EXCEPTION;
  PRAGMA EXCEPTION_INIT(general_error_exc, -20000);      -- must be a literal, not the constant

  projekt_not_found_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(projekt_not_found_exc, -20100);

  invalid_koltseg_exc   EXCEPTION;
  PRAGMA EXCEPTION_INIT(invalid_koltseg_exc, -20101);

END pkg_exception;
/
```

- User error codes live in **-20000 … -20999**.
- `PRAGMA EXCEPTION_INIT` also lets you name an unnamed Oracle error, e.g. `ORA-00054` (row locked) or `ORA-02291` (FK parent missing):

```sql
-- @tag:exception-init  naming a built-in ORA error
DECLARE
  resource_busy_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(resource_busy_exc, -54);
BEGIN
  NULL;
EXCEPTION
  WHEN resource_busy_exc THEN dbms_output.put_line('A sor zarolva van.');
END;
/
```

[↑ back to top](#toc)

<a id="zh3-raise"></a>
## 4.4 Raising, logging and re-raising errors

```sql
-- @tag:raise
RAISE pkg_exception.invalid_koltseg_exc;                       -- raise by name (message is empty)
raise_application_error(pkg_exception.gc_invalid_koltseg_code, -- raise by code WITH a message
                        'A koltseg nem pozitiv: ' || p_koltseg);
RAISE;                                                         -- inside a handler: re-raise the current error
```

Both forms are caught by `WHEN pkg_exception.invalid_koltseg_exc` because of the `EXCEPTION_INIT` binding. Prefer `raise_application_error` when the caller should see a text message.

The full handler pattern the ZH3 asks for — *print the error, the parameters and the procedure name, then pass it on*:

```sql
-- @tag:error-log @tag:exception
EXCEPTION
  WHEN no_data_found THEN
    dbms_output.put_line('Hiba: '       || SQLERRM);
    dbms_output.put_line('Eljaras: '    || $$PLSQL_UNIT);          -- name of the compiled unit
    dbms_output.put_line('Parameterek: p_projekt_id=' || p_projekt_id || ', p_koltseg=' || p_koltseg);
    raise_application_error(pkg_exception.gc_projekt_not_found_code,
                            'Projekt nem talalhato: ' || p_projekt_id);

  WHEN pkg_exception.invalid_koltseg_exc THEN
    RAISE;                           -- own error: let it through untouched (else OTHERS would swallow it)

  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line(dbms_utility.format_error_backtrace);
    dbms_output.put_line('Parameterek: p_projekt_id=' || p_projekt_id || ', p_koltseg=' || p_koltseg);
    raise_application_error(pkg_exception.gc_general_error_code,
                            'Varatlan hiba: ' || SQLERRM);
END;
```

Why the middle handler matters: an exception raised in the body lands in the handler section; without a dedicated `WHEN` for your own error, `WHEN OTHERS` converts it into the general -20000 error and the caller never sees -20101.

`raise_application_error(code, msg, TRUE)` keeps the original error on the stack as well.

[↑ back to top](#toc)

<a id="zh3-exc-deep"></a>
## 4.4a Exception handling in depth

Basics: [3.3](#zh2-exceptions), custom error package: [4.3](#zh3-error-package), `RAISE` syntax: [4.4](#zh3-raise). Examples use the JEGYIRODA tables.

### Propagation

```text
 client:  EXEC a          no handler anywhere → ORA- error at the client, changes of THIS call undone
   ▲
   │ propagates
 PROCEDURE a              handler here? ── yes ──► runs, a ends normally, client sees success
   ▲
   │ propagates
 PROCEDURE b
   DECLARE  v NUMBER(1) := 100;   ──── error here ──────► skips b's own handlers, goes to a
   BEGIN
     BEGIN                        inner block
       <error> ───────────────┐
       next statement         │   never executed
     EXCEPTION                ▼
       WHEN x THEN …              matching handler → continue AFTER the inner END;
              └─ error in handler ─► not caught by sibling handlers → goes to the enclosing block
     END;
     continues here
   EXCEPTION
     WHEN OTHERS THEN …           catches what the inner block let through
   END b;
```

| Raised in | First place it can be caught |
|---|---|
| executable part (`BEGIN … EXCEPTION`) | handlers of the same block |
| declaration part (`v NUMBER(1) := 100;`) | **enclosing** block / caller |
| exception handler | **enclosing** block / caller |
| called procedure without a matching handler | the block containing the call |

There is no way back to the failed statement: to continue after it, put it in its own inner block.

### What is rolled back

| Case | Effect on data |
|---|---|
| single DML fails | that statement is undone completely (statement-level rollback), earlier DML stays |
| exception **handled** in PL/SQL | nothing is undone automatically; earlier DML of the procedure stays pending |
| exception **unhandled**, reaches the client | everything done by that top-level call is undone; the transaction and DML from earlier calls stay |

A handler that only prints the error therefore leaves half-finished changes that a later `COMMIT` makes permanent → `ROLLBACK TO` a savepoint (pattern e).

An exception leaving a procedure also means its `OUT` parameters are **not** copied back to the caller (unless `NOCOPY`).

### Scope, shadowing, EXCEPTION_INIT, handler order

```sql
-- @tag:exception-scope  same name in two blocks = two different exceptions
DECLARE
  sajat_exc EXCEPTION;
BEGIN
  DECLARE
    sajat_exc EXCEPTION;                               -- hides the outer one
  BEGIN
    RAISE sajat_exc;                                   -- raises the inner one
  END;
EXCEPTION
  WHEN sajat_exc THEN dbms_output.put_line('kulso sajat_exc');     -- not a match
  WHEN OTHERS    THEN dbms_output.put_line('OTHERS: ' || SQLCODE || ' ' || SQLERRM);
END;
/
```

```text
OTHERS: 1 User-Defined Exception
```

- Declare an exception **once**, in a package spec, if the caller must catch it by name. A locally declared one can be caught outside its block only with `WHEN OTHERS`.
- Two exceptions bound to the same number with `PRAGMA EXCEPTION_INIT` match each other's handlers: matching is by number.
- Do not declare `no_data_found EXCEPTION;` yourself: it hides the predefined one (`STANDARD.no_data_found`).
- `PRAGMA EXCEPTION_INIT(name, code)` must be in the same declaration part as the exception; code is a literal, negative (`-2292`), for `NO_DATA_FOUND` 100.
- Handlers are checked top to bottom, one runs at most. `WHEN a OR b THEN` is allowed. `WHEN OTHERS` must be last (PLS-00370).
- `WHEN OTHERS` is acceptable if it logs/cleans up and ends with `RAISE` / `raise_application_error`, or if the task explicitly asks not to throw. `WHEN OTHERS THEN NULL;` hides every bug.

### What the caller sees

| Statement | `SQLCODE` | `SQLERRM` | Unhandled at the client |
|---|---|---|---|
| `RAISE sajat_exc;` without `EXCEPTION_INIT` | **1** | `User-Defined Exception` | ORA-06510 |
| `RAISE sajat_exc;` with `EXCEPTION_INIT(…, -20001)` | -20001 | `ORA-20001: ` (empty text) | ORA-20001 |
| `raise_application_error(-20001, 'szoveg')` | -20001 | `ORA-20001: szoveg` | ORA-20001: szoveg |
| `RAISE no_data_found;` | **100** | `ORA-01403: no data found` | ORA-01403 |
| `RAISE;` in a handler | original | original | original |
| `raise_application_error(…)` in a handler | new | new text | new; original lost |
| `raise_application_error(…, TRUE)` in a handler | new | new text | new + original below it |

- `RAISE;` is valid only inside a handler (PLS-00367 otherwise).
- `raise_application_error` accepts -20000 … -20999 (else ORA-21000), text max. 2048 bytes.
- `SQLCODE` / `SQLERRM` cannot be used directly in SQL: assign to a variable first (`INSERT … VALUES (SQLERRM)` → ORA-00984). Outside a handler `SQLCODE` = 0.
- `NO_DATA_FOUND` raised inside a function **called from SQL** is swallowed: the function returns NULL without an error.

### SQLERRM vs DBMS_UTILITY

```sql
-- @tag:error-stack @tag:backtrace
CREATE OR REPLACE PROCEDURE prc_c IS
  v NUMBER;
BEGIN
  v := 1 / 0;
END;
/
CREATE OR REPLACE PROCEDURE prc_b(p_mod IN VARCHAR2) IS
BEGIN
  prc_c;
EXCEPTION
  WHEN OTHERS THEN
    CASE p_mod
      WHEN 'RAISE'     THEN RAISE;
      WHEN 'RAE'       THEN raise_application_error(-20010, 'Hiba a B-ben');
      WHEN 'RAE_TRUE'  THEN raise_application_error(-20010, 'Hiba a B-ben', TRUE);
    END CASE;
END;
/
CREATE OR REPLACE PROCEDURE prc_a(p_mod IN VARCHAR2) IS
BEGIN
  prc_b(p_mod);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('##### ' || p_mod);
    dbms_output.put_line('SQLERRM:   ' || SQLERRM);
    dbms_output.put_line('-- stack'     || CHR(10) || dbms_utility.format_error_stack);
    dbms_output.put_line('-- backtrace' || CHR(10) || dbms_utility.format_error_backtrace);
END;
/
BEGIN
  prc_a('RAISE');
  prc_a('RAE');
  prc_a('RAE_TRUE');
END;
/
```

```text
##### RAISE
SQLERRM:   ORA-01476: divisor is equal to zero
-- stack
ORA-01476: divisor is equal to zero
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 7
ORA-06512: at "GUIDE_PLSQL.PRC_C", line 4
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 3

-- backtrace
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 7
ORA-06512: at "GUIDE_PLSQL.PRC_C", line 4
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 3
ORA-06512: at "GUIDE_PLSQL.PRC_A", line 3

##### RAE
SQLERRM:   ORA-20010: Hiba a B-ben
-- stack
ORA-20010: Hiba a B-ben
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 8

-- backtrace
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 8
ORA-06512: at "GUIDE_PLSQL.PRC_A", line 3

##### RAE_TRUE
SQLERRM:   ORA-20010: Hiba a B-ben
-- stack
ORA-20010: Hiba a B-ben
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 9
ORA-01476: divisor is equal to zero
ORA-06512: at "GUIDE_PLSQL.PRC_C", line 4
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 3

-- backtrace
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 9
ORA-06512: at "GUIDE_PLSQL.PRC_C", line 4
ORA-06512: at "GUIDE_PLSQL.PRC_B", line 3
ORA-06512: at "GUIDE_PLSQL.PRC_A", line 3
```

| Function | Content | Use for |
|---|---|---|
| `SQLERRM` | current error text (documented max. 512 bytes) | message to the user |
| `format_error_stack` | all errors on the stack, up to 2000 bytes | log |
| `format_error_backtrace` | unit + line numbers from the point of raise to the handler; no error text | finding the failing line |
| `format_call_stack` | who called whom at this moment, works without an error | tracing |

- `RAE`: the new exception starts at line 8 of `prc_b`; line 4 of `prc_c` is gone, because the original error was replaced on the stack. `TRUE` puts the new error on top and keeps the chain.
- With `RAISE` and `RAE_TRUE` the first line is the re-raise point; the original location is `PRC_C`, line 4. Line numbers count from `CREATE`.
- Safest: print the backtrace in the innermost handler, before any re-raise.

```sql
-- @tag:call-stack
CREATE OR REPLACE PROCEDURE prc_ki_hivott IS
BEGIN
  dbms_output.put_line(dbms_utility.format_call_stack);
END;
/
BEGIN
  prc_ki_hivott;
END;
/
```

```text
----- PL/SQL Call Stack -----
  object      line  object
  handle    number  name
0x201ea0aa8         3  procedure GUIDE_PLSQL.PRC_KI_HIVOTT
0x224ab3308         2  anonymous block
```

### Patterns required by the exams

**(a) "Írd ki és ne dobjon hibát"**: handler assigns every `OUT` parameter, no `RAISE`.

```sql
-- @tag:pattern-swallow
CREATE OR REPLACE PROCEDURE prc_nev(p_id IN NUMBER, p_nev OUT VARCHAR2) IS
BEGIN
  SELECT l.nev INTO p_nev FROM latogato l WHERE l.latogato_id = p_id;
EXCEPTION
  WHEN no_data_found THEN
    dbms_output.put_line('PRC_NEV: nem letezo latogato, p_id=' || p_id);
    p_nev := 'Nem létező látogató';
  WHEN OTHERS THEN
    dbms_output.put_line('PRC_NEV: ' || SQLERRM || ', p_id=' || p_id);
    p_nev := NULL;
END;
/
```

**(b) "Írd ki és dobd tovább az eredeti kivételt"**: bare `RAISE;`, not `raise_application_error`.

```sql
-- @tag:pattern-reraise
CREATE OR REPLACE PROCEDURE prc_ar_modosit(p_id IN NUMBER, p_ar IN NUMBER) IS
BEGIN
  UPDATE esemeny SET jegy_ar = p_ar WHERE esemeny_id = p_id;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('PRC_AR_MODOSIT(p_id=' || p_id || ', p_ar=' || p_ar || ')');
    RAISE;                                             -- SQLCODE and text unchanged for the caller
END;
/
```

**(c) Translate to a custom error**

```sql
-- @tag:pattern-translate
CREATE OR REPLACE PACKAGE pkg_hiba AS
  nem_letezo_esemeny EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_esemeny, -20201);
END pkg_hiba;
/
CREATE OR REPLACE FUNCTION fnc_jegy_ar(p_id IN NUMBER) RETURN NUMBER IS
  v_ar esemeny.jegy_ar%TYPE;
BEGIN
  SELECT e.jegy_ar INTO v_ar FROM esemeny e WHERE e.esemeny_id = p_id;
  RETURN v_ar;
EXCEPTION
  WHEN no_data_found THEN
    raise_application_error(-20201, 'Nem letezo esemeny: ' || p_id);
END;
/

-- caller of (a), (b), (c)
DECLARE
  v_nev VARCHAR2(100);
BEGIN
  prc_nev(1, v_nev);
  dbms_output.put_line('(a) ' || v_nev);
  BEGIN
    prc_ar_modosit(2000, -1);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('(b) a hivo latja: ' || SQLCODE);
  END;
  dbms_output.put_line(fnc_jegy_ar(1));
EXCEPTION
  WHEN pkg_hiba.nem_letezo_esemeny THEN dbms_output.put_line('(c) ' || SQLERRM);
END;
/
```

```text
PRC_NEV: nem letezo latogato, p_id=1
(a) Nem létező látogató
Hiba: ORA-02290: check constraint (GUIDE_PLSQL.ESEMENY_JEGY_AR_CK) violated
PRC_AR_MODOSIT(p_id=2000, p_ar=-1)
(b) a hivo latja: -2290
(c) ORA-20201: Nem letezo esemeny: 1
```

**(d) Continue the loop after a failing row, (e) savepoint per unit of work**

```sql
-- @tag:pattern-continue @tag:savepoint
DECLARE
  v_szabad NUMBER;
BEGIN
  FOR r IN (SELECT f.foglalas_id, f.esemeny_id, f.darabszam
            FROM foglalas f WHERE f.foglalas_id IN (1000, 1004, 1005) ORDER BY 1) LOOP
    BEGIN                                              -- inner block = one row
      SAVEPOINT sp_sor;
      UPDATE foglalas SET statusz = 'LEFOGLALVA' WHERE foglalas_id = r.foglalas_id;
      UPDATE esemeny  SET szabad_hely = szabad_hely - r.darabszam      -- CHECK (szabad_hely >= 0)
      WHERE  esemeny_id = r.esemeny_id;
      dbms_output.put_line(r.foglalas_id || ': OK');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK TO sp_sor;                            -- undoes the first UPDATE too, keeps other rows
        dbms_output.put_line(r.foglalas_id || ': ' || SQLERRM);
    END;                                               -- loop goes on
  END LOOP;
  SELECT COUNT(*) INTO v_szabad FROM foglalas WHERE statusz = 'LEFOGLALVA';
  dbms_output.put_line('Modositott sorok: ' || v_szabad);
  ROLLBACK;                                            -- demo only
END;
/
```

```text
1000: OK
1004: ORA-02290: check constraint (GUIDE_PLSQL.ESEMENY_SZABAD_HELY_CK) violated
1005: ORA-02290: check constraint (GUIDE_PLSQL.ESEMENY_SZABAD_HELY_CK) violated
Modositott sorok: 1
```

`ROLLBACK TO` keeps the transaction open and releases only the locks taken after the savepoint. It is not allowed in a trigger (ORA-04092).

**(f) Log that survives the rollback**

```sql
-- @tag:pattern-log @tag:autonomous-transaction
CREATE TABLE hiba_log (
  idopont      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  eljaras      VARCHAR2(100)  NOT NULL,
  parameterek  VARCHAR2(1000) NOT NULL,
  uzenet       VARCHAR2(4000) NOT NULL
);

CREATE OR REPLACE PROCEDURE prc_hiba_log(
  p_eljaras IN VARCHAR2, p_param IN VARCHAR2, p_uzenet IN VARCHAR2) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO hiba_log (eljaras, parameterek, uzenet)
  VALUES (p_eljaras, p_param, SUBSTR(p_uzenet, 1, 4000));
  COMMIT;                                              -- commits only this INSERT
END;
/
DECLARE
  v_db NUMBER;
BEGIN
  UPDATE esemeny SET szabad_hely = 0;
  UPDATE esemeny SET szabad_hely = -1;
EXCEPTION
  WHEN OTHERS THEN
    prc_hiba_log('DEMO', '-', SQLERRM || CHR(10) || dbms_utility.format_error_backtrace);
    ROLLBACK;
    SELECT COUNT(*) INTO v_db FROM hiba_log;
    dbms_output.put_line('Naplosorok ROLLBACK utan: ' || v_db);
END;
/
```

```text
Naplosorok ROLLBACK utan: 1
```

Without `COMMIT`/`ROLLBACK` at its end the autonomous procedure raises ORA-06519. It cannot see the caller's uncommitted changes and deadlocks (ORA-00060) if it needs a row the caller has locked.

**(g) Resource cleanup**: close in both paths, check before closing.

```sql
-- @tag:pattern-cleanup
DECLARE
  v_ref SYS_REFCURSOR;
  v_dyn INTEGER;
  v_id  NUMBER;

  PROCEDURE takarit IS                                 -- one routine for the normal and the error path
  BEGIN
    IF v_ref%ISOPEN THEN CLOSE v_ref; dbms_output.put_line('ref cursor lezarva'); END IF;
    IF v_dyn IS NOT NULL AND dbms_sql.is_open(v_dyn) THEN
      dbms_sql.close_cursor(v_dyn);
      dbms_output.put_line('dbms_sql kurzor lezarva');
    END IF;
  END;
BEGIN
  OPEN v_ref FOR SELECT foglalas_id FROM foglalas;
  v_dyn := dbms_sql.open_cursor;
  dbms_sql.parse(v_dyn, 'SELECT nincs_ilyen FROM foglalas', dbms_sql.native);
  takarit;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line(SQLERRM);
    takarit;                                           -- unhandled error in here would replace the original
    -- RAISE;
END;
/
```

```text
ORA-00904: "NINCS_ILYEN": invalid identifier
ref cursor lezarva
dbms_sql kurzor lezarva
```

### DML errors

| Name | Code | Raised when |
|---|---|---|
| `DUP_VAL_ON_INDEX` (predefined) | ORA-00001 | PK / UNIQUE violated |
| `EXCEPTION_INIT(…, -2291)` | ORA-02291 | FK: parent key not found (`INSERT`/`UPDATE` child) |
| `EXCEPTION_INIT(…, -2292)` | ORA-02292 | FK: child record found (`DELETE` parent) |
| `EXCEPTION_INIT(…, -2290)` | ORA-02290 | CHECK violated |
| `EXCEPTION_INIT(…, -1400)` | ORA-01400 | NULL into a NOT NULL column (`INSERT`); `UPDATE` → ORA-01407 |
| `EXCEPTION_INIT(…, -12899)` | ORA-12899 | value too long for the column |
| `EXCEPTION_INIT(…, -54)` | ORA-00054 | row / table locked, `NOWAIT` |
| `EXCEPTION_INIT(…, -30006)` | ORA-30006 | `FOR UPDATE WAIT n` expired (23ai: ORA-00054) |

`UPDATE` / `DELETE` with 0 rows, `INSERT … SELECT` with 0 rows and `BULK COLLECT` with 0 rows raise nothing: test `SQL%ROWCOUNT = 0` and raise your own exception.

```sql
-- @tag:exception-init @tag:dml-error
CREATE OR REPLACE PROCEDURE prc_foglalas_teszt(p_latogato_id IN NUMBER, p_db IN NUMBER) IS
  nincs_szulo_exc EXCEPTION;  PRAGMA EXCEPTION_INIT(nincs_szulo_exc, -2291);
  null_ertek_exc  EXCEPTION;  PRAGMA EXCEPTION_INIT(null_ertek_exc,  -1400);
BEGIN
  INSERT INTO foglalas (foglalas_id, latogato_id, esemeny_id, darabszam, vegosszeg, statusz)
  VALUES (1000 + NVL(p_db, 0) * 100, p_latogato_id, 2000, p_db, 15000, 'UJ');
  dbms_output.put_line('OK');
  ROLLBACK;
EXCEPTION
  WHEN dup_val_on_index THEN dbms_output.put_line('mar letezo azonosito');
  WHEN nincs_szulo_exc  THEN dbms_output.put_line('nincs ilyen latogato vagy esemeny');
  WHEN null_ertek_exc   THEN dbms_output.put_line('kotelezo mezo ures');
END;
/
BEGIN
  prc_foglalas_teszt(12500, 0);
  prc_foglalas_teszt(1, 1);
  prc_foglalas_teszt(12500, NULL);
END;
/
```

```text
mar letezo azonosito
nincs ilyen latogato vagy esemeny
kotelezo mezo ures
```

### Exceptions in triggers and package initialisation

An unhandled exception in a trigger aborts the triggering DML (statement-level rollback, including the trigger's own changes). ORA-04088 is added below the original error; `SQLCODE` stays the original.

```sql
-- @tag:trigger-exception
CREATE OR REPLACE TRIGGER latogato_del_trg
BEFORE DELETE ON latogato
FOR EACH ROW
BEGIN
  raise_application_error(-20301, 'Latogato nem torolheto: ' || :OLD.latogato_id);
END;
/
BEGIN
  DELETE FROM latogato WHERE latogato_id = 12503;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('SQLCODE=' || SQLCODE);
    dbms_output.put_line(SQLERRM);
END;
/
DROP TRIGGER latogato_del_trg;
```

```text
SQLCODE=-20301
ORA-20301: Latogato nem torolheto: 12503
ORA-06512: at "GUIDE_PLSQL.LATOGATO_DEL_TRG", line 2
ORA-04088: error during execution of trigger 'GUIDE_PLSQL.LATOGATO_DEL_TRG'
```

The first line alone: `REGEXP_SUBSTR(SQLERRM, '^.*$', 1, 1, 'm')`. A custom exception declared in a package spec can be raised in the trigger and caught by name in the caller.

Package initialisation block (`BEGIN … END pkg;` at the end of the body) runs at the first reference in the session:

- An exception inside the block propagates to the caller of that first reference; handle it in the block's own `EXCEPTION` part.
- An error in a package-level variable initialiser (`gv NUMBER(1) := 100;`) happens before the block: its handler does **not** catch it. Assign risky values inside the block.
- After a failed initialisation the next reference runs it again (observed on 23ai).

[↑ back to top](#toc)

<a id="zh3-locking"></a>
## 4.5 Transactions & row locking

```sql
-- @tag:transaction
COMMIT;
ROLLBACK;
SAVEPOINT sp_before_update;
ROLLBACK TO sp_before_update;
```

"Más tranzakció ne tudja párhuzamosan módosítani a tranzakció végéig" → lock the row with **`SELECT … FOR UPDATE`** as the first statement. The lock is released by `COMMIT` / `ROLLBACK`.

```sql
-- @tag:lock
SELECT p.projekt_id
INTO   v_projekt_id
FROM   projekt p
WHERE  p.projekt_id = p_projekt_id
FOR UPDATE;                 -- waits if someone else holds the row
-- FOR UPDATE NOWAIT;       -- fails immediately with ORA-00054 if locked
-- FOR UPDATE WAIT 5;       -- waits max 5 seconds, then ORA-30006 (23ai: ORA-00054)
-- FOR UPDATE OF p.koltseg; -- in joins: lock only the table owning that column
```

- The `SELECT INTO` doubles as the existence check: no row → `NO_DATA_FOUND`.
- With a cursor: `CURSOR c IS SELECT … FOR UPDATE;` then `UPDATE … WHERE CURRENT OF c;`.
- Testing a lock: run the procedure in session 1 **without commit**, call it for the same row in session 2 — it hangs (or fails with NOWAIT) until session 1 commits.
- Whether the procedure itself commits is a design choice; usually leave `COMMIT` to the caller so the whole operation stays one transaction.

```sql
-- @tag:transaction  autonomous transaction: log something that survives the caller's ROLLBACK
CREATE OR REPLACE PROCEDURE log_error(p_msg IN VARCHAR2) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO error_log (log_time, msg) VALUES (SYSDATE, p_msg);
  COMMIT;                                   -- mandatory before leaving
END;
/
```

[↑ back to top](#toc)

<a id="zh3-dynamic-sql"></a>
## 4.6 Dynamic SQL

The SQL text is a string built at run time. **Values go in through bind variables (`:name`)**, never through `||` concatenation. That is what "a paramétereket ne közvetlen szövegösszefűzéssel égesd bele" means (SQL injection + hard parsing). Examples use the JEGYIRODA tables.

| | `EXECUTE IMMEDIATE` | `OPEN cur FOR … USING` | `DBMS_SQL` |
|---|---|---|---|
| Statement | DDL, DML, PL/SQL block, query | query only | anything |
| Result | `INTO` one row / `BULK COLLECT INTO` all | row-by-row or `LIMIT`; can be passed to a caller | row-by-row, or convert with `to_refcursor` |
| Binding | by **position** | by **position** | by **NAME** (`bind_variable`) |
| Number of binds | fixed at compile time | fixed at compile time | decided at run time |
| Number / types of columns | fixed (`INTO` list) | fixed (`FETCH` list) | run time (`describe_columns`) |
| Cleanup | automatic | `CLOSE` | `dbms_sql.close_cursor` |
| Choose when | default choice | multi-row, result handed over | "NÉV szerinti kötés", optional filters, unknown column list |

### EXECUTE IMMEDIATE

```sql
-- @tag:execute-immediate @tag:bind
DECLARE
  v_db     NUMBER;
  v_ar     esemeny.jegy_ar%TYPE;
  v_ossz   NUMBER := 100;
  v_nev    VARCHAR2(100);
  TYPE ty_nev_tab IS TABLE OF esemeny.esemeny_nev%TYPE;
  v_nevek  ty_nev_tab;
BEGIN
  -- DDL: impossible as static SQL; no binds (ORA-01027); implicit COMMIT before and after
  EXECUTE IMMEDIATE 'CREATE TABLE tmp_dyn (id NUMBER)';
  EXECUTE IMMEDIATE 'DROP TABLE tmp_dyn PURGE';

  -- single-row query: INTO, then USING; 0 rows → NO_DATA_FOUND, 2+ rows → TOO_MANY_ROWS
  EXECUTE IMMEDIATE
    'SELECT COUNT(*) FROM foglalas WHERE statusz = :b_statusz AND vegosszeg > :b_min'
    INTO  v_db
    USING 'FIZETVE', 10000;                            -- matched by POSITION, not by name
  dbms_output.put_line('INTO: ' || v_db);

  -- multi-row query into a collection
  EXECUTE IMMEDIATE 'SELECT esemeny_nev FROM esemeny WHERE kategoria = :b ORDER BY 1'
    BULK COLLECT INTO v_nevek USING 'Koncert';
  dbms_output.put_line('BULK COLLECT: ' || v_nevek.COUNT);

  -- DML + SQL%ROWCOUNT
  EXECUTE IMMEDIATE 'UPDATE foglalas SET statusz = :b1 WHERE statusz = :b2' USING 'FIZETVE', 'UJ';
  dbms_output.put_line('UPDATE: ' || SQL%ROWCOUNT);

  -- RETURNING: placeholder in the text + RETURNING INTO after USING (multi-row: BULK COLLECT INTO)
  EXECUTE IMMEDIATE
    'UPDATE esemeny SET jegy_ar = jegy_ar + :b1 WHERE esemeny_id = :b2 RETURNING jegy_ar INTO :b3'
    USING 500, 2000 RETURNING INTO v_ar;
  dbms_output.put_line('RETURNING: ' || v_ar);
  ROLLBACK;

  -- PL/SQL block: ends with ";", modes IN (default) / OUT / IN OUT; same name twice = ONE bind
  EXECUTE IMMEDIATE
    'BEGIN
       SELECT nev INTO :b_nev FROM latogato WHERE latogato_id = :b_id;
       :b_ossz := :b_ossz + :b_id;
     END;'
    USING OUT v_nev, IN 12500, IN OUT v_ossz;
  dbms_output.put_line('PL/SQL blokk: ' || v_nev || ', ' || v_ossz);
END;
/
```

```text
INTO: 2
BULK COLLECT: 2
UPDATE: 2
RETURNING: 15500
PL/SQL blokk: Kovács Anna, 12600
```

**Positional binding rule**

```text
 SQL statement:   WHERE a = :x AND b = :y OR c = :x      USING v1, v2, v3     3 occurrences → 3 values
                            │         │         │              │   │   │      (names are irrelevant)
                            └─ 1st    └─ 2nd    └─ 3rd         1.  2.  3.

 PL/SQL block:    BEGIN p(:x, :y, :x); END;              USING v1, v2         2 distinct names → 2 values
                                                               x   y          (order of first occurrence)
```

- A literal `NULL` cannot be bound (PLS-00457): use an uninitialised variable.
- Bindable types are SQL types: PL/SQL-only types such as records are not possible; `BOOLEAN` only from 12c into PL/SQL blocks.
- Roles are disabled in definer-rights procedures: DDL from a stored procedure needs the privilege granted directly (`GRANT CREATE TABLE TO …`), else ORA-01031.

### Ref cursor (`OPEN … FOR`)

```sql
-- @tag:dynamic-sql @tag:ref-cursor @tag:bind
DECLARE
  v_sql     VARCHAR2(1000);
  v_cur     SYS_REFCURSOR;
  v_id      projekt.projekt_id%TYPE;
  v_cim     projekt.munkavegzes_cim%TYPE;
  v_koltseg projekt.koltseg%TYPE;
BEGIN
  v_sql := 'SELECT p.projekt_id, p.munkavegzes_cim, p.koltseg
            FROM   projekt p
            WHERE  p.statusz = :b_statusz
            AND    p.koltseg > :b_min_koltseg
            ORDER BY p.projekt_id';

  OPEN v_cur FOR v_sql USING 'FOLYAMATBAN', 10000000;
  LOOP
    FETCH v_cur INTO v_id, v_cim, v_koltseg;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_cim || ' | ' || v_koltseg);
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_cur%ISOPEN THEN                    -- "nyitva maradt erőforrások lezárása"
      CLOSE v_cur;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM);
    RAISE;
END;
/
```

Returning it to the caller: `PROCEDURE get_list(p_cur OUT SYS_REFCURSOR)`, see [3.7](#zh2-cursors).

### Object collection as result

The `SELECT` list contains **one** column: the object constructor. The types must be schema-level.

```sql
-- @tag:object-list
CREATE OR REPLACE TYPE ty_foglalas AS OBJECT (
  foglalas_id NUMBER,
  esemeny_nev VARCHAR2(100),
  kategoria   VARCHAR2(50)
);
/
CREATE OR REPLACE TYPE ty_foglalas_list AS TABLE OF ty_foglalas;
/
DECLARE
  v_list ty_foglalas_list;
BEGIN
  EXECUTE IMMEDIATE
    'SELECT ty_foglalas(f.foglalas_id, e.esemeny_nev, e.kategoria)
     FROM   foglalas f JOIN esemeny e ON e.esemeny_id = f.esemeny_id
     WHERE  e.kategoria = :b_kategoria
     ORDER BY f.foglalas_id'
    BULK COLLECT INTO v_list USING 'Koncert';
  FOR i IN 1 .. v_list.COUNT LOOP
    dbms_output.put_line(v_list(i).foglalas_id || ' ' || v_list(i).esemeny_nev);
  END LOOP;
END;
/
```

```text
1000 Tavaszi Szimfónia
1001 Jazz Est
1002 Tavaszi Szimfónia
```

Selecting plain columns into an object list → ORA-00932.

### Optional filters

"Csak a ténylesegen megadott (nem null) feltételekre szűr" (pót ZH task 8). With `USING` the number of values is fixed in the source, so the text must always contain the same number of placeholders.

```sql
-- @tag:optional-filter @tag:exam-potzh8
CREATE OR REPLACE FUNCTION fnc_kereso(p_technika  IN NUMBER,
                                      p_kategoria IN VARCHAR2,
                                      p_min       IN NUMBER) RETURN ty_foglalas_list IS
  v_sql  VARCHAR2(2000) :=
    'SELECT ty_foglalas(f.foglalas_id, e.esemeny_nev, e.kategoria)
     FROM   foglalas f JOIN esemeny e ON e.esemeny_id = f.esemeny_id
     WHERE  1 = 1';
  v_list ty_foglalas_list;
BEGIN
  IF p_technika = 1 THEN
    -- (1) constant text, every value passed twice
    v_sql := v_sql || ' AND (:b1 IS NULL OR e.kategoria  = :b2)'
                   || ' AND (:b3 IS NULL OR f.vegosszeg >= :b4)';
    EXECUTE IMMEDIATE v_sql BULK COLLECT INTO v_list
      USING p_kategoria, p_kategoria, p_min, p_min;
  ELSE
    -- (2) condition added only when needed; the other branch still consumes the bind
    v_sql := v_sql || CASE WHEN p_kategoria IS NOT NULL
                           THEN ' AND e.kategoria = :b_kategoria'
                           ELSE ' AND (1 = 1 OR :b_kategoria IS NULL)' END;
    v_sql := v_sql || CASE WHEN p_min IS NOT NULL
                           THEN ' AND f.vegosszeg >= :b_min'
                           ELSE ' AND (1 = 1 OR :b_min IS NULL)' END;
    EXECUTE IMMEDIATE v_sql BULK COLLECT INTO v_list
      USING p_kategoria, p_min;                        -- always the same USING list
  END IF;
  RETURN v_list;
END;
/
DECLARE
  PROCEDURE teszt(p_kat VARCHAR2, p_min NUMBER) IS
  BEGIN
    dbms_output.put_line(RPAD(NVL(p_kat, 'null') || ', ' || NVL(TO_CHAR(p_min), 'null'), 18)
      || fnc_kereso(1, p_kat, p_min).COUNT || ' / ' || fnc_kereso(2, p_kat, p_min).COUNT);
  END;
BEGIN
  teszt(NULL, NULL);
  teszt('Koncert', NULL);
  teszt(NULL, 34000);
  teszt('Koncert', 30000);
END;
/
```

```text
null, null        6 / 6
Koncert, null     3 / 3
null, 34000       3 / 3
Koncert, 30000    2 / 2
```

| Technique | + | − |
|---|---|---|
| (1) `(:b IS NULL OR col = :b)` | simplest, constant text; works as static SQL too | values duplicated in `USING`; one plan for all cases, index often not used |
| (2) conditional `WHERE` + always-bind branch | each combination gets its own text and plan; `USING` stays fixed | the dummy branch must not be forgotten (else ORA-01006) |
| (3) `DBMS_SQL`, bind only what was added | no dummy conditions; binding by name | more code, manual cleanup (next section) |
| nested `IF` with 2ⁿ `EXECUTE IMMEDIATE` | – | unmanageable above 2 filters |

`ELSE ' AND :b_kategoria IS NULL'` is an equivalent dummy branch: the value bound there is always NULL.

### DBMS_SQL

```text
 1 open_cursor                          v_cur (INTEGER id)
 2 parse(v_cur, v_sql, native)          syntax check
 3 bind_variable(v_cur, 'name', value)  BY NAME, once per name, only for binds present in the text
       │  then either A or B
       ▼
       ┌── A: row by row ─────────────────────┐        ┌── B: shorter, queries only ──────────┐
       │  4 define_column(v_cur, pos, var)    │        │  4 execute(v_cur)                    │
       │  5 execute(v_cur)                    │        │  5 v_ref := to_refcursor(v_cur)      │
       │  6 fetch_rows(v_cur) ◄───────┐       │        │  6 FETCH v_ref BULK COLLECT INTO …   │
       │      > 0 → column_value(…) ──┘       │        │  7 CLOSE v_ref                       │
       │      = 0 → 7 close_cursor(v_cur)     │        │    (no define_column / column_value) │
       └──────────────────────────────────────┘        └──────────────────────────────────────┘
 error anywhere → handler: IF is_open(v_cur) THEN close_cursor(v_cur);
                          IF v_ref%ISOPEN THEN CLOSE v_ref;
```

| Call | Note |
|---|---|
| `v_cur := dbms_sql.open_cursor;` | returns an INTEGER id |
| `dbms_sql.parse(v_cur, v_sql, dbms_sql.native);` | syntax errors appear here; DDL is executed here |
| `dbms_sql.bind_variable(v_cur, 'b_min', p_min);` | the leading `:` is optional; a name used twice in the text is bound **once** |
| `dbms_sql.define_column(v_cur, 1, v_id);` | VARCHAR2 needs the size: `define_column(v_cur, 2, v_nev, 100)` |
| `v_rows := dbms_sql.execute(v_cur);` | function, the return value must be stored |
| `dbms_sql.fetch_rows(v_cur)` | number of rows fetched: 1 or 0 |
| `dbms_sql.column_value(v_cur, 1, v_id);` | copies the value of the current row |
| `dbms_sql.is_open(v_cur)` | guard for the handler |
| `dbms_sql.close_cursor(v_cur);` | sets `v_cur` to NULL |

**Variant A: `fetch_rows` / `column_value`** (pótpót ZH task 8, extended with optional filters)

```sql
-- @tag:dbms-sql @tag:exam-potpotzh8
CREATE OR REPLACE FUNCTION foglalas_keres(p_kategoria  IN VARCHAR2,
                                          p_min_osszeg IN NUMBER) RETURN ty_foglalas_list IS
  v_sql         VARCHAR2(2000);
  v_cur         INTEGER;
  v_rows        INTEGER;
  v_foglalas_id foglalas.foglalas_id%TYPE;
  v_esemeny_nev esemeny.esemeny_nev%TYPE;
  v_kategoria   esemeny.kategoria%TYPE;
  v_list        ty_foglalas_list := ty_foglalas_list();          -- must be initialised for EXTEND
BEGIN
  v_sql := 'SELECT f.foglalas_id, e.esemeny_nev, e.kategoria
            FROM   foglalas f
            JOIN   esemeny e ON e.esemeny_id = f.esemeny_id
            WHERE  1 = 1';
  IF p_kategoria  IS NOT NULL THEN v_sql := v_sql || ' AND e.kategoria = :b_kategoria';   END IF;
  IF p_min_osszeg IS NOT NULL THEN v_sql := v_sql || ' AND f.vegosszeg >= :b_min_osszeg'; END IF;
  v_sql := v_sql || ' ORDER BY f.foglalas_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_kategoria  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_kategoria',  p_kategoria);  END IF;
  IF p_min_osszeg IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_min_osszeg', p_min_osszeg); END IF;

  dbms_sql.define_column(v_cur, 1, v_foglalas_id);
  dbms_sql.define_column(v_cur, 2, v_esemeny_nev, 100);
  dbms_sql.define_column(v_cur, 3, v_kategoria, 50);

  v_rows := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_foglalas_id);
    dbms_sql.column_value(v_cur, 2, v_esemeny_nev);
    dbms_sql.column_value(v_cur, 3, v_kategoria);
    v_list.EXTEND;
    v_list(v_list.LAST) := ty_foglalas(v_foglalas_id, v_esemeny_nev, v_kategoria);
  END LOOP;

  dbms_sql.close_cursor(v_cur);
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('FOGLALAS_KERES(p_kategoria=' || p_kategoria
                         || ', p_min_osszeg=' || p_min_osszeg || ')');
    IF dbms_sql.is_open(v_cur) THEN dbms_sql.close_cursor(v_cur); END IF;
    RAISE;                                             -- original exception
END foglalas_keres;
/
SELECT * FROM TABLE(foglalas_keres('Koncert', 30000));
```

```text
FOGLALAS_ID ESEMENY_NEV          KATEGORIA
----------- -------------------- ------------
       1000 Tavaszi Szimfónia    Koncert
       1001 Jazz Est             Koncert
```

**Variant B: `to_refcursor` + `BULK COLLECT`** (same signature; shorter)

```sql
-- @tag:dbms-sql @tag:to-refcursor @tag:exam-potpotzh8
CREATE OR REPLACE FUNCTION foglalas_keres2(p_kategoria  IN VARCHAR2,
                                           p_min_osszeg IN NUMBER) RETURN ty_foglalas_list IS
  v_sql  VARCHAR2(2000);
  v_cur  INTEGER;
  v_rows INTEGER;
  v_ref  SYS_REFCURSOR;
  v_list ty_foglalas_list;
BEGIN
  v_sql := 'SELECT ty_foglalas(f.foglalas_id, e.esemeny_nev, e.kategoria)
            FROM   foglalas f
            JOIN   esemeny e ON e.esemeny_id = f.esemeny_id
            WHERE  1 = 1';
  IF p_kategoria  IS NOT NULL THEN v_sql := v_sql || ' AND e.kategoria = :b_kategoria';   END IF;
  IF p_min_osszeg IS NOT NULL THEN v_sql := v_sql || ' AND f.vegosszeg >= :b_min_osszeg'; END IF;
  v_sql := v_sql || ' ORDER BY f.foglalas_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);
  IF p_kategoria  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_kategoria',  p_kategoria);  END IF;
  IF p_min_osszeg IS NOT NULL THEN dbms_sql.bind_variable(v_cur, 'b_min_osszeg', p_min_osszeg); END IF;
  v_rows := dbms_sql.execute(v_cur);                   -- must precede to_refcursor

  v_ref := dbms_sql.to_refcursor(v_cur);               -- v_cur is no longer usable, v_ref owns the cursor
  FETCH v_ref BULK COLLECT INTO v_list;
  CLOSE v_ref;
  RETURN v_list;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('FOGLALAS_KERES2(p_kategoria=' || p_kategoria
                         || ', p_min_osszeg=' || p_min_osszeg || ')');
    IF v_ref%ISOPEN THEN CLOSE v_ref; END IF;                              -- error after the conversion
    IF dbms_sql.is_open(v_cur) THEN dbms_sql.close_cursor(v_cur); END IF;  -- error before it
    RAISE;
END foglalas_keres2;
/
DECLARE
  PROCEDURE teszt(p_kat VARCHAR2, p_min NUMBER) IS
  BEGIN
    dbms_output.put_line(RPAD(NVL(p_kat, 'null') || ', ' || NVL(TO_CHAR(p_min), 'null'), 18)
      || foglalas_keres(p_kat, p_min).COUNT || ' / ' || foglalas_keres2(p_kat, p_min).COUNT);
  END;
BEGIN
  teszt(NULL, NULL);
  teszt('Koncert', NULL);
  teszt(NULL, 34000);
  teszt('Koncert', 30000);
  teszt('Nincs ilyen', 1);                             -- empty list, not NULL, no exception
END;
/
```

```text
null, null        6 / 6
Koncert, null     3 / 3
null, 34000       3 / 3
Koncert, 30000    2 / 2
Nincs ilyen, 1    0 / 0
```

- `is_open(NULL)` returns FALSE, so the handler is safe even if `open_cursor` never ran. Calling other `DBMS_SQL` subprograms with an invalid id raises ORA-29471 and blocks `DBMS_SQL` for the rest of the session: always guard with `is_open`.
- Reverse direction: `dbms_sql.to_cursor_number(v_ref)`, then `describe_columns` for an unknown column list.
- If both filters are mandatory, drop the four `IF`s; everything else is the same.

### What cannot be bound

Only **values** can be bound. Table, column and schema names, `ASC`/`DESC`, operators and the length of an `IN` list cannot.

- `WHERE id IN (:b)` with `'1,2,3'` compares with one string. Use one bind per element, or a collection: `IN (SELECT column_value FROM TABLE(:b_lista))`.
- `ORDER BY :b` with `'jegy_ar'` runs without an error but sorts by a constant.

```sql
-- @tag:whitelist @tag:dbms-assert
CREATE OR REPLACE FUNCTION fnc_rendezett(p_tabla IN VARCHAR2, p_oszlop IN VARCHAR2, p_irany IN VARCHAR2)
  RETURN VARCHAR2 IS
  v_sql    VARCHAR2(1000);
  v_oszlop VARCHAR2(30);
  v_elso   VARCHAR2(100);
BEGIN
  v_oszlop := CASE UPPER(p_oszlop)                     -- whitelist: only own literals reach the text
                WHEN 'AR'    THEN 'jegy_ar'
                WHEN 'DATUM' THEN 'esemeny_datum'
                ELSE 'esemeny_id'
              END;
  v_sql := 'SELECT esemeny_nev FROM ' || dbms_assert.sql_object_name(p_tabla)
        || ' ORDER BY ' || v_oszlop
        || CASE WHEN UPPER(p_irany) = 'DESC' THEN ' DESC' ELSE ' ASC' END;
  EXECUTE IMMEDIATE 'SELECT * FROM (' || v_sql || ') WHERE ROWNUM = 1' INTO v_elso;
  RETURN v_elso;
END;
/
BEGIN
  dbms_output.put_line(fnc_rendezett('esemeny', 'ar', 'desc'));
  dbms_output.put_line(fnc_rendezett('esemeny; DROP TABLE x', 'ar', 'desc'));
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line(SQLERRM);
END;
/
```

```text
Tavaszi Szimfónia
ORA-44002: invalid object name
```

| `dbms_assert.` | Checks / does | Raises |
|---|---|---|
| `simple_sql_name(s)` | single identifier: `foglalas` ok; `a.b`, `1a`, `foglalas f` not | ORA-44003 |
| `qualified_sql_name(s)` | dotted name syntax: `a.b` | ORA-44004 |
| `sql_object_name(s)` | existing object visible to the user | ORA-44002 |
| `schema_name(s)` | existing schema, case-sensitive (uppercase) | ORA-44001 |
| `enquote_name(s)` | `foglalas` → `"FOGLALAS"` | ORA-44003 |
| `enquote_literal(s)` | `abc` → `'abc'`; inner single quotes must already be doubled | ORA-06502 |

### SQL injection

```sql
-- @tag:sql-injection
DECLARE
  v_input VARCHAR2(100) := q'[x' OR '1'='1]';          -- "user input"
  v_db    NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM foglalas WHERE statusz = ''' || v_input || '''' INTO v_db;
  dbms_output.put_line('osszefuzes: ' || v_db || ' sor');        -- condition became always true
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM foglalas WHERE statusz = :b' INTO v_db USING v_input;
  dbms_output.put_line('bind:       ' || v_db || ' sor');        -- compared as plain text
END;
/
```

```text
osszefuzes: 6 sor
bind:       0 sor
```

### Quoting, errors, debugging

```sql
-- @tag:quoting  same text twice; a line break or space is needed between concatenated parts
DECLARE
  v1 VARCHAR2(200) := 'SELECT COUNT(*) FROM foglalas WHERE statusz = ''UJ''';
  v2 VARCHAR2(200) := q'[SELECT COUNT(*) FROM foglalas WHERE statusz = 'UJ']';
BEGIN
  dbms_output.put_line(v1);                            -- debugging: print BEFORE executing
  dbms_output.put_line(CASE WHEN v1 = v2 THEN 'azonos' END);
END;
/
```

```text
SELECT COUNT(*) FROM foglalas WHERE statusz = 'UJ'
azonos
```

| Error | Cause |
|---|---|
| ORA-00911 invalid character | `;` at the end of a SQL statement (23ai tolerates it); a PL/SQL block **must** end with `;` (else PLS-00103) |
| ORA-01008 not all variables bound | fewer `USING` values than placeholders; same name repeated in SQL but passed once; missing `bind_variable` |
| ORA-01006 bind variable does not exist | more `USING` values than placeholders; wrong name in `bind_variable`; placeholder inside quotes (`'':b''`) |
| ORA-00933 SQL command not properly ended | missing space between concatenated parts (`FROM foglalas fWHERE …`); 23ai reports ORA-03049 and similar codes |
| ORA-06535 | statement string is NULL |
| ORA-01027 | bind variable in DDL |
| ORA-00903 / ORA-00904 | invalid table name (e.g. bound as `:t`) / invalid column |
| ORA-00932 / ORA-06504 | `INTO` / `FETCH` target types do not match the `SELECT` list |

Print the text in the handler as well (`dbms_output.put_line(v_sql);`) and run it by hand with the binds.

[↑ back to top](#toc)

<a id="zh3-jobs"></a>
## 4.7 Scheduled jobs (DBMS_SCHEDULER)

Needs `GRANT CREATE JOB`. Arguments are passed with `=>`; `create_job` commits implicitly.

```sql
-- @tag:job  inline PL/SQL block as the action
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_PROJEKT_ELLENORZES',
    job_type        => 'PLSQL_BLOCK',
    job_action      => q'[
      BEGIN
        UPDATE projekt p
        SET    p.statusz = 'ELLENORZESRE_VAR'
        WHERE  p.statusz = 'FOLYAMATBAN'
        AND    EXISTS (SELECT 1 FROM projekt_brigad pb
                       WHERE  pb.projekt_id = p.projekt_id
                       AND    pb.tervezett_vegdatum < SYSDATE);
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          dbms_output.put_line('Hiba: ' || SQLERRM);
      END;]',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY; BYHOUR=2; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Lejart brigad-hozzarendelesu projektek ellenorzesre');
END;
/

-- @tag:job  stored procedure as the action
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_NIGHTLY',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PKG_DEMO.PRINT_BOLTOK',      -- no parentheses, no semicolon
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=HOURLY; INTERVAL=1',
    enabled         => TRUE);
END;
/

-- @tag:job  run by hand (testing), inspect, manage
BEGIN
  dbms_scheduler.run_job(job_name => 'JOB_PROJEKT_ELLENORZES', use_current_session => TRUE);
END;
/
SELECT job_name, enabled, state, repeat_interval, last_start_date, next_run_date
FROM   user_scheduler_jobs;
SELECT job_name, status, actual_start_date, additional_info
FROM   user_scheduler_job_run_details ORDER BY log_date DESC;

BEGIN dbms_scheduler.disable('JOB_PROJEKT_ELLENORZES'); END;
/
BEGIN dbms_scheduler.enable('JOB_PROJEKT_ELLENORZES'); END;
/
BEGIN dbms_scheduler.drop_job('JOB_PROJEKT_ELLENORZES'); END;
/
```

`repeat_interval` (calendar syntax) examples:

| Value | Meaning |
|---|---|
| `FREQ=MINUTELY; INTERVAL=5` | every 5 minutes |
| `FREQ=HOURLY` | every hour |
| `FREQ=DAILY; BYHOUR=2; BYMINUTE=0; BYSECOND=0` | daily at 02:00 |
| `FREQ=WEEKLY; BYDAY=MON,FRI; BYHOUR=8` | Monday and Friday 08:00 |
| `FREQ=MONTHLY; BYMONTHDAY=1` | first day of each month |

- `use_current_session => TRUE` runs it synchronously in your session, so `dbms_output` is visible and errors come back to you. When the scheduler runs the job in the background, `dbms_output` goes nowhere.
- The job must `COMMIT` its own work.
- Job names are stored uppercase.

[↑ back to top](#toc)

<a id="zh3-dbms"></a>
## 4.8 DBMS_* packages you actually need

| Package | For | Grant needed |
|---|---|---|
| `DBMS_OUTPUT` | console text | – |
| `DBMS_LOCK` (18c+: `DBMS_SESSION`) | `sleep` | `GRANT EXECUTE ON sys.dbms_lock` (none for `DBMS_SESSION`) |
| `DBMS_UTILITY` | error stack, backtrace, timing | – |
| `UTL_CALL_STACK` (12c+, **not on 11g**) | name of the running subprogram | – |
| `DBMS_SQL` | dynamic SQL with binds by name → [4.6](#zh3-dynamic-sql) | – |
| `DBMS_ASSERT` | identifier validation → [4.6](#zh3-dynamic-sql) | – |
| `DBMS_SCHEDULER` | jobs → [4.7](#zh3-jobs) | `CREATE JOB` |
| `DBMS_RANDOM` | test data | – |
| `DBMS_METADATA` | DDL of an existing object | – (own objects) |
| `DBMS_APPLICATION_INFO` | label the session | – |

### DBMS_OUTPUT

| Call | Meaning |
|---|---|
| `put_line(s)` | text + newline; one line max. 32767 bytes (ORA-20000 above) |
| `put(s)` | text without newline; **not shown** until a `new_line` / `put_line` closes the line |
| `new_line` | closes the line |
| `enable(NULL)` | unlimited buffer; `enable(20000)` = 20000 bytes → ORA-20000 (ORU-10027) when full |
| `SET SERVEROUTPUT ON SIZE UNLIMITED` | client side: enable + read the buffer after each call |

```sql
-- @tag:dbms-output
BEGIN
  dbms_output.enable(NULL);
  FOR r IN (SELECT kategoria FROM esemeny GROUP BY kategoria ORDER BY 1) LOOP
    dbms_output.put(r.kategoria || '; ');
  END LOOP;
  dbms_output.new_line;
  dbms_output.put_line('NULL erteke: [' || NULL || ']');
END;
/
```

```text
Humor; Kiállítás; Koncert; Színház;
NULL erteke: []
```

The buffer is displayed only **after** the whole call has finished: a procedure with a 5 s wait prints everything at the end. The buffer is not transactional, so text survives `ROLLBACK` and unhandled exceptions. `BOOLEAN` cannot be printed directly: use `CASE WHEN v THEN 'TRUE' … END`.

### SLEEP and testing a lock

```sql
-- @tag:sleep
BEGIN
  dbms_lock.sleep(1);                                  -- 11g: the only option; needs the grant below
  -- dbms_session.sleep(1);                            -- 18c+ only, no grant
END;
/
-- as SYS:  GRANT EXECUTE ON sys.dbms_lock TO jegyiroda;   (direct grant, not via role)
```

```text
 time   session 1                                  session 2 (second connection)
 ────   ────────────────────────────────────────   ─────────────────────────────────────────────
  t0    EXEC pkg_foglalas.uj_foglalas(…, 2000, 1)
        FOR UPDATE on event 2000, sleeping 5 s
  t1                                               EXEC pkg_foglalas.uj_foglalas(…, 2000, 1)
                                                   blocked at SELECT … FOR UPDATE
  t5    procedure returns, row STILL locked        still blocked
  t6    COMMIT;                                    lock acquired, reads the NEW szabad_hely
```

Two worksheets in SQL Developer share one session by default: open the second with *Unshared SQL Worksheet* (Ctrl+Shift+N) or a second connection. Lock test without a procedure: session 1 `SELECT … FOR UPDATE`, session 2 the same with `NOWAIT` → ORA-00054.

### DBMS_UTILITY

`format_error_stack`, `format_error_backtrace`, `format_call_stack`: see [4.4a](#zh3-exc-deep).

```sql
-- @tag:get-time  elapsed time in 1/100 s; only differences are meaningful
DECLARE
  v_start PLS_INTEGER := dbms_utility.get_time;
BEGIN
  dbms_lock.sleep(1);
  dbms_output.put_line(ROUND((dbms_utility.get_time - v_start) / 100) || ' s');
END;
/
```

### Procedure name in the error message

"csomag.eljárás névvel és paraméterekkel":

| Expression | Value inside `pkg_nev_demo.prc_teszt` |
|---|---|
| `$$PLSQL_UNIT` | `PKG_NEV_DEMO`: only the package; standalone procedure → its name; anonymous block → NULL |
| `$$PLSQL_LINE` | source line of the directive |
| `utl_call_stack.subprogram(1)` | 12c+ only, **does not compile on 11g**: current subprogram as a name array; `(2)` = its caller |
| own constant | simplest, works everywhere — **use this on 11g** |

```sql
-- @tag:unit-name @tag:utl-call-stack
CREATE OR REPLACE PACKAGE pkg_nev_demo AS
  PROCEDURE prc_teszt(p_id IN NUMBER);
END pkg_nev_demo;
/
CREATE OR REPLACE PACKAGE BODY pkg_nev_demo AS
  PROCEDURE prc_teszt(p_id IN NUMBER) IS
    c_eljaras CONSTANT VARCHAR2(100) := $$PLSQL_UNIT || '.PRC_TESZT';
    v_nev latogato.nev%TYPE;
  BEGIN
    SELECT nev INTO v_nev FROM latogato WHERE latogato_id = p_id;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('unit:       ' || $$PLSQL_UNIT || ', sor: ' || $$PLSQL_LINE);
      dbms_output.put_line('konstans:   ' || c_eljaras);
      dbms_output.put_line('call stack: '               -- 12c+ only: delete these two lines on 11g
        || utl_call_stack.concatenate_subprogram(utl_call_stack.subprogram(1)));
      dbms_output.put_line(c_eljaras || '(p_id=' || p_id || '): ' || SQLERRM);
  END prc_teszt;
END pkg_nev_demo;
/
BEGIN
  pkg_nev_demo.prc_teszt(1);
END;
/
```

```text
unit:       PKG_NEV_DEMO, sor: 9
konstans:   PKG_NEV_DEMO.PRC_TESZT
call stack: PKG_NEV_DEMO.PRC_TESZT
PKG_NEV_DEMO.PRC_TESZT(p_id=1): ORA-01403: no data found
```

Put the `utl_call_stack` call directly in the procedure: inside a helper it returns the helper's name, there use `subprogram(2)`.

### DBMS_APPLICATION_INFO

```sql
-- @tag:application-info  visible to a DBA in v$session.module / action while the code runs
BEGIN
  dbms_application_info.set_module(module_name => 'PKG_FOGLALAS', action_name => 'UJ_FOGLALAS');
  dbms_output.put_line(SYS_CONTEXT('USERENV', 'MODULE') || ' / ' || SYS_CONTEXT('USERENV', 'ACTION'));
  dbms_application_info.set_module(NULL, NULL);        -- clear at the end
END;
/
```

```text
PKG_FOGLALAS / UJ_FOGLALAS
```

### DBMS_SCHEDULER: one-off job with arguments

Arguments work only with `job_type => 'STORED_PROCEDURE'` (or a program). Create disabled → set every argument → enable.

```sql
-- @tag:job @tag:job-argument
CREATE OR REPLACE PROCEDURE prc_job_teszt(p_esemeny_id IN NUMBER, p_szoveg IN VARCHAR2) IS
BEGIN
  INSERT INTO job_naplo (idopont, uzenet) VALUES (SYSDATE, p_szoveg || ' ' || p_esemeny_id);
  COMMIT;
END;
/
BEGIN
  dbms_scheduler.create_job(
    job_name            => 'JOB_EGYSZERI',
    job_type            => 'STORED_PROCEDURE',
    job_action          => 'PRC_JOB_TESZT',
    number_of_arguments => 2,
    start_date          => SYSTIMESTAMP + INTERVAL '1' SECOND,   -- no repeat_interval = runs once
    enabled             => FALSE,
    auto_drop           => TRUE);                                -- default: job disappears after the run
  dbms_scheduler.set_job_argument_value('JOB_EGYSZERI', 1, '2000');        -- by position, VARCHAR2
  dbms_scheduler.set_job_argument_value('JOB_EGYSZERI', 2, 'Ellenorizve:');
  dbms_scheduler.enable('JOB_EGYSZERI');
END;
/
-- a few seconds later
SELECT uzenet FROM job_naplo;
SELECT job_name, status, error#, errors FROM user_scheduler_job_run_details
WHERE  job_name = 'JOB_EGYSZERI' ORDER BY log_date DESC;
```

```text
UZENET
-------------------------
Ellenorizve: 2000

JOB_NAME        STATUS           ERROR# ERRORS
--------------- ------------ ---------- --------------------
JOB_EGYSZERI    SUCCEEDED             0
JOB_EGYSZERI    SUCCEEDED             0
JOB_EGYSZERI    SUCCEEDED             0
```

`user_scheduler_jobs` = existing jobs, `user_scheduler_running_jobs` = running now, `user_scheduler_job_run_details` = history (kept after the job is dropped). Missing argument value → the job run fails, not `create_job`.

### DBMS_RANDOM

```sql
-- @tag:dbms-random
SELECT TRUNC(dbms_random.value(1, 7))   AS dobokocka,  -- 1 <= x < 7, so 1..6
       dbms_random.string('U', 5)       AS szoveg,     -- U upper, L lower, A mixed, X upper+digit, P printable
       ROUND(dbms_random.value, 2)      AS nulla_egy   -- 0 <= x < 1
FROM   dual;

-- random row / random order
SELECT * FROM (SELECT latogato_id FROM latogato ORDER BY dbms_random.value) WHERE ROWNUM = 1;
```

Fixed sequence for repeatable tests: `dbms_random.seed(42);`.

### DBMS_METADATA

```sql
-- @tag:get-ddl  names are case-sensitive (uppercase); SET LONG and LONGCHUNKSIZE: SQL*Plus only
SET LONG 20000 LONGCHUNKSIZE 20000 PAGESIZE 0
BEGIN
  dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SEGMENT_ATTRIBUTES', FALSE);
  dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SQLTERMINATOR', TRUE);
END;
/
SELECT dbms_metadata.get_ddl('TABLE', 'LATOGATO') FROM dual;
```

```text
  CREATE TABLE "GUIDE_PLSQL"."LATOGATO"
   (	"LATOGATO_ID" NUMBER DEFAULT "GUIDE_PLSQL"."LATOGATO_SEQ"."NEXTVAL",
	"NEV" VARCHAR2(100) NOT NULL ENABLE,
	"EMAIL" VARCHAR2(100) NOT NULL ENABLE,
	"TELEFONSZAM" VARCHAR2(20),
	"TAGSAG_KOD" CHAR(1) NOT NULL ENABLE,
	 CONSTRAINT "LATOGATO_LATOGATO_ID_PK" PRIMARY KEY ("LATOGATO_ID")
  USING INDEX  ENABLE,
	 CONSTRAINT "LATOGATO_EMAIL_UK" UNIQUE ("EMAIL")
  USING INDEX  ENABLE
   ) ;
```

Object types: `'TABLE'`, `'VIEW'`, `'TRIGGER'`, `'CONSTRAINT'`, `'REF_CONSTRAINT'` (FK), `'PACKAGE_SPEC'`, `'PACKAGE_BODY'`, `'PROCEDURE'`. All foreign keys of a table: `get_dependent_ddl('REF_CONSTRAINT', 'FOGLALAS')`.

### Table lock with a helper table

Pót ZH task 7: "művelet elején táblaszintű zárolás": only one session can be inside the procedure at a time. The helper table needs no rows; other tables stay unlocked.

```sql
-- @tag:lock-table @tag:exam-potzh7
CREATE TABLE foglalas_zarolas (id NUMBER);

CREATE OR REPLACE PROCEDURE prc_egyedi_futas(p_esemeny_id IN NUMBER) IS
  foglalt_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(foglalt_exc, -54);
BEGIN
  LOCK TABLE foglalas_zarolas IN EXCLUSIVE MODE NOWAIT;    -- without NOWAIT: waits; WAIT 5: max. 5 s
  UPDATE esemeny SET szabad_hely = szabad_hely + 1 WHERE esemeny_id = p_esemeny_id;
  dbms_output.put_line('Modositva: ' || SQL%ROWCOUNT);
  -- lock is held until COMMIT / ROLLBACK (no UNLOCK statement exists)
EXCEPTION
  WHEN foglalt_exc THEN
    dbms_output.put_line('PRC_EGYEDI_FUTAS(p_esemeny_id=' || p_esemeny_id || '): mar fut masik munkamenetben');
END;
/
-- test in one session: an autonomous transaction plays the "other session"
DECLARE
  PROCEDURE masik_munkamenet IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    prc_egyedi_futas(2000);
    ROLLBACK;
  END;
BEGIN
  prc_egyedi_futas(2000);                              -- takes the lock
  masik_munkamenet;                                    -- refused
  ROLLBACK;                                            -- releases it
  masik_munkamenet;                                    -- works now
END;
/
```

```text
Modositva: 1
PRC_EGYEDI_FUTAS(p_esemeny_id=2000): mar fut masik munkamenetben
Modositva: 1
```

- `COMMIT`, `ROLLBACK` or any DDL inside the procedure releases the lock early. `ROLLBACK TO sp` releases it only if the savepoint was set before the `LOCK TABLE`.
- `EXCLUSIVE MODE` still allows queries; `SHARE MODE` allows other `SHARE` locks but no DML.

### Package flag + trigger guard

Pótpót ZH task 7: direct `INSERT` is refused, only the package procedure may insert.

```text
 INSERT INTO foglalas … ─────────────► trigger: flag FALSE ──► RAISE tiltott_modositas
 pkg.uj_foglalas ──► flag := TRUE ──► INSERT ──► trigger: flag TRUE ──► ok ──► flag := FALSE
                                        │ error
                                        └──► handler: flag := FALSE ──► RAISE
```

```sql
-- @tag:trigger-guard @tag:exam-potpotzh7
CREATE OR REPLACE PACKAGE pkg_foglalas_vedett AS
  tiltott_modositas EXCEPTION;
  PRAGMA EXCEPTION_INIT(tiltott_modositas, -20401);
  FUNCTION  beszuras_engedelyezett RETURN BOOLEAN;     -- trigger reads the flag, nobody can set it
  PROCEDURE uj_foglalas(p_latogato_id IN NUMBER, p_esemeny_id IN NUMBER, p_darabszam IN NUMBER);
END pkg_foglalas_vedett;
/
CREATE OR REPLACE PACKAGE BODY pkg_foglalas_vedett AS
  gv_engedelyezett BOOLEAN := FALSE;                   -- private, one value per session

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_engedelyezett;
  END;

  PROCEDURE uj_foglalas(p_latogato_id IN NUMBER, p_esemeny_id IN NUMBER, p_darabszam IN NUMBER) IS
  BEGIN
    gv_engedelyezett := TRUE;                          -- directly before the INSERT
    INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
    SELECT p_latogato_id, e.esemeny_id, p_darabszam, e.jegy_ar * p_darabszam, 'UJ', SYSDATE
    FROM   esemeny e WHERE e.esemeny_id = p_esemeny_id;
    gv_engedelyezett := FALSE;                         -- normal path
  EXCEPTION
    WHEN OTHERS THEN
      gv_engedelyezett := FALSE;                       -- error path: otherwise direct INSERT stays allowed
      dbms_output.put_line('PKG_FOGLALAS_VEDETT.UJ_FOGLALAS: ' || SQLERRM);
      RAISE;
  END;
END pkg_foglalas_vedett;
/
CREATE OR REPLACE TRIGGER foglalas_vedelem_trg
BEFORE INSERT ON foglalas                              -- statement level is enough
BEGIN
  IF NOT pkg_foglalas_vedett.beszuras_engedelyezett THEN
    raise_application_error(-20401, 'Kozvetlen beszuras tiltott, hasznalja az uj_foglalas eljarast');
  END IF;
END;
/
DECLARE
  PROCEDURE kozvetlen(p_lepes VARCHAR2) IS
  BEGIN
    INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz)
    VALUES (12500, 2000, 1, 1, 'UJ');
    dbms_output.put_line(p_lepes || ' kozvetlen: SIKERULT');
  EXCEPTION
    WHEN pkg_foglalas_vedett.tiltott_modositas THEN dbms_output.put_line(p_lepes || ' kozvetlen: tiltva');
  END;
BEGIN
  kozvetlen('1.');
  pkg_foglalas_vedett.uj_foglalas(12500, 2000, 1);
  dbms_output.put_line('2. eljarassal: ' || SQL%ROWCOUNT || ' sor');
  kozvetlen('3.');                                     -- flag was reset on the normal path
  BEGIN
    pkg_foglalas_vedett.uj_foglalas(-1, 2000, 1);      -- FK error
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('4. hibas hivas: ' || SQLCODE);
  END;
  kozvetlen('5.');                                     -- flag was reset on the error path
  ROLLBACK;
END;
/
```

```text
1. kozvetlen: tiltva
2. eljarassal: 1 sor
3. kozvetlen: tiltva
PKG_FOGLALAS_VEDETT.UJ_FOGLALAS: ORA-02291: integrity constraint (GUIDE_PLSQL.FOGLALAS_LATOGATO_ID_FK) violated - parent key not found
4. hibas hivas: -2291
5. kozvetlen: tiltva
```

- Install the trigger **after** running `insert.sql`, or the supplied `INSERT`s fail too.
- Public flag variant: declare `gv_engedelyezett BOOLEAN := FALSE;` in the spec and read it directly in the trigger. Shorter, but any session can set it.
- `RAISE pkg_foglalas_vedett.tiltott_modositas;` in the trigger also works; the caller then gets no message text.

[↑ back to top](#toc)


---

<a id="debug"></a>
## 5. Debugging compile errors

```sql
-- @tag:debug
SHOW ERRORS;                                              -- SQL*Plus / SQL Developer, right after CREATE
SELECT name, type, line, position, text FROM user_errors ORDER BY name, type, sequence;
SELECT object_name, object_type FROM user_objects WHERE status = 'INVALID';
ALTER PACKAGE pkg_raktar COMPILE BODY;                    -- ALTER FUNCTION x COMPILE; ALTER TRIGGER x COMPILE;
```

| Message | Usual cause |
|---|---|
| "created with compilation errors" | syntax/semantic error → `user_errors` |
| `PLS-00103: Encountered the symbol …` | missing `;`, `END IF`, `THEN`, `/`; or two units in one batch |
| `PLS-00201: identifier 'X' must be declared` | typo, object missing, missing grant, wrong schema |
| `PL/SQL: ORA-00942: table or view does not exist` | wrong schema / table name |
| `PLS-00323` | body is missing a subprogram declared in the spec, or signatures differ |
| `ORA-06503: Function returned without value` | a path (often an exception handler) has no `RETURN` |
| `ORA-06530: Reference to uninitialized composite` | object variable never constructed |
| `ORA-01031` / `ORA-27486` | missing privilege (see [Setup](#setup)) |
| `ORA-04091` | row trigger reads its own table |
| `ORA-00955` | name already used → `OR REPLACE` or drop first |
| `ORA-02291` / `ORA-02292` | FK: parent key missing / child rows exist |

[↑ back to top](#toc)

<a id="pitfalls"></a>
## 6. Common pitfalls checklist

- [ ] `/` after **every** PL/SQL unit and anonymous block in a script.
- [ ] `SET SERVEROUTPUT ON` before testing anything that prints.
- [ ] Constraints, indexes, sequences, triggers all have **explicit names**.
- [ ] FK added only after the referenced PK exists.
- [ ] `CREATE OR REPLACE` for views / code; tables and sequences have no `OR REPLACE`.
- [ ] Function: `RETURN` on every path including handlers.
- [ ] `WHEN OTHERS` is the last handler, and it does not silently swallow errors unless the task says so.
- [ ] `SELECT INTO` → handled `NO_DATA_FOUND` and `TOO_MANY_ROWS` when the task asks.
- [ ] Type has spec **and** body when it declares a constructor.
- [ ] Package: spec compiled before body; init block at the very end of the body.
- [ ] Sequence `START WITH` matches the required first ID — and you did not burn values while testing.
- [ ] Missing grants added (`CREATE TYPE`, `CREATE TRIGGER`, `CREATE JOB`).
- [ ] `FOR UPDATE` is the first statement when a lock is required.
- [ ] Own exceptions get their own `WHEN` so `OTHERS` doesn't re-wrap them.
- [ ] Dynamic SQL uses `:bind` + `USING`; no trailing `;` inside SQL strings; cursor closed in the handler too.
- [ ] Job: created, commits its work, and you wrote the `run_job` call.
- [ ] `COMMIT` after test DML when later tasks depend on the data.

[↑ back to top](#toc)

<a id="glossary"></a>
## 7. Hungarian task wording → what to write

| In the task | Meaning | Go to |
|---|---|---|
| "adj megfelelő jogot a sémának" | `GRANT CREATE … TO user` as SYS | [1](#setup) |
| "elsődleges kulcs", "idegen kulcs", "egyedi", "megszorítás" | PK, FK, UNIQUE, constraint | [2.2](#zh1-constraints) |
| "nézet" | view | [2.5](#zh1-views) |
| "típus … attribútuma" | object type + attributes | [3.4](#zh2-types) |
| "paraméter nélküli konstruktor" | `CONSTRUCTOR FUNCTION x RETURN SELF AS RESULT` | [3.4](#zh2-types) |
| "függvény … visszatérési értéke" | function, `RETURN` type | [3.5](#zh2-functions) |
| "eljárás" | procedure | [3.6](#zh2-procedures) |
| "kezeld a kivételeket: ha nincs adat / túl sok sor" | `NO_DATA_FOUND` / `TOO_MANY_ROWS` | [3.3](#zh2-exceptions) |
| "fűzd össze … vesszővel elválasztva, név szerint rendezve" | `LISTAGG(x, ',') WITHIN GROUP (ORDER BY x)` | [2.7](#zh1-select) |
| "csomag (fejléc és törzs)" | package spec + body | [3.8](#zh2-packages) |
| "csomag inicializációs blokkjában" | `BEGIN … END pkg;` at the end of the body | [3.8](#zh2-packages) |
| "csomagszintű változó" | package variable `gv_…` | [3.8](#zh2-packages) |
| "kurzor segítségével írasd ki" | cursor loop + `dbms_output.put_line` | [3.7](#zh2-cursors) |
| "konzolos hibaüzenet", "írasd ki a kimenetre / outputra" | `dbms_output.put_line` | [3.1](#zh2-block) |
| "azonosító automatikusan kerüljön kitöltésre … X-től induljon" | sequence `START WITH X` + trigger / default | [4.1](#zh3-sequences) |
| "csomag a saját hibák kezelésére … hibakód" | spec-only package: `EXCEPTION` + `PRAGMA EXCEPTION_INIT` | [4.3](#zh3-error-package) |
| "más tranzakció ne tudja párhuzamosan módosítani" | `SELECT … FOR UPDATE` | [4.5](#zh3-locking) |
| "dobd a hibát" / "dobd tovább" | `RAISE` / `raise_application_error` / re-raise | [4.4](#zh3-raise) |
| "általános alkalmazáshiba szöveges üzenettel" | `raise_application_error(-20000, 'text')` | [4.4](#zh3-raise) |
| "dinamikus SQL … ne közvetlen szövegösszefűzéssel" | `OPEN cur FOR sql USING …` with binds | [4.6](#zh3-dynamic-sql) |
| "nyitva maradt erőforrások lezárása" | `IF cur%ISOPEN THEN CLOSE cur;` in the handler | [4.6](#zh3-dynamic-sql) |
| "ütemezett feladat" | `dbms_scheduler.create_job` | [4.7](#zh3-jobs) |
| "kézi elindításához szükséges utasítás" | `dbms_scheduler.run_job` | [4.7](#zh3-jobs) |

[↑ back to top](#toc)

---

# Worked solutions of the practice tests

<a id="sol-zh2"></a>
## 8. ZH2 próba — full solution (`TERMEK_NYILVANTARTO`)

Schema: `bolt(id, nev, cim)`, `termek(id, megnevezes, reszletek)`, `bolt_termek(id, bolt_id, termek_id, egysegar, keszlet)`.

**Task 1 — type with parameterless constructor**

```sql
-- @tag:solution-zh2  task 1  (the grant runs as SYS: the init script does not give CREATE TYPE)
GRANT CREATE TYPE TO termek_nyilvantarto;

CREATE OR REPLACE TYPE ty_termek_type AS OBJECT
(
  termek_id   NUMBER,
  megnevezes  VARCHAR2(250),
  CONSTRUCTOR FUNCTION ty_termek_type RETURN SELF AS RESULT
);
/

CREATE OR REPLACE TYPE BODY ty_termek_type AS
  CONSTRUCTOR FUNCTION ty_termek_type RETURN SELF AS RESULT IS
  BEGIN
    RETURN;
  END;
END;
/
```

**Task 2 — function returning the type**

```sql
-- @tag:solution-zh2  task 2
CREATE OR REPLACE FUNCTION get_termek_adatok(p_termek_id IN NUMBER) RETURN ty_termek_type IS
  v_termek ty_termek_type;
BEGIN
  SELECT ty_termek_type(t.id, t.megnevezes)
  INTO   v_termek
  FROM   termek t
  WHERE  t.id = p_termek_id;

  RETURN v_termek;
EXCEPTION
  WHEN no_data_found THEN
    RETURN ty_termek_type();
  WHEN too_many_rows THEN
    RETURN NULL;
END get_termek_adatok;
/

-- test
DECLARE
  v ty_termek_type;
BEGIN
  v := get_termek_adatok(9000);
  dbms_output.put_line(v.termek_id || ' - ' || v.megnevezes);      -- 9000 - Tej
  v := get_termek_adatok(-1);
  dbms_output.put_line(NVL(v.megnevezes, '(ures objektum)'));
END;
/
```

**Task 3 — product names of a shop**

```sql
-- @tag:solution-zh2  task 3
CREATE OR REPLACE FUNCTION get_termek_nevek_by_bolt(p_bolt_id IN NUMBER) RETURN VARCHAR2 IS
  v_count  NUMBER;
  v_result VARCHAR2(4000);
BEGIN
  SELECT COUNT(*)
  INTO   v_count
  FROM   bolt_termek bt
  WHERE  bt.bolt_id = p_bolt_id;

  IF v_count = 0 THEN
    RETURN 'Nincs termek!';
  ELSIF v_count > 1 THEN
    SELECT LISTAGG(t.megnevezes, ',') WITHIN GROUP (ORDER BY t.megnevezes)
    INTO   v_result
    FROM   bolt_termek bt
           JOIN termek t ON t.id = bt.termek_id
    WHERE  bt.bolt_id = p_bolt_id;
  ELSE
    SELECT t.megnevezes
    INTO   v_result
    FROM   bolt_termek bt
           JOIN termek t ON t.id = bt.termek_id
    WHERE  bt.bolt_id = p_bolt_id;
  END IF;

  RETURN v_result;
END get_termek_nevek_by_bolt;
/

SELECT get_termek_nevek_by_bolt(12300) FROM dual;   -- Kenyér,Tej
SELECT get_termek_nevek_by_bolt(12302) FROM dual;   -- Alma
SELECT get_termek_nevek_by_bolt(1)     FROM dual;   -- Nincs termek!
```

**Task 4 — package `pkg_raktar`**

```sql
-- @tag:solution-zh2  task 4 spec
CREATE OR REPLACE PACKAGE pkg_raktar AS

  gv_alap_keszlet NUMBER;

  FUNCTION  get_keszlet_ertek(p_bolt_termek_id IN NUMBER) RETURN NUMBER;
  PROCEDURE ar_kalkulacio(p_bolt_termek_id IN NUMBER);
  PROCEDURE print_termek_boltok(p_termek_id IN NUMBER);

END pkg_raktar;
/

-- @tag:solution-zh2  task 4 body
CREATE OR REPLACE PACKAGE BODY pkg_raktar AS

  FUNCTION get_keszlet_ertek(p_bolt_termek_id IN NUMBER) RETURN NUMBER IS
    v_keszlet  bolt_termek.keszlet%TYPE;
    v_egysegar bolt_termek.egysegar%TYPE;
  BEGIN
    SELECT bt.keszlet, bt.egysegar
    INTO   v_keszlet, v_egysegar
    FROM   bolt_termek bt
    WHERE  bt.id = p_bolt_termek_id;

    RETURN v_keszlet * v_egysegar;
  EXCEPTION
    WHEN no_data_found THEN
      RETURN -1;
    WHEN too_many_rows THEN
      RETURN -2;
  END get_keszlet_ertek;

  PROCEDURE ar_kalkulacio(p_bolt_termek_id IN NUMBER) IS
    v_keszlet bolt_termek.keszlet%TYPE;
  BEGIN
    SELECT bt.keszlet
    INTO   v_keszlet
    FROM   bolt_termek bt
    WHERE  bt.id = p_bolt_termek_id;

    IF v_keszlet < gv_alap_keszlet THEN
      UPDATE bolt_termek bt
      SET    bt.egysegar = bt.egysegar * 1.1
      WHERE  bt.id = p_bolt_termek_id;
    END IF;
  EXCEPTION
    WHEN no_data_found THEN
      dbms_output.put_line('Nincs ilyen bolt-termek rekord: ' || p_bolt_termek_id);
    WHEN too_many_rows THEN
      dbms_output.put_line('Tul sok talalat a bolt-termek azonositora: ' || p_bolt_termek_id);
  END ar_kalkulacio;

  PROCEDURE print_termek_boltok(p_termek_id IN NUMBER) IS
    v_megnevezes termek.megnevezes%TYPE;

    CURSOR cur_boltok(cp_termek_id NUMBER) IS
      SELECT b.nev
      FROM   bolt b
             JOIN bolt_termek bt ON bt.bolt_id = b.id
      WHERE  bt.termek_id = cp_termek_id
      ORDER BY b.nev;
  BEGIN
    BEGIN
      SELECT t.megnevezes
      INTO   v_megnevezes
      FROM   termek t
      WHERE  t.id = p_termek_id;
    EXCEPTION
      WHEN no_data_found THEN
        dbms_output.put_line('Nem talalhato termek: ' || p_termek_id);
        RETURN;                                   -- leave the procedure
      WHEN too_many_rows THEN
        dbms_output.put_line('Tul sok termek az azonositora: ' || p_termek_id);
        RETURN;
    END;

    dbms_output.put_line('Termek: ' || v_megnevezes);

    FOR r IN cur_boltok(p_termek_id) LOOP
      dbms_output.put_line('  Bolt: ' || r.nev);
    END LOOP;
  END print_termek_boltok;

BEGIN
  gv_alap_keszlet := 100;
END pkg_raktar;
/

-- tests
SELECT pkg_raktar.get_keszlet_ertek(10000) FROM dual;    -- 350 * 120 = 42000
SELECT pkg_raktar.get_keszlet_ertek(1)     FROM dual;    -- -1
BEGIN
  pkg_raktar.ar_kalkulacio(10001);          -- keszlet 45 < 100 → 550 becomes 605
  pkg_raktar.ar_kalkulacio(10000);          -- keszlet 120 → unchanged
  pkg_raktar.ar_kalkulacio(1);              -- console message
  pkg_raktar.print_termek_boltok(9000);     -- Tej: Sarki Kisbolt, Szuper Diszkont
  pkg_raktar.print_termek_boltok(1);        -- not found message
END;
/
```

[↑ back to top](#toc)

<a id="sol-zh3"></a>
## 9. ZH3 próba — full solution (`EPITESI_VALLALKOZAS`)

Schema: `megrendelo` 1—N `projekt` 1—N `projekt_brigad` N—1 `brigad`. Order: `init.sql` → task 1 → `insert.sql` → the rest.

**Task 1 — auto IDs from fixed starting values**

```sql
-- @tag:solution-zh3  task 1   (as SYS — the init script grants neither of these)
GRANT CREATE TRIGGER TO epitesi_vallalkozas;
GRANT CREATE JOB     TO epitesi_vallalkozas;     -- needed for task 5

CREATE SEQUENCE brigad_seq         START WITH 13500  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE megrendelo_seq     START WITH 34600  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE projekt_seq        START WITH 150000 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE projekt_brigad_seq START WITH 1      INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER brigad_bi_trg
  BEFORE INSERT ON brigad
  FOR EACH ROW
BEGIN
  IF :new.brigad_id IS NULL THEN
    :new.brigad_id := brigad_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER megrendelo_bi_trg
  BEFORE INSERT ON megrendelo
  FOR EACH ROW
BEGIN
  IF :new.megrendelo_id IS NULL THEN
    :new.megrendelo_id := megrendelo_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER projekt_bi_trg
  BEFORE INSERT ON projekt
  FOR EACH ROW
BEGIN
  IF :new.projekt_id IS NULL THEN
    :new.projekt_id := projekt_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER projekt_brigad_bi_trg
  BEFORE INSERT ON projekt_brigad
  FOR EACH ROW
BEGIN
  IF :new.projekt_brigad_id IS NULL THEN
    :new.projekt_brigad_id := projekt_brigad_seq.NEXTVAL;
  END IF;
END;
/

-- now run insert.sql, then verify:
SELECT MIN(brigad_id), MAX(brigad_id) FROM brigad;                     -- 13500, 13503
SELECT MIN(projekt_id), MAX(projekt_id) FROM projekt;                  -- 150000, 150004
```

12c+ only (not on the class 11g): trigger-free `ALTER TABLE brigad MODIFY (brigad_id DEFAULT brigad_seq.NEXTVAL);`.

**Task 2 — error package**

```sql
-- @tag:solution-zh3  task 2
CREATE OR REPLACE PACKAGE pkg_exception AS

  gc_general_error_code     CONSTANT NUMBER := -20000;
  gc_projekt_not_found_code CONSTANT NUMBER := -20100;
  gc_invalid_koltseg_code   CONSTANT NUMBER := -20101;

  general_error_exc     EXCEPTION;
  PRAGMA EXCEPTION_INIT(general_error_exc, -20000);

  projekt_not_found_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(projekt_not_found_exc, -20100);

  invalid_koltseg_exc   EXCEPTION;
  PRAGMA EXCEPTION_INIT(invalid_koltseg_exc, -20101);

END pkg_exception;
/
```

**Task 3 — locked update with error handling**

```sql
-- @tag:solution-zh3  task 3
CREATE OR REPLACE PROCEDURE pr_projekt_modosit(
  p_projekt_id  IN NUMBER,
  p_uj_koltseg  IN NUMBER,
  p_uj_statusz  IN VARCHAR2
) IS
  v_projekt_id projekt.projekt_id%TYPE;
BEGIN
  -- 1) lock the row until the end of the transaction (also the existence check)
  SELECT p.projekt_id
  INTO   v_projekt_id
  FROM   projekt p
  WHERE  p.projekt_id = p_projekt_id
  FOR UPDATE;

  -- 2) validation
  IF p_uj_koltseg IS NULL OR p_uj_koltseg <= 0 THEN
    raise_application_error(pkg_exception.gc_invalid_koltseg_code,
                            'Ervenytelen projektkoltseg: ' || p_uj_koltseg);
  END IF;

  -- 3) the change
  UPDATE projekt p
  SET    p.koltseg = p_uj_koltseg
        ,p.statusz = p_uj_statusz
  WHERE  p.projekt_id = p_projekt_id;

EXCEPTION
  WHEN no_data_found THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Eljaras: ' || $$PLSQL_UNIT);
    dbms_output.put_line('Parameterek: p_projekt_id=' || p_projekt_id ||
                         ', p_uj_koltseg=' || p_uj_koltseg ||
                         ', p_uj_statusz=' || p_uj_statusz);
    raise_application_error(pkg_exception.gc_projekt_not_found_code,
                            'A projekt nem talalhato: ' || p_projekt_id);

  WHEN pkg_exception.invalid_koltseg_exc THEN
    RAISE;

  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_projekt_id=' || p_projekt_id ||
                         ', p_uj_koltseg=' || p_uj_koltseg ||
                         ', p_uj_statusz=' || p_uj_statusz);
    raise_application_error(pkg_exception.gc_general_error_code,
                            'Varatlan hiba a projekt modositasakor: ' || SQLERRM);
END pr_projekt_modosit;
/

-- tests
BEGIN pr_projekt_modosit(150001, 20000000, 'FOLYAMATBAN'); END;   -- OK (then COMMIT or ROLLBACK)
/
BEGIN pr_projekt_modosit(150001, -5, 'FOLYAMATBAN'); END;         -- ORA-20101
/
BEGIN pr_projekt_modosit(1, 100, 'LEZART'); END;                  -- output + ORA-20100
/
```

**Task 4 — dynamic SQL with bind variables**

```sql
-- @tag:solution-zh3  task 4
CREATE OR REPLACE PROCEDURE pr_projekt_lista(
  p_statusz      IN VARCHAR2,
  p_min_koltseg  IN NUMBER
) IS
  v_sql     VARCHAR2(1000);
  v_cur     SYS_REFCURSOR;
  v_id      projekt.projekt_id%TYPE;
  v_cim     projekt.munkavegzes_cim%TYPE;
  v_koltseg projekt.koltseg%TYPE;
BEGIN
  v_sql := 'SELECT p.projekt_id, p.munkavegzes_cim, p.koltseg
            FROM   projekt p
            WHERE  p.statusz = :b_statusz
            AND    p.koltseg > :b_min_koltseg
            ORDER BY p.projekt_id';

  OPEN v_cur FOR v_sql USING p_statusz, p_min_koltseg;

  LOOP
    FETCH v_cur INTO v_id, v_cim, v_koltseg;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_cim || ' | ' || v_koltseg);
  END LOOP;

  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;
    END IF;
    dbms_output.put_line('Hiba a projektek lekerdezesekor: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_statusz=' || p_statusz || ', p_min_koltseg=' || p_min_koltseg);
    RAISE;
END pr_projekt_lista;
/

BEGIN pr_projekt_lista('FOLYAMATBAN', 20000000); END;   -- 150000 and 150002
/
```

**Task 5 — scheduled job + manual start**

```sql
-- @tag:solution-zh3  task 5
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_PROJEKT_ELLENORZES',
    job_type        => 'PLSQL_BLOCK',
    job_action      => q'[
      BEGIN
        UPDATE projekt p
        SET    p.statusz = 'ELLENORZESRE_VAR'
        WHERE  p.statusz = 'FOLYAMATBAN'
        AND    EXISTS (SELECT 1
                       FROM   projekt_brigad pb
                       WHERE  pb.projekt_id = p.projekt_id
                       AND    pb.tervezett_vegdatum < SYSDATE);
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          dbms_output.put_line('Hiba a job futasakor: ' || SQLERRM);
      END;]',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY; BYHOUR=1; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Lejart vegdatumu FOLYAMATBAN projektek -> ELLENORZESRE_VAR');
END;
/

-- manual start for testing
BEGIN
  dbms_scheduler.run_job(job_name => 'JOB_PROJEKT_ELLENORZES', use_current_session => TRUE);
END;
/

SELECT projekt_id, statusz FROM projekt ORDER BY projekt_id;
-- with the sample data (today after 2026-02-28): 150000 and 150004 become ELLENORZESRE_VAR,
-- 150002 stays FOLYAMATBAN (its assignment ends in 2027)
```

[↑ back to top](#toc)

---

# Combined mock tests

Each mock covers all three blocks. Rules to simulate the real thing: 90 minutes, own notes allowed, **no looking at the solutions until the timer ends**. Solutions are collapsed below each test. Time budgets are suggestions; total = 90 minutes. The task sheets are in Hungarian, worded like the real tests; the solutions keep English comments.

<a id="mock-a"></a>
## 10. Mock test A — Könyvtár (`KONYVTAR_ZH`)

`-- @tag:mock-a`

### Init script (run as SYS)

```sql
-- @tag:mock-a  init
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'KONYVTAR_ZH';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER KONYVTAR_ZH CASCADE';
  END IF;
END;
/

CREATE USER konyvtar_zh IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO konyvtar_zh;

ALTER SESSION SET CURRENT_SCHEMA = konyvtar_zh;

CREATE TABLE tag (
  tag_id         NUMBER         NOT NULL,
  nev            VARCHAR2(200)  NOT NULL,
  email          VARCHAR2(150),
  belepes_datum  DATE           DEFAULT SYSDATE NOT NULL
);

CREATE TABLE konyv (
  konyv_id            NUMBER         NOT NULL,
  cim                 VARCHAR2(300)  NOT NULL,
  szerzo              VARCHAR2(200)  NOT NULL,
  isbn                VARCHAR2(20),
  peldanyszam         NUMBER         NOT NULL,
  napi_kesedelmi_dij  NUMBER         NOT NULL
);

CREATE TABLE kolcsonzes (
  kolcsonzes_id     NUMBER        NOT NULL,
  tag_id            NUMBER        NOT NULL,
  konyv_id          NUMBER        NOT NULL,
  kolcsonzes_datum  DATE          NOT NULL,
  hatarido          DATE          NOT NULL,
  visszahozva       DATE,
  statusz           VARCHAR2(30)  NOT NULL
);

INSERT INTO tag (tag_id, nev, email, belepes_datum) VALUES (100, 'Kiss Anna',    'kiss.anna@pelda.hu', DATE '2024-02-10');
INSERT INTO tag (tag_id, nev, email, belepes_datum) VALUES (101, 'Nagy Béla',    'nagy.bela@pelda.hu', DATE '2025-06-01');
INSERT INTO tag (tag_id, nev, email, belepes_datum) VALUES (102, 'Szabó Csilla', NULL,                 DATE '2026-09-15');

INSERT INTO konyv (konyv_id, cim, szerzo, isbn, peldanyszam, napi_kesedelmi_dij) VALUES (1, 'Egri csillagok',     'Gárdonyi Géza',  '9789630900011', 3, 50);
INSERT INTO konyv (konyv_id, cim, szerzo, isbn, peldanyszam, napi_kesedelmi_dij) VALUES (2, 'A Pál utcai fiúk',  'Molnár Ferenc',  '9789630900028', 1, 40);
INSERT INTO konyv (konyv_id, cim, szerzo, isbn, peldanyszam, napi_kesedelmi_dij) VALUES (3, 'Abigél',            'Szabó Magda',    '9789630900035', 0, 60);
INSERT INTO konyv (konyv_id, cim, szerzo, isbn, peldanyszam, napi_kesedelmi_dij) VALUES (4, 'Tüskevár',          'Fekete István',  NULL,            2, 30);

INSERT INTO kolcsonzes (kolcsonzes_id, tag_id, konyv_id, kolcsonzes_datum, hatarido, visszahozva, statusz)
VALUES (1, 100, 1, DATE '2026-10-01', DATE '2026-10-31', DATE '2026-10-20', 'LEZART');
INSERT INTO kolcsonzes (kolcsonzes_id, tag_id, konyv_id, kolcsonzes_datum, hatarido, visszahozva, statusz)
VALUES (2, 100, 3, DATE '2026-11-01', DATE '2026-11-30', NULL, 'AKTIV');
INSERT INTO kolcsonzes (kolcsonzes_id, tag_id, konyv_id, kolcsonzes_datum, hatarido, visszahozva, statusz)
VALUES (3, 101, 2, DATE '2026-11-20', DATE '2027-01-20', NULL, 'AKTIV');
INSERT INTO kolcsonzes (kolcsonzes_id, tag_id, konyv_id, kolcsonzes_datum, hatarido, visszahozva, statusz)
VALUES (4, 101, 3, DATE '2026-09-01', DATE '2026-09-30', DATE '2026-10-10', 'LEZART');

COMMIT;
```

### Feladatok (12 feladat, 90 perc)

| # | Blokk | Feladat | ~perc |
|---|---|---|---|
| 1 | ZH1 | **Megszorítások.** Adj névvel ellátott elsődleges kulcsot mindhárom táblához. Vegyél fel idegen kulcsokat a `kolcsonzes` táblából a `tag` és a `konyv` táblára. A `konyv.isbn` legyen egyedi. A `konyv.peldanyszam` nem lehet negatív. A `kolcsonzes.statusz` értéke csak `AKTIV`, `LEZART` vagy `KESIK` lehet. | 7 |
| 2 | ZH1 | **Nézet + index.** Készíts egy `vw_aktiv_kolcsonzesek` nevű nézetet: minden még vissza nem hozott kölcsönzéshez jelenítsd meg a tag nevét, a könyv címét, a határidőt, a késedelmes napok számát (0, ha nem késik), valamint egy tagonként újrainduló sorszámot határidő szerint rendezve. Hozz létre indexet, amely a kölcsönzések tag és státusz szerinti keresését támogatja. | 8 |
| 3 | ZH1 | **Összesítő nézet.** Készíts egy `vw_tag_statisztika` nevű nézetet: tagonként egy sor (azok a tagok is szerepeljenek, akiknek nincs kölcsönzésük) a névvel, a kölcsönzések számával és a legutóbbi kölcsönzés dátumával. | 5 |
| 4 | ZH2 | **Típus.** Hozz létre egy `ty_konyv_type` nevű típust, ha szükséges, akkor adj megfelelő jogot a sémának. Legyen két attribútuma: könyvazonosító és cím. Készíts hozzá egy paraméter nélküli konstruktort. | 5 |
| 5 | ZH2 | **Függvény.** Készíts egy `get_konyv_adatok` nevű függvényt, amely egy könyv azonosítóját várja paraméterként, visszatérési értéke `ty_konyv_type`. Kérdezze le a könyv azonosítóját és címét. Ha nincs ilyen adat, térjen vissza a paraméter nélküli konstruktorral; ha túl sok sor térne vissza, akkor `NULL`-lal. | 6 |
| 6 | ZH2 | **Függvény.** Készíts egy `get_tag_konyvei` nevű függvényt, amely egy tag azonosítóját kapja, és visszaadja az általa valaha kölcsönzött könyvek címeit. Ha 0 kölcsönzése van, térjen vissza a `'Nincs kolcsonzes!'` szöveggel. Ha pontosan 1, kérdezze le azt az egy címet. Ha több, fűzd össze a címeket vesszővel elválasztva, cím szerint rendezve. | 8 |
| 7 | ZH2 | **`pkg_konyvtar` csomag** (fejléc és törzs). Legyen egy `gv_max_kolcsonzes` változó, amelyet a csomag inicializációs blokkjában állíts be 3-ra. `get_kesedelmi_dij` függvény: egy kölcsönzés azonosítóját várja; a késedelmes napok száma (a visszahozás dátuma – vagy ha még nincs visszahozva, a mai nap – mínusz a határidő; negatív nem lehet) szorozva a könyv napi késedelmi díjával. Ha nincs adat, térjen vissza -1-gyel, ha túl sok sor lenne, -2-vel. `print_konyv_kolcsonzok` eljárás: egy könyvazonosítót vár; kérdezd le és írasd ki a könyv címét (kezeld konzolos üzenettel, ha nem található vagy túl sok eredmény lenne), majd kurzor segítségével írasd ki azoknak a tagoknak a nevét, akik kikölcsönözték. | 14 |
| 8 | ZH3 | **Automatikus azonosítók.** A `kolcsonzes.kolcsonzes_id` automatikusan kerüljön kitöltésre 5000-től indulva, a `tag.tag_id` pedig 200-tól, ne kelljen azonosítót kézzel beszúrni. Ha szükséges, adj megfelelő jogot a sémának. | 6 |
| 9 | ZH3 | **`pkg_hiba` hibacsomag.** Készíts egy csomagot a saját hibák kezelésére: a könyv nem található (-20200 hibakód), nincs szabad példány (-20201 hibakód), valamint egy általános alkalmazáshiba (-20000 hibakód). | 4 |
| 10 | ZH3 | **`pr_kolcsonoz(p_tag_id, p_konyv_id, p_napok DEFAULT 30)` eljárás.** A művelet elején oldd meg, hogy a könyv rekordját más tranzakció ne tudja párhuzamosan módosítani a tranzakció végéig. Ha a könyv nem létezik: írasd ki a kimenetre a hibát, a kapott paramétereket és az eljárás nevét, majd dobd a nem található könyv hibát. Ha a `peldanyszam` 0: dobd a nincs szabad példány hibát. Egyébként csökkentsd eggyel a `peldanyszam` értékét, és szúrj be egy `AKTIV` kölcsönzést (mai dátum, határidő: ma + `p_napok`). Minden egyéb hiba esetén írasd ki a hibát és a paramétereket, a hívó felé pedig adj vissza általános alkalmazáshibát szöveges üzenettel. | 12 |
| 11 | ZH3 | **Dinamikus SQL.** `pr_kolcsonzes_lista(p_statusz, p_datumtol)`: dinamikus SQL segítségével kérdezd le az adott státuszú, a megadott dátumtól kezdődő kölcsönzések azonosítóját, a tag nevét, a könyv címét és a kölcsönzés dátumát úgy, hogy a paramétereket ne közvetlen szövegösszefűzéssel égesd bele az utasításba. A sorokat írasd ki a kimenetre, gondoskodj a hibakezelésről és a nyitva maradt erőforrások lezárásáról. | 9 |
| 12 | ZH3 | **Ütemezett feladat.** Hozz létre egy naponta futó ütemezett feladatot, amely `KESIK` státuszra állítja azokat az `AKTIV` kölcsönzéseket, amelyeket még nem hoztak vissza és a határidejük lejárt. Váratlan hiba esetén írassa ki a hibaüzenetet a kimenetre. Készítsd el a feladat kézi elindításához szükséges utasítást is. | 6 |

<a id="mock-a-solutions"></a>
### Mock A — solutions

<details>
<summary><b>Tasks 1–3 (ZH1 part)</b></summary>

```sql
-- @tag:mock-a  solution 1
ALTER TABLE tag        ADD CONSTRAINT tag_pk        PRIMARY KEY (tag_id);
ALTER TABLE konyv      ADD CONSTRAINT konyv_pk      PRIMARY KEY (konyv_id);
ALTER TABLE kolcsonzes ADD CONSTRAINT kolcsonzes_pk PRIMARY KEY (kolcsonzes_id);

ALTER TABLE kolcsonzes ADD CONSTRAINT kolcsonzes_tag_fk   FOREIGN KEY (tag_id)   REFERENCES tag(tag_id);
ALTER TABLE kolcsonzes ADD CONSTRAINT kolcsonzes_konyv_fk FOREIGN KEY (konyv_id) REFERENCES konyv(konyv_id);

ALTER TABLE konyv      ADD CONSTRAINT konyv_isbn_uk        UNIQUE (isbn);
ALTER TABLE konyv      ADD CONSTRAINT konyv_peldany_ck     CHECK (peldanyszam >= 0);
ALTER TABLE kolcsonzes ADD CONSTRAINT kolcsonzes_statusz_ck CHECK (statusz IN ('AKTIV', 'LEZART', 'KESIK'));

-- @tag:mock-a  solution 2
CREATE OR REPLACE VIEW vw_aktiv_kolcsonzesek AS
SELECT t.nev
      ,k.cim
      ,ko.hatarido
      ,GREATEST(TRUNC(SYSDATE) - TRUNC(ko.hatarido), 0)                    AS kesedelem_nap
      ,ROW_NUMBER() OVER (PARTITION BY t.tag_id ORDER BY ko.hatarido)      AS sorszam
FROM   kolcsonzes ko
       JOIN tag t   ON t.tag_id = ko.tag_id
       JOIN konyv k ON k.konyv_id = ko.konyv_id
WHERE  ko.visszahozva IS NULL;

CREATE INDEX kolcsonzes_ix_01 ON kolcsonzes(tag_id, statusz);

-- @tag:mock-a  solution 3
CREATE OR REPLACE VIEW vw_tag_statisztika AS
SELECT t.tag_id
      ,t.nev
      ,COUNT(ko.kolcsonzes_id)   AS kolcsonzes_db        -- COUNT(column) → 0 for members without loans
      ,MAX(ko.kolcsonzes_datum)  AS utolso_kolcsonzes
FROM   tag t
       LEFT JOIN kolcsonzes ko ON ko.tag_id = t.tag_id
GROUP BY t.tag_id, t.nev;
```

</details>

<details>
<summary><b>Tasks 4–7 (ZH2 part)</b></summary>

```sql
-- @tag:mock-a  solution 4   (as SYS)
GRANT CREATE TYPE TO konyvtar_zh;

CREATE OR REPLACE TYPE ty_konyv_type AS OBJECT
(
  konyv_id NUMBER,
  cim      VARCHAR2(300),
  CONSTRUCTOR FUNCTION ty_konyv_type RETURN SELF AS RESULT
);
/
CREATE OR REPLACE TYPE BODY ty_konyv_type AS
  CONSTRUCTOR FUNCTION ty_konyv_type RETURN SELF AS RESULT IS
  BEGIN
    RETURN;
  END;
END;
/

-- @tag:mock-a  solution 5
CREATE OR REPLACE FUNCTION get_konyv_adatok(p_konyv_id IN NUMBER) RETURN ty_konyv_type IS
  v_konyv ty_konyv_type;
BEGIN
  SELECT ty_konyv_type(k.konyv_id, k.cim)
  INTO   v_konyv
  FROM   konyv k
  WHERE  k.konyv_id = p_konyv_id;
  RETURN v_konyv;
EXCEPTION
  WHEN no_data_found THEN
    RETURN ty_konyv_type();
  WHEN too_many_rows THEN
    RETURN NULL;
END get_konyv_adatok;
/

-- @tag:mock-a  solution 6
CREATE OR REPLACE FUNCTION get_tag_konyvei(p_tag_id IN NUMBER) RETURN VARCHAR2 IS
  v_count  NUMBER;
  v_result VARCHAR2(4000);
BEGIN
  SELECT COUNT(*) INTO v_count FROM kolcsonzes ko WHERE ko.tag_id = p_tag_id;

  IF v_count = 0 THEN
    RETURN 'Nincs kolcsonzes!';
  ELSIF v_count = 1 THEN
    SELECT k.cim
    INTO   v_result
    FROM   kolcsonzes ko JOIN konyv k ON k.konyv_id = ko.konyv_id
    WHERE  ko.tag_id = p_tag_id;
  ELSE
    SELECT LISTAGG(k.cim, ',') WITHIN GROUP (ORDER BY k.cim)
    INTO   v_result
    FROM   kolcsonzes ko JOIN konyv k ON k.konyv_id = ko.konyv_id
    WHERE  ko.tag_id = p_tag_id;
  END IF;

  RETURN v_result;
END get_tag_konyvei;
/
-- get_tag_konyvei(100) → Abigél,Egri csillagok   | (102) → Nincs kolcsonzes!

-- @tag:mock-a  solution 7
CREATE OR REPLACE PACKAGE pkg_konyvtar AS
  gv_max_kolcsonzes NUMBER;

  FUNCTION  get_kesedelmi_dij(p_kolcsonzes_id IN NUMBER) RETURN NUMBER;
  PROCEDURE print_konyv_kolcsonzok(p_konyv_id IN NUMBER);
END pkg_konyvtar;
/

CREATE OR REPLACE PACKAGE BODY pkg_konyvtar AS

  FUNCTION get_kesedelmi_dij(p_kolcsonzes_id IN NUMBER) RETURN NUMBER IS
    v_dij NUMBER;
  BEGIN
    SELECT GREATEST(TRUNC(NVL(ko.visszahozva, SYSDATE)) - TRUNC(ko.hatarido), 0) * k.napi_kesedelmi_dij
    INTO   v_dij
    FROM   kolcsonzes ko
           JOIN konyv k ON k.konyv_id = ko.konyv_id
    WHERE  ko.kolcsonzes_id = p_kolcsonzes_id;
    RETURN v_dij;
  EXCEPTION
    WHEN no_data_found THEN RETURN -1;
    WHEN too_many_rows THEN RETURN -2;
  END get_kesedelmi_dij;

  PROCEDURE print_konyv_kolcsonzok(p_konyv_id IN NUMBER) IS
    v_cim konyv.cim%TYPE;

    CURSOR cur_tagok(cp_konyv_id NUMBER) IS
      SELECT DISTINCT t.nev
      FROM   kolcsonzes ko JOIN tag t ON t.tag_id = ko.tag_id
      WHERE  ko.konyv_id = cp_konyv_id
      ORDER BY t.nev;
  BEGIN
    BEGIN
      SELECT k.cim INTO v_cim FROM konyv k WHERE k.konyv_id = p_konyv_id;
    EXCEPTION
      WHEN no_data_found THEN
        dbms_output.put_line('Nem talalhato konyv: ' || p_konyv_id);
        RETURN;
      WHEN too_many_rows THEN
        dbms_output.put_line('Tul sok konyv az azonositora: ' || p_konyv_id);
        RETURN;
    END;

    dbms_output.put_line('Konyv: ' || v_cim);
    FOR r IN cur_tagok(p_konyv_id) LOOP
      dbms_output.put_line('  Kolcsonzo: ' || r.nev);
    END LOOP;
  END print_konyv_kolcsonzok;

BEGIN
  gv_max_kolcsonzes := 3;
END pkg_konyvtar;
/
-- pkg_konyvtar.get_kesedelmi_dij(4) → 10 days * 60 = 600 ; (1) → 0 ; (99) → -1
```

</details>

<details>
<summary><b>Tasks 8–12 (ZH3 part)</b></summary>

```sql
-- @tag:mock-a  solution 8   (as SYS)
GRANT CREATE TRIGGER TO konyvtar_zh;
GRANT CREATE JOB     TO konyvtar_zh;      -- for task 12

CREATE SEQUENCE kolcsonzes_seq START WITH 5000 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE tag_seq        START WITH 200  INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER kolcsonzes_bi_trg
  BEFORE INSERT ON kolcsonzes
  FOR EACH ROW
BEGIN
  IF :new.kolcsonzes_id IS NULL THEN
    :new.kolcsonzes_id := kolcsonzes_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER tag_bi_trg
  BEFORE INSERT ON tag
  FOR EACH ROW
BEGIN
  IF :new.tag_id IS NULL THEN
    :new.tag_id := tag_seq.NEXTVAL;
  END IF;
END;
/

-- @tag:mock-a  solution 9
CREATE OR REPLACE PACKAGE pkg_hiba AS
  gc_general_code         CONSTANT NUMBER := -20000;
  gc_konyv_not_found_code CONSTANT NUMBER := -20200;
  gc_nincs_peldany_code   CONSTANT NUMBER := -20201;

  general_exc         EXCEPTION;
  PRAGMA EXCEPTION_INIT(general_exc, -20000);
  konyv_not_found_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(konyv_not_found_exc, -20200);
  nincs_peldany_exc   EXCEPTION;
  PRAGMA EXCEPTION_INIT(nincs_peldany_exc, -20201);
END pkg_hiba;
/

-- @tag:mock-a  solution 10
CREATE OR REPLACE PROCEDURE pr_kolcsonoz(
  p_tag_id   IN NUMBER,
  p_konyv_id IN NUMBER,
  p_napok    IN NUMBER DEFAULT 30
) IS
  v_peldany konyv.peldanyszam%TYPE;
BEGIN
  SELECT k.peldanyszam
  INTO   v_peldany
  FROM   konyv k
  WHERE  k.konyv_id = p_konyv_id
  FOR UPDATE;

  IF v_peldany <= 0 THEN
    raise_application_error(pkg_hiba.gc_nincs_peldany_code,
                            'Nincs szabad peldany a konyvbol: ' || p_konyv_id);
  END IF;

  UPDATE konyv k
  SET    k.peldanyszam = k.peldanyszam - 1
  WHERE  k.konyv_id = p_konyv_id;

  INSERT INTO kolcsonzes (tag_id, konyv_id, kolcsonzes_datum, hatarido, statusz)
  VALUES (p_tag_id, p_konyv_id, TRUNC(SYSDATE), TRUNC(SYSDATE) + p_napok, 'AKTIV');

EXCEPTION
  WHEN no_data_found THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Eljaras: ' || $$PLSQL_UNIT);
    dbms_output.put_line('Parameterek: p_tag_id=' || p_tag_id || ', p_konyv_id=' || p_konyv_id ||
                         ', p_napok=' || p_napok);
    raise_application_error(pkg_hiba.gc_konyv_not_found_code, 'A konyv nem talalhato: ' || p_konyv_id);

  WHEN pkg_hiba.nincs_peldany_exc THEN
    RAISE;

  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_tag_id=' || p_tag_id || ', p_konyv_id=' || p_konyv_id ||
                         ', p_napok=' || p_napok);
    raise_application_error(pkg_hiba.gc_general_code, 'Varatlan hiba kolcsonzeskor: ' || SQLERRM);
END pr_kolcsonoz;
/
-- pr_kolcsonoz(102, 1)   → OK, new loan id 5000, Egri csillagok 3 → 2
-- pr_kolcsonoz(102, 3)   → ORA-20201 (0 copies)
-- pr_kolcsonoz(102, 99)  → output + ORA-20200
-- pr_kolcsonoz(999, 1)   → FK violation → output + ORA-20000

-- @tag:mock-a  solution 11
CREATE OR REPLACE PROCEDURE pr_kolcsonzes_lista(
  p_statusz  IN VARCHAR2,
  p_datumtol IN DATE
) IS
  v_sql   VARCHAR2(1000);
  v_cur   SYS_REFCURSOR;
  v_id    kolcsonzes.kolcsonzes_id%TYPE;
  v_nev   tag.nev%TYPE;
  v_cim   konyv.cim%TYPE;
  v_datum kolcsonzes.kolcsonzes_datum%TYPE;
BEGIN
  v_sql := 'SELECT ko.kolcsonzes_id, t.nev, k.cim, ko.kolcsonzes_datum
            FROM   kolcsonzes ko
                   JOIN tag t   ON t.tag_id = ko.tag_id
                   JOIN konyv k ON k.konyv_id = ko.konyv_id
            WHERE  ko.statusz = :b_statusz
            AND    ko.kolcsonzes_datum >= :b_datumtol
            ORDER BY ko.kolcsonzes_datum';

  OPEN v_cur FOR v_sql USING p_statusz, p_datumtol;
  LOOP
    FETCH v_cur INTO v_id, v_nev, v_cim, v_datum;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_nev || ' | ' || v_cim || ' | ' || TO_CHAR(v_datum, 'yyyy.mm.dd'));
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM);
    RAISE;
END pr_kolcsonzes_lista;
/
-- BEGIN pr_kolcsonzes_lista('AKTIV', DATE '2026-11-01'); END;   → loans 2 and 3

-- @tag:mock-a  solution 12
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_KESO_KOLCSONZESEK',
    job_type        => 'PLSQL_BLOCK',
    job_action      => q'[
      BEGIN
        UPDATE kolcsonzes ko
        SET    ko.statusz = 'KESIK'
        WHERE  ko.statusz = 'AKTIV'
        AND    ko.visszahozva IS NULL
        AND    ko.hatarido < TRUNC(SYSDATE);
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          dbms_output.put_line('Hiba: ' || SQLERRM);
      END;]',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY; BYHOUR=0; BYMINUTE=30; BYSECOND=0',
    enabled         => TRUE);
END;
/
BEGIN
  dbms_scheduler.run_job(job_name => 'JOB_KESO_KOLCSONZESEK', use_current_session => TRUE);
END;
/
-- loan 2 (deadline 2026-11-30) becomes KESIK
```

</details>

[↑ back to top](#toc)

---

<a id="mock-b"></a>
## 11. Mock test B — Autószerviz (`AUTOSZERVIZ_ZH`)

`-- @tag:mock-b`

This one follows the ZH3 flow: the tables start empty, **task 1 must be done before the insert script runs**.

### Init script (run as SYS)

```sql
-- @tag:mock-b  init
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'AUTOSZERVIZ_ZH';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER AUTOSZERVIZ_ZH CASCADE';
  END IF;
END;
/

CREATE USER autoszerviz_zh IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO autoszerviz_zh;

ALTER SESSION SET CURRENT_SCHEMA = autoszerviz_zh;

CREATE TABLE ugyfel (
  ugyfel_id    NUMBER         CONSTRAINT pk_ugyfel PRIMARY KEY,
  nev          VARCHAR2(200)  NOT NULL,
  telefonszam  VARCHAR2(50)   NOT NULL,
  email        VARCHAR2(150)
);

CREATE TABLE auto (
  auto_id    NUMBER         CONSTRAINT pk_auto PRIMARY KEY,
  ugyfel_id  NUMBER         NOT NULL,
  rendszam   VARCHAR2(20)   NOT NULL,
  tipus      VARCHAR2(100)  NOT NULL,
  evjarat    NUMBER(4)      NOT NULL
);

CREATE TABLE munkalap (
  munkalap_id     NUMBER         CONSTRAINT pk_munkalap PRIMARY KEY,
  auto_id         NUMBER         NOT NULL,
  leiras          VARCHAR2(500)  NOT NULL,
  statusz         VARCHAR2(30)   NOT NULL,
  munkaora        NUMBER         NOT NULL,
  oradij          NUMBER         NOT NULL,
  felvetel_datum  DATE           NOT NULL,
  hatarido        DATE           NOT NULL
);
```

### Insert script (run **after task 1**, do not modify)

```sql
-- @tag:mock-b  insert
-- Ügyfelek (várható azonosítók: 500 .. 502)
INSERT INTO ugyfel (nev, telefonszam, email) VALUES ('Varga Tamás',  '+36301112233', 'varga.tamas@pelda.hu');
INSERT INTO ugyfel (nev, telefonszam, email) VALUES ('Molnár Kft.',  '+3614445566',  'iroda@molnarkft.hu');
INSERT INTO ugyfel (nev, telefonszam, email) VALUES ('Papp Júlia',   '+36207778899', NULL);

-- Autók (várható azonosítók: 2000 .. 2002)
INSERT INTO auto (ugyfel_id, rendszam, tipus, evjarat) VALUES (500, 'ABC-123',   'Opel Astra',    2012);
INSERT INTO auto (ugyfel_id, rendszam, tipus, evjarat) VALUES (500, 'AA-BB-456', 'Skoda Octavia', 2021);
INSERT INTO auto (ugyfel_id, rendszam, tipus, evjarat) VALUES (501, 'XYZ-789',   'Ford Transit',  2018);

-- Munkalapok (várható azonosítók: 70000 .. 70004)
INSERT INTO munkalap (auto_id, leiras, statusz, munkaora, oradij, felvetel_datum, hatarido)
VALUES (2000, 'Olajcsere',                  'KESZ',          1.5, 12000, DATE '2026-10-05', DATE '2026-10-06');
INSERT INTO munkalap (auto_id, leiras, statusz, munkaora, oradij, felvetel_datum, hatarido)
VALUES (2000, 'Fékbetét csere',             'JAVITAS_ALATT', 3,   14000, DATE '2026-11-20', DATE '2026-11-25');
INSERT INTO munkalap (auto_id, leiras, statusz, munkaora, oradij, felvetel_datum, hatarido)
VALUES (2001, 'Műszaki vizsga felkészítés', 'FELVEVE',       0,   15000, DATE '2026-12-01', DATE '2027-01-15');
INSERT INTO munkalap (auto_id, leiras, statusz, munkaora, oradij, felvetel_datum, hatarido)
VALUES (2002, 'Motor generál',              'JAVITAS_ALATT', 24,  18000, DATE '2026-11-02', DATE '2026-12-01');
INSERT INTO munkalap (auto_id, leiras, statusz, munkaora, oradij, felvetel_datum, hatarido)
VALUES (2002, 'Kuplung csere',              'JAVITAS_ALATT', 8,   16000, DATE '2026-12-02', DATE '2027-02-10');

COMMIT;
```

### Feladatok (12 feladat, 90 perc)

| # | Blokk | Feladat | ~perc |
|---|---|---|---|
| 1 | ZH3 | **Automatikus azonosítók.** Az init sql futtatása után oldd meg, hogy az insert sql módosítás nélkül futtatható legyen: az azonosítók automatikusan kerüljenek kitöltésre; az `ugyfel` tábla azonosítója 500-tól, az `auto` tábláé 2000-től, a `munkalap` tábláé 70000-től induljon. Ezután futtasd az insert sql-t. | 7 |
| 2 | ZH1 | **Megszorítások.** Idegen kulcsok: `auto → ugyfel` és `munkalap → auto`. Az `auto.rendszam` legyen egyedi. A `munkalap.munkaora` nem lehet negatív, az `oradij` legyen pozitív, a `hatarido` nem lehet korábbi a `felvetel_datum` értékénél. A `statusz` értéke csak `FELVEVE`, `JAVITAS_ALATT`, `KESZ` vagy `KESESBEN` lehet. | 7 |
| 3 | ZH1 | **Táblamódosítás.** Nevezd át a `munkalap.leiras` oszlopot `hiba_leiras` névre. Adj a táblához egy `modositva` oszlopot (dátum, alapértéke az aktuális időpont, kötelező). Lásd el megjegyzéssel a `munkalap` táblát. | 4 |
| 4 | ZH1 | **Nézet + index.** `vw_nyitott_munkalapok`: minden nem `KESZ` státuszú munkalaphoz az ügyfél neve, a rendszám, a hiba leírása, a státusz, a határidő, a munkadíj (munkaóra × óradíj), valamint minden sorban az adott ügyfél nyitott munkalapjainak száma. Hozz létre indexet a munkalapok státusz és határidő szerinti kereséséhez. | 8 |
| 5 | ZH2 | **Típus.** Hozz létre egy `ty_auto_type` nevű típust, ha szükséges, akkor adj megfelelő jogot a sémának. Attribútumai: autóazonosító, rendszám és típus. Készíts hozzá egy paraméter nélküli konstruktort. | 5 |
| 6 | ZH2 | **Függvény.** `get_auto_adatok(p_auto_id)`: visszatérési értéke `ty_auto_type`. Ha nincs ilyen adat, térjen vissza a paraméter nélküli konstruktorral; ha túl sok sor térne vissza, akkor `NULL`-lal. | 5 |
| 7 | ZH2 | **Függvény.** `get_rendszamok_by_ugyfel(p_ugyfel_id)`: ha az ügyfélnek 0 autója van, térjen vissza a `'Nincs auto!'` szöveggel; ha pontosan 1, kérdezze le azt az egy rendszámot; ha több, fűzd össze a rendszámokat vesszővel elválasztva, rendezve. | 7 |
| 8 | ZH2 | **`pkg_szerviz` csomag** (fejléc és törzs). Legyen egy `gv_kedvezmeny_hatar` változó, amelyet a csomag inicializációs blokkjában állíts be 10-re. `get_munkadij(p_munkalap_id)` függvény: munkaóra × óradíj; ha nincs adat, -1; ha túl sok sor lenne, -2. `oradij_kedvezmeny(p_munkalap_id)` eljárás: ha a munkalap munkaórája nagyobb, mint a `gv_kedvezmeny_hatar`, csökkentsd az óradíját 10%-kal; ha nincs eredmény vagy túl sok találat lenne, kezeld konzolos hibaüzenettel. `print_ugyfel_autok(p_ugyfel_id)` eljárás: írasd ki az ügyfél nevét (kezeld, ha nem található vagy túl sok eredmény lenne), majd kurzor segítségével írasd ki az autóinak rendszámát és típusát. | 14 |
| 9 | ZH3 | **`pkg_szerviz_hiba` hibacsomag.** A munkalap nem található (-20300 hibakód), érvénytelen munkaóra (-20301 hibakód), általános alkalmazáshiba (-20000 hibakód), valamint egy névvel ellátott kivétel az Oracle „resource busy” hibájára (ORA-00054). | 5 |
| 10 | ZH3 | **`pr_munkalap_lezar(p_munkalap_id, p_munkaora)` eljárás.** A művelet elején zárold a munkalap rekordját; ha azt már egy másik tranzakció zárolja, **ne** várakozz: írj ki üzenetet a kimenetre, és dobj általános alkalmazáshibát. Ha a `p_munkaora` nem pozitív, dobd az érvénytelen munkaóra hibát. Ha a munkalap nem létezik, írasd ki a hibát, a paramétereket és az eljárás nevét, majd dobd a nem található munkalap hibát. Egyébként állítsd be a munkaórát, a `KESZ` státuszt és a `modositva` oszlopot. Minden egyéb hiba esetén írasd ki a hibát és a paramétereket, a hívó felé pedig adj vissza általános alkalmazáshibát szöveges üzenettel. | 12 |
| 11 | ZH3 | **Dinamikus SQL.** `pr_munkalap_lista(p_statusz, p_min_munkaora, p_rendezes DEFAULT 'HATARIDO')`: listázd az adott státuszú, a megadott értéknél nagyobb munkaórájú munkalapok azonosítóját, rendszámát, munkaóráját és határidejét. A `p_rendezes` a rendezést választja ki: `'HATARIDO'` (határidő szerint növekvő) vagy `'MUNKAORA'` (munkaóra szerint csökkenő); minden más érték hiba. Az értékeket bind változóként add át, a rendezés legyen védett az SQL injection ellen. A sorokat írasd ki, gondoskodj a hibakezelésről és a nyitva maradt erőforrások lezárásáról. | 10 |
| 12 | ZH3 | **Ütemezett feladat.** Írj egy `pr_kesesben_jelol` nevű eljárást, amely `KESESBEN` státuszra állítja azokat a `FELVEVE` / `JAVITAS_ALATT` státuszú munkalapokat, amelyeknek a határideje lejárt, váratlan hiba esetén pedig kiírja a hibaüzenetet a kimenetre. Ütemezd óránkénti futásra tárolt eljárást hívó feladatként, és készítsd el a kézi elindításához szükséges utasítást is. | 6 |

<a id="mock-b-solutions"></a>
### Mock B — solutions

<details>
<summary><b>Task 1 (auto IDs) and tasks 2–4 (ZH1 part)</b></summary>

```sql
-- @tag:mock-b  solution 1 — sequence + BEFORE INSERT trigger
-- as SYS first:  GRANT CREATE TRIGGER TO autoszerviz_zh;
CREATE SEQUENCE ugyfel_seq   START WITH 500   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE auto_seq     START WITH 2000  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE munkalap_seq START WITH 70000 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER ugyfel_bi_trg
  BEFORE INSERT ON ugyfel FOR EACH ROW
BEGIN
  IF :new.ugyfel_id IS NULL THEN :new.ugyfel_id := ugyfel_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER auto_bi_trg
  BEFORE INSERT ON auto FOR EACH ROW
BEGIN
  IF :new.auto_id IS NULL THEN :new.auto_id := auto_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER munkalap_bi_trg
  BEFORE INSERT ON munkalap FOR EACH ROW
BEGIN
  IF :new.munkalap_id IS NULL THEN :new.munkalap_id := munkalap_seq.NEXTVAL; END IF;
END;
/

-- 12c+ only, no trigger: ALTER TABLE ugyfel MODIFY (ugyfel_id DEFAULT ugyfel_seq.NEXTVAL);

-- run the insert script, then check:
SELECT MIN(ugyfel_id), MIN(auto_id) FROM ugyfel, auto;       -- 500, 2000
SELECT MIN(munkalap_id), MAX(munkalap_id) FROM munkalap;     -- 70000, 70004

-- @tag:mock-b  solution 2
ALTER TABLE auto     ADD CONSTRAINT auto_ugyfel_fk   FOREIGN KEY (ugyfel_id) REFERENCES ugyfel(ugyfel_id);
ALTER TABLE munkalap ADD CONSTRAINT munkalap_auto_fk FOREIGN KEY (auto_id)   REFERENCES auto(auto_id);

ALTER TABLE auto     ADD CONSTRAINT auto_rendszam_uk     UNIQUE (rendszam);
ALTER TABLE munkalap ADD CONSTRAINT munkalap_munkaora_ck CHECK (munkaora >= 0);
ALTER TABLE munkalap ADD CONSTRAINT munkalap_oradij_ck   CHECK (oradij > 0);
ALTER TABLE munkalap ADD CONSTRAINT munkalap_datum_ck    CHECK (hatarido >= felvetel_datum);
ALTER TABLE munkalap ADD CONSTRAINT munkalap_statusz_ck
  CHECK (statusz IN ('FELVEVE', 'JAVITAS_ALATT', 'KESZ', 'KESESBEN'));

-- @tag:mock-b  solution 3
ALTER TABLE munkalap RENAME COLUMN leiras TO hiba_leiras;
ALTER TABLE munkalap ADD (modositva DATE DEFAULT SYSDATE NOT NULL);
COMMENT ON TABLE munkalap IS 'Szerviz munkalapok';

-- @tag:mock-b  solution 4
CREATE OR REPLACE VIEW vw_nyitott_munkalapok AS
SELECT u.nev
      ,a.rendszam
      ,m.hiba_leiras
      ,m.statusz
      ,m.hatarido
      ,m.munkaora * m.oradij                       AS munkadij
      ,COUNT(*) OVER (PARTITION BY u.ugyfel_id)    AS ugyfel_nyitott_db
FROM   munkalap m
       JOIN auto a   ON a.auto_id = m.auto_id
       JOIN ugyfel u ON u.ugyfel_id = a.ugyfel_id
WHERE  m.statusz <> 'KESZ';

CREATE INDEX munkalap_ix_01 ON munkalap(statusz, hatarido);
```

</details>

<details>
<summary><b>Tasks 5–8 (ZH2 part)</b></summary>

```sql
-- @tag:mock-b  solution 5   (as SYS)
GRANT CREATE TYPE TO autoszerviz_zh;

CREATE OR REPLACE TYPE ty_auto_type AS OBJECT
(
  auto_id  NUMBER,
  rendszam VARCHAR2(20),
  tipus    VARCHAR2(100),
  CONSTRUCTOR FUNCTION ty_auto_type RETURN SELF AS RESULT
);
/
CREATE OR REPLACE TYPE BODY ty_auto_type AS
  CONSTRUCTOR FUNCTION ty_auto_type RETURN SELF AS RESULT IS
  BEGIN
    RETURN;
  END;
END;
/

-- @tag:mock-b  solution 6
CREATE OR REPLACE FUNCTION get_auto_adatok(p_auto_id IN NUMBER) RETURN ty_auto_type IS
  v_auto ty_auto_type;
BEGIN
  SELECT ty_auto_type(a.auto_id, a.rendszam, a.tipus)
  INTO   v_auto
  FROM   auto a
  WHERE  a.auto_id = p_auto_id;
  RETURN v_auto;
EXCEPTION
  WHEN no_data_found THEN
    RETURN ty_auto_type();
  WHEN too_many_rows THEN
    RETURN NULL;
END get_auto_adatok;
/

-- @tag:mock-b  solution 7
CREATE OR REPLACE FUNCTION get_rendszamok_by_ugyfel(p_ugyfel_id IN NUMBER) RETURN VARCHAR2 IS
  v_count  NUMBER;
  v_result VARCHAR2(4000);
BEGIN
  SELECT COUNT(*) INTO v_count FROM auto a WHERE a.ugyfel_id = p_ugyfel_id;

  IF v_count = 0 THEN
    RETURN 'Nincs auto!';
  ELSIF v_count = 1 THEN
    SELECT a.rendszam INTO v_result FROM auto a WHERE a.ugyfel_id = p_ugyfel_id;
  ELSE
    SELECT LISTAGG(a.rendszam, ',') WITHIN GROUP (ORDER BY a.rendszam)
    INTO   v_result
    FROM   auto a
    WHERE  a.ugyfel_id = p_ugyfel_id;
  END IF;

  RETURN v_result;
END get_rendszamok_by_ugyfel;
/
-- (500) → AA-BB-456,ABC-123 | (501) → XYZ-789 | (502) → Nincs auto!

-- @tag:mock-b  solution 8
CREATE OR REPLACE PACKAGE pkg_szerviz AS
  gv_kedvezmeny_hatar NUMBER;

  FUNCTION  get_munkadij(p_munkalap_id IN NUMBER) RETURN NUMBER;
  PROCEDURE oradij_kedvezmeny(p_munkalap_id IN NUMBER);
  PROCEDURE print_ugyfel_autok(p_ugyfel_id IN NUMBER);
END pkg_szerviz;
/

CREATE OR REPLACE PACKAGE BODY pkg_szerviz AS

  FUNCTION get_munkadij(p_munkalap_id IN NUMBER) RETURN NUMBER IS
    v_munkaora munkalap.munkaora%TYPE;
    v_oradij   munkalap.oradij%TYPE;
  BEGIN
    SELECT m.munkaora, m.oradij
    INTO   v_munkaora, v_oradij
    FROM   munkalap m
    WHERE  m.munkalap_id = p_munkalap_id;
    RETURN v_munkaora * v_oradij;
  EXCEPTION
    WHEN no_data_found THEN RETURN -1;
    WHEN too_many_rows THEN RETURN -2;
  END get_munkadij;

  PROCEDURE oradij_kedvezmeny(p_munkalap_id IN NUMBER) IS
    v_munkaora munkalap.munkaora%TYPE;
  BEGIN
    SELECT m.munkaora INTO v_munkaora FROM munkalap m WHERE m.munkalap_id = p_munkalap_id;

    IF v_munkaora > gv_kedvezmeny_hatar THEN
      UPDATE munkalap m
      SET    m.oradij = m.oradij * 0.9
      WHERE  m.munkalap_id = p_munkalap_id;
    END IF;
  EXCEPTION
    WHEN no_data_found THEN
      dbms_output.put_line('Nincs ilyen munkalap: ' || p_munkalap_id);
    WHEN too_many_rows THEN
      dbms_output.put_line('Tul sok talalat a munkalap azonositora: ' || p_munkalap_id);
  END oradij_kedvezmeny;

  PROCEDURE print_ugyfel_autok(p_ugyfel_id IN NUMBER) IS
    v_nev ugyfel.nev%TYPE;

    CURSOR cur_autok(cp_ugyfel_id NUMBER) IS
      SELECT a.rendszam, a.tipus
      FROM   auto a
      WHERE  a.ugyfel_id = cp_ugyfel_id
      ORDER BY a.rendszam;
  BEGIN
    BEGIN
      SELECT u.nev INTO v_nev FROM ugyfel u WHERE u.ugyfel_id = p_ugyfel_id;
    EXCEPTION
      WHEN no_data_found THEN
        dbms_output.put_line('Nem talalhato ugyfel: ' || p_ugyfel_id);
        RETURN;
      WHEN too_many_rows THEN
        dbms_output.put_line('Tul sok ugyfel az azonositora: ' || p_ugyfel_id);
        RETURN;
    END;

    dbms_output.put_line('Ugyfel: ' || v_nev);
    FOR r IN cur_autok(p_ugyfel_id) LOOP
      dbms_output.put_line('  ' || r.rendszam || ' - ' || r.tipus);
    END LOOP;
  END print_ugyfel_autok;

BEGIN
  gv_kedvezmeny_hatar := 10;
END pkg_szerviz;
/
-- get_munkadij(70003) → 24 * 18000 = 432000 ; oradij_kedvezmeny(70003) → 18000 becomes 16200
```

</details>

<details>
<summary><b>Tasks 9–12 (ZH3 part)</b></summary>

```sql
-- @tag:mock-b  solution 9
CREATE OR REPLACE PACKAGE pkg_szerviz_hiba AS
  gc_general_code            CONSTANT NUMBER := -20000;
  gc_munkalap_not_found_code CONSTANT NUMBER := -20300;
  gc_invalid_munkaora_code   CONSTANT NUMBER := -20301;

  general_exc            EXCEPTION;
  PRAGMA EXCEPTION_INIT(general_exc, -20000);
  munkalap_not_found_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(munkalap_not_found_exc, -20300);
  invalid_munkaora_exc   EXCEPTION;
  PRAGMA EXCEPTION_INIT(invalid_munkaora_exc, -20301);

  rekord_foglalt_exc     EXCEPTION;                 -- ORA-00054: resource busy (NOWAIT)
  PRAGMA EXCEPTION_INIT(rekord_foglalt_exc, -54);
END pkg_szerviz_hiba;
/

-- @tag:mock-b  solution 10
CREATE OR REPLACE PROCEDURE pr_munkalap_lezar(
  p_munkalap_id IN NUMBER,
  p_munkaora    IN NUMBER
) IS
  v_id munkalap.munkalap_id%TYPE;
BEGIN
  SELECT m.munkalap_id
  INTO   v_id
  FROM   munkalap m
  WHERE  m.munkalap_id = p_munkalap_id
  FOR UPDATE NOWAIT;

  IF p_munkaora IS NULL OR p_munkaora <= 0 THEN
    raise_application_error(pkg_szerviz_hiba.gc_invalid_munkaora_code,
                            'Ervenytelen munkaora: ' || p_munkaora);
  END IF;

  UPDATE munkalap m
  SET    m.munkaora  = p_munkaora
        ,m.statusz   = 'KESZ'
        ,m.modositva = SYSDATE
  WHERE  m.munkalap_id = p_munkalap_id;

EXCEPTION
  WHEN pkg_szerviz_hiba.rekord_foglalt_exc THEN
    dbms_output.put_line('A munkalapot masik tranzakcio zarolja: ' || p_munkalap_id);
    raise_application_error(pkg_szerviz_hiba.gc_general_code,
                            'A munkalap jelenleg foglalt: ' || p_munkalap_id);

  WHEN no_data_found THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Eljaras: ' || $$PLSQL_UNIT);
    dbms_output.put_line('Parameterek: p_munkalap_id=' || p_munkalap_id || ', p_munkaora=' || p_munkaora);
    raise_application_error(pkg_szerviz_hiba.gc_munkalap_not_found_code,
                            'A munkalap nem talalhato: ' || p_munkalap_id);

  WHEN pkg_szerviz_hiba.invalid_munkaora_exc THEN
    RAISE;

  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_munkalap_id=' || p_munkalap_id || ', p_munkaora=' || p_munkaora);
    raise_application_error(pkg_szerviz_hiba.gc_general_code,
                            'Varatlan hiba a munkalap lezarasakor: ' || SQLERRM);
END pr_munkalap_lezar;
/
-- pr_munkalap_lezar(70001, 3.5) → OK | (70001, 0) → ORA-20301 | (1, 2) → output + ORA-20300
-- lock test: session 1 runs it without COMMIT, session 2 calls the same id → ORA-20000 "foglalt"

-- @tag:mock-b  solution 11
CREATE OR REPLACE PROCEDURE pr_munkalap_lista(
  p_statusz       IN VARCHAR2,
  p_min_munkaora  IN NUMBER,
  p_rendezes      IN VARCHAR2 DEFAULT 'HATARIDO'
) IS
  v_sql      VARCHAR2(1000);
  v_order    VARCHAR2(50);
  v_cur      SYS_REFCURSOR;
  v_id       munkalap.munkalap_id%TYPE;
  v_rendszam auto.rendszam%TYPE;
  v_munkaora munkalap.munkaora%TYPE;
  v_hatarido munkalap.hatarido%TYPE;
BEGIN
  -- identifiers cannot be bound → whitelist: only our own fixed strings ever reach the SQL text
  v_order := CASE UPPER(p_rendezes)
               WHEN 'HATARIDO' THEN 'm.hatarido ASC'
               WHEN 'MUNKAORA' THEN 'm.munkaora DESC'
             END;

  IF v_order IS NULL THEN
    raise_application_error(pkg_szerviz_hiba.gc_general_code, 'Ervenytelen rendezes: ' || p_rendezes);
  END IF;

  v_sql := 'SELECT m.munkalap_id, a.rendszam, m.munkaora, m.hatarido
            FROM   munkalap m
                   JOIN auto a ON a.auto_id = m.auto_id
            WHERE  m.statusz = :b_statusz
            AND    m.munkaora > :b_min_munkaora
            ORDER BY ' || v_order;

  OPEN v_cur FOR v_sql USING p_statusz, p_min_munkaora;
  LOOP
    FETCH v_cur INTO v_id, v_rendszam, v_munkaora, v_hatarido;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_rendszam || ' | ' || v_munkaora || ' | ' ||
                         TO_CHAR(v_hatarido, 'yyyy.mm.dd'));
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_statusz=' || p_statusz || ', p_min_munkaora=' || p_min_munkaora ||
                         ', p_rendezes=' || p_rendezes);
    RAISE;
END pr_munkalap_lista;
/
-- BEGIN pr_munkalap_lista('JAVITAS_ALATT', 2, 'MUNKAORA'); END;  → 70003 (24), 70004 (8), 70001 (3)

-- @tag:mock-b  solution 12   (as SYS first: GRANT CREATE JOB TO autoszerviz_zh;)
CREATE OR REPLACE PROCEDURE pr_kesesben_jelol IS
BEGIN
  UPDATE munkalap m
  SET    m.statusz   = 'KESESBEN'
        ,m.modositva = SYSDATE
  WHERE  m.statusz IN ('FELVEVE', 'JAVITAS_ALATT')
  AND    m.hatarido < TRUNC(SYSDATE);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
END pr_kesesben_jelol;
/

BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_KESESBEN_JELOL',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PR_KESESBEN_JELOL',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=HOURLY; INTERVAL=1',
    enabled         => TRUE);
END;
/
BEGIN
  dbms_scheduler.run_job(job_name => 'JOB_KESESBEN_JELOL', use_current_session => TRUE);
END;
/
-- 70001 (deadline 2026-11-25) and 70003 (deadline 2026-12-01) become KESESBEN
```

</details>

---

<a id="mock-c"></a>
## 12. Mock test C — Szálloda (`SZALLODA_ZH`)

`-- @tag:mock-c`

13 feladat. Ez a sor néhány új elemet is hoz a korábbiakhoz képest: `RANK()`, típus tagfüggvénnyel, kézi `OPEN / FETCH / CLOSE` kurzor, naplózó trigger, `FOR UPDATE WAIT`.

### Init script (run as SYS)

```sql
-- @tag:mock-c  init
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'SZALLODA_ZH';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER SZALLODA_ZH CASCADE';
  END IF;
END;
/

CREATE USER szalloda_zh IDENTIFIED BY "12345678" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO szalloda_zh;

ALTER SESSION SET CURRENT_SCHEMA = szalloda_zh;

CREATE TABLE vendeg (
  vendeg_id    NUMBER         NOT NULL,
  nev          VARCHAR2(200)  NOT NULL,
  email        VARCHAR2(150),
  torzsvendeg  CHAR(1)        NOT NULL
);

CREATE TABLE szoba (
  szoba_id   NUMBER        NOT NULL,
  szobaszam  VARCHAR2(10)  NOT NULL,
  tipus      VARCHAR2(30)  NOT NULL,
  ferohely   NUMBER        NOT NULL,
  ar_per_ej  NUMBER        NOT NULL
);

CREATE TABLE foglalas (
  foglalas_id  NUMBER        NOT NULL,
  vendeg_id    NUMBER        NOT NULL,
  szoba_id     NUMBER        NOT NULL,
  erkezes      DATE          NOT NULL,
  tavozas      DATE          NOT NULL,
  statusz      VARCHAR2(30)  NOT NULL,
  fizetendo    NUMBER        NOT NULL
);

INSERT INTO vendeg (vendeg_id, nev, email, torzsvendeg) VALUES (10, 'Horváth Dóra', 'horvath.dora@pelda.hu', 'I');
INSERT INTO vendeg (vendeg_id, nev, email, torzsvendeg) VALUES (11, 'Balogh Márk',  'balogh.mark@pelda.hu',  'N');
INSERT INTO vendeg (vendeg_id, nev, email, torzsvendeg) VALUES (12, 'Fehér Zita',   NULL,                    'N');

INSERT INTO szoba (szoba_id, szobaszam, tipus, ferohely, ar_per_ej) VALUES (1, '101', 'EGYAGYAS',   1, 18000);
INSERT INTO szoba (szoba_id, szobaszam, tipus, ferohely, ar_per_ej) VALUES (2, '102', 'KETAGYAS',   2, 26000);
INSERT INTO szoba (szoba_id, szobaszam, tipus, ferohely, ar_per_ej) VALUES (3, '201', 'LAKOSZTALY', 4, 55000);
INSERT INTO szoba (szoba_id, szobaszam, tipus, ferohely, ar_per_ej) VALUES (4, '202', 'KETAGYAS',   2, 28000);

INSERT INTO foglalas (foglalas_id, vendeg_id, szoba_id, erkezes, tavozas, statusz, fizetendo)
VALUES (1, 10, 1, DATE '2026-11-10', DATE '2026-11-13', 'LEZART', 54000);
INSERT INTO foglalas (foglalas_id, vendeg_id, szoba_id, erkezes, tavozas, statusz, fizetendo)
VALUES (2, 10, 3, DATE '2026-12-20', DATE '2026-12-27', 'FOGLALT', 385000);
INSERT INTO foglalas (foglalas_id, vendeg_id, szoba_id, erkezes, tavozas, statusz, fizetendo)
VALUES (3, 11, 2, DATE '2026-12-01', DATE '2026-12-03', 'FOGLALT', 52000);
INSERT INTO foglalas (foglalas_id, vendeg_id, szoba_id, erkezes, tavozas, statusz, fizetendo)
VALUES (4, 11, 2, DATE '2026-10-05', DATE '2026-10-06', 'LEZART', 26000);
INSERT INTO foglalas (foglalas_id, vendeg_id, szoba_id, erkezes, tavozas, statusz, fizetendo)
VALUES (5, 10, 4, DATE '2026-12-04', DATE '2026-12-08', 'BEJELENTKEZETT', 112000);

COMMIT;
```

### Feladatok (13 feladat, 90 perc)

| # | Blokk | Feladat | ~perc |
|---|---|---|---|
| 1 | ZH1 | **Megszorítások.** Adj névvel ellátott elsődleges kulcsot mindhárom táblához. Idegen kulcsok: `foglalas → vendeg` és `foglalas → szoba`. A `szoba.szobaszam` legyen egyedi. A `szoba.ferohely` 1 és 6 közötti érték lehet. A `foglalas.tavozas` legyen későbbi, mint az `erkezes`. A `vendeg.torzsvendeg` értéke csak `'I'` vagy `'N'` lehet. A `foglalas.statusz` értéke csak `FOGLALT`, `BEJELENTKEZETT`, `LEZART`, `LEMONDVA` vagy `NEM_JELENT_MEG` lehet. | 6 |
| 2 | ZH1 | **Nézet + index.** `vw_foglalas_reszletek`: minden foglaláshoz a vendég neve, a szobaszám, az érkezés, a távozás, az éjszakák száma, a fizetendő összeg, valamint a foglalás vendégen belüli rangsora a fizetendő összeg szerint csökkenő sorrendben (azonos összeg azonos helyezést kapjon). Hozz létre indexet a foglalások szoba és érkezés szerinti kereséséhez. | 7 |
| 3 | ZH1 | **Összesítő nézet.** `vw_szoba_bevetel`: szobánként egy sor (a foglalás nélküli szobák is szerepeljenek) a szobaszámmal, a típussal, a nem `LEMONDVA` státuszú foglalások számával és azok fizetendő összegének összegével (foglalás nélkül 0). | 5 |
| 4 | ZH2 | **Típus.** Hozz létre egy `ty_szoba_type` nevű típust, ha szükséges, akkor adj megfelelő jogot a sémának. Attribútumai: szobaazonosító, szobaszám és éjszakánkénti ár. Készíts hozzá egy paraméter nélküli konstruktort, valamint egy `leiras` nevű tagfüggvényt, amely a `'<szobaszám> (<ár> Ft/ej)'` formátumú szöveggel tér vissza. | 6 |
| 5 | ZH2 | **Függvény.** `get_szoba_adatok(p_szoba_id)`: visszatérési értéke `ty_szoba_type`. Ha nincs ilyen adat, térjen vissza a paraméter nélküli konstruktorral; ha túl sok sor térne vissza, akkor `NULL`-lal. | 5 |
| 6 | ZH2 | **Függvény.** `get_vendeg_szobai(p_vendeg_id)`: adja vissza azoknak a szobáknak a számát, amelyeket a vendég valaha lefoglalt; minden szoba csak egyszer szerepeljen. Ha 0 különböző szoba van, térjen vissza a `'Nincs foglalas!'` szöveggel; ha pontosan 1, kérdezze le azt az egy szobaszámot; ha több, fűzd össze a szobaszámokat vesszővel elválasztva, rendezve. | 7 |
| 7 | ZH2 | **`pkg_szalloda` csomag** (fejléc és törzs). Legyen egy `gv_torzsvendeg_kedvezmeny` változó (százalék), amelyet a csomag inicializációs blokkjában állíts be 15-re. `get_foglalas_ar(p_foglalas_id)` függvény: éjszakák száma × a szoba éjszakánkénti ára; ha a vendég törzsvendég (`'I'`), az összeget csökkentsd a csomagszintű változóban megadott százalékkal. Ha nincs adat, -1; ha túl sok sor lenne, -2. `ar_frissites(p_foglalas_id)` eljárás: állítsa a foglalás `fizetendo` értékét az előző függvénnyel számolt árra; ha a foglalás nem található vagy túl sok találat lenne, kezeld konzolos hibaüzenettel. `print_szoba_foglalasok(p_szoba_id)` eljárás: írasd ki a szobaszámot (kezeld, ha nem található vagy túl sok eredmény lenne), majd **kézzel megnyitott, léptetett és lezárt** kurzorral írasd ki a szoba foglalásaihoz a vendég nevét, az érkezést és a távozást. | 14 |
| 8 | ZH3 | **Automatikus azonosítók.** A `foglalas.foglalas_id` automatikusan kerüljön kitöltésre 1000-től indulva, a `vendeg.vendeg_id` pedig 100-tól. Ha szükséges, adj megfelelő jogot a sémának. | 5 |
| 9 | ZH3 | **Naplózó trigger.** Hozz létre egy `foglalas_naplo` táblát (foglalásazonosító, régi státusz, új státusz, módosító felhasználó, módosítás időpontja), és egy triggert, amely a foglalás státuszának tényleges megváltozásakor naplóbejegyzést ír ebbe a táblába. | 7 |
| 10 | ZH3 | **`pkg_szalloda_hiba` hibacsomag.** A foglalás nem található (-20400 hibakód), érvénytelen státuszváltás (-20401 hibakód), általános alkalmazáshiba (-20000 hibakód). | 4 |
| 11 | ZH3 | **`pr_foglalas_lemond(p_foglalas_id)` eljárás.** A művelet elején zárold a foglalás rekordját úgy, hogy legfeljebb 5 másodpercig várakozz a zárra. Ha a foglalás nem létezik: írasd ki a hibát, a paramétert és az eljárás nevét, majd dobd a nem található foglalás hibát. Ha a foglalás státusza nem `FOGLALT`, dobd az érvénytelen státuszváltás hibát. Egyébként állítsd a státuszt `LEMONDVA` értékre, a `fizetendo` értékét pedig 0-ra. Minden egyéb hiba esetén írasd ki a hibát és a paramétert, a hívó felé pedig adj vissza általános alkalmazáshibát szöveges üzenettel. | 10 |
| 12 | ZH3 | **Dinamikus SQL.** `pr_szabad_szobak(p_erkezes, p_tavozas, p_min_ferohely)`: dinamikus SQL segítségével listázd azoknak a szobáknak az azonosítóját, szobaszámát és éjszakánkénti árát, amelyek férőhelye legalább a megadott érték, és amelyekre a megadott időszakban nincs átfedő, nem `LEMONDVA` státuszú foglalás. A paramétereket ne közvetlen szövegösszefűzéssel égesd bele az utasításba. A sorokat írasd ki, gondoskodj a hibakezelésről és a nyitva maradt erőforrások lezárásáról. | 8 |
| 13 | ZH3 | **Ütemezett feladat.** Hozz létre egy naponta futó ütemezett feladatot, amely `NEM_JELENT_MEG` státuszra állítja azokat a `FOGLALT` státuszú foglalásokat, amelyeknek az érkezési napja már elmúlt. Váratlan hiba esetén írassa ki a hibaüzenetet a kimenetre. Készítsd el a feladat kézi elindításához szükséges utasítást is. | 6 |

<a id="mock-c-solutions"></a>
### Mock C — solutions

<details>
<summary><b>Tasks 1–3 (ZH1 part)</b></summary>

```sql
-- @tag:mock-c  solution 1
ALTER TABLE vendeg   ADD CONSTRAINT vendeg_pk   PRIMARY KEY (vendeg_id);
ALTER TABLE szoba    ADD CONSTRAINT szoba_pk    PRIMARY KEY (szoba_id);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_pk PRIMARY KEY (foglalas_id);

ALTER TABLE foglalas ADD CONSTRAINT foglalas_vendeg_fk FOREIGN KEY (vendeg_id) REFERENCES vendeg(vendeg_id);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_szoba_fk  FOREIGN KEY (szoba_id)  REFERENCES szoba(szoba_id);

ALTER TABLE szoba    ADD CONSTRAINT szoba_szobaszam_uk UNIQUE (szobaszam);
ALTER TABLE szoba    ADD CONSTRAINT szoba_ferohely_ck  CHECK (ferohely BETWEEN 1 AND 6);
ALTER TABLE foglalas ADD CONSTRAINT foglalas_datum_ck  CHECK (tavozas > erkezes);
ALTER TABLE vendeg   ADD CONSTRAINT vendeg_torzs_ck    CHECK (torzsvendeg IN ('I', 'N'));
ALTER TABLE foglalas ADD CONSTRAINT foglalas_statusz_ck
  CHECK (statusz IN ('FOGLALT', 'BEJELENTKEZETT', 'LEZART', 'LEMONDVA', 'NEM_JELENT_MEG'));

-- @tag:mock-c  solution 2
CREATE OR REPLACE VIEW vw_foglalas_reszletek AS
SELECT v.nev
      ,sz.szobaszam
      ,f.erkezes
      ,f.tavozas
      ,f.tavozas - f.erkezes                                               AS ejszakak
      ,f.fizetendo
      ,RANK() OVER (PARTITION BY v.vendeg_id ORDER BY f.fizetendo DESC)    AS rangsor
FROM   foglalas f
       JOIN vendeg v ON v.vendeg_id = f.vendeg_id
       JOIN szoba sz ON sz.szoba_id = f.szoba_id;

CREATE INDEX foglalas_ix_01 ON foglalas(szoba_id, erkezes);

-- @tag:mock-c  solution 3
-- the status filter belongs in the ON clause: in WHERE it would drop the rooms without bookings
CREATE OR REPLACE VIEW vw_szoba_bevetel AS
SELECT sz.szoba_id
      ,sz.szobaszam
      ,sz.tipus
      ,COUNT(f.foglalas_id)      AS foglalas_db
      ,NVL(SUM(f.fizetendo), 0)  AS bevetel
FROM   szoba sz
       LEFT JOIN foglalas f
         ON  f.szoba_id = sz.szoba_id
         AND f.statusz <> 'LEMONDVA'
GROUP BY sz.szoba_id, sz.szobaszam, sz.tipus;
```

</details>

<details>
<summary><b>Tasks 4–7 (ZH2 part)</b></summary>

```sql
-- @tag:mock-c  solution 4   (as SYS)
GRANT CREATE TYPE TO szalloda_zh;

CREATE OR REPLACE TYPE ty_szoba_type AS OBJECT
(
  szoba_id   NUMBER,
  szobaszam  VARCHAR2(10),
  ar_per_ej  NUMBER,
  CONSTRUCTOR FUNCTION ty_szoba_type RETURN SELF AS RESULT,
  MEMBER FUNCTION leiras RETURN VARCHAR2
);
/
CREATE OR REPLACE TYPE BODY ty_szoba_type AS

  CONSTRUCTOR FUNCTION ty_szoba_type RETURN SELF AS RESULT IS
  BEGIN
    RETURN;
  END;

  MEMBER FUNCTION leiras RETURN VARCHAR2 IS
  BEGIN
    RETURN SELF.szobaszam || ' (' || SELF.ar_per_ej || ' Ft/ej)';
  END;

END;
/

-- @tag:mock-c  solution 5
CREATE OR REPLACE FUNCTION get_szoba_adatok(p_szoba_id IN NUMBER) RETURN ty_szoba_type IS
  v_szoba ty_szoba_type;
BEGIN
  SELECT ty_szoba_type(sz.szoba_id, sz.szobaszam, sz.ar_per_ej)
  INTO   v_szoba
  FROM   szoba sz
  WHERE  sz.szoba_id = p_szoba_id;
  RETURN v_szoba;
EXCEPTION
  WHEN no_data_found THEN
    RETURN ty_szoba_type();
  WHEN too_many_rows THEN
    RETURN NULL;
END get_szoba_adatok;
/
-- DECLARE v ty_szoba_type; BEGIN v := get_szoba_adatok(3); dbms_output.put_line(v.leiras()); END;
-- → 201 (55000 Ft/ej)

-- @tag:mock-c  solution 6
CREATE OR REPLACE FUNCTION get_vendeg_szobai(p_vendeg_id IN NUMBER) RETURN VARCHAR2 IS
  v_count  NUMBER;
  v_result VARCHAR2(4000);
BEGIN
  SELECT COUNT(DISTINCT f.szoba_id)
  INTO   v_count
  FROM   foglalas f
  WHERE  f.vendeg_id = p_vendeg_id;

  IF v_count = 0 THEN
    RETURN 'Nincs foglalas!';
  ELSIF v_count = 1 THEN
    SELECT DISTINCT sz.szobaszam            -- DISTINCT: the same room may be booked several times
    INTO   v_result
    FROM   foglalas f JOIN szoba sz ON sz.szoba_id = f.szoba_id
    WHERE  f.vendeg_id = p_vendeg_id;
  ELSE
    SELECT LISTAGG(t.szobaszam, ',') WITHIN GROUP (ORDER BY t.szobaszam)
    INTO   v_result
    FROM  (SELECT DISTINCT sz.szobaszam
           FROM   foglalas f JOIN szoba sz ON sz.szoba_id = f.szoba_id
           WHERE  f.vendeg_id = p_vendeg_id) t;
  END IF;

  RETURN v_result;
END get_vendeg_szobai;
/
-- (10) → 101,201,202 | (11) → 102 (booked twice, listed once) | (12) → Nincs foglalas!

-- @tag:mock-c  solution 7
CREATE OR REPLACE PACKAGE pkg_szalloda AS
  gv_torzsvendeg_kedvezmeny NUMBER;

  FUNCTION  get_foglalas_ar(p_foglalas_id IN NUMBER) RETURN NUMBER;
  PROCEDURE ar_frissites(p_foglalas_id IN NUMBER);
  PROCEDURE print_szoba_foglalasok(p_szoba_id IN NUMBER);
END pkg_szalloda;
/

CREATE OR REPLACE PACKAGE BODY pkg_szalloda AS

  FUNCTION get_foglalas_ar(p_foglalas_id IN NUMBER) RETURN NUMBER IS
    v_ar    NUMBER;
    v_torzs vendeg.torzsvendeg%TYPE;
  BEGIN
    SELECT (f.tavozas - f.erkezes) * sz.ar_per_ej, v.torzsvendeg
    INTO   v_ar, v_torzs
    FROM   foglalas f
           JOIN szoba sz ON sz.szoba_id = f.szoba_id
           JOIN vendeg v ON v.vendeg_id = f.vendeg_id
    WHERE  f.foglalas_id = p_foglalas_id;

    IF v_torzs = 'I' THEN
      v_ar := v_ar * (1 - gv_torzsvendeg_kedvezmeny / 100);
    END IF;

    RETURN v_ar;
  EXCEPTION
    WHEN no_data_found THEN RETURN -1;
    WHEN too_many_rows THEN RETURN -2;
  END get_foglalas_ar;

  PROCEDURE ar_frissites(p_foglalas_id IN NUMBER) IS
    v_ar NUMBER;
  BEGIN
    v_ar := get_foglalas_ar(p_foglalas_id);

    IF v_ar = -1 THEN
      dbms_output.put_line('Nincs ilyen foglalas: ' || p_foglalas_id);
    ELSIF v_ar = -2 THEN
      dbms_output.put_line('Tul sok talalat a foglalas azonositora: ' || p_foglalas_id);
    ELSE
      UPDATE foglalas f
      SET    f.fizetendo = v_ar
      WHERE  f.foglalas_id = p_foglalas_id;
    END IF;
  END ar_frissites;

  PROCEDURE print_szoba_foglalasok(p_szoba_id IN NUMBER) IS
    v_szobaszam szoba.szobaszam%TYPE;

    CURSOR cur_foglalasok(cp_szoba_id NUMBER) IS
      SELECT v.nev, f.erkezes, f.tavozas
      FROM   foglalas f JOIN vendeg v ON v.vendeg_id = f.vendeg_id
      WHERE  f.szoba_id = cp_szoba_id
      ORDER BY f.erkezes;

    v_sor cur_foglalasok%ROWTYPE;
  BEGIN
    BEGIN
      SELECT sz.szobaszam INTO v_szobaszam FROM szoba sz WHERE sz.szoba_id = p_szoba_id;
    EXCEPTION
      WHEN no_data_found THEN
        dbms_output.put_line('Nem talalhato szoba: ' || p_szoba_id);
        RETURN;
      WHEN too_many_rows THEN
        dbms_output.put_line('Tul sok szoba az azonositora: ' || p_szoba_id);
        RETURN;
    END;

    dbms_output.put_line('Szoba: ' || v_szobaszam);

    OPEN cur_foglalasok(p_szoba_id);
    LOOP
      FETCH cur_foglalasok INTO v_sor;
      EXIT WHEN cur_foglalasok%NOTFOUND;
      dbms_output.put_line('  ' || v_sor.nev || ': ' || TO_CHAR(v_sor.erkezes, 'yyyy.mm.dd') ||
                           ' - ' || TO_CHAR(v_sor.tavozas, 'yyyy.mm.dd'));
    END LOOP;
    CLOSE cur_foglalasok;
  EXCEPTION
    WHEN OTHERS THEN
      IF cur_foglalasok%ISOPEN THEN
        CLOSE cur_foglalasok;
      END IF;
      RAISE;
  END print_szoba_foglalasok;

BEGIN
  gv_torzsvendeg_kedvezmeny := 15;
END pkg_szalloda;
/
-- get_foglalas_ar(2) → 7 * 55000 * 0.85 = 327250 (torzsvendeg) ; (3) → 2 * 26000 = 52000 ; (99) → -1
```

</details>

<details>
<summary><b>Tasks 8–13 (ZH3 part)</b></summary>

```sql
-- @tag:mock-c  solution 8   (as SYS)
GRANT CREATE TRIGGER TO szalloda_zh;
GRANT CREATE JOB     TO szalloda_zh;      -- for task 13

CREATE SEQUENCE foglalas_seq START WITH 1000 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE vendeg_seq   START WITH 100  INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER foglalas_bi_trg
  BEFORE INSERT ON foglalas
  FOR EACH ROW
BEGIN
  IF :new.foglalas_id IS NULL THEN
    :new.foglalas_id := foglalas_seq.NEXTVAL;
  END IF;
END;
/
CREATE OR REPLACE TRIGGER vendeg_bi_trg
  BEFORE INSERT ON vendeg
  FOR EACH ROW
BEGIN
  IF :new.vendeg_id IS NULL THEN
    :new.vendeg_id := vendeg_seq.NEXTVAL;
  END IF;
END;
/

-- @tag:mock-c  solution 9
CREATE TABLE foglalas_naplo (
  foglalas_id    NUMBER         NOT NULL,
  regi_statusz   VARCHAR2(30),
  uj_statusz     VARCHAR2(30),
  modosito       VARCHAR2(100)  NOT NULL,
  modositas_ido  DATE           NOT NULL
);

CREATE OR REPLACE TRIGGER foglalas_statusz_au_trg
  AFTER UPDATE OF statusz ON foglalas
  FOR EACH ROW
  WHEN (old.statusz <> new.statusz)          -- only real changes; no colon inside WHEN
BEGIN
  INSERT INTO foglalas_naplo (foglalas_id, regi_statusz, uj_statusz, modosito, modositas_ido)
  VALUES (:old.foglalas_id, :old.statusz, :new.statusz, USER, SYSDATE);
END;
/

-- @tag:mock-c  solution 10
CREATE OR REPLACE PACKAGE pkg_szalloda_hiba AS
  gc_general_code            CONSTANT NUMBER := -20000;
  gc_foglalas_not_found_code CONSTANT NUMBER := -20400;
  gc_invalid_statusz_code    CONSTANT NUMBER := -20401;

  general_exc            EXCEPTION;
  PRAGMA EXCEPTION_INIT(general_exc, -20000);
  foglalas_not_found_exc EXCEPTION;
  PRAGMA EXCEPTION_INIT(foglalas_not_found_exc, -20400);
  invalid_statusz_exc    EXCEPTION;
  PRAGMA EXCEPTION_INIT(invalid_statusz_exc, -20401);
END pkg_szalloda_hiba;
/

-- @tag:mock-c  solution 11
CREATE OR REPLACE PROCEDURE pr_foglalas_lemond(p_foglalas_id IN NUMBER) IS
  v_statusz foglalas.statusz%TYPE;
BEGIN
  SELECT f.statusz
  INTO   v_statusz
  FROM   foglalas f
  WHERE  f.foglalas_id = p_foglalas_id
  FOR UPDATE WAIT 5;                 -- after 5 s: ORA-30006 → lands in WHEN OTHERS

  IF v_statusz <> 'FOGLALT' THEN
    raise_application_error(pkg_szalloda_hiba.gc_invalid_statusz_code,
                            'Csak FOGLALT statuszu foglalas mondhato le, jelenlegi: ' || v_statusz);
  END IF;

  UPDATE foglalas f
  SET    f.statusz   = 'LEMONDVA'
        ,f.fizetendo = 0
  WHERE  f.foglalas_id = p_foglalas_id;

EXCEPTION
  WHEN no_data_found THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Eljaras: ' || $$PLSQL_UNIT);
    dbms_output.put_line('Parameter: p_foglalas_id=' || p_foglalas_id);
    raise_application_error(pkg_szalloda_hiba.gc_foglalas_not_found_code,
                            'A foglalas nem talalhato: ' || p_foglalas_id);

  WHEN pkg_szalloda_hiba.invalid_statusz_exc THEN
    RAISE;

  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameter: p_foglalas_id=' || p_foglalas_id);
    raise_application_error(pkg_szalloda_hiba.gc_general_code,
                            'Varatlan hiba a foglalas lemondasakor: ' || SQLERRM);
END pr_foglalas_lemond;
/
-- pr_foglalas_lemond(2)  → OK, LEMONDVA + one row in foglalas_naplo (FOGLALT → LEMONDVA)
-- pr_foglalas_lemond(1)  → ORA-20401 (LEZART)
-- pr_foglalas_lemond(99) → output + ORA-20400

-- @tag:mock-c  solution 12
CREATE OR REPLACE PROCEDURE pr_szabad_szobak(
  p_erkezes       IN DATE,
  p_tavozas       IN DATE,
  p_min_ferohely  IN NUMBER
) IS
  v_sql       VARCHAR2(1000);
  v_cur       SYS_REFCURSOR;
  v_id        szoba.szoba_id%TYPE;
  v_szobaszam szoba.szobaszam%TYPE;
  v_ar        szoba.ar_per_ej%TYPE;
BEGIN
  -- two intervals overlap when: existing.erkezes < new.tavozas AND existing.tavozas > new.erkezes
  v_sql := q'[SELECT sz.szoba_id, sz.szobaszam, sz.ar_per_ej
              FROM   szoba sz
              WHERE  sz.ferohely >= :b_min_ferohely
              AND    NOT EXISTS (SELECT 1
                                 FROM   foglalas f
                                 WHERE  f.szoba_id = sz.szoba_id
                                 AND    f.statusz <> 'LEMONDVA'
                                 AND    f.erkezes < :b_tavozas
                                 AND    f.tavozas > :b_erkezes)
              ORDER BY sz.szobaszam]';

  OPEN v_cur FOR v_sql USING p_min_ferohely, p_tavozas, p_erkezes;   -- order of the placeholders!
  LOOP
    FETCH v_cur INTO v_id, v_szobaszam, v_ar;
    EXIT WHEN v_cur%NOTFOUND;
    dbms_output.put_line(v_id || ' | ' || v_szobaszam || ' | ' || v_ar);
  END LOOP;
  CLOSE v_cur;
EXCEPTION
  WHEN OTHERS THEN
    IF v_cur%ISOPEN THEN
      CLOSE v_cur;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Parameterek: p_erkezes=' || TO_CHAR(p_erkezes, 'yyyy.mm.dd') ||
                         ', p_tavozas=' || TO_CHAR(p_tavozas, 'yyyy.mm.dd') ||
                         ', p_min_ferohely=' || p_min_ferohely);
    RAISE;
END pr_szabad_szobak;
/
-- BEGIN pr_szabad_szobak(DATE '2026-12-22', DATE '2026-12-24', 2); END;
-- with the original data → 102 and 202 (201 is booked 12.20–12.27, 101 has only 1 bed)

-- @tag:mock-c  solution 13
BEGIN
  dbms_scheduler.create_job(
    job_name        => 'JOB_NEM_JELENT_MEG',
    job_type        => 'PLSQL_BLOCK',
    job_action      => q'[
      BEGIN
        UPDATE foglalas f
        SET    f.statusz = 'NEM_JELENT_MEG'
        WHERE  f.statusz = 'FOGLALT'
        AND    f.erkezes < TRUNC(SYSDATE);
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          dbms_output.put_line('Hiba: ' || SQLERRM);
      END;]',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=DAILY; BYHOUR=3; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE);
END;
/
BEGIN
  dbms_scheduler.run_job(job_name => 'JOB_NEM_JELENT_MEG', use_current_session => TRUE);
END;
/
-- booking 3 (arrival 2026-12-01, still FOGLALT) becomes NEM_JELENT_MEG, and the trigger logs it
```

</details>

### Self-check after a mock

- Did every object compile? `SELECT object_name, object_type FROM user_objects WHERE status = 'INVALID';` should return nothing.
- Did you test the *error* paths (missing id, invalid value), not only the happy path?
- Which task ate the most time? Re-read its section above and redo only that task tomorrow from an empty editor.

[↑ back to top](#toc)

---

# Exam-style mock tests (modelled on the pót / pótpót ZH, ~20% harder)

Source exams: [`ZH_POT/potzh.pdf`](ZH_POT/potzh.pdf) + [`potzh_insert.sql`](ZH_POT/potzh_insert.sql) (INGATLANIRODA), [`ZH_POT/potpotzh.pdf`](ZH_POT/potpotzh.pdf) + [`potpotzh_insert.sql`](ZH_POT/potpotzh_insert.sql) (JEGYIRODA). Each mock: 8 tasks, beugró + ~50 points, 90 minutes; every solution was executed on Oracle 23ai Free.

<a id="mock-d"></a>
## 13. Mock test D — Orvosi rendelő (`RENDELO`)

`-- @tag:mock-d`

Covers the same 8 tasks as the two real exams (schema, tables, auto ids, view, set-based DML, procedure, package, dynamic SQL).
Harder in five places: analytics over aggregates (4), `MERGE` with `DELETE WHERE` (5), a record collection with a running total (6), `NOWAIT` + a log that survives rollback (7), three optional filters bound by name (8).

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-d  insert
-- 1. Páciensek (várható azonosítók: 3100 .. 3104)
INSERT INTO paciens (paciens_nev, taj_szam, email, biztositas_kod)
VALUES ('Lakatos Ilona', '612345678', 'lakatos.ilona@pelda.hu', 'T');

INSERT INTO paciens (paciens_nev, taj_szam, email, biztositas_kod)
VALUES ('Farkas Dénes', '487654321', NULL, 'M');

INSERT INTO paciens (paciens_nev, taj_szam, email, biztositas_kod)
VALUES ('Orbán Zsófia', '334455667', 'orban.zsofia@pelda.hu', 'T');

INSERT INTO paciens (paciens_nev, taj_szam, email, biztositas_kod)
VALUES ('Simon Áron', '778899001', NULL, 'E');

INSERT INTO paciens (paciens_nev, taj_szam, email, biztositas_kod)
VALUES ('Lakatos Ilona', '905566778', 'l.ilona@pelda.hu', 'M');

-- 2. Orvosok (várható azonosítók: 40 .. 45)
INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Halmos Katalin', 'O-51120', 'Kardiológia', 18000, 3);

INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Rácz Bence', 'O-51388', 'Kardiológia', 20000, 0);

INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Fekete Noémi', 'O-60215', 'Kardiológia', 12000, 5);

INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Bíró Márton', 'O-60777', 'Bőrgyógyászat', 15500.50, 1);

INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Sipos Vera', 'O-71003', 'Bőrgyógyászat', 14000, 4);

INSERT INTO orvos (orvos_nev, pecset_szam, szakterulet, alap_dij, szabad_hely)
VALUES ('Dr. Pintér Olivér', 'O-71450', 'Szemészet', 16000, 2);

-- 3. Időpontok (várható azonosítók: 900 .. 908)
INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3100, 40, DATE '2026-11-10', 18000, 'TELJESITVE', 'Éves kontroll');

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3101, 40, DATE '2026-11-12', 22000, 'TELJESITVE', NULL);

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3100, 41, DATE '2026-11-17', 40000, 'TELJESITVE', 'Terheléses vizsgálat');

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3102, 43, DATE '2026-11-19', 15500.50, 'TELJESITVE', NULL);

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3102, 43, DATE '2027-02-03', 15500, 'FOGLALT', 'Kontroll');

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3101, 44, DATE '2026-12-01', 14000, 'LEMONDVA', 'A páciens lemondta');

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3103, 42, DATE '2026-12-02', 12000, 'TELJESITVE', NULL);

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3100, 43, DATE '2027-02-10', 16000, 'FOGLALT', NULL);

INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz, megjegyzes)
VALUES (3103, 40, DATE '2027-01-20', 18000, 'LEMONDVA', NULL);

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `RENDELO` nevű sémát `rendeloJelszo` jelszóval, és add meg a feladatok megoldásához szükséges fejlesztői jogokat. Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. |
| 2 | 5 | **Táblák.** Hozd létre a `paciens`, `orvos` és `idopont` táblákat; az oszlopok nevét az insert.sql alapján állapítsd meg, az azonosítók neve `<tábla>_id`. A `biztositas_kod` pontosan 1 karakter hosszú, fix hosszúságú típus; az `alap_dij` és a `dij` legfeljebb 8 számjegyű, ebből 2 tizedesjegy. Az `email` és a `megjegyzes` kivételével minden oszlop kötelező. A NOT NULL kivételével minden megszorítást utólag, ALTER TABLE utasítással adj hozzá, beszédes, egyedi névvel (`<tábla>_<oszlop>_pk/fk/uk/ck`): elsődleges kulcsok, idegen kulcsok; a TAJ-szám, az e-mail és a pecsétszám egyedi; a TAJ-szám pontosan 9 számjegy; a biztosítás kódja `T`, `M` vagy `E`; az alapdíj és a díj pozitív; a szabad helyek száma nem lehet negatív; a státusz `FOGLALT`, `TELJESITVE` vagy `LEMONDVA`. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: a `paciens` tábláé 3100-tól, az `orvos` tábláé 40-től, az `idopont` tábláé 900-tól induljon. Az insert.sql módosítás nélkül fusson le. |
| 4 | 6 | **Nézet.** `vw_orvos_bevetel`: orvosonként csoportosítva minden orvos jelenjen meg (az időpont nélküliek is): azonosító, név, szakterület, a nem lemondott időpontok száma (0, ha nincs), a lemondott időpontok száma (0, ha nincs), a bevétel (a `TELJESITVE` státuszú időpontok díjának összege, 0, ha nincs), az orvos helyezése a saját szakterületén belül bevétel szerint csökkenően (holtverseny esetén azonos helyezés, a következő helyezés kihagyás nélkül folytatódjon), valamint a bevétel aránya a rendelő teljes bevételéhez képest százalékban, 2 tizedesjegyre kerekítve. |
| 5 | 6 | **Szinkronizálás.** Hozd létre az `idopont_naptar` táblát (`idopont_id` elsődleges kulcs, `orvos_id`, `datum`, `dij`, `statusz`), majd a `prc_naptar_szinkron` eljárást, amely **egyetlen SQL utasítással** azonosító alapján szinkronizálja az `idopont` tábla tartalmát: a naptárban már szereplő időpont adatait frissíti; ha az időpontot időközben lemondták, a sort törli a naptárból; a hiányzó időpontokat beszúrja, de lemondott időpont nem kerülhet be. Önálló INSERT, UPDATE, DELETE és TRUNCATE nem használható. Az eljárás bármennyiszer futtatható legyen, és írja ki az érintett sorok számát. Váratlan hiba esetén írja ki a hibát a konzolra, majd dobja tovább. |
| 6 | 9 | **Eljárás.** `prc_orvos_ertekel(p_orvos_id IN, p_lista OUT, p_osszeg OUT, p_minosites OUT)`: ha az orvos nem létezik, írjon beszédes üzenetet a konzolra (eljárásnév és paraméter), és adjon vissza `'-'`, 0 és `'Nem létező orvos'` értékeket, kivételt ne dobjon. Egyébként explicit kurzorral járja be az orvos nem lemondott időpontjait a páciensekkel együtt, és töltsön fel egy lokális asszociatív tömböt: az index a páciens TAJ-száma (szöveg), az érték egy rekord (páciens neve, időpontok száma, díjak összege). Ezután a tömböt bejárva állítsa elő a listát `' \| '` elválasztóval, páciensenként `név: darab db, összeg Ft, göngyölt: összeg Ft` formában (`'-'`, ha nincs időpont); a göngyölt összeg az addig bejárt páciensek díjainak összege, a végső értéke a `p_osszeg`. Minősítés többágú elágazással (CASE, nem IF): 0 → `'Nincs forgalom'`, legalább 45000 → `'Kiemelt'`, egyébként `'Átlagos'`. Váratlan hiba esetén írja ki a hibaüzenetet, az eljárás nevét és a paramétert, majd dobja tovább. |
| 7 | 11 | **Csomag.** Hozz létre egy `hivas_naplo` táblát (időpont – alapértéke az aktuális idő, eljárás neve, paraméterek, státusz – mind kötelező; hibaüzenet – opcionális). A `pkg_idopont` csomag fejlécében deklaráld a `nem_letezo_orvos` (-20410), `nincs_szabad_hely` (-20411) és `tiltott_beszuras` (-20412) kivételeket, valamint egy `eroforras_foglalt` nevű kivételt az ORA-00054 hibára. `uj_idopont(p_paciens_id, p_orvos_id, p_datum)`: kérdezd le az orvost sor típusú változóba, a rekord zárolásával; ha azt már másik tranzakció zárolja, **ne** várakozz. Nem létező orvos, illetve 0 szabad hely esetén dobd a megfelelő kivételt. Csökkentsd az orvos szabad helyeinek számát, majd szúrd be az időpontot `FOGLALT` státusszal, az orvos alapdíjával. Siker esetén `'OK'`, hiba esetén `'HIBA'` naplóbejegyzés készüljön; a napló akkor is maradjon meg, ha a hívó visszagörgeti a tranzakcióját. Minden hiba esetén: a művelet egyetlen módosítása se maradjon meg, a konzolra kerüljön ki az üzenet, a csomag.eljárás név és a paraméterek, majd az eredeti kivétel jusson el a hívóhoz. Trigger: az `idopont` táblába közvetlenül ne lehessen beszúrni (`tiltott_beszuras`), csak az `uj_idopont` eljáráson keresztül. |
| 8 | 10 | **Dinamikus SQL.** `ty_idopont_talalat` objektumtípus (időpont azonosítója, páciens neve, orvos neve, dátum, díj) és `ty_idopont_talalat_list` listatípus. `fnc_idopont_kereso(p_szakterulet, p_statusz, p_min_dij)`: az időpontokat adja vissza listában, azonosító szerint rendezve. Bármelyik paraméter lehet NULL; a lekérdezés csak a ténylegesen megadott feltételekre szűrjön (szakterület egyezés, státusz egyezés, díj legalább `p_min_dij`). Az értékeket **név szerint** kösd be (nem pozíció szerint, nem szövegösszefűzéssel). Hiba esetén írd ki a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, majd dobd tovább az eredeti kivételt. |

<a id="mock-d-solutions"></a>
### Mock D — solutions

<details>
<summary><b>Tasks 1–3 (schema, tables, auto ids)</b></summary>

```sql
-- @tag:mock-d  solution 1   (as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'RENDELO';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER rendelo CASCADE';
  END IF;
END;
/

CREATE USER rendelo IDENTIFIED BY "rendeloJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO rendelo;
-- needed for dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO rendelo;
```

- `DROP USER` fails with ORA-01940 while `RENDELO` is still connected: disconnect that session before re-running.
- The quoted password is case-sensitive; the unquoted user name is stored as `RENDELO`, so the `dba_users` filter must be upper case.

```sql
-- @tag:mock-d  solution 2   (from here on as RENDELO)
CREATE TABLE paciens (
  paciens_id      NUMBER         NOT NULL,
  paciens_nev     VARCHAR2(100)  NOT NULL,
  taj_szam        VARCHAR2(9)    NOT NULL,
  email           VARCHAR2(150),
  biztositas_kod  CHAR(1)        NOT NULL
);

CREATE TABLE orvos (
  orvos_id     NUMBER         NOT NULL,
  orvos_nev    VARCHAR2(100)  NOT NULL,
  pecset_szam  VARCHAR2(20)   NOT NULL,
  szakterulet  VARCHAR2(100)  NOT NULL,
  alap_dij     NUMBER(8,2)    NOT NULL,
  szabad_hely  NUMBER         NOT NULL
);

CREATE TABLE idopont (
  idopont_id  NUMBER         NOT NULL,
  paciens_id  NUMBER         NOT NULL,
  orvos_id    NUMBER         NOT NULL,
  datum       DATE           NOT NULL,
  dij         NUMBER(8,2)    NOT NULL,
  statusz     VARCHAR2(20)   NOT NULL,
  megjegyzes  VARCHAR2(500)
);

ALTER TABLE paciens ADD CONSTRAINT paciens_paciens_id_pk     PRIMARY KEY (paciens_id);
ALTER TABLE paciens ADD CONSTRAINT paciens_taj_szam_uk       UNIQUE (taj_szam);
ALTER TABLE paciens ADD CONSTRAINT paciens_email_uk          UNIQUE (email);
ALTER TABLE paciens ADD CONSTRAINT paciens_taj_szam_ck       CHECK (REGEXP_LIKE(taj_szam, '^[0-9]{9}$'));
ALTER TABLE paciens ADD CONSTRAINT paciens_biztositas_kod_ck CHECK (biztositas_kod IN ('T', 'M', 'E'));

ALTER TABLE orvos ADD CONSTRAINT orvos_orvos_id_pk    PRIMARY KEY (orvos_id);
ALTER TABLE orvos ADD CONSTRAINT orvos_pecset_szam_uk UNIQUE (pecset_szam);
ALTER TABLE orvos ADD CONSTRAINT orvos_alap_dij_ck    CHECK (alap_dij > 0);
ALTER TABLE orvos ADD CONSTRAINT orvos_szabad_hely_ck CHECK (szabad_hely >= 0);

ALTER TABLE idopont ADD CONSTRAINT idopont_idopont_id_pk PRIMARY KEY (idopont_id);
ALTER TABLE idopont ADD CONSTRAINT idopont_paciens_id_fk FOREIGN KEY (paciens_id) REFERENCES paciens(paciens_id);
ALTER TABLE idopont ADD CONSTRAINT idopont_orvos_id_fk   FOREIGN KEY (orvos_id)   REFERENCES orvos(orvos_id);
ALTER TABLE idopont ADD CONSTRAINT idopont_dij_ck        CHECK (dij > 0);
ALTER TABLE idopont ADD CONSTRAINT idopont_statusz_ck    CHECK (statusz IN ('FOGLALT', 'TELJESITVE', 'LEMONDVA'));

-- @tag:mock-d  solution 3
CREATE SEQUENCE paciens_seq START WITH 3100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE orvos_seq   START WITH 40   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE idopont_seq START WITH 900  INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER paciens_id_trg
  BEFORE INSERT ON paciens FOR EACH ROW
BEGIN
  IF :new.paciens_id IS NULL THEN :new.paciens_id := paciens_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER orvos_id_trg
  BEFORE INSERT ON orvos FOR EACH ROW
BEGIN
  IF :new.orvos_id IS NULL THEN :new.orvos_id := orvos_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER idopont_id_trg
  BEFORE INSERT ON idopont FOR EACH ROW
BEGIN
  IF :new.idopont_id IS NULL THEN :new.idopont_id := idopont_seq.NEXTVAL; END IF;
END;
/
```

```sql
-- @tag:mock-d  test 1-3   (after running insert.sql)
SELECT 'paciens' AS tabla, MIN(paciens_id) AS min_id, MAX(paciens_id) AS max_id, COUNT(*) AS db FROM paciens
UNION ALL
SELECT 'orvos', MIN(orvos_id), MAX(orvos_id), COUNT(*) FROM orvos
UNION ALL
SELECT 'idopont', MIN(idopont_id), MAX(idopont_id), COUNT(*) FROM idopont;
--   TABLA        MIN_ID     MAX_ID         DB
--   -------- ---------- ---------- ----------
--   paciens        3100       3104          5
--   orvos            40         45          6
--   idopont         900        908          9
```

- A `UNIQUE` constraint accepts any number of `NULL` e-mails: a single-column key that is `NULL` is not indexed.
- If an insert fails and is repeated, the sequence has already moved on and the hard-coded ids no longer match. Start again from task 1.

</details>

<details>
<summary><b>Tasks 4–5 (view, MERGE)</b></summary>

```sql
-- @tag:mock-d  solution 4
CREATE OR REPLACE VIEW vw_orvos_bevetel AS
SELECT s.orvos_id
      ,s.orvos_nev
      ,s.szakterulet
      ,s.idopont_db
      ,s.lemondott_db
      ,s.bevetel
      ,DENSE_RANK() OVER (PARTITION BY s.szakterulet ORDER BY s.bevetel DESC) AS helyezes
      ,NVL(ROUND(100 * RATIO_TO_REPORT(s.bevetel) OVER (), 2), 0)             AS szazalek
FROM   (SELECT o.orvos_id
              ,o.orvos_nev
              ,o.szakterulet
              ,COUNT(CASE WHEN i.statusz <> 'LEMONDVA' THEN 1 END)               AS idopont_db
              ,COUNT(CASE WHEN i.statusz =  'LEMONDVA' THEN 1 END)               AS lemondott_db
              ,NVL(SUM(CASE WHEN i.statusz = 'TELJESITVE' THEN i.dij END), 0)    AS bevetel
        FROM   orvos o
               LEFT JOIN idopont i ON i.orvos_id = o.orvos_id
        GROUP  BY o.orvos_id, o.orvos_nev, o.szakterulet) s;

-- @tag:mock-d  test 4
SELECT * FROM vw_orvos_bevetel ORDER BY szakterulet, helyezes, orvos_id;
--     ORVOS_ID ORVOS_NEV           SZAKTERULET    IDOPONT_DB LEMONDOTT_DB    BEVETEL   HELYEZES   SZAZALEK
--   ---------- ------------------- -------------- ---------- ------------ ---------- ---------- ----------
--           43 Dr. Bíró Márton     Bőrgyógyászat           3            0    15500.5          1      14.42
--           44 Dr. Sipos Vera      Bőrgyógyászat           0            1          0          2          0
--           40 Dr. Halmos Katalin  Kardiológia             2            1      40000          1      37.21
--           41 Dr. Rácz Bence      Kardiológia             1            0      40000          1      37.21
--           42 Dr. Fekete Noémi    Kardiológia             1            0      12000          2      11.16
--           45 Dr. Pintér Olivér   Szemészet               0            0          0          1          0
```

- The status filter belongs in the `CASE`, not in `WHERE`: `WHERE i.statusz <> 'LEMONDVA'` would drop doctors 44 and 45.
- `COUNT(*)` would return 1 for a doctor without appointments, because the outer join produces one row.
- `NVL` before ranking is required: with `ORDER BY ... DESC` a `NULL` revenue sorts first and would get rank 1.

```sql
-- @tag:mock-d  solution 5
CREATE TABLE idopont_naptar (
  idopont_id  NUMBER        NOT NULL,
  orvos_id    NUMBER        NOT NULL,
  datum       DATE          NOT NULL,
  dij         NUMBER(8,2)   NOT NULL,
  statusz     VARCHAR2(20)  NOT NULL
);
ALTER TABLE idopont_naptar ADD CONSTRAINT idopont_naptar_idopont_id_pk PRIMARY KEY (idopont_id);

CREATE OR REPLACE PROCEDURE prc_naptar_szinkron IS
BEGIN
  MERGE INTO idopont_naptar n
  USING idopont i
  ON (n.idopont_id = i.idopont_id)
  WHEN MATCHED THEN
    UPDATE SET n.orvos_id = i.orvos_id
              ,n.datum    = i.datum
              ,n.dij      = i.dij
              ,n.statusz  = i.statusz
    DELETE WHERE n.statusz = 'LEMONDVA'
  WHEN NOT MATCHED THEN
    INSERT (idopont_id, orvos_id, datum, dij, statusz)
    VALUES (i.idopont_id, i.orvos_id, i.datum, i.dij, i.statusz)
    WHERE i.statusz <> 'LEMONDVA';

  dbms_output.put_line('Érintett sorok: ' || SQL%ROWCOUNT);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_naptar_szinkron');
    RAISE;
END prc_naptar_szinkron;
/

-- @tag:mock-d  test 5
SET SERVEROUTPUT ON
EXEC prc_naptar_szinkron
SELECT COUNT(*) AS db FROM idopont_naptar;
--   Érintett sorok: 7
--           DB
--   ----------
--            7

-- both rows are matched: 904 must be deleted, 907 must be updated
UPDATE idopont SET statusz = 'LEMONDVA' WHERE idopont_id = 904;
UPDATE idopont SET dij = 17000          WHERE idopont_id = 907;
EXEC prc_naptar_szinkron
SELECT idopont_id, dij, statusz FROM idopont_naptar ORDER BY idopont_id;
--   Érintett sorok: 7
--   IDOPONT_ID        DIJ STATUSZ
--   ---------- ---------- -----------
--          900      18000 TELJESITVE
--          901      22000 TELJESITVE
--          902      40000 TELJESITVE
--          903    15500.5 TELJESITVE
--          906      12000 TELJESITVE
--          907      17000 FOGLALT

EXEC prc_naptar_szinkron
--   Érintett sorok: 6
ROLLBACK;

-- error path: a temporary constraint rejects row 902
ALTER TABLE idopont_naptar ADD CONSTRAINT teszt_ck CHECK (dij < 40000);
BEGIN
  prc_naptar_szinkron;
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
SELECT COUNT(*) AS db FROM idopont_naptar;
ALTER TABLE idopont_naptar DROP CONSTRAINT teszt_ck;
--   Hiba: ORA-02290: check constraint (RENDELO.TESZT_CK) violated | prc_naptar_szinkron
--   Hívó: SQLCODE=-2290
--           DB
--   ----------
--            0
```

- `DELETE WHERE` only examines rows the `UPDATE` branch has just updated, and `n.statusz` is the value after the update.
- The insert branch needs its own `WHERE`; without it, cancelled rows 905 and 908 would be inserted and then removed on the next run.
- Columns in the `ON` clause cannot be updated (ORA-38104). Rows physically deleted from `idopont` are not removed from the calendar.
- The procedure does not commit; the caller controls the transaction.

</details>

<details>
<summary><b>Task 6 (procedure, record collection)</b></summary>

```sql
-- @tag:mock-d  solution 6
CREATE OR REPLACE PROCEDURE prc_orvos_ertekel(p_orvos_id  IN  NUMBER
                                             ,p_lista     OUT VARCHAR2
                                             ,p_osszeg    OUT NUMBER
                                             ,p_minosites OUT VARCHAR2) IS
  gc_nev CONSTANT VARCHAR2(30) := 'prc_orvos_ertekel';

  CURSOR cur_idopont IS
    SELECT p.taj_szam, p.paciens_nev, i.dij
    FROM   idopont i
           JOIN paciens p ON p.paciens_id = i.paciens_id
    WHERE  i.orvos_id = p_orvos_id
    AND    i.statusz <> 'LEMONDVA';

  TYPE ty_paciens_rec IS RECORD (
    nev    paciens.paciens_nev%TYPE
   ,db     PLS_INTEGER
   ,osszeg NUMBER
  );
  TYPE ty_paciens_tab IS TABLE OF ty_paciens_rec INDEX BY VARCHAR2(9);

  v_sor     cur_idopont%ROWTYPE;
  v_tab     ty_paciens_tab;
  v_kulcs   VARCHAR2(9);
  v_letezik NUMBER;
BEGIN
  p_lista  := '-';
  p_osszeg := 0;

  SELECT COUNT(*) INTO v_letezik FROM orvos o WHERE o.orvos_id = p_orvos_id;
  IF v_letezik = 0 THEN
    dbms_output.put_line('Nem létező orvos | ' || gc_nev || ' | p_orvos_id=' || p_orvos_id);
    p_minosites := 'Nem létező orvos';
    RETURN;
  END IF;

  OPEN cur_idopont;
  LOOP
    FETCH cur_idopont INTO v_sor;
    EXIT WHEN cur_idopont%NOTFOUND;
    IF v_tab.EXISTS(v_sor.taj_szam) THEN
      v_tab(v_sor.taj_szam).db     := v_tab(v_sor.taj_szam).db + 1;
      v_tab(v_sor.taj_szam).osszeg := v_tab(v_sor.taj_szam).osszeg + v_sor.dij;
    ELSE
      v_tab(v_sor.taj_szam).nev    := v_sor.paciens_nev;
      v_tab(v_sor.taj_szam).db     := 1;
      v_tab(v_sor.taj_szam).osszeg := v_sor.dij;
    END IF;
  END LOOP;
  CLOSE cur_idopont;

  v_kulcs := v_tab.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    p_osszeg := p_osszeg + v_tab(v_kulcs).osszeg;
    p_lista  := CASE WHEN p_lista = '-' THEN NULL ELSE p_lista || ' | ' END
                || v_tab(v_kulcs).nev || ': ' || v_tab(v_kulcs).db || ' db, '
                || TO_CHAR(v_tab(v_kulcs).osszeg, 'FM99999990.00') || ' Ft, göngyölt: '
                || TO_CHAR(p_osszeg, 'FM99999990.00') || ' Ft';
    v_kulcs  := v_tab.NEXT(v_kulcs);
  END LOOP;

  p_minosites := CASE
                   WHEN p_osszeg = 0      THEN 'Nincs forgalom'
                   WHEN p_osszeg >= 45000 THEN 'Kiemelt'
                   ELSE 'Átlagos'
                 END;
EXCEPTION
  WHEN OTHERS THEN
    IF cur_idopont%ISOPEN THEN
      CLOSE cur_idopont;
    END IF;
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | ' || gc_nev || ' | p_orvos_id=' || p_orvos_id);
    RAISE;
END prc_orvos_ertekel;
/

-- @tag:mock-d  test 6
SET SERVEROUTPUT ON
DECLARE
  v_lista     VARCHAR2(4000);
  v_osszeg    NUMBER;
  v_minosites VARCHAR2(50);
BEGIN
  FOR r IN (SELECT COLUMN_VALUE AS id FROM TABLE(sys.odcinumberlist(40, 43, 44, 99))) LOOP
    prc_orvos_ertekel(r.id, v_lista, v_osszeg, v_minosites);
    dbms_output.put_line(r.id || ' [' || v_minosites || '] ' || v_osszeg);
    dbms_output.put_line(v_lista);
  END LOOP;
END;
/
--   40 [Átlagos] 40000
--   Farkas Dénes: 1 db, 22000.00 Ft, göngyölt: 22000.00 Ft | Lakatos Ilona: 1 db, 18000.00 Ft, göngyölt: 40000.00 Ft
--   43 [Kiemelt] 47000.5
--   Orbán Zsófia: 2 db, 31000.50 Ft, göngyölt: 31000.50 Ft | Lakatos Ilona: 1 db, 16000.00 Ft, göngyölt: 47000.50 Ft
--   44 [Nincs forgalom] 0
--   -
--   Nem létező orvos | prc_orvos_ertekel | p_orvos_id=99
--   99 [Nem létező orvos] 0
--   -

-- error path: the caller's list variable is too short
DECLARE
  v_lista     VARCHAR2(10);
  v_osszeg    NUMBER;
  v_minosites VARCHAR2(50);
BEGIN
  prc_orvos_ertekel(40, v_lista, v_osszeg, v_minosites);
EXCEPTION
  WHEN VALUE_ERROR THEN
    dbms_output.put_line('Hívó: VALUE_ERROR');
END;
/
--   Hiba: ORA-06502: PL/SQL: value or conversion error: character string buffer too small | prc_orvos_ertekel | p_orvos_id=40
--   Hívó: VALUE_ERROR
```

- The key is the TAJ number because names repeat: patients 3100 and 3104 are both `Lakatos Ilona`.
- `FIRST`/`NEXT` follow the string order of the key, not the fetch order. `FOR i IN 1 .. v_tab.COUNT` does not work with a `VARCHAR2` index.
- Reading a missing key raises `NO_DATA_FOUND`, so test with `EXISTS` first. Assigning one field of a missing element creates it.

</details>

<details>
<summary><b>Task 7 (package, NOWAIT, autonomous log, trigger)</b></summary>

```sql
-- @tag:mock-d  solution 7
CREATE TABLE hivas_naplo (
  idopont      TIMESTAMP       DEFAULT SYSTIMESTAMP NOT NULL,
  eljaras      VARCHAR2(100)   NOT NULL,
  parameterek  VARCHAR2(1000)  NOT NULL,
  statusz      VARCHAR2(10)    NOT NULL,
  hibauzenet   VARCHAR2(4000)
);

CREATE OR REPLACE PACKAGE pkg_idopont IS
  nem_letezo_orvos  EXCEPTION;
  nincs_szabad_hely EXCEPTION;
  tiltott_beszuras  EXCEPTION;
  eroforras_foglalt EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_orvos,  -20410);
  PRAGMA EXCEPTION_INIT(nincs_szabad_hely, -20411);
  PRAGMA EXCEPTION_INIT(tiltott_beszuras,  -20412);
  PRAGMA EXCEPTION_INIT(eroforras_foglalt, -54);

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN;

  PROCEDURE uj_idopont(p_paciens_id IN NUMBER
                      ,p_orvos_id   IN NUMBER
                      ,p_datum      IN DATE);
END pkg_idopont;
/

CREATE OR REPLACE PACKAGE BODY pkg_idopont IS
  gv_beszuras_ok BOOLEAN := FALSE;   -- private: only this package can set it

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_beszuras_ok;
  END beszuras_engedelyezett;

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

  PROCEDURE uj_idopont(p_paciens_id IN NUMBER
                      ,p_orvos_id   IN NUMBER
                      ,p_datum      IN DATE) IS
    gc_nev   CONSTANT VARCHAR2(50) := 'pkg_idopont.uj_idopont';
    v_param  VARCHAR2(1000);
    v_orvos  orvos%ROWTYPE;

    PROCEDURE hiba_kezel(p_uzenet IN VARCHAR2) IS
    BEGIN
      gv_beszuras_ok := FALSE;
      ROLLBACK TO SAVEPOINT sp_uj_idopont;
      dbms_output.put_line('Hiba: ' || p_uzenet);
      dbms_output.put_line(gc_nev || ' | ' || v_param);
      naploz(gc_nev, v_param, 'HIBA', p_uzenet);
    END hiba_kezel;
  BEGIN
    SAVEPOINT sp_uj_idopont;
    v_param := 'p_paciens_id=' || p_paciens_id || ', p_orvos_id=' || p_orvos_id
               || ', p_datum=' || TO_CHAR(p_datum, 'YYYY-MM-DD');

    BEGIN
      SELECT * INTO v_orvos
      FROM   orvos o
      WHERE  o.orvos_id = p_orvos_id
      FOR    UPDATE NOWAIT;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20410, 'Nem létező orvos: ' || p_orvos_id);
    END;

    IF v_orvos.szabad_hely <= 0 THEN
      raise_application_error(-20411, 'Nincs szabad hely: ' || v_orvos.orvos_nev);
    END IF;

    UPDATE orvos o
    SET    o.szabad_hely = o.szabad_hely - 1
    WHERE  o.orvos_id = p_orvos_id;

    gv_beszuras_ok := TRUE;
    INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz)
    VALUES (p_paciens_id, p_orvos_id, p_datum, v_orvos.alap_dij, 'FOGLALT');
    gv_beszuras_ok := FALSE;

    naploz(gc_nev, v_param, 'OK');
  EXCEPTION
    WHEN eroforras_foglalt THEN
      hiba_kezel('Az orvos rekordját másik tranzakció zárolja (ORA-00054)');
      RAISE;
    WHEN OTHERS THEN
      hiba_kezel(SQLERRM);
      RAISE;
  END uj_idopont;
END pkg_idopont;
/

CREATE OR REPLACE TRIGGER idopont_bi_trg
  BEFORE INSERT ON idopont
BEGIN
  IF NOT pkg_idopont.beszuras_engedelyezett THEN
    raise_application_error(-20412, 'Közvetlen beszúrás tiltott, használd: pkg_idopont.uj_idopont');
  END IF;
END idopont_bi_trg;
/
```

```sql
-- @tag:mock-d  test 7
SET SERVEROUTPUT ON
-- success
EXEC pkg_idopont.uj_idopont(3104, 42, DATE '2027-03-01')
SELECT o.szabad_hely, i.paciens_id, i.dij, i.statusz
FROM   orvos o JOIN idopont i ON i.orvos_id = o.orvos_id
WHERE  o.orvos_id = 42 AND i.datum = DATE '2027-03-01';
--   SZABAD_HELY PACIENS_ID        DIJ STATUSZ
--   ----------- ---------- ---------- -----------
--             4       3104      12000 FOGLALT

-- custom exceptions, caught by name
BEGIN
  pkg_idopont.uj_idopont(3104, 99, DATE '2027-03-01');
EXCEPTION
  WHEN pkg_idopont.nem_letezo_orvos THEN dbms_output.put_line('Hívó: nem_letezo_orvos');
END;
/
BEGIN
  pkg_idopont.uj_idopont(3104, 41, DATE '2027-03-01');
EXCEPTION
  WHEN pkg_idopont.nincs_szabad_hely THEN dbms_output.put_line('Hívó: nincs_szabad_hely');
END;
/
BEGIN
  INSERT INTO idopont (paciens_id, orvos_id, datum, dij, statusz)
  VALUES (3104, 45, DATE '2027-03-01', 16000, 'FOGLALT');
EXCEPTION
  WHEN pkg_idopont.tiltott_beszuras THEN dbms_output.put_line('Hívó: ' || SQLERRM);
END;
/
--   Hiba: ORA-20410: Nem létező orvos: 99
--   pkg_idopont.uj_idopont | p_paciens_id=3104, p_orvos_id=99, p_datum=2027-03-01
--   Hívó: nem_letezo_orvos
--   Hiba: ORA-20411: Nincs szabad hely: Dr. Rácz Bence
--   pkg_idopont.uj_idopont | p_paciens_id=3104, p_orvos_id=41, p_datum=2027-03-01
--   Hívó: nincs_szabad_hely
--   Hívó: ORA-20412: Közvetlen beszúrás tiltott, használd: pkg_idopont.uj_idopont
--   ORA-06512: at "RENDELO.IDOPONT_BI_TRG", line 3
--   ORA-04088: error during execution of trigger 'RENDELO.IDOPONT_BI_TRG'

-- unexpected error after the UPDATE: missing patient, szabad_hely must stay 2
BEGIN
  pkg_idopont.uj_idopont(9999, 45, DATE '2027-03-01');
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
SELECT szabad_hely FROM orvos WHERE orvos_id = 45;
--   Hiba: ORA-02291: integrity constraint (RENDELO.IDOPONT_PACIENS_ID_FK) violated - parent key not found
--   pkg_idopont.uj_idopont | p_paciens_id=9999, p_orvos_id=45, p_datum=2027-03-01
--   Hívó: SQLCODE=-2291
--   SZABAD_HELY
--   -----------
--             2

-- the log survives the caller's rollback, the booking does not
ROLLBACK;
SELECT COUNT(*) AS idopont_db FROM idopont;
SELECT statusz, parameterek FROM hivas_naplo ORDER BY idopont;
--   IDOPONT_DB
--   ----------
--            9
--   STATUSZ     PARAMETEREK
--   ----------- ------------------------------------------------------------
--   OK          p_paciens_id=3104, p_orvos_id=42, p_datum=2027-03-01
--   HIBA        p_paciens_id=3104, p_orvos_id=99, p_datum=2027-03-01
--   HIBA        p_paciens_id=3104, p_orvos_id=41, p_datum=2027-03-01
--   HIBA        p_paciens_id=9999, p_orvos_id=45, p_datum=2027-03-01
```

```sql
-- @tag:mock-d  test 7 — NOWAIT with two sessions
-- session A: books and keeps the transaction open
EXEC pkg_idopont.uj_idopont(3104, 45, DATE '2027-03-02')
EXEC dbms_lock.sleep(15)
ROLLBACK;

-- session B: started while A is sleeping
SET SERVEROUTPUT ON
DECLARE
  v_kezdet NUMBER := dbms_utility.get_time;
BEGIN
  pkg_idopont.uj_idopont(3103, 45, DATE '2027-03-03');
EXCEPTION
  WHEN pkg_idopont.eroforras_foglalt THEN
    dbms_output.put_line('Hívó: eroforras_foglalt, várakozás 1 mp alatt: '
      || CASE WHEN dbms_utility.get_time - v_kezdet < 100 THEN 'igen' ELSE 'nem' END);
END;
/
--   Hiba: Az orvos rekordját másik tranzakció zárolja (ORA-00054)
--   pkg_idopont.uj_idopont | p_paciens_id=3103, p_orvos_id=45, p_datum=2027-03-03
--   Hívó: eroforras_foglalt, várakozás 1 mp alatt: igen
```

- `RAISE nem_letezo_orvos` would also work, but without a message text. `raise_application_error` with the code from `EXCEPTION_INIT` gives both the text and a catchable name.
- The autonomous procedure must end with `COMMIT` or `ROLLBACK`, otherwise ORA-06519. It cannot see the caller's uncommitted changes. An `'OK'` row also remains if the caller later rolls back.
- `ROLLBACK TO SAVEPOINT` undoes only this procedure's work and releases the row lock taken after the savepoint. A plain `ROLLBACK` would discard the caller's earlier changes as well.
- The flag must be reset on the error path too; otherwise direct inserts stay enabled for the rest of the session.
- Create the trigger only after insert.sql has run, because it blocks direct inserts. The failed insert still consumes a sequence value, so gaps in `idopont_id` are normal.

</details>

<details>
<summary><b>Task 8 (object type, DBMS_SQL search)</b></summary>

```sql
-- @tag:mock-d  solution 8
CREATE OR REPLACE TYPE ty_idopont_talalat AS OBJECT (
  idopont_id  NUMBER,
  paciens_nev VARCHAR2(100),
  orvos_nev   VARCHAR2(100),
  datum       DATE,
  dij         NUMBER
);
/
CREATE OR REPLACE TYPE ty_idopont_talalat_list AS TABLE OF ty_idopont_talalat;
/

CREATE OR REPLACE FUNCTION fnc_idopont_kereso(p_szakterulet IN VARCHAR2
                                             ,p_statusz     IN VARCHAR2
                                             ,p_min_dij     IN NUMBER) RETURN ty_idopont_talalat_list IS
  v_sql         VARCHAR2(4000);
  v_cur         INTEGER;
  v_dummy       INTEGER;
  v_lista       ty_idopont_talalat_list := ty_idopont_talalat_list();
  v_idopont_id  NUMBER;
  v_paciens_nev VARCHAR2(100);
  v_orvos_nev   VARCHAR2(100);
  v_datum       DATE;
  v_dij         NUMBER;
BEGIN
  v_sql := 'SELECT i.idopont_id, p.paciens_nev, o.orvos_nev, i.datum, i.dij'
        || ' FROM idopont i'
        || ' JOIN paciens p ON p.paciens_id = i.paciens_id'
        || ' JOIN orvos o ON o.orvos_id = i.orvos_id'
        || ' WHERE 1 = 1';
  IF p_szakterulet IS NOT NULL THEN
    v_sql := v_sql || ' AND o.szakterulet = :b_szakterulet';
  END IF;
  IF p_statusz IS NOT NULL THEN
    v_sql := v_sql || ' AND i.statusz = :b_statusz';
  END IF;
  IF p_min_dij IS NOT NULL THEN
    v_sql := v_sql || ' AND i.dij >= :b_min_dij';
  END IF;
  v_sql := v_sql || ' ORDER BY i.idopont_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_szakterulet IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_szakterulet', p_szakterulet);
  END IF;
  IF p_statusz IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_statusz', p_statusz);
  END IF;
  IF p_min_dij IS NOT NULL THEN
    dbms_sql.bind_variable(v_cur, ':b_min_dij', p_min_dij);
  END IF;

  dbms_sql.define_column(v_cur, 1, v_idopont_id);
  dbms_sql.define_column(v_cur, 2, v_paciens_nev, 100);
  dbms_sql.define_column(v_cur, 3, v_orvos_nev, 100);
  dbms_sql.define_column(v_cur, 4, v_datum);
  dbms_sql.define_column(v_cur, 5, v_dij);

  v_dummy := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_idopont_id);
    dbms_sql.column_value(v_cur, 2, v_paciens_nev);
    dbms_sql.column_value(v_cur, 3, v_orvos_nev);
    dbms_sql.column_value(v_cur, 4, v_datum);
    dbms_sql.column_value(v_cur, 5, v_dij);
    v_lista.EXTEND;
    v_lista(v_lista.LAST) := ty_idopont_talalat(v_idopont_id, v_paciens_nev, v_orvos_nev, v_datum, v_dij);
  END LOOP;

  dbms_sql.close_cursor(v_cur);
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_idopont_kereso | p_szakterulet=' || p_szakterulet
                         || ', p_statusz=' || p_statusz || ', p_min_dij=' || p_min_dij);
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    RAISE;
END fnc_idopont_kereso;
/

-- @tag:mock-d  test 8
-- all three filters
SELECT * FROM TABLE(fnc_idopont_kereso('Kardiológia', 'TELJESITVE', 18000));
--   IDOPONT_ID PACIENS_NEV    ORVOS_NEV           DATUM             DIJ
--   ---------- -------------- ------------------- ---------- ----------
--          900 Lakatos Ilona  Dr. Halmos Katalin  2026-11-10      18000
--          901 Farkas Dénes   Dr. Halmos Katalin  2026-11-12      22000
--          902 Lakatos Ilona  Dr. Rácz Bence      2026-11-17      40000

-- one filter
SELECT * FROM TABLE(fnc_idopont_kereso(NULL, 'LEMONDVA', NULL));
--   IDOPONT_ID PACIENS_NEV    ORVOS_NEV           DATUM             DIJ
--   ---------- -------------- ------------------- ---------- ----------
--          905 Farkas Dénes   Dr. Sipos Vera      2026-12-01      14000
--          908 Simon Áron     Dr. Halmos Katalin  2027-01-20      18000

-- no filter; injection attempt is only a value
SELECT COUNT(*) AS osszes FROM TABLE(fnc_idopont_kereso(NULL, NULL, NULL));
SELECT COUNT(*) AS injekcio FROM TABLE(fnc_idopont_kereso('x'' OR ''1''=''1', NULL, NULL));
--       OSSZES
--   ----------
--            9
--     INJEKCIO
--   ----------
--            0

-- error path: a renamed column makes the dynamic statement fail at parse
SET SERVEROUTPUT ON
ALTER TABLE idopont RENAME COLUMN dij TO dij_x;
DECLARE
  v_lista ty_idopont_talalat_list;
BEGIN
  v_lista := fnc_idopont_kereso(NULL, 'FOGLALT', 1000);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('Hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE idopont RENAME COLUMN dij_x TO dij;
--   Hiba: ORA-00904: "I"."DIJ": invalid identifier
--   fnc_idopont_kereso | p_szakterulet=, p_statusz=FOGLALT, p_min_dij=1000
--   Hívó: SQLCODE=-904
```

- The same `IF` conditions must guard the SQL text and the binds. Binding a name that is not in the statement raises ORA-01006.
- `EXECUTE IMMEDIATE ... USING` and `OPEN ... FOR ... USING` bind by position, so they need a separate branch for every filter combination (8 here), or a `(:b IS NULL OR ...)` pattern.
- A `DBMS_SQL` cursor is not closed when the block ends. Without `close_cursor` on the error path, repeated failures lead to ORA-01000.
- Renaming the column in the test marks dependent objects `INVALID`; Oracle recompiles them on next use.
- `is_open(NULL)` is avoided by the `IS NOT NULL` test, which matters if `open_cursor` itself fails.

</details>

[↑ back to top](#toc)

---

<a id="mock-e"></a>
## 14. Mock test E — Webshop (`WEBSHOP`)

`-- @tag:mock-e`

Same skeleton as the two real exams (8 tasks, beugró + 50 points, 90 min), about 20% harder: one extra twist per task.
Extras vs. the real exams: running total / `LAG` in the view, three-target `INSERT ALL` + `INSERT FIRST`, parameterised cursor + nested table of records, order cancelling with `WHERE CURRENT OF`, whitelisted dynamic `ORDER BY`.
Order of work: tasks 1–3, then `insert.sql`, then tasks 4–8 (the task 7 trigger blocks `insert.sql`).

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-e  insert
-- 1. Vevők (várható azonosítók: 3000 .. 3004)
INSERT INTO vevo (vevo_nev, email, telefonszam, huseg_kod)
VALUES ('Kiss Andrea', 'kiss.andrea@mail.hu', '+36301112233', 'V');

INSERT INTO vevo (vevo_nev, email, telefonszam, huseg_kod)
VALUES ('Nagy Balázs', 'nagy.balazs@mail.hu', '+36204445566', 'E');

INSERT INTO vevo (vevo_nev, email, telefonszam, huseg_kod)
VALUES ('Fehér Dóra', 'feher.dora@mail.hu', NULL, 'A');

INSERT INTO vevo (vevo_nev, email, telefonszam, huseg_kod)
VALUES ('Balogh Márton', 'balogh.marton@mail.hu', '+36309998877', 'A');

INSERT INTO vevo (vevo_nev, email, telefonszam, huseg_kod)
VALUES ('Lakatos Nóra', 'lakatos.nora@mail.hu', '+36205556677', 'A');

-- 2. Termékek (várható azonosítók: 500 .. 505)
INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('Vezeték nélküli egér', 'Periféria', 7990, 25);

INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('Mechanikus billentyűzet', 'Periféria', 32500, 4);

INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('27 colos monitor', 'Monitor', 89990, 6);

INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('USB-C dokkoló', 'Kiegészítő', 24990.50, 0);

INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('Laptop állvány', 'Kiegészítő', 12500, 15);

INSERT INTO termek (termek_nev, kategoria, ar, keszlet)
VALUES ('Webkamera', 'Periféria', 18000, 10);

-- 3. Rendelések (várható azonosítók: 70000, 70010, .. 70080)
INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3000, 500, 2, 15980, 'FIZETVE', DATE '2026-11-03');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3000, 502, 1, 89990, 'UJ', DATE '2026-11-10');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3001, 501, 1, 32500, 'UJ', DATE '2026-11-12');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3000, 504, 1, 12500, 'FIZETVE', DATE '2026-11-10');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3002, 503, 2, 49981, 'FIZETVE', DATE '2026-11-15');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3001, 502, 2, 179980, 'KISZALLITVA', DATE '2026-11-20');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3002, 500, 1, 7990, 'TOROLT', DATE '2026-11-21');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3004, 504, 3, 37500, 'TOROLT', DATE '2026-11-25');

INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3001, 504, 2, 25000, 'UJ', DATE '2026-12-01');

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `WEBSHOP` nevű sémát `webshopJelszo` jelszóval, és add meg a feladatok megoldásához szükséges fejlesztői jogokat. Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen, akkor is, ha a felhasználóval épp be van jelentkezve valaki (a munkameneteit bontsa a szkript). |
| 2 | 5 | **Táblák.** Hozd létre a `vevo`, `termek` és `rendeles` táblákat; a tábla- és oszlopneveket az insert.sql alapján határozd meg, az azonosítók neve `vevo_id`, `termek_id`, `rendeles_id`. A `huseg_kod` fix 1 karakteres (nem varchar2), az `ar` legfeljebb 8 számjegyű, ebből 2 tizedes, a `vegosszeg` legfeljebb 10 számjegyű, ebből 2 tizedes. A telefonszám kivételével minden oszlop kötelező. A megszorításokat (a NOT NULL kivételével) utólag, ALTER TABLE utasítással add hozzá, `<tábla>_<oszlop>_pk/fk/uk/ck` alakú névvel: elsődleges kulcsok; idegen kulcsok; a vevő e-mail címe egyedi; a terméknév kategórián belül egyedi; a vevő neve legalább 5 karakter; az ár és a mennyiség pozitív; a készlet nem negatív; a hűségkód csak `A`, `E` vagy `V`; a státusz csak `UJ`, `FIZETVE`, `KISZALLITVA` vagy `TOROLT` lehet. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: a `vevo` 3000-től, a `termek` 500-tól egyesével, a `rendeles` 70000-től **tízesével**. Az insert.sql módosítás nélkül fusson le. |
| 4 | 5 | **Nézet.** `vw_vevo_rendeles_elemzes`: minden vevő minden nem `TOROLT` rendelése külön sorban; azok a vevők is szerepeljenek, akiknek nincs ilyen rendelésük. Oszlopok: vevő neve, hűségkód, termék neve (`'Nincs rendelés'`, ha nincs), rendelés dátuma, végösszeg (0, ha nincs), a vevő rendeléseinek göngyölített végösszege dátum szerint növekvően (azonos dátumnál azonosító szerint; 0, ha nincs), eltérés a vevő előző rendelésének végösszegétől (az első rendelésnél és rendelés nélkül 0), valamint vevőnként sorszám a végösszeg szerint csökkenően. |
| 5 | 5 | **Szétválogatás.** Hozd létre a `rendeles_nagy`, `rendeles_nyitott` és `rendeles_archiv` táblákat a `rendeles` szerkezetének üres másolataként, az oszlopok felsorolása nélkül. a) Egyetlen SQL utasítással válogasd szét a rendeléseket: végösszeg ≥ 50000 és a státusz nem `TOROLT` → `rendeles_nagy`; státusz `UJ` → `rendeles_nyitott`; státusz `KISZALLITVA` vagy `TOROLT` → `rendeles_archiv`. Ha egy sorra több feltétel is igaz, mindegyik táblába kerüljön be. b) Ürítsd a táblákat, majd egyetlen utasítással töltsd fel őket úgy, hogy minden rendelés legfeljebb egy táblába kerüljön, a fenti sorrend szerinti első teljesülő feltétel alapján. Megjegyzésben írd le a két megoldás közti különbséget. |
| 6 | 8 | **Eljárás.** `prc_vevo_ertekel(p_vevo_id IN, p_termekek OUT, p_osszeg OUT, p_szint OUT)`. Ha a vevő nem létezik: beszédes üzenet a konzolra (eljárás neve, paraméter), a kimenetek értéke `'-'`, 0 és `'Nem létező vevő'`; az eljárás ne dobjon hibát. Ha létezik: **paraméterezett explicit kurzorral** (vevő azonosítója, kihagyandó státusz) járd be a nem `TOROLT` rendeléseit, és töltsd a terméknevet és a végösszeget egy rekordokból álló beágyazott táblába (nested table). A kollekciót bejárva állítsd elő a `terméknév (végösszeg)` elemekből álló, `' \| '` jellel elválasztott listát, végösszeg szerint csökkenő sorrendben (`'-'`, ha nincs elem), és számold ki az összeget. A szintet többágú elágazással (CASE, nem IF) határozd meg: 0 → `'Inaktív'`; ≥ 200000 → `'Kiemelt'`; ≥ 100000 → `'Törzsvásárló'`; egyébként `'Normál'`. Váratlan hiba esetén írd a konzolra a hibaüzenetet, az eljárás nevét és a paramétert. |
| 7 | 13 | **`pkg_rendeles` csomag.** a) `uj_rendeles(p_vevo_id, p_termek_id, p_mennyiseg)`: ha a mennyiség null vagy nem pozitív → `ervenytelen_mennyiseg` kivétel; a termék sorát kérdezd le sor típusú változóba, zárolással, nem létező termék → `nem_letezo_termek`; várakozz 5 másodpercet (párhuzamos hívás szimulálása); ha nincs elég készlet → `nincs_eleg_keszlet`; csökkentsd a készletet, majd szúrd be a rendelést (ár × mennyiség, `'UJ'`, aktuális időpont). Nem létező vevő esetén az idegen kulcs sértése `nem_letezo_vevo` kivételként jelenjen meg. b) `rendeles_torol(p_rendeles_id)`: nem létező rendelés → `nem_letezo_rendeles`; `TOROLT` vagy `KISZALLITVA` státusz → `nem_torolheto`; egyébként a státusz legyen `TOROLT`, és a mennyiség kerüljön vissza a termék készletébe. A sorokat `FOR UPDATE` kurzorral zárold, a módosítás `WHERE CURRENT OF` használatával történjen. c) Mindkét eljárásban bármely hiba esetén: a részleges módosítás ne maradjon meg, a konzolra kerüljön ki a hibaüzenet, a csomag.eljárás név és a paraméterek, majd a hiba dobódjon tovább. d) Trigger a `rendeles` táblára: közvetlen INSERT esetén `tiltott_beszuras` kivétel; beszúrni csak az `uj_rendeles` eljáráson keresztül lehessen. Az engedélyező csomagváltozó kívülről ne legyen módosítható, és hiba esetén is álljon vissza. |
| 8 | 10 | **Dinamikus kereső.** `ty_rendeles_talalat` objektumtípus (rendelés azonosító, vevő neve, termék neve, végösszeg) és `ty_rendeles_talalat_list` lista. `fnc_rendeles_kereso(p_kategoria, p_statusz, p_min_osszeg, p_rendezes DEFAULT 'DATUM')`: dinamikus SQL-lel adja vissza a találatokat; csak a ténylegesen megadott (nem null) feltételekre szűrjön (a végösszeg legalább `p_min_osszeg`). Az értékeket **név szerint** kösd be (nem pozíció szerint, nem összefűzéssel). `p_rendezes`: `'DATUM'` (dátum szerint növekvő), `'OSSZEG'` (végösszeg szerint csökkenő) vagy `'VEVO'` (vevő neve szerint); minden más érték → `ervenytelen_rendezes` kivétel (-20801). Hiba esetén írd a konzolra a hibaüzenetet, a függvény nevét és a paramétereket, zárd le a kurzort, és dobd tovább az eredeti kivételt. |

<a id="mock-e-solutions"></a>
### Mock E — solutions

Outputs are from a real run (`SET SERVEROUTPUT ON`); trimmed: DDL feedback, echoed source lines, `ORA-06512` and `Help:` lines.

<details>
<summary><b>Tasks 1–3 (schema, tables, auto IDs)</b></summary>

```sql
-- @tag:mock-e  solution 1 — run as SYS
DECLARE
  e_bejelentkezve EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bejelentkezve, -1940);   -- cannot drop a user that is currently connected
  e_mar_kilepett EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_mar_kilepett, -30);      -- session no longer exists
  e_kill_folyamatban EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_kill_folyamatban, -31);  -- active session: marked for kill, ends shortly
  v_db     NUMBER;
  v_proba  PLS_INTEGER := 0;
BEGIN
  SELECT COUNT(*) INTO v_db FROM dba_users WHERE username = 'WEBSHOP';
  WHILE v_db = 1 LOOP
    FOR r IN (SELECT sid, serial# AS ser FROM v$session WHERE username = 'WEBSHOP' AND status <> 'KILLED') LOOP
      BEGIN
        EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || r.sid || ',' || r.ser || ''' IMMEDIATE';
      EXCEPTION
        WHEN e_mar_kilepett OR e_kill_folyamatban THEN NULL;
      END;
    END LOOP;
    BEGIN
      EXECUTE IMMEDIATE 'DROP USER webshop CASCADE';
      v_db := 0;
    EXCEPTION
      WHEN e_bejelentkezve THEN                    -- killed session not cleaned up yet: retry
        v_proba := v_proba + 1;
        IF v_proba >= 10 THEN RAISE; END IF;
        dbms_lock.sleep(1);                        -- needs EXECUTE on dbms_lock (18c+: dbms_session.sleep)
    END;
  END LOOP;
END;
/

CREATE USER webshop IDENTIFIED BY "webshopJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO webshop;
-- needed for dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO webshop;
```

- Catch only the expected error codes. `WHEN OTHERS THEN NULL` around the DROP hides ORA-01940, and the script then fails at `CREATE USER` with ORA-01920.
- The password is case-sensitive: quote it. `CREATE PROCEDURE` covers functions and packages; `CREATE TRIGGER` and `CREATE TYPE` are separate privileges.
- Without `QUOTA`, `CREATE TABLE` succeeds (deferred segment) and the first INSERT fails with ORA-01950.
- Everything from here on runs as `WEBSHOP`.

```sql
-- @tag:mock-e  solution 2 — tables
CREATE TABLE vevo (
  vevo_id      NUMBER         NOT NULL,
  vevo_nev     VARCHAR2(100)  NOT NULL,
  email        VARCHAR2(150)  NOT NULL,
  telefonszam  VARCHAR2(20),
  huseg_kod    CHAR(1)        NOT NULL
);

CREATE TABLE termek (
  termek_id    NUMBER         NOT NULL,
  termek_nev   VARCHAR2(100)  NOT NULL,
  kategoria    VARCHAR2(50)   NOT NULL,
  ar           NUMBER(8,2)    NOT NULL,
  keszlet      NUMBER         NOT NULL
);

CREATE TABLE rendeles (
  rendeles_id     NUMBER        NOT NULL,
  vevo_id         NUMBER        NOT NULL,
  termek_id       NUMBER        NOT NULL,
  mennyiseg       NUMBER        NOT NULL,
  vegosszeg       NUMBER(10,2)  NOT NULL,
  statusz         VARCHAR2(20)  NOT NULL,
  rendeles_datum  DATE          NOT NULL
);

ALTER TABLE vevo     ADD CONSTRAINT vevo_vevo_id_pk         PRIMARY KEY (vevo_id);
ALTER TABLE termek   ADD CONSTRAINT termek_termek_id_pk     PRIMARY KEY (termek_id);
ALTER TABLE rendeles ADD CONSTRAINT rendeles_rendeles_id_pk PRIMARY KEY (rendeles_id);

ALTER TABLE rendeles ADD CONSTRAINT rendeles_vevo_id_fk   FOREIGN KEY (vevo_id)   REFERENCES vevo (vevo_id);
ALTER TABLE rendeles ADD CONSTRAINT rendeles_termek_id_fk FOREIGN KEY (termek_id) REFERENCES termek (termek_id);

ALTER TABLE vevo   ADD CONSTRAINT vevo_email_uk                  UNIQUE (email);
ALTER TABLE termek ADD CONSTRAINT termek_termek_nev_kategoria_uk UNIQUE (termek_nev, kategoria);

ALTER TABLE vevo     ADD CONSTRAINT vevo_vevo_nev_ck      CHECK (LENGTH(TRIM(vevo_nev)) >= 5);
ALTER TABLE vevo     ADD CONSTRAINT vevo_huseg_kod_ck     CHECK (huseg_kod IN ('A', 'E', 'V'));
ALTER TABLE termek   ADD CONSTRAINT termek_ar_ck          CHECK (ar > 0);
ALTER TABLE termek   ADD CONSTRAINT termek_keszlet_ck     CHECK (keszlet >= 0);
ALTER TABLE rendeles ADD CONSTRAINT rendeles_mennyiseg_ck CHECK (mennyiseg > 0);
ALTER TABLE rendeles ADD CONSTRAINT rendeles_statusz_ck
  CHECK (statusz IN ('UJ', 'FIZETVE', 'KISZALLITVA', 'TOROLT'));

-- @tag:mock-e  solution 3 — sequence + BEFORE INSERT trigger
CREATE SEQUENCE vevo_seq     START WITH 3000  INCREMENT BY 1  NOCACHE;
CREATE SEQUENCE termek_seq   START WITH 500   INCREMENT BY 1  NOCACHE;
CREATE SEQUENCE rendeles_seq START WITH 70000 INCREMENT BY 10 NOCACHE;

CREATE OR REPLACE TRIGGER vevo_bi_trg
  BEFORE INSERT ON vevo FOR EACH ROW
BEGIN
  IF :new.vevo_id IS NULL THEN :new.vevo_id := vevo_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER termek_bi_trg
  BEFORE INSERT ON termek FOR EACH ROW
BEGIN
  IF :new.termek_id IS NULL THEN :new.termek_id := termek_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER rendeles_bi_trg
  BEFORE INSERT ON rendeles FOR EACH ROW
BEGIN
  IF :new.rendeles_id IS NULL THEN :new.rendeles_id := rendeles_seq.NEXTVAL; END IF;
END;
/
```

Run `insert.sql` now, then check:

```sql
-- @tag:mock-e  test 1-3
SELECT 'vevo' AS tabla, MIN(vevo_id) AS min_id, MAX(vevo_id) AS max_id, COUNT(*) AS db FROM vevo
UNION ALL
SELECT 'termek', MIN(termek_id), MAX(termek_id), COUNT(*) FROM termek
UNION ALL
SELECT 'rendeles', MIN(rendeles_id), MAX(rendeles_id), COUNT(*) FROM rendeles;
-- TABLA        MIN_ID     MAX_ID         DB
-- -------- ---------- ---------- ----------
-- vevo           3000       3004          5
-- termek          500        505          6
-- rendeles      70000      70080          9

SELECT constraint_type AS tipus, COUNT(*) AS db
FROM   user_constraints
WHERE  constraint_name NOT LIKE 'SYS\_%' ESCAPE '\'
GROUP  BY constraint_type
ORDER  BY constraint_type;
-- TIPUS         DB
-- ----- ----------
-- C              6
-- P              3
-- R              2
-- U              2

UPDATE termek SET ar = 0 WHERE termek_id = 500;
-- ERROR at line 1:
-- ORA-02290: check constraint (WEBSHOP.TERMEK_AR_CK) violated
```

- A failed INSERT still consumes a sequence value. If `insert.sql` fails halfway, the hard-coded ids no longer match: rerun from task 1, do not just rerun the inserts.
- Test CHECK constraints with UPDATE, not INSERT, for the same reason.

</details>

<details>
<summary><b>Tasks 4–5 (view, multi-table INSERT)</b></summary>

```sql
-- @tag:mock-e  solution 4
CREATE OR REPLACE VIEW vw_vevo_rendeles_elemzes AS
SELECT v.vevo_nev
      ,v.huseg_kod
      ,NVL(t.termek_nev, 'Nincs rendelés')  AS termek_nev
      ,r.rendeles_datum
      ,NVL(r.vegosszeg, 0)                  AS vegosszeg
      ,NVL(SUM(r.vegosszeg) OVER (PARTITION BY v.vevo_id
                                  ORDER BY r.rendeles_datum, r.rendeles_id
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 0) AS gongyolt_osszeg
      ,NVL(r.vegosszeg - LAG(r.vegosszeg, 1, r.vegosszeg)
                           OVER (PARTITION BY v.vevo_id
                                 ORDER BY r.rendeles_datum, r.rendeles_id), 0)          AS elteres
      ,ROW_NUMBER() OVER (PARTITION BY v.vevo_id
                          ORDER BY r.vegosszeg DESC, r.rendeles_id)                     AS sorszam
FROM   vevo v
       LEFT JOIN rendeles r ON r.vevo_id = v.vevo_id AND r.statusz <> 'TOROLT'
       LEFT JOIN termek t   ON t.termek_id = r.termek_id;

-- test
SELECT vevo_nev, huseg_kod AS hk, termek_nev, TO_CHAR(rendeles_datum, 'YYYY-MM-DD') AS datum
      ,vegosszeg, gongyolt_osszeg, elteres, sorszam
FROM   vw_vevo_rendeles_elemzes
ORDER  BY vevo_nev, gongyolt_osszeg;
-- VEVO_NEV       HK TERMEK_NEV               DATUM       VEGOSSZEG GONGYOLT_OSSZEG    ELTERES    SORSZAM
-- -------------- -- ------------------------ ---------- ---------- --------------- ---------- ----------
-- Balogh Márton  A  Nincs rendelés                               0               0          0          1
-- Fehér Dóra     A  USB-C dokkoló            2026-11-15      49981           49981          0          1
-- Kiss Andrea    V  Vezeték nélküli egér     2026-11-03      15980           15980          0          2
-- Kiss Andrea    V  27 colos monitor         2026-11-10      89990          105970      74010          1
-- Kiss Andrea    V  Laptop állvány           2026-11-10      12500          118470     -77490          3
-- Lakatos Nóra   A  Nincs rendelés                               0               0          0          1
-- Nagy Balázs    E  Mechanikus billentyűzet  2026-11-12      32500           32500          0          2
-- Nagy Balázs    E  27 colos monitor         2026-11-20     179980          212480     147480          1
-- Nagy Balázs    E  Laptop állvány           2026-12-01      25000          237480    -154980          3
-- 9 rows selected.

-- frame check: same-day orders of customer 3000 (70010, 70030), ordered by date only
SELECT rendeles_id, vegosszeg
      ,SUM(vegosszeg) OVER (ORDER BY rendeles_datum)                                   AS alap_range
      ,SUM(vegosszeg) OVER (ORDER BY rendeles_datum, rendeles_id
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)          AS rows_keret
FROM   rendeles
WHERE  vevo_id = 3000
ORDER  BY rendeles_id;
-- RENDELES_ID  VEGOSSZEG ALAP_RANGE ROWS_KERET
-- ----------- ---------- ---------- ----------
--       70000      15980      15980      15980
--       70010      89990     118470     105970
--       70030      12500     118470     118470
```

- The status filter belongs in the `ON` clause. In `WHERE` it removes Balogh Márton (no orders) and Lakatos Nóra (only cancelled orders).
- With `ORDER BY` but no frame, the default is `RANGE … CURRENT ROW`: rows with equal dates all get the total of the whole group (`alap_range`). `ROWS` plus a unique tiebreaker gives a deterministic row-by-row total.
- The third `LAG` argument (default) is the row's own amount, so the first difference is 0 without a CASE.

```sql
-- @tag:mock-e  solution 5
CREATE TABLE rendeles_nagy    AS SELECT * FROM rendeles WHERE 1 = 0;
CREATE TABLE rendeles_nyitott AS SELECT * FROM rendeles WHERE 1 = 0;
CREATE TABLE rendeles_archiv  AS SELECT * FROM rendeles WHERE 1 = 0;

-- a) INSERT ALL: every WHEN is evaluated for every row; one row can go into several tables
INSERT ALL
  WHEN vegosszeg >= 50000 AND statusz <> 'TOROLT' THEN INTO rendeles_nagy
  WHEN statusz = 'UJ'                             THEN INTO rendeles_nyitott
  WHEN statusz IN ('KISZALLITVA', 'TOROLT')       THEN INTO rendeles_archiv
SELECT * FROM rendeles;
-- 8 rows created.

SELECT 'nagy' AS cel, rendeles_id, vegosszeg, statusz FROM rendeles_nagy
UNION ALL
SELECT 'nyitott', rendeles_id, vegosszeg, statusz FROM rendeles_nyitott
UNION ALL
SELECT 'archiv', rendeles_id, vegosszeg, statusz FROM rendeles_archiv
ORDER  BY 1, 2;
-- CEL     RENDELES_ID  VEGOSSZEG STATUSZ
-- ------- ----------- ---------- ------------
-- archiv        70050     179980 KISZALLITVA
-- archiv        70060       7990 TOROLT
-- archiv        70070      37500 TOROLT
-- nagy          70010      89990 UJ
-- nagy          70050     179980 KISZALLITVA
-- nyitott       70010      89990 UJ
-- nyitott       70020      32500 UJ
-- nyitott       70080      25000 UJ
-- 8 rows selected.

TRUNCATE TABLE rendeles_nagy;
TRUNCATE TABLE rendeles_nyitott;
TRUNCATE TABLE rendeles_archiv;

-- b) INSERT FIRST: evaluation stops at the first true WHEN; one row goes into at most one table
INSERT FIRST
  WHEN vegosszeg >= 50000 AND statusz <> 'TOROLT' THEN INTO rendeles_nagy
  WHEN statusz = 'UJ'                             THEN INTO rendeles_nyitott
  WHEN statusz IN ('KISZALLITVA', 'TOROLT')       THEN INTO rendeles_archiv
SELECT * FROM rendeles;
-- 6 rows created.

SELECT 'nagy' AS cel, rendeles_id, vegosszeg, statusz FROM rendeles_nagy
UNION ALL
SELECT 'nyitott', rendeles_id, vegosszeg, statusz FROM rendeles_nyitott
UNION ALL
SELECT 'archiv', rendeles_id, vegosszeg, statusz FROM rendeles_archiv
ORDER  BY 1, 2;
-- CEL     RENDELES_ID  VEGOSSZEG STATUSZ
-- ------- ----------- ---------- ------------
-- archiv        70060       7990 TOROLT
-- archiv        70070      37500 TOROLT
-- nagy          70010      89990 UJ
-- nagy          70050     179980 KISZALLITVA
-- nyitott       70020      32500 UJ
-- nyitott       70080      25000 UJ
-- 6 rows selected.

COMMIT;
```

- Difference: 70010 (large + `UJ`) and 70050 (large + `KISZALLITVA`) match two conditions. `ALL` stores them twice, `FIRST` only in `rendeles_nagy`. With `FIRST` the order of the `WHEN` branches matters, with `ALL` it does not.
- 70000, 70030 and 70040 (49981, just below the limit) match nothing and are skipped silently; an `ELSE INTO …` branch would catch them.
- CTAS copies columns, types and explicit NOT NULLs, but not PK/FK/UK/CHECK or triggers (so the copies get no auto id). Repeating the INSERT duplicates rows.

</details>

<details>
<summary><b>Task 6 (procedure with OUT parameters)</b></summary>

```sql
-- @tag:mock-e  solution 6
CREATE OR REPLACE PROCEDURE prc_vevo_ertekel(p_vevo_id  IN  NUMBER
                                            ,p_termekek OUT VARCHAR2
                                            ,p_osszeg   OUT NUMBER
                                            ,p_szint    OUT VARCHAR2) IS
  CURSOR c_rendeles(cp_vevo_id NUMBER, cp_kihagyott VARCHAR2) IS
    SELECT t.termek_nev, r.vegosszeg
    FROM   rendeles r
           JOIN termek t ON t.termek_id = r.termek_id
    WHERE  r.vevo_id = cp_vevo_id
    AND    r.statusz <> cp_kihagyott
    ORDER  BY r.vegosszeg DESC, r.rendeles_id;

  TYPE ty_tetel     IS RECORD (termek_nev termek.termek_nev%TYPE, vegosszeg rendeles.vegosszeg%TYPE);
  TYPE ty_tetel_tab IS TABLE OF ty_tetel;

  v_tetel    ty_tetel;
  v_tetelek  ty_tetel_tab := ty_tetel_tab();
  v_db       NUMBER;
  v_lista    VARCHAR2(4000);
  v_osszeg   NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_db FROM vevo WHERE vevo_id = p_vevo_id;
  IF v_db = 0 THEN
    dbms_output.put_line('Nem létező vevő: prc_vevo_ertekel(p_vevo_id=' || NVL(TO_CHAR(p_vevo_id), 'NULL') || ')');
    p_termekek := '-';
    p_osszeg   := 0;
    p_szint    := 'Nem létező vevő';
    RETURN;
  END IF;

  OPEN c_rendeles(p_vevo_id, 'TOROLT');
  LOOP
    FETCH c_rendeles INTO v_tetel;
    EXIT WHEN c_rendeles%NOTFOUND;
    v_tetelek.EXTEND;
    v_tetelek(v_tetelek.LAST) := v_tetel;
  END LOOP;
  CLOSE c_rendeles;

  FOR i IN 1 .. v_tetelek.COUNT LOOP
    v_lista  := v_lista || CASE WHEN i > 1 THEN ' | ' END
                || v_tetelek(i).termek_nev || ' (' || v_tetelek(i).vegosszeg || ')';
    v_osszeg := v_osszeg + v_tetelek(i).vegosszeg;
  END LOOP;

  p_termekek := NVL(v_lista, '-');
  p_osszeg   := v_osszeg;
  p_szint    := CASE
                  WHEN v_osszeg = 0       THEN 'Inaktív'
                  WHEN v_osszeg >= 200000 THEN 'Kiemelt'
                  WHEN v_osszeg >= 100000 THEN 'Törzsvásárló'
                  ELSE 'Normál'
                END;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Hely: prc_vevo_ertekel(p_vevo_id=' || NVL(TO_CHAR(p_vevo_id), 'NULL') || ')');
    IF c_rendeles%ISOPEN THEN
      CLOSE c_rendeles;
    END IF;
END prc_vevo_ertekel;
/
SHOW ERRORS
-- No errors.

-- test: all CASE branches + non-existing customer
DECLARE
  v_termekek VARCHAR2(4000);
  v_osszeg   NUMBER;
  v_szint    VARCHAR2(50);
BEGIN
  FOR i IN 3000 .. 3005 LOOP
    prc_vevo_ertekel(i, v_termekek, v_osszeg, v_szint);
    dbms_output.put_line(i || ': ' || v_szint || ', ' || v_osszeg || ', ' || v_termekek);
  END LOOP;
END;
/
-- 3000: Törzsvásárló, 118470, 27 colos monitor (89990) | Vezeték nélküli egér (15980) | Laptop állvány (12500)
-- 3001: Kiemelt, 237480, 27 colos monitor (179980) | Mechanikus billentyűzet (32500) | Laptop állvány (25000)
-- 3002: Normál, 49981, USB-C dokkoló (49981)
-- 3003: Inaktív, 0, -
-- 3004: Inaktív, 0, -
-- Nem létező vevő: prc_vevo_ertekel(p_vevo_id=3005)
-- 3005: Nem létező vevő, 0, -

-- test: unexpected error (caller's variable is too short for the list)
DECLARE
  v_termekek VARCHAR2(5);
  v_osszeg   NUMBER;
  v_szint    VARCHAR2(50);
BEGIN
  prc_vevo_ertekel(3000, v_termekek, v_osszeg, v_szint);
END;
/
-- Hiba: ORA-06502: PL/SQL: value or conversion error: character string buffer too small
-- Hely: prc_vevo_ertekel(p_vevo_id=3000)
```

- `EXIT WHEN %NOTFOUND` goes directly after `FETCH`. Checked only after the append, the last row is stored twice.
- A nested table must be initialised (`ty_tetel_tab()`) and extended before assignment, otherwise ORA-06531 / ORA-06533.
- `CASE` returns the first true branch: ≥ 200000 must precede ≥ 100000.

</details>

<details>
<summary><b>Task 7 (package, locking, guard trigger)</b></summary>

```sql
-- @tag:mock-e  solution 7 — package specification
CREATE OR REPLACE PACKAGE pkg_rendeles IS
  ervenytelen_mennyiseg EXCEPTION;
  nem_letezo_termek     EXCEPTION;
  nincs_eleg_keszlet    EXCEPTION;
  nem_letezo_rendeles   EXCEPTION;
  nem_torolheto         EXCEPTION;
  tiltott_beszuras      EXCEPTION;
  nem_letezo_vevo       EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_mennyiseg, -20701);
  PRAGMA EXCEPTION_INIT(nem_letezo_termek,     -20702);
  PRAGMA EXCEPTION_INIT(nincs_eleg_keszlet,    -20703);
  PRAGMA EXCEPTION_INIT(nem_letezo_rendeles,   -20704);
  PRAGMA EXCEPTION_INIT(nem_torolheto,         -20705);
  PRAGMA EXCEPTION_INIT(tiltott_beszuras,      -20706);
  PRAGMA EXCEPTION_INIT(nem_letezo_vevo,       -2291);   -- FK violation: parent key not found

  PROCEDURE uj_rendeles(p_vevo_id IN NUMBER, p_termek_id IN NUMBER, p_mennyiseg IN NUMBER);
  PROCEDURE rendeles_torol(p_rendeles_id IN NUMBER);
  FUNCTION  beszuras_engedelyezett RETURN BOOLEAN;       -- read-only access to the private flag
END pkg_rendeles;
/
SHOW ERRORS
-- No errors.

-- @tag:mock-e  solution 7 — package body
CREATE OR REPLACE PACKAGE BODY pkg_rendeles IS
  gv_engedelyezett BOOLEAN := FALSE;                     -- private: declared in the body only

  FUNCTION beszuras_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_engedelyezett;
  END beszuras_engedelyezett;

  PROCEDURE uj_rendeles(p_vevo_id IN NUMBER, p_termek_id IN NUMBER, p_mennyiseg IN NUMBER) IS
    v_termek termek%ROWTYPE;
  BEGIN
    SAVEPOINT sp_uj_rendeles;

    IF p_mennyiseg IS NULL OR p_mennyiseg <= 0 THEN
      raise_application_error(-20701, 'Érvénytelen mennyiség');
    END IF;

    BEGIN
      SELECT * INTO v_termek FROM termek WHERE termek_id = p_termek_id FOR UPDATE;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(-20702, 'Nem létező termék');
    END;

    dbms_lock.sleep(5);                                  -- needs EXECUTE on dbms_lock (18c+: dbms_session.sleep)

    IF v_termek.keszlet < p_mennyiseg THEN
      raise_application_error(-20703, 'Nincs elég készlet, elérhető: ' || v_termek.keszlet);
    END IF;

    UPDATE termek SET keszlet = keszlet - p_mennyiseg WHERE termek_id = p_termek_id;

    gv_engedelyezett := TRUE;
    INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
    VALUES (p_vevo_id, p_termek_id, p_mennyiseg, v_termek.ar * p_mennyiseg, 'UJ', SYSDATE);
    gv_engedelyezett := FALSE;
  EXCEPTION
    WHEN OTHERS THEN
      gv_engedelyezett := FALSE;                         -- first: must not stay open after an error
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('Hely: pkg_rendeles.uj_rendeles(p_vevo_id=' || NVL(TO_CHAR(p_vevo_id), 'NULL')
                           || ', p_termek_id=' || NVL(TO_CHAR(p_termek_id), 'NULL')
                           || ', p_mennyiseg=' || NVL(TO_CHAR(p_mennyiseg), 'NULL') || ')');
      ROLLBACK TO sp_uj_rendeles;
      RAISE;
  END uj_rendeles;

  PROCEDURE rendeles_torol(p_rendeles_id IN NUMBER) IS
    CURSOR c_rendeles IS
      SELECT * FROM rendeles WHERE rendeles_id = p_rendeles_id FOR UPDATE OF statusz;
    CURSOR c_termek(cp_termek_id NUMBER) IS
      SELECT * FROM termek WHERE termek_id = cp_termek_id FOR UPDATE OF keszlet;
    v_rendeles rendeles%ROWTYPE;
    v_termek   termek%ROWTYPE;
  BEGIN
    SAVEPOINT sp_rendeles_torol;

    OPEN c_rendeles;
    FETCH c_rendeles INTO v_rendeles;
    IF c_rendeles%NOTFOUND THEN
      raise_application_error(-20704, 'Nem létező rendelés');
    END IF;
    IF v_rendeles.statusz IN ('TOROLT', 'KISZALLITVA') THEN
      raise_application_error(-20705, 'A rendelés nem törölhető, státusz: ' || v_rendeles.statusz);
    END IF;

    UPDATE rendeles SET statusz = 'TOROLT' WHERE CURRENT OF c_rendeles;

    OPEN c_termek(v_rendeles.termek_id);
    FETCH c_termek INTO v_termek;
    UPDATE termek SET keszlet = keszlet + v_rendeles.mennyiseg WHERE CURRENT OF c_termek;

    CLOSE c_termek;
    CLOSE c_rendeles;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('Hely: pkg_rendeles.rendeles_torol(p_rendeles_id='
                           || NVL(TO_CHAR(p_rendeles_id), 'NULL') || ')');
      IF c_termek%ISOPEN   THEN CLOSE c_termek;   END IF;
      IF c_rendeles%ISOPEN THEN CLOSE c_rendeles; END IF;
      ROLLBACK TO sp_rendeles_torol;
      RAISE;
  END rendeles_torol;
END pkg_rendeles;
/
SHOW ERRORS
-- No errors.

-- @tag:mock-e  solution 7 — guard trigger (statement level is enough)
CREATE OR REPLACE TRIGGER rendeles_beszuras_trg
  BEFORE INSERT ON rendeles
BEGIN
  IF NOT pkg_rendeles.beszuras_engedelyezett THEN
    raise_application_error(-20706, 'Közvetlen beszúrás tiltott, használd: pkg_rendeles.uj_rendeles');
  END IF;
END rendeles_beszuras_trg;
/
SHOW ERRORS
-- No errors.
```

```sql
-- @tag:mock-e  test 7 — error paths of uj_rendeles; the caller catches the named exceptions
BEGIN
  BEGIN
    pkg_rendeles.uj_rendeles(3000, 500, 0);
  EXCEPTION WHEN pkg_rendeles.ervenytelen_mennyiseg THEN dbms_output.put_line('-> ervenytelen_mennyiseg');
  END;
  BEGIN
    pkg_rendeles.uj_rendeles(3000, 999, 1);
  EXCEPTION WHEN pkg_rendeles.nem_letezo_termek THEN dbms_output.put_line('-> nem_letezo_termek');
  END;
  BEGIN
    pkg_rendeles.uj_rendeles(3000, 503, 1);
  EXCEPTION WHEN pkg_rendeles.nincs_eleg_keszlet THEN dbms_output.put_line('-> nincs_eleg_keszlet');
  END;
  BEGIN
    pkg_rendeles.uj_rendeles(9999, 505, 1);     -- fails in the INSERT: flag is already TRUE, stock already reduced
  EXCEPTION WHEN pkg_rendeles.nem_letezo_vevo THEN dbms_output.put_line('-> nem_letezo_vevo');
  END;
END;
/
-- Hiba: ORA-20701: Érvénytelen mennyiség
-- Hely: pkg_rendeles.uj_rendeles(p_vevo_id=3000, p_termek_id=500, p_mennyiseg=0)
-- -> ervenytelen_mennyiseg
-- Hiba: ORA-20702: Nem létező termék
-- Hely: pkg_rendeles.uj_rendeles(p_vevo_id=3000, p_termek_id=999, p_mennyiseg=1)
-- -> nem_letezo_termek
-- Hiba: ORA-20703: Nincs elég készlet, elérhető: 0
-- Hely: pkg_rendeles.uj_rendeles(p_vevo_id=3000, p_termek_id=503, p_mennyiseg=1)
-- -> nincs_eleg_keszlet
-- Hiba: ORA-02291: integrity constraint (WEBSHOP.RENDELES_VEVO_ID_FK) violated - parent key not found
-- Hely: pkg_rendeles.uj_rendeles(p_vevo_id=9999, p_termek_id=505, p_mennyiseg=1)
-- -> nem_letezo_vevo

-- flag was reset and the stock change undone on the error path
SELECT keszlet FROM termek WHERE termek_id = 505;
--    KESZLET
-- ----------
--         10
INSERT INTO rendeles (vevo_id, termek_id, mennyiseg, vegosszeg, statusz, rendeles_datum)
VALUES (3000, 500, 1, 7990, 'UJ', SYSDATE);
-- ERROR at line 1:
-- ORA-20706: Közvetlen beszúrás tiltott, használd: pkg_rendeles.uj_rendeles
-- ORA-04088: error during execution of trigger 'WEBSHOP.RENDELES_BESZURAS_TRG'

-- success, then cancel the new order: stock 10 -> 7 -> 10
DECLARE
  v_id      rendeles.rendeles_id%TYPE;
  v_sor     rendeles%ROWTYPE;
  v_keszlet termek.keszlet%TYPE;
BEGIN
  pkg_rendeles.uj_rendeles(3003, 505, 3);
  SELECT MAX(rendeles_id) INTO v_id FROM rendeles WHERE vevo_id = 3003;
  SELECT * INTO v_sor FROM rendeles WHERE rendeles_id = v_id;
  SELECT keszlet INTO v_keszlet FROM termek WHERE termek_id = 505;
  dbms_output.put_line('uj: ' || v_sor.vegosszeg || ', ' || v_sor.statusz || ', készlet ' || v_keszlet);

  pkg_rendeles.rendeles_torol(v_id);
  SELECT * INTO v_sor FROM rendeles WHERE rendeles_id = v_id;
  SELECT keszlet INTO v_keszlet FROM termek WHERE termek_id = 505;
  dbms_output.put_line('torol: ' || v_sor.statusz || ', készlet ' || v_keszlet);
END;
/
-- uj: 54000, UJ, készlet 7
-- torol: TOROLT, készlet 10

-- error paths of rendeles_torol: missing, delivered, already cancelled
BEGIN
  pkg_rendeles.rendeles_torol(1);
END;
/
-- Hiba: ORA-20704: Nem létező rendelés
-- Hely: pkg_rendeles.rendeles_torol(p_rendeles_id=1)
-- ERROR at line 1:
-- ORA-20704: Nem létező rendelés
BEGIN
  pkg_rendeles.rendeles_torol(70050);
END;
/
-- Hiba: ORA-20705: A rendelés nem törölhető, státusz: KISZALLITVA
-- Hely: pkg_rendeles.rendeles_torol(p_rendeles_id=70050)
-- ERROR at line 1:
-- ORA-20705: A rendelés nem törölhető, státusz: KISZALLITVA
BEGIN
  pkg_rendeles.rendeles_torol(70060);
END;
/
-- Hiba: ORA-20705: A rendelés nem törölhető, státusz: TOROLT
-- Hely: pkg_rendeles.rendeles_torol(p_rendeles_id=70060)
-- ERROR at line 1:
-- ORA-20705: A rendelés nem törölhető, státusz: TOROLT

ROLLBACK;
```

Locking test with two concurrent sessions (stock of product 501 is 4, both want 3; B starts about 1 s after A):

```sql
-- @tag:mock-e  test 7 — locking
-- both sessions: SET SERVEROUTPUT ON, print the time before and after the call

-- session A
BEGIN
  pkg_rendeles.uj_rendeles(3000, 501, 3);
END;
/
COMMIT;
-- 22:39:37 start
-- 22:39:42 end

-- session B (second SQL*Plus / SQL Developer connection)
BEGIN
  pkg_rendeles.uj_rendeles(3001, 501, 3);
END;
/
ROLLBACK;
-- 22:39:38 start
-- Hiba: ORA-20703: Nincs elég készlet, elérhető: 1
-- Hely: pkg_rendeles.uj_rendeles(p_vevo_id=3001, p_termek_id=501, p_mennyiseg=3)
-- ERROR at line 1:
-- ORA-20703: Nincs elég készlet, elérhető: 1
-- 22:39:47 end

SELECT keszlet FROM termek WHERE termek_id = 501;
--    KESZLET
-- ----------
--          1
```

```sql
-- @tag:mock-e  test 7 — restore the data after the locking test
DELETE FROM rendeles WHERE rendeles_id > 70080;
UPDATE termek SET keszlet = 4 WHERE termek_id = 501;
COMMIT;
```

- `FOR UPDATE` must be in the SELECT that reads the stock. Without it both sessions read 4, and B's UPDATE fails only on `termek_keszlet_ck` (ORA-02290) instead of the custom exception.
- The procedure does not COMMIT: the lock is held until the caller ends the transaction.
- `SAVEPOINT` / `ROLLBACK TO` undoes only this procedure's work. It matters when the caller catches the exception: the reduced stock would otherwise stay in the open transaction.
- `raise_application_error` + `EXCEPTION_INIT` on the same code gives a readable `SQLERRM` and a name the caller can catch. A bare `RAISE ervenytelen_mennyiseg` without a message is less useful in the log.
- `WHERE CURRENT OF` compiles only for a cursor declared `FOR UPDATE`, and updates the last fetched row. A COMMIT between FETCH and UPDATE releases the lock and breaks the cursor.
- The trigger also blocks rerunning `insert.sql`: drop or disable it first, or restart from task 1.

</details>

<details>
<summary><b>Task 8 (object list + dynamic search)</b></summary>

```sql
-- @tag:mock-e  solution 8
CREATE OR REPLACE TYPE ty_rendeles_talalat FORCE AS OBJECT (
  rendeles_id  NUMBER,
  vevo_nev     VARCHAR2(100),
  termek_nev   VARCHAR2(100),
  vegosszeg    NUMBER
);
/
CREATE OR REPLACE TYPE ty_rendeles_talalat_list AS TABLE OF ty_rendeles_talalat;
/

CREATE OR REPLACE FUNCTION fnc_rendeles_kereso(p_kategoria  IN VARCHAR2
                                              ,p_statusz    IN VARCHAR2
                                              ,p_min_osszeg IN NUMBER
                                              ,p_rendezes   IN VARCHAR2 DEFAULT 'DATUM')
  RETURN ty_rendeles_talalat_list IS
  ervenytelen_rendezes EXCEPTION;
  PRAGMA EXCEPTION_INIT(ervenytelen_rendezes, -20801);

  v_lista       ty_rendeles_talalat_list := ty_rendeles_talalat_list();
  v_sql         VARCHAR2(4000);
  v_rendezes    VARCHAR2(100);
  v_cur         INTEGER;
  v_sorok       INTEGER;
  v_id          rendeles.rendeles_id%TYPE;
  v_vevo_nev    vevo.vevo_nev%TYPE;
  v_termek_nev  termek.termek_nev%TYPE;
  v_vegosszeg   rendeles.vegosszeg%TYPE;
BEGIN
  -- whitelist: only these constants can get into the ORDER BY
  CASE UPPER(p_rendezes)
    WHEN 'DATUM'  THEN v_rendezes := 'r.rendeles_datum, r.rendeles_id';
    WHEN 'OSSZEG' THEN v_rendezes := 'r.vegosszeg DESC, r.rendeles_id';
    WHEN 'VEVO'   THEN v_rendezes := 'v.vevo_nev, r.rendeles_id';
    ELSE raise_application_error(-20801, 'Érvénytelen rendezés: ' || NVL(p_rendezes, 'NULL'));
  END CASE;

  v_sql := 'SELECT r.rendeles_id, v.vevo_nev, t.termek_nev, r.vegosszeg
            FROM   rendeles r
                   JOIN vevo v   ON v.vevo_id = r.vevo_id
                   JOIN termek t ON t.termek_id = r.termek_id
            WHERE  1 = 1';
  IF p_kategoria  IS NOT NULL THEN v_sql := v_sql || ' AND t.kategoria = :b_kategoria';   END IF;
  IF p_statusz    IS NOT NULL THEN v_sql := v_sql || ' AND r.statusz = :b_statusz';       END IF;
  IF p_min_osszeg IS NOT NULL THEN v_sql := v_sql || ' AND r.vegosszeg >= :b_min_osszeg'; END IF;
  v_sql := v_sql || ' ORDER BY ' || v_rendezes;

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_kategoria  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_kategoria',  p_kategoria);  END IF;
  IF p_statusz    IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_statusz',    p_statusz);    END IF;
  IF p_min_osszeg IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_min_osszeg', p_min_osszeg); END IF;

  dbms_sql.define_column(v_cur, 1, v_id);
  dbms_sql.define_column(v_cur, 2, v_vevo_nev,   100);
  dbms_sql.define_column(v_cur, 3, v_termek_nev, 100);
  dbms_sql.define_column(v_cur, 4, v_vegosszeg);

  v_sorok := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_id);
    dbms_sql.column_value(v_cur, 2, v_vevo_nev);
    dbms_sql.column_value(v_cur, 3, v_termek_nev);
    dbms_sql.column_value(v_cur, 4, v_vegosszeg);
    v_lista.EXTEND;
    v_lista(v_lista.LAST) := ty_rendeles_talalat(v_id, v_vevo_nev, v_termek_nev, v_vegosszeg);
  END LOOP;

  dbms_sql.close_cursor(v_cur);
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('Hely: fnc_rendeles_kereso(p_kategoria=' || NVL(p_kategoria, 'NULL')
                         || ', p_statusz=' || NVL(p_statusz, 'NULL')
                         || ', p_min_osszeg=' || NVL(TO_CHAR(p_min_osszeg), 'NULL')
                         || ', p_rendezes=' || NVL(p_rendezes, 'NULL') || ')');
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    RAISE;
END fnc_rendeles_kereso;
/
SHOW ERRORS
-- No errors.
```

```sql
-- @tag:mock-e  test 8
SELECT * FROM TABLE(fnc_rendeles_kereso('Periféria', NULL, 10000, 'OSSZEG'));
-- RENDELES_ID VEVO_NEV       TERMEK_NEV                VEGOSSZEG
-- ----------- -------------- ------------------------ ----------
--       70020 Nagy Balázs    Mechanikus billentyűzet       32500
--       70000 Kiss Andrea    Vezeték nélküli egér          15980
SELECT * FROM TABLE(fnc_rendeles_kereso(NULL, 'UJ', NULL, 'VEVO'));
-- RENDELES_ID VEVO_NEV       TERMEK_NEV                VEGOSSZEG
-- ----------- -------------- ------------------------ ----------
--       70010 Kiss Andrea    27 colos monitor              89990
--       70020 Nagy Balázs    Mechanikus billentyűzet       32500
--       70080 Nagy Balázs    Laptop állvány                25000
SELECT COUNT(*) AS db FROM TABLE(fnc_rendeles_kereso(NULL, NULL, NULL));
--         DB
-- ----------
--          9

-- injection attempt in a value: treated as plain text, no match
SELECT COUNT(*) AS db FROM TABLE(fnc_rendeles_kereso('x'' OR ''1''=''1', NULL, NULL));
--         DB
-- ----------
--          0

-- invalid ORDER BY key
DECLARE
  v_lista ty_rendeles_talalat_list;
BEGIN
  v_lista := fnc_rendeles_kereso(NULL, 'UJ', 1000, 'vegosszeg; DROP TABLE vevo');
END;
/
-- Hiba: ORA-20801: Érvénytelen rendezés: vegosszeg; DROP TABLE vevo
-- Hely: fnc_rendeles_kereso(p_kategoria=NULL, p_statusz=UJ, p_min_osszeg=1000, p_rendezes=vegosszeg; DROP TABLE vevo)
-- ERROR at line 1:
-- ORA-20801: Érvénytelen rendezés: vegosszeg; DROP TABLE vevo

-- cursor leak check: force a parse error 1000 times (open_cursors is 300 by default)
ALTER TABLE rendeles RENAME COLUMN rendeles_datum TO rendeles_datum_x;
DECLARE
  v_lista ty_rendeles_talalat_list;
  v_904   PLS_INTEGER := 0;
  v_egyeb PLS_INTEGER := 0;
BEGIN
  dbms_output.disable;
  FOR i IN 1 .. 1000 LOOP
    BEGIN
      v_lista := fnc_rendeles_kereso(NULL, NULL, NULL);
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -904 THEN v_904 := v_904 + 1; ELSE v_egyeb := v_egyeb + 1; END IF;
    END;
  END LOOP;
  dbms_output.enable;
  dbms_output.put_line('ORA-00904: ' || v_904 || ', egyéb (pl. ORA-01000): ' || v_egyeb);
END;
/
-- ORA-00904: 1000, egyéb (pl. ORA-01000): 0
ALTER TABLE rendeles RENAME COLUMN rendeles_datum_x TO rendeles_datum;
```

- An `ORDER BY` expression cannot be a bind variable: a bound value is a constant, so the query runs but does not sort. Map the parameter to fixed strings instead.
- `DBMS_SQL` binds by name, so a varying number of conditions needs no `USING` list combinations. Binding a name that is not in the statement raises ORA-01006, hence the same `IF`s twice.
- `v_cur` is NULL if the error occurs before `open_cursor` (invalid `p_rendezes`), hence the NULL check. A `DBMS_SQL` cursor is not closed automatically when the function exits.
- `RAISE` without a name keeps the original error code; `raise_application_error` in the handler would replace it.

</details>

[↑ back to top](#toc)

---

<a id="mock-f"></a>
## 15. Mock test F — Edzőterem (`EDZOTEREM`)

`-- @tag:mock-f`

Same 8-task layout and skills as the two real exams (pót ZH, pótpót ZH), about 20% harder: one extra twist per task.
Twists: trigger-only ids, composite UNIQUE + multi-column CHECK, `RANK` over aggregates, `MERGE` from an aggregated subquery, manual cursor + two collections, error log that survives the rollback, optional filters with `DBMS_SQL.to_refcursor`.

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-f  insert
-- Tagok (elvárt ID-k: 5100..5105)
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Kovács Béla', 'kovacs.bela@mail.hu', 'P');
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Szabó Anna',  'szabo.anna@mail.hu',  'A');
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Nagy Péter',  'nagy.peter@mail.hu',  'D');
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Tóth Eszter', 'toth.eszter@mail.hu', 'P');
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Antal Lilla', 'antal.lilla@mail.hu', 'A');
INSERT INTO tag (nev, email, berlet_kod) VALUES ('Varga Dóra',  'varga.dora@mail.hu',  'D');

-- Órák (elvárt ID-k: 300..305)
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Kiss Márta',   'JOGA',     6,  4,  2500, TO_DATE('2027-02-01 18:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Kiss Márta',   'JOGA',     2,  0,  3000, TO_DATE('2027-02-03 18:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Balogh Gábor', 'SPINNING', 4,  2,  2000, TO_DATE('2027-02-02 07:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Balogh Gábor', 'SPINNING', 2,  1,  2200, TO_DATE('2027-02-04 07:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Orosz Dávid',  'CROSSFIT', 10, 10, 3500, TO_DATE('2027-02-05 19:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO ora (edzo_nev, tipus, max_letszam, szabad_hely, ar, kezdes)
VALUES ('Orosz Dávid',  'SPINNING', 8,  8,  1800, TO_DATE('2027-02-06 09:00', 'YYYY-MM-DD HH24:MI'));

-- Jelentkezések (elvárt ID-k: 90001..90009)
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5100, 300, 'FIZETVE', 2500, DATE '2027-01-10');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5101, 300, 'UJ',      0,    DATE '2027-01-11');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5102, 300, 'TOROLT',  0,    DATE '2027-01-11');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5100, 301, 'FIZETVE', 3000, DATE '2027-01-12');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5103, 301, 'FIZETVE', 3000, DATE '2027-01-12');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5101, 302, 'FIZETVE', 2000, DATE '2027-01-13');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5104, 302, 'UJ',      0,    DATE '2027-01-14');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5100, 303, 'UJ',      0,    DATE '2027-01-15');
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
VALUES (5104, 305, 'TOROLT',  0,    DATE '2027-01-15');

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `EDZOTEREM` nevű sémát `edzoteremJelszo` jelszóval, és add meg a fejlesztéshez szükséges jogokat (tábla, nézet, szekvencia, eljárás, trigger, típus). Ha a séma már létezik, előtte dobd el. A szkript bármennyiszer hiba nélkül újrafuttatható legyen. |
| 2 | 6 | **Táblák.** Hozd létre a `tag`, `ora` és `jelentkezes` táblákat az insert.sql-ben szereplő oszlopnevekkel; az azonosítók neve `tag_id`, `ora_id`, `jelentkezes_id`. A `berlet_kod` pontosan 1 karakteres, fix hosszúságú (nem varchar2), az `ar` `NUMBER(7,2)`, a `fizetett` `NUMBER(8,2)`, a `jelentkezes_datum` alapértéke az aktuális időpont. Minden oszlop kötelező. A megszorításokat (a NOT NULL kivételével) utólag, ALTER TABLE utasítással add hozzá, beszédes, egyedi névvel (`<tábla>_<oszlop>_pk/fk/uk/ck`): elsődleges kulcsok; idegen kulcsok; az e-mail egyedi; egy tag egy órára csak egyszer jelentkezhet (összetett egyedi kulcs); a `berlet_kod` értéke `A`, `P` vagy `D`; az ár pozitív; a `max_letszam` pozitív, a `szabad_hely` pedig 0 és `max_letszam` közötti (egyetlen megszorításban); a `statusz` értéke `UJ`, `FIZETVE` vagy `TOROLT`; a `fizetett` nem negatív. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: `tag` 5100-tól, `ora` 300-tól, `jelentkezes` 90001-től. A megoldás szekvencia + `BEFORE INSERT` trigger legyen; identity oszlop és `DEFAULT seq.NEXTVAL` **nem elfogadható**. Ezután az insert.sql módosítás nélkül fusson le. |
| 4 | 6 | **Nézet.** `vw_ora_osszesito`: óránként csoportosítva minden óra jelenjen meg (jelentkezés nélküliek is). Oszlopok: óra azonosítója, típusa, edző neve; összes jelentkezés száma; `UJ`, `FIZETVE` és `TOROLT` státuszú jelentkezések száma külön-külön; a nem törölt jelentkezők nevei `'; '` elválasztóval, ABC sorrendben (`'Nincs jelentkező'`, ha nincs ilyen); kihasználtság százalékban, 1 tizedesre kerekítve (nem törölt jelentkezések / `max_letszam`); az óra helyezése az azonos típusú órák között kihasználtság szerint csökkenően (azonos kihasználtság = azonos helyezés). |
| 5 | 5 | **Statisztika szinkronizálása.** Hozd létre a `tag_statisztika` táblát (tag azonosító – elsődleges kulcs, jelentkezések száma, törölt jelentkezések száma, nem törölt jelentkezésekre fizetett összeg, frissítés ideje). A `prc_tag_statisztika_frissit` eljárás egyetlen utasítással, összesítő allekérdezésből töltse fel: a már szereplő tag sorát frissítse, a hiányzót szúrja be; a jelentkezés nélküli tagok 0 értékekkel szerepeljenek. DELETE, TRUNCATE és sima INSERT … SELECT használata tilos. Az eljárás bármennyiszer futtatható legyen, írja ki a feldolgozott sorok számát; váratlan hiba esetén vonja vissza a módosítást, és írja ki a hibát a konzolra. |
| 6 | 9 | **Eljárás.** `prc_tag_ertekel(p_tag_id IN, p_lista OUT, p_osszeg OUT, p_szint OUT)`. Nem létező tag: üzenet a konzolra (eljárásnév + paraméter), a kimenet `'-'`, 0, `'Nem létező tag'`; nem dob hibát. Egyébként explicit kurzorral járd be a tag nem törölt jelentkezéseit az órákkal együtt; a kurzort **kézzel** kezeld (OPEN / FETCH / CLOSE, cursor FOR loop nem elfogadható). Közben két lokális kollekciót tölts: (a) szöveges indexű asszociatív tömb: index = edző neve, érték = az edzőnél lévő órák száma; (b) beágyazott tábla (nested table) a fizetett összegekkel. A `p_lista` az (a) tömb bejárásával készüljön `edző (darab)` formában, `' \| '` elválasztóval (`'-'`, ha üres); a `p_osszeg` a (b) bejárásával. A `p_szint` CASE-szel (nem IF): 0 → `'Nem fizető'`, ≥ 5000 → `'Kiemelt'`, egyébként `'Normál'`. Váratlan hiba → konzol (üzenet, eljárásnév, paraméter), a nyitott kurzort a hibaágon is zárd le, a kimenet `'-'`, 0, `'Hiba'`. |
| 7 | 11 | **Csomag.** `pkg_jelentkezes.prc_jelentkezik(p_tag_id, p_ora_id)`. Hozz létre egy zárolásra szolgáló segédtáblát (`jelentkezes_zar`) és egy hívásnaplózó táblát (`hivas_naplo`: időpont – alapértéke az aktuális idő, eljárás neve, paraméterek, státusz `OK`/`ERROR` – kötelezők; üzenet). Az eljárás elején kizárólagos, táblaszintű zárolást kérj a segédtáblára, hogy a párhuzamos hívások egymás után fussanak. Ellenőrzések saját, a csomag fejlécében deklarált kivételekkel: `nem_letezo_tag` (-20701), `nem_letezo_ora` (-20702), `nincs_szabad_hely` (-20703), `duplikalt_jelentkezes` (-20704; az egyedi kulcs megsértéséből képezd, előzetes lekérdezés nélkül; a törölt jelentkezés is számít). Siker: a szabad helyek száma 1-gyel csökken, új jelentkezés `UJ` státusszal, 0 fizetett összeggel, `OK` naplóbejegyzés, véglegesítés. Minden hiba: teljes visszavonás, konzolra a hibaüzenet, a csomag.eljárás neve és a paraméterek, majd a kivétel továbbdobása; az `ERROR` naplóbejegyzés a visszavonás ellenére **maradjon meg**. |
| 8 | 9 | **Dinamikus kereső.** `ty_ora_talalat_type` (óra azonosító, típus, edző neve, szabad hely, ár) és `ty_ora_talalat_list`. `fnc_ora_kereso(p_tipus, p_max_ar, p_kezdes_tol)` → `ty_ora_talalat_list`: típus egyezik, ár legfeljebb `p_max_ar`, kezdés legkorábban `p_kezdes_tol`. Mindhárom paraméter opcionális; csak a megadott (nem null) feltétel kerüljön a dinamikus SQL-be. Az értékeket **név szerint** kösd (`DBMS_SQL.bind_variable`), összefűzés tilos. Az eredményt `DBMS_SQL.to_refcursor` és `BULK COLLECT` segítségével olvasd a listába. Hiba → konzol (üzenet, név, paraméterek), nyitott kurzor lezárása, az eredeti kivétel továbbdobása. |

<a id="mock-f-solutions"></a>
### Mock F — solutions

Test outputs are from Oracle 23ai (SQL*Plus, run in task order, `Help:` lines and blank lines removed). On 19c/21c some messages are shorter (ORA-00001 without the column list, ORA-00942 without the table name).

<details>
<summary><b>Tasks 1–3 (schema, tables, auto IDs)</b></summary>

```sql
-- @tag:mock-f  solution 1 (run as SYS)
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users t WHERE t.username = 'EDZOTEREM';
  IF v_count = 1 THEN
    EXECUTE IMMEDIATE 'DROP USER edzoterem CASCADE';
  END IF;
END;
/

CREATE USER edzoterem IDENTIFIED BY "edzoteremJelszo" DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO edzoterem;
-- needed for dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO edzoterem;
```

```sql
-- @tag:mock-f  solution 2 (from here on: connected as EDZOTEREM)
CREATE TABLE tag (
  tag_id      NUMBER         NOT NULL,
  nev         VARCHAR2(100)  NOT NULL,
  email       VARCHAR2(150)  NOT NULL,
  berlet_kod  CHAR(1)        NOT NULL
);

CREATE TABLE ora (
  ora_id       NUMBER         NOT NULL,
  edzo_nev     VARCHAR2(100)  NOT NULL,
  tipus        VARCHAR2(50)   NOT NULL,
  max_letszam  NUMBER(3)      NOT NULL,
  szabad_hely  NUMBER(3)      NOT NULL,
  ar           NUMBER(7,2)    NOT NULL,
  kezdes       DATE           NOT NULL
);

CREATE TABLE jelentkezes (
  jelentkezes_id     NUMBER                NOT NULL,
  tag_id             NUMBER                NOT NULL,
  ora_id             NUMBER                NOT NULL,
  statusz            VARCHAR2(20)          NOT NULL,
  fizetett           NUMBER(8,2)           NOT NULL,
  jelentkezes_datum  DATE DEFAULT SYSDATE  NOT NULL
);

ALTER TABLE tag         ADD CONSTRAINT tag_tag_id_pk                 PRIMARY KEY (tag_id);
ALTER TABLE ora         ADD CONSTRAINT ora_ora_id_pk                 PRIMARY KEY (ora_id);
ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_jelentkezes_id_pk PRIMARY KEY (jelentkezes_id);

ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_tag_id_fk FOREIGN KEY (tag_id) REFERENCES tag(tag_id);
ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_ora_id_fk FOREIGN KEY (ora_id) REFERENCES ora(ora_id);

ALTER TABLE tag         ADD CONSTRAINT tag_email_uk              UNIQUE (email);
ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_tag_id_ora_id_uk UNIQUE (tag_id, ora_id);

ALTER TABLE tag         ADD CONSTRAINT tag_berlet_kod_ck  CHECK (berlet_kod IN ('A', 'P', 'D'));
ALTER TABLE ora         ADD CONSTRAINT ora_ar_ck          CHECK (ar > 0);
ALTER TABLE ora         ADD CONSTRAINT ora_szabad_hely_max_letszam_ck
  CHECK (max_letszam > 0 AND szabad_hely BETWEEN 0 AND max_letszam);
ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_statusz_ck  CHECK (statusz IN ('UJ', 'FIZETVE', 'TOROLT'));
ALTER TABLE jelentkezes ADD CONSTRAINT jelentkezes_fizetett_ck CHECK (fizetett >= 0);
```

```sql
-- @tag:mock-f  solution 3
CREATE SEQUENCE tag_seq         START WITH 5100  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE ora_seq         START WITH 300   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE jelentkezes_seq START WITH 90001 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE TRIGGER tag_bi_trg
  BEFORE INSERT ON tag FOR EACH ROW
BEGIN
  IF :new.tag_id IS NULL THEN
    :new.tag_id := tag_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER ora_bi_trg
  BEFORE INSERT ON ora FOR EACH ROW
BEGIN
  IF :new.ora_id IS NULL THEN
    :new.ora_id := ora_seq.NEXTVAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER jelentkezes_bi_trg
  BEFORE INSERT ON jelentkezes FOR EACH ROW
BEGIN
  IF :new.jelentkezes_id IS NULL THEN
    :new.jelentkezes_id := jelentkezes_seq.NEXTVAL;
  END IF;
END;
/
```

```sql
-- @tag:mock-f  test 3 (after insert.sql)
SELECT 'tag' AS tabla, MIN(tag_id) AS min_id, MAX(tag_id) AS max_id FROM tag
UNION ALL SELECT 'ora', MIN(ora_id), MAX(ora_id) FROM ora
UNION ALL SELECT 'jelentkezes', MIN(jelentkezes_id), MAX(jelentkezes_id) FROM jelentkezes;

-- both must fail: composite UNIQUE, multi-column CHECK
INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett) VALUES (5100, 300, 'UJ', 0);
UPDATE ora SET szabad_hely = 7 WHERE ora_id = 300;

-- output:
-- TABLA            MIN_ID     MAX_ID
-- ------------ ---------- ----------
-- tag                5100       5105
-- ora                 300        305
-- jelentkezes       90001      90009
-- INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett) VALUES (5100, 300, 'UJ', 0)
-- *
-- ERROR at line 1:
-- ORA-00001: unique constraint (EDZOTEREM.JELENTKEZES_TAG_ID_ORA_ID_UK) violated on table EDZOTEREM.JELENTKEZES columns (TAG_ID, ORA_ID)
-- ORA-03301: (ORA-00001 details) row with column values (TAG_ID:5100, ORA_ID:300) already exists
-- UPDATE ora SET szabad_hely = 7 WHERE ora_id = 300
-- *
-- ERROR at line 1:
-- ORA-02290: check constraint (EDZOTEREM.ORA_SZABAD_HELY_MAX_LETSZAM_CK) violated
```

- `DROP USER` fails with ORA-01940 while a session of `EDZOTEREM` is open: disconnect it before re-running task 1.
- A CHECK that references two columns cannot be written inline at column level; it must be table level (out of line), which `ALTER TABLE … ADD CONSTRAINT` always is.
- A failed INSERT still consumes a sequence value, so ids after the test above continue with a gap (not a bug).

</details>

<details>
<summary><b>Tasks 4–5 (view, MERGE statistics)</b></summary>

```sql
-- @tag:mock-f  solution 4
CREATE OR REPLACE VIEW vw_ora_osszesito AS
SELECT o.ora_id
      ,o.tipus
      ,o.edzo_nev
      ,COUNT(j.jelentkezes_id)                              AS osszes_db
      ,COUNT(CASE WHEN j.statusz = 'UJ'      THEN 1 END)    AS uj_db
      ,COUNT(CASE WHEN j.statusz = 'FIZETVE' THEN 1 END)    AS fizetve_db
      ,COUNT(CASE WHEN j.statusz = 'TOROLT'  THEN 1 END)    AS torolt_db
      ,NVL(LISTAGG(CASE WHEN j.statusz <> 'TOROLT' THEN t.nev END, '; ')
             WITHIN GROUP (ORDER BY t.nev), 'Nincs jelentkező')  AS resztvevok
      ,ROUND(100 * COUNT(CASE WHEN j.statusz <> 'TOROLT' THEN 1 END) / o.max_letszam, 1) AS kihasznaltsag
      ,RANK() OVER (PARTITION BY o.tipus
                    ORDER BY COUNT(CASE WHEN j.statusz <> 'TOROLT' THEN 1 END) / o.max_letszam DESC) AS helyezes
FROM   ora o
       LEFT JOIN jelentkezes j ON j.ora_id = o.ora_id
       LEFT JOIN tag t         ON t.tag_id = j.tag_id
GROUP  BY o.ora_id, o.tipus, o.edzo_nev, o.max_letszam;
```

```sql
-- @tag:mock-f  test 4
SELECT * FROM vw_ora_osszesito ORDER BY tipus, helyezes, ora_id;

-- output:
--  ORA_ID TIPUS     EDZO_NEV      OSSZES_DB  UJ_DB FIZETVE_DB  TOROLT_DB RESZTVEVOK               KIHASZNALTSAG   HELYEZES
-- ------- --------- ------------- --------- ------ ---------- ---------- ------------------------ ------------- ----------
--     304 CROSSFIT  Orosz Dávid           0      0          0          0 Nincs jelentkező                     0          1
--     301 JOGA      Kiss Márta            2      0          2          0 Kovács Béla; Tóth Eszter           100          1
--     300 JOGA      Kiss Márta            3      1          1          1 Kovács Béla; Szabó Anna           33.3          2
--     302 SPINNING  Balogh Gábor          2      1          1          0 Antal Lilla; Szabó Anna             50          1
--     303 SPINNING  Balogh Gábor          1      1          0          0 Kovács Béla                         50          1
--     305 SPINNING  Orosz Dávid           1      0          0          1 Nincs jelentkező                     0          3
```

- `COUNT(j.jelentkezes_id)`, not `COUNT(*)`: the outer join produces one all-NULL row for class 304, `COUNT(*)` would return 1.
- `LISTAGG` skips NULLs, so the `CASE` inside it filters cancelled rows without losing the class. `WHERE j.statusz <> 'TOROLT'` would drop 304 and 305.
- Analytic functions are evaluated after `GROUP BY`, so `RANK` can order by an aggregate. Rank by the unrounded ratio. `RANK` skips after ties (1, 1, 3); `DENSE_RANK` does not.

```sql
-- @tag:mock-f  solution 5
CREATE TABLE tag_statisztika (
  tag_id          NUMBER                NOT NULL,
  jelentkezes_db  NUMBER                NOT NULL,
  torolt_db       NUMBER                NOT NULL,
  ossz_fizetett   NUMBER(10,2)          NOT NULL,
  frissitve       DATE DEFAULT SYSDATE  NOT NULL
);
ALTER TABLE tag_statisztika ADD CONSTRAINT tag_statisztika_tag_id_pk PRIMARY KEY (tag_id);

CREATE OR REPLACE PROCEDURE prc_tag_statisztika_frissit IS
BEGIN
  MERGE INTO tag_statisztika s
  USING (SELECT t.tag_id
               ,COUNT(j.jelentkezes_id)                            AS jelentkezes_db
               ,COUNT(CASE WHEN j.statusz = 'TOROLT' THEN 1 END)   AS torolt_db
               ,NVL(SUM(CASE WHEN j.statusz <> 'TOROLT' THEN j.fizetett END), 0) AS ossz_fizetett
         FROM   tag t
                LEFT JOIN jelentkezes j ON j.tag_id = t.tag_id
         GROUP  BY t.tag_id) q
  ON (s.tag_id = q.tag_id)
  WHEN MATCHED THEN UPDATE
    SET s.jelentkezes_db = q.jelentkezes_db
       ,s.torolt_db      = q.torolt_db
       ,s.ossz_fizetett  = q.ossz_fizetett
       ,s.frissitve      = SYSDATE
  WHEN NOT MATCHED THEN
    INSERT (tag_id, jelentkezes_db, torolt_db, ossz_fizetett)
    VALUES (q.tag_id, q.jelentkezes_db, q.torolt_db, q.ossz_fizetett);

  dbms_output.put_line('Feldolgozott sorok: ' || SQL%ROWCOUNT);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    dbms_output.put_line('Hiba a prc_tag_statisztika_frissit eljárásban: ' || SQLERRM);
END prc_tag_statisztika_frissit;
/
```

```sql
-- @tag:mock-f  test 5: 1st run = 6 inserts; then one row spoiled + one removed -> 2nd run = 5 updates + 1 insert
EXEC prc_tag_statisztika_frissit
UPDATE tag_statisztika SET ossz_fizetett = 1 WHERE tag_id = 5100;
DELETE FROM tag_statisztika WHERE tag_id = 5105;
EXEC prc_tag_statisztika_frissit
SELECT tag_id, jelentkezes_db, torolt_db, ossz_fizetett FROM tag_statisztika ORDER BY tag_id;

-- error path: temporary constraint that every row violates
ALTER TABLE tag_statisztika ADD CONSTRAINT tmp_ck CHECK (jelentkezes_db < 0) ENABLE NOVALIDATE;
EXEC prc_tag_statisztika_frissit
ALTER TABLE tag_statisztika DROP CONSTRAINT tmp_ck;

-- output:
-- Feldolgozott sorok: 6
-- Feldolgozott sorok: 6
--     TAG_ID JELENTKEZES_DB  TOROLT_DB OSSZ_FIZETETT
-- ---------- -------------- ---------- -------------
--       5100              3          0          5500
--       5101              2          0          2000
--       5102              1          1             0
--       5103              1          0          3000
--       5104              2          1             0
--       5105              0          0             0
-- Hiba a prc_tag_statisztika_frissit eljárásban: ORA-02290: check constraint (EDZOTEREM.TMP_CK) violated
```

- The source must have one row per `tag_id` (hence the `GROUP BY` in the subquery), otherwise ORA-30926.
- `LEFT JOIN` from `tag` also resets members whose sign-ups were removed; an inner source would leave stale rows.
- The column in the `ON` clause cannot be updated (ORA-38104).

</details>

<details>
<summary><b>Task 6 (procedure, manual cursor, two collections)</b></summary>

```sql
-- @tag:mock-f  solution 6
CREATE OR REPLACE PROCEDURE prc_tag_ertekel(
  p_tag_id  IN  NUMBER
 ,p_lista   OUT VARCHAR2
 ,p_osszeg  OUT NUMBER
 ,p_szint   OUT VARCHAR2
) IS
  CURSOR cur_jel IS
    SELECT o.edzo_nev, j.fizetett
    FROM   jelentkezes j
           JOIN ora o ON o.ora_id = j.ora_id
    WHERE  j.tag_id = p_tag_id
    AND    j.statusz <> 'TOROLT'
    ORDER  BY j.jelentkezes_id;

  TYPE ty_edzo_tab  IS TABLE OF PLS_INTEGER INDEX BY VARCHAR2(100);  -- key: trainer, value: number of classes
  TYPE ty_osszeg_nt IS TABLE OF NUMBER;

  v_sor        cur_jel%ROWTYPE;
  v_edzok      ty_edzo_tab;
  v_osszegek   ty_osszeg_nt := ty_osszeg_nt();
  v_kulcs      VARCHAR2(100);
  v_tag_db     PLS_INTEGER;
BEGIN
  p_lista  := '-';
  p_osszeg := 0;

  SELECT COUNT(*) INTO v_tag_db FROM tag t WHERE t.tag_id = p_tag_id;
  IF v_tag_db = 0 THEN
    p_szint := 'Nem létező tag';
    dbms_output.put_line('prc_tag_ertekel: nem létező tag, p_tag_id=' || p_tag_id);
    RETURN;
  END IF;

  OPEN cur_jel;
  LOOP
    FETCH cur_jel INTO v_sor;
    EXIT WHEN cur_jel%NOTFOUND;

    IF v_edzok.EXISTS(v_sor.edzo_nev) THEN
      v_edzok(v_sor.edzo_nev) := v_edzok(v_sor.edzo_nev) + 1;
    ELSE
      v_edzok(v_sor.edzo_nev) := 1;
    END IF;

    v_osszegek.EXTEND;
    v_osszegek(v_osszegek.LAST) := v_sor.fizetett;
  END LOOP;
  CLOSE cur_jel;

  v_kulcs := v_edzok.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    p_lista := CASE WHEN p_lista = '-' THEN NULL ELSE p_lista || ' | ' END
               || v_kulcs || ' (' || v_edzok(v_kulcs) || ')';
    v_kulcs := v_edzok.NEXT(v_kulcs);
  END LOOP;

  FOR i IN 1 .. v_osszegek.COUNT LOOP
    p_osszeg := p_osszeg + v_osszegek(i);
  END LOOP;

  CASE
    WHEN p_osszeg = 0     THEN p_szint := 'Nem fizető';
    WHEN p_osszeg >= 5000 THEN p_szint := 'Kiemelt';
    ELSE                       p_szint := 'Normál';
  END CASE;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('prc_tag_ertekel, p_tag_id=' || p_tag_id);
    IF cur_jel%ISOPEN THEN
      CLOSE cur_jel;
      dbms_output.put_line('Kurzor lezárva a hibaágon.');
    END IF;
    p_lista  := '-';
    p_osszeg := 0;
    p_szint  := 'Hiba';
END prc_tag_ertekel;
/
```

```sql
-- @tag:mock-f  test 6: 5100 two trainers, 5101 normal, 5104 unpaid + cancelled, 5105 no sign-up, 9999 does not exist
DECLARE
  v_lista  VARCHAR2(4000);
  v_osszeg NUMBER;
  v_szint  VARCHAR2(50);
BEGIN
  FOR r IN (SELECT column_value AS id FROM TABLE(sys.odcinumberlist(5100, 5101, 5104, 5105, 9999))) LOOP
    prc_tag_ertekel(r.id, v_lista, v_osszeg, v_szint);
    dbms_output.put_line(r.id || ': ' || v_lista || ' / ' || v_osszeg || ' / ' || v_szint);
  END LOOP;
END;
/

-- error path inside the fetch loop: a NULL trainer name cannot be a collection key
ALTER TABLE ora MODIFY (edzo_nev NULL);
UPDATE ora SET edzo_nev = NULL WHERE ora_id = 301;
DECLARE
  v_lista  VARCHAR2(4000);
  v_osszeg NUMBER;
  v_szint  VARCHAR2(50);
BEGIN
  prc_tag_ertekel(5100, v_lista, v_osszeg, v_szint);
  dbms_output.put_line(v_lista || ' / ' || v_osszeg || ' / ' || v_szint);
END;
/
ROLLBACK;
ALTER TABLE ora MODIFY (edzo_nev NOT NULL);

-- output:
-- 5100: Balogh Gábor (1) | Kiss Márta (2) / 5500 / Kiemelt
-- 5101: Balogh Gábor (1) | Kiss Márta (1) / 2000 / Normál
-- 5104: Balogh Gábor (1) / 0 / Nem fizető
-- 5105: - / 0 / Nem fizető
-- prc_tag_ertekel: nem létező tag, p_tag_id=9999
-- 9999: - / 0 / Nem létező tag
-- Hiba: ORA-06502: PL/SQL: value or conversion error: NULL index table key value
-- prc_tag_ertekel, p_tag_id=5100
-- Kurzor lezárva a hibaágon.
-- - / 0 / Hiba
```

- `EXIT WHEN cur_jel%NOTFOUND` goes directly after `FETCH`; placed at the end of the loop, the last row is processed twice.
- The nested table must be initialised (ORA-06531) and extended (ORA-06533) before assignment; the associative array needs neither, but reading a missing key raises NO_DATA_FOUND, hence `EXISTS`.
- `FIRST`/`NEXT` on a VARCHAR2 index walks in key order (per `NLS_SORT`/`NLS_COMP`; binary by default), so the list needs no extra sorting.

</details>

<details>
<summary><b>Task 7 (package: lock, exceptions, autonomous log)</b></summary>

```sql
-- @tag:mock-f  solution 7
CREATE TABLE jelentkezes_zar (
  zar_id  NUMBER
);

CREATE TABLE hivas_naplo (
  idopont      TIMESTAMP DEFAULT SYSTIMESTAMP  NOT NULL,
  eljaras      VARCHAR2(100)                   NOT NULL,
  parameterek  VARCHAR2(500)                   NOT NULL,
  statusz      VARCHAR2(10)                    NOT NULL,
  uzenet       VARCHAR2(4000)
);
ALTER TABLE hivas_naplo ADD CONSTRAINT hivas_naplo_statusz_ck CHECK (statusz IN ('OK', 'ERROR'));

CREATE OR REPLACE PACKAGE pkg_jelentkezes IS
  nem_letezo_tag         EXCEPTION;
  nem_letezo_ora         EXCEPTION;
  nincs_szabad_hely      EXCEPTION;
  duplikalt_jelentkezes  EXCEPTION;
  PRAGMA EXCEPTION_INIT(nem_letezo_tag,        -20701);
  PRAGMA EXCEPTION_INIT(nem_letezo_ora,        -20702);
  PRAGMA EXCEPTION_INIT(nincs_szabad_hely,     -20703);
  PRAGMA EXCEPTION_INIT(duplikalt_jelentkezes, -20704);

  PROCEDURE prc_jelentkezik(p_tag_id IN NUMBER, p_ora_id IN NUMBER);
END pkg_jelentkezes;
/

CREATE OR REPLACE PACKAGE BODY pkg_jelentkezes IS

  PROCEDURE prc_hiba_naploz(p_eljaras IN VARCHAR2, p_parameterek IN VARCHAR2, p_uzenet IN VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO hivas_naplo (eljaras, parameterek, statusz, uzenet)
    VALUES (p_eljaras, p_parameterek, 'ERROR', p_uzenet);
    COMMIT;
  END prc_hiba_naploz;

  PROCEDURE prc_jelentkezik(p_tag_id IN NUMBER, p_ora_id IN NUMBER) IS
    gc_eljaras  CONSTANT VARCHAR2(100) := 'pkg_jelentkezes.prc_jelentkezik';
    v_param     VARCHAR2(500) := 'p_tag_id=' || NVL(TO_CHAR(p_tag_id), 'NULL')
                              || ', p_ora_id=' || NVL(TO_CHAR(p_ora_id), 'NULL');
    v_hiba      VARCHAR2(4000);
    v_tag_db    PLS_INTEGER;
    v_ora       ora%ROWTYPE;
  BEGIN
    LOCK TABLE jelentkezes_zar IN EXCLUSIVE MODE;

    SELECT COUNT(*) INTO v_tag_db FROM tag t WHERE t.tag_id = p_tag_id;
    IF v_tag_db = 0 THEN
      raise_application_error(-20701, 'Nem létező tag');
    END IF;

    BEGIN
      SELECT * INTO v_ora FROM ora o WHERE o.ora_id = p_ora_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20702, 'Nem létező óra');
    END;

    IF v_ora.szabad_hely = 0 THEN
      raise_application_error(-20703, 'Nincs szabad hely az órán');
    END IF;

    UPDATE ora o SET o.szabad_hely = o.szabad_hely - 1 WHERE o.ora_id = p_ora_id;

    BEGIN
      INSERT INTO jelentkezes (tag_id, ora_id, statusz, fizetett, jelentkezes_datum)
      VALUES (p_tag_id, p_ora_id, 'UJ', 0, SYSDATE);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        raise_application_error(-20704, 'A tag erre az órára már jelentkezett');
    END;

    INSERT INTO hivas_naplo (eljaras, parameterek, statusz) VALUES (gc_eljaras, v_param, 'OK');
    COMMIT;                                       -- also releases the table lock
  EXCEPTION
    WHEN OTHERS THEN
      v_hiba := SQLERRM;
      ROLLBACK;                                   -- undoes the decrement, releases the lock
      dbms_output.put_line('Hiba: ' || v_hiba);
      dbms_output.put_line(gc_eljaras || ', ' || v_param);
      prc_hiba_naploz(gc_eljaras, v_param, v_hiba);
      RAISE;
  END prc_jelentkezik;

END pkg_jelentkezes;
/
```

```sql
-- @tag:mock-f  test 7
DECLARE
  PROCEDURE hiv(p_tag NUMBER, p_ora NUMBER) IS
  BEGIN
    pkg_jelentkezes.prc_jelentkezik(p_tag, p_ora);
    dbms_output.put_line('Sikeres: ' || p_tag || ' -> ' || p_ora);
  EXCEPTION
    WHEN pkg_jelentkezes.duplikalt_jelentkezes THEN
      dbms_output.put_line('hívó: duplikalt_jelentkezes');
    WHEN OTHERS THEN
      dbms_output.put_line('hívó: SQLCODE=' || SQLCODE);
  END;
BEGIN
  hiv(5105, 300);   -- OK
  hiv(9999, 300);   -- no such member
  hiv(5105, 999);   -- no such class
  hiv(5101, 301);   -- full class
  hiv(5102, 300);   -- duplicate (the existing row is TOROLT)
END;
/

-- unexpected error: without the trigger the id stays NULL
ALTER TRIGGER jelentkezes_bi_trg DISABLE;
EXEC pkg_jelentkezes.prc_jelentkezik(5105, 304)
ALTER TRIGGER jelentkezes_bi_trg ENABLE;

-- the ERROR rows survive the rollback, the data changes do not (300: 4 -> 3 from the one OK call, 304: still 10)
ROLLBACK;
SELECT statusz, parameterek, uzenet FROM hivas_naplo ORDER BY idopont;
SELECT ora_id, szabad_hely FROM ora WHERE ora_id IN (300, 301, 304) ORDER BY ora_id;

-- output:
-- Sikeres: 5105 -> 300
-- Hiba: ORA-20701: Nem létező tag
-- pkg_jelentkezes.prc_jelentkezik, p_tag_id=9999, p_ora_id=300
-- hívó: SQLCODE=-20701
-- Hiba: ORA-20702: Nem létező óra
-- pkg_jelentkezes.prc_jelentkezik, p_tag_id=5105, p_ora_id=999
-- hívó: SQLCODE=-20702
-- Hiba: ORA-20703: Nincs szabad hely az órán
-- pkg_jelentkezes.prc_jelentkezik, p_tag_id=5101, p_ora_id=301
-- hívó: SQLCODE=-20703
-- Hiba: ORA-20704: A tag erre az órára már jelentkezett
-- pkg_jelentkezes.prc_jelentkezik, p_tag_id=5102, p_ora_id=300
-- hívó: duplikalt_jelentkezes
-- Hiba: ORA-01400: cannot insert NULL into ("EDZOTEREM"."JELENTKEZES"."JELENTKEZES_ID")
-- pkg_jelentkezes.prc_jelentkezik, p_tag_id=5105, p_ora_id=304
-- BEGIN pkg_jelentkezes.prc_jelentkezik(5105, 304); END;
-- *
-- ERROR at line 1:
-- ORA-01400: cannot insert NULL into ("EDZOTEREM"."JELENTKEZES"."JELENTKEZES_ID")
-- ORA-06512: at "EDZOTEREM.PKG_JELENTKEZES", line 56
-- ORA-06512: at "EDZOTEREM.PKG_JELENTKEZES", line 40
-- ORA-06512: at line 1
-- STATUSZ  PARAMETEREK                  UZENET
-- -------- ---------------------------- ------------------------------------------------------------------------------------------
-- OK       p_tag_id=5105, p_ora_id=300
-- ERROR    p_tag_id=9999, p_ora_id=300  ORA-20701: Nem létező tag
-- ERROR    p_tag_id=5105, p_ora_id=999  ORA-20702: Nem létező óra
-- ERROR    p_tag_id=5101, p_ora_id=301  ORA-20703: Nincs szabad hely az órán
-- ERROR    p_tag_id=5102, p_ora_id=300  ORA-20704: A tag erre az órára már jelentkezett
-- ERROR    p_tag_id=5105, p_ora_id=304  ORA-01400: cannot insert NULL into ("EDZOTEREM"."JELENTKEZES"."JELENTKEZES_ID")
--  ORA_ID SZABAD_HELY
-- ------- -----------
--     300           3
--     301           0
--     304          10
```

```sql
-- @tag:mock-f  lock test (two sessions)
-- session A:
LOCK TABLE jelentkezes_zar IN EXCLUSIVE MODE;
-- session B: waits until session A ends its transaction
EXEC pkg_jelentkezes.prc_jelentkezik(5101, 301)
-- session A:
ROLLBACK;
-- session B now continues: ORA-20703: Nincs szabad hely az órán
```

- `PRAGMA AUTONOMOUS_TRANSACTION` only on the logging procedure, and it must `COMMIT` (otherwise ORA-06519). On the main procedure it would detach the business change from the caller.
- The `OK` row belongs to the main transaction on purpose: if the `COMMIT` fails, no false `OK` remains.
- `raise_application_error` with the code bound by `EXCEPTION_INIT` gives both a readable message and a nameable exception; a bare `RAISE nem_letezo_tag` would show only "ORA-20701:" without text.
- Save `SQLERRM` before calling anything else in the handler. The full `ROLLBACK` also undoes the caller's earlier uncommitted work; the task requires it.

</details>

<details>
<summary><b>Task 8 (object list, dynamic search)</b></summary>

```sql
-- @tag:mock-f  solution 8
CREATE OR REPLACE TYPE ty_ora_talalat_type AS OBJECT (
  ora_id       NUMBER,
  tipus        VARCHAR2(50),
  edzo_nev     VARCHAR2(100),
  szabad_hely  NUMBER,
  ar           NUMBER
);
/
CREATE OR REPLACE TYPE ty_ora_talalat_list AS TABLE OF ty_ora_talalat_type;
/

CREATE OR REPLACE FUNCTION fnc_ora_kereso(
  p_tipus       IN VARCHAR2 DEFAULT NULL
 ,p_max_ar      IN NUMBER   DEFAULT NULL
 ,p_kezdes_tol  IN DATE     DEFAULT NULL
) RETURN ty_ora_talalat_list IS
  v_sql    VARCHAR2(4000);
  v_cur    INTEGER;
  v_dummy  INTEGER;
  v_rc     SYS_REFCURSOR;
  v_lista  ty_ora_talalat_list;
BEGIN
  v_sql := 'SELECT ty_ora_talalat_type(o.ora_id, o.tipus, o.edzo_nev, o.szabad_hely, o.ar)'
        || ' FROM ora o WHERE 1 = 1';
  IF p_tipus      IS NOT NULL THEN v_sql := v_sql || ' AND o.tipus = :b_tipus';            END IF;
  IF p_max_ar     IS NOT NULL THEN v_sql := v_sql || ' AND o.ar <= :b_max_ar';             END IF;
  IF p_kezdes_tol IS NOT NULL THEN v_sql := v_sql || ' AND o.kezdes >= :b_kezdes_tol';     END IF;
  v_sql := v_sql || ' ORDER BY o.ora_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  IF p_tipus      IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_tipus', p_tipus);           END IF;
  IF p_max_ar     IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_max_ar', p_max_ar);         END IF;
  IF p_kezdes_tol IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_kezdes_tol', p_kezdes_tol); END IF;

  v_dummy := dbms_sql.execute(v_cur);
  v_rc    := dbms_sql.to_refcursor(v_cur);        -- from here only v_rc is usable
  v_cur   := NULL;

  FETCH v_rc BULK COLLECT INTO v_lista;
  CLOSE v_rc;
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM);
    dbms_output.put_line('fnc_ora_kereso, p_tipus=' || p_tipus || ', p_max_ar=' || p_max_ar
                         || ', p_kezdes_tol=' || TO_CHAR(p_kezdes_tol, 'YYYY-MM-DD HH24:MI'));
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    IF v_rc%ISOPEN THEN
      CLOSE v_rc;
    END IF;
    RAISE;
END fnc_ora_kereso;
/
```

```sql
-- @tag:mock-f  test 8: all filters / one filter / none / injection attempt is just a value
SELECT * FROM TABLE(fnc_ora_kereso('SPINNING', 2000, DATE '2027-02-03'));
SELECT * FROM TABLE(fnc_ora_kereso(p_max_ar => 2200));
SELECT COUNT(*) AS osszes FROM TABLE(fnc_ora_kereso());
SELECT COUNT(*) AS injekcio FROM TABLE(fnc_ora_kereso('X'' OR ''1''=''1'));

-- error path: the table is missing at run time (the function stays VALID, the SQL is dynamic)
ALTER TABLE ora RENAME TO ora_tmp;
DECLARE
  v_lista ty_ora_talalat_list;
BEGIN
  v_lista := fnc_ora_kereso('JOGA', 3000);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('hívó: SQLCODE=' || SQLCODE);
END;
/
ALTER TABLE ora_tmp RENAME TO ora;

-- output:
--  ORA_ID TIPUS     EDZO_NEV      SZABAD_HELY     AR
-- ------- --------- ------------- ----------- ------
--     305 SPINNING  Orosz Dávid             8   1800
--  ORA_ID TIPUS     EDZO_NEV      SZABAD_HELY     AR
-- ------- --------- ------------- ----------- ------
--     302 SPINNING  Balogh Gábor            2   2000
--     303 SPINNING  Balogh Gábor            1   2200
--     305 SPINNING  Orosz Dávid             8   1800
--     OSSZES
-- ----------
--          6
--   INJEKCIO
-- ----------
--          0
-- Hiba: ORA-00942: table or view "EDZOTEREM"."ORA" does not exist
-- fnc_ora_kereso, p_tipus=JOGA, p_max_ar=3000, p_kezdes_tol=
-- hívó: SQLCODE=-942
```

- Bind only what was added to the text: `bind_variable` for a placeholder not in the SQL raises ORA-01006. The two `IF` groups must match.
- `EXECUTE` must precede `to_refcursor`. After the conversion the DBMS_SQL number is no longer usable, so the error path checks both handles.
- DBMS_SQL cursors are not closed at the end of the block; each unclosed error path leaks one until ORA-01000.

</details>

[↑ back to top](#toc)

---

<a id="mock-g"></a>
## 16. Mock test G — Autókölcsönző (`AUTOKOLCSONZO`)

`-- @tag:mock-g`

Same 8-task structure as the two real exams (pót / pótpót ZH), with one extra twist per task.
Extra compared with the real exams: latest row per group + two different `PARTITION BY`s, change-only `MERGE` + status history trigger, `REF CURSOR` OUT parameter, `FOR UPDATE … WAIT` + `SAVEPOINT`, spec-only error package, full `DBMS_SQL` fetch loop.
Order: tasks 1–3, then the insert script, then tasks 4–8.

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-g  insert
-- 1. Ügyfelek (várható azonosítók: 3000 .. 3004)
INSERT INTO ugyfel (nev, jogositvany_szam, tipus_kod, telefonszam)
VALUES ('Kovács Gergely', 'AB123456', 'M', '+36301112233');

INSERT INTO ugyfel (nev, jogositvany_szam, tipus_kod, telefonszam)
VALUES ('Pannon Logisztika Kft.', 'CD234567', 'C', '+3672555666');

INSERT INTO ugyfel (nev, jogositvany_szam, tipus_kod, telefonszam)
VALUES ('Szabó Eszter', 'EF345678', 'M', '+36204445566');

INSERT INTO ugyfel (nev, jogositvany_szam, tipus_kod, telefonszam)
VALUES ('Tóth Barnabás', 'GH456789', 'M', NULL);

INSERT INTO ugyfel (nev, jogositvany_szam, tipus_kod, telefonszam)
VALUES ('Varga Réka', 'IJ567890', 'M', '+36205556677');

-- 2. Járművek (várható azonosítók: 500, 510, 520, 530, 540, 550)
INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-BC-101', 'Suzuki Swift', 'Kisautó', 12000, 'SZABAD');

INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-BC-202', 'Skoda Octavia', 'Középkategória', 18500.50, 'KIADVA');

INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-DE-303', 'Volkswagen Golf', 'Középkategória', 17000, 'SZABAD');

INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-FG-404', 'Ford Transit', 'Kisbusz', 32000, 'KIADVA');

INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-HI-505', 'Opel Corsa', 'Kisautó', 11500, 'SZABAD');

INSERT INTO jarmu (rendszam, modell, kategoria, napi_dij, allapot)
VALUES ('AA-JK-606', 'BMW 530', 'Prémium', 45000, 'SZERVIZ');

-- 3. Bérlések (várható azonosítók: 90000 .. 90008)
INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3000, 500, DATE '2026-10-01', DATE '2026-10-04', 3, 36000, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3001, 510, DATE '2026-10-05', DATE '2026-10-12', 7, 129503.50, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3001, 500, DATE '2026-10-10', DATE '2026-10-15', 5, 60000, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3002, 520, DATE '2026-11-02', DATE '2026-11-04', 2, 34000, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3002, 500, DATE '2026-11-20', DATE '2026-11-20', 1, 12000, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3000, 500, DATE '2026-11-20', DATE '2026-11-22', 2, 24000, 'LEZART');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3004, 520, DATE '2026-12-01', NULL, NULL, NULL, 'TOROLT');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3001, 530, DATE '2026-12-10', NULL, NULL, NULL, 'AKTIV');

INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz)
VALUES (3000, 510, DATE '2026-12-15', NULL, NULL, NULL, 'AKTIV');

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozd létre az `AUTOKOLCSONZO` sémát `kolcsonzoJelszo` jelszóval, és add meg a fejlesztéshez szükséges jogokat (tábla, nézet, szekvencia, eljárás, trigger, típus). Ha a séma már létezik, a szkript előtte dobja el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. Kizárólag a „nem létező felhasználó” hiba nyelhető el, minden más hiba (pl. a felhasználó be van jelentkezve) jelenjen meg. |
| 2 | 5 | **Táblák.** Hozd létre az `ugyfel`, `jarmu` és `berles` táblát, az oszlopok nevei az insert.sql szerint; az azonosítók neve `ugyfel_id`, `jarmu_id`, `berles_id`. A `tipus_kod` pontosan 1 karakter hosszú, fix hosszúságú típus (nem `VARCHAR2`), a `napi_dij` legfeljebb 8 számjegy, ebből 2 tizedes; a `vegosszeg` legfeljebb 10 számjegy, ebből 2 tizedes. A `telefonszam`, `veg`, `napok` és `vegosszeg` lehet üres, minden más oszlop kötelező. A megszorításokat (a NOT NULL kivételével) utólag, `ALTER TABLE` utasítással add hozzá, `<tábla>_<oszlop>_<pk\|fk\|uk\|ck>` nevekkel: elsődleges és idegen kulcsok; a jogosítványszám és a rendszám egyedi; `tipus_kod`: `M` vagy `C`; `napi_dij` > 0; `allapot`: `SZABAD`, `KIADVA`, `SZERVIZ`; bérlés `statusz`: `AKTIV`, `LEZART`, `TOROLT`; a `veg` nem lehet korábbi a `kezdet` értékénél; `AKTIV` bérlésnek nem lehet, `LEZART` bérlésnek kötelező a vége. |
| 3 | 4 | **Automatikus azonosítók.** Az azonosítók automatikusan töltődjenek ki: `ugyfel` 3000-től egyesével, `jarmu` 500-tól **tízesével**, `berles` 90000-től egyesével. Az insert.sql módosítás nélkül fusson le. |
| 4 | 5 | **Nézet.** `vw_jarmu_kihasznaltsag`: minden jármű pontosan egy sorban (a soha ki nem adottak is): rendszám, kategória, a legutóbbi bérlés ügyfelének neve (`'Nem volt bérlés'`, ha nincs) és kezdete, a jármű összes bevétele, a jármű kategóriájának összes bevétele, valamint a jármű részesedése a kategória bevételéből százalékban, 2 tizedesre kerekítve (0, ha a kategóriának nincs bevétele). Azonos kezdet esetén a nagyobb azonosítójú bérlés a legutóbbi. A `TOROLT` bérléseket sehol ne vedd figyelembe. |
| 5 | 5 | **Archiválás és előzmények.** Hozd létre a `berles_archiv` táblát (a `berles` oszlopai + `szinkron_ido`), és írj `prc_berles_archival` eljárást, amely **egyetlen** utasítással szinkronizálja bele a `LEZART` bérléseket: az új sorokat beszúrja, a már archiváltak közül csak a ténylegesen megváltozottakat frissíti. `DELETE`, `TRUNCATE` és sima `INSERT … SELECT` nem használható; az eljárás bármennyiszer futtatható, és kiírja az érintett sorok számát; a tranzakciót a hívó zárja le. Váratlan hibát írj ki a konzolra, majd dobd tovább. Hozz létre `berles_statusz_naplo` táblát (azonosító, bérlés, régi és új státusz, felhasználó, időpont) és egy triggert, amely a bérlés státuszának tényleges megváltozásakor naplózza a régi és az új értéket. |
| 6 | 9 | **Eljárás.** `prc_ugyfel_ertekel(p_ugyfel_id IN, p_lista OUT, p_szint OUT, p_berlesek OUT)`. Explicit kurzorral (a kurzor kezelését az Oracle végezze) járd be az ügyfél nem `TOROLT` bérléseit, és gyűjtsd egy lokális asszociatív tömbbe a napok összegét járművenként (szöveges index = rendszám; nyitott bérlés 0 nap). A tömböt kulcs szerinti sorrendben bejárva állítsd elő a `p_lista` értékét: `rendszám: n nap`, `' \| '` elválasztóval (`'-'`, ha nincs). `p_szint` többágú elágazással (`CASE`, nem `IF`): nincs bérlés → `'Nincs bérlés'`, összesen ≥ 10 nap → `'Arany'`, ≥ 5 nap → `'Ezüst'`, egyébként `'Bronz'`. `p_berlesek`: `SYS_REFCURSOR` a nem `TOROLT` bérlésekkel (azonosító, rendszám, kezdet, vég, státusz), kezdet szerint rendezve. Nem létező ügyfélnél beszédes üzenet a konzolra (eljárásnév, paraméter), `'-'` és `'Nem létező ügyfél'`, hiba nélkül; a kurzor ekkor is legyen olvasható. Váratlan hiba → konzol (üzenet, név, paraméter), majd továbbdobás. Írj névtelen blokkot, amely a kurzor sorait is kiírja. |
| 7 | 12 | **Csomagok.** `pkg_berles_hiba` (csak fejléc): általános alkalmazáshiba (-20400), nem létező bérlés (-20401), nem aktív bérlés (-20402), érvénytelen dátum (-20403), valamint az ORA-30006 (lejárt zárolási várakozás) névvel ellátott kivétele. `pkg_berles.prc_visszavetel(p_berles_id, p_veg DEFAULT SYSDATE)`: zárold a bérlés és a hozzá tartozó jármű sorát, legfeljebb 3 másodpercet várakozva; ha a zárolás nem sikerül, írj ki üzenetet, és dobj általános alkalmazáshibát. Ellenőrizd, hogy a bérlés létezik-e, aktív-e, és a dátum meg van-e adva és nem korábbi-e a kezdetnél; hiba esetén a megfelelő kivételt dobd, beszédes üzenettel. Számold ki a napokat (a két dátum különbsége, legalább 1) és a végösszeget (napok × napi díj), a bérlés legyen `LEZART`, a jármű `SZABAD`. Hiba esetén egyik tábla se módosuljon, de a hívó korábbi, még nem véglegesített módosításai maradjanak meg; a tranzakciót a hívó zárja le. Minden hiba → konzol (üzenet, csomag.eljárás, paraméterek); váratlan hibánál a hiba helye (backtrace) is, a hívó felé pedig általános alkalmazáshiba az eredeti hibaverem megőrzésével. |
| 8 | 10 | **Dinamikus kereső.** Hozd létre a `ty_berles_talalat` objektumtípust (bérlés azonosító, rendszám, ügyfél neve, kezdet, végösszeg) és a `ty_berles_talalat_list` listát. `fnc_berles_kereso(p_kategoria, p_statusz, p_tol, p_ig)` a listával tér vissza; csak a ténylegesen megadott (nem null) feltételekre szűr; a `p_tol`–`p_ig` időszak a `kezdet` oszlopra vonatkozik, mindkét nap beleértendő. Kötelező a `DBMS_SQL` használata végig: bindolás **név szerint**, oszlopok definiálása, soronkénti beolvasás ciklusban, a lista feltöltése. Az értékek nem fűzhetők a szövegbe. A kurzort sikeres és hibás ágon is zárd le; váratlan hiba → konzol (hiba, név, paraméterek), majd az eredeti kivétel továbbdobása. |

<a id="mock-g-solutions"></a>
### Mock G — solutions

Outputs are from Oracle 26ai Free; SQL\*Plus feedback lines are omitted, `(…)` marks shortened text (`SET SERVEROUTPUT ON FORMAT WRAPPED`, `SET ERRORDETAILS OFF`). Run the tests in the given order.

<details>
<summary><b>Tasks 1–3 (schema, tables, auto IDs)</b></summary>

```sql
-- @tag:mock-g  solution 1 — run as SYS
DECLARE
  e_nincs_user EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_nincs_user, -1918);
BEGIN
  EXECUTE IMMEDIATE 'DROP USER autokolcsonzo CASCADE';
EXCEPTION
  WHEN e_nincs_user THEN
    NULL;                                  -- first run: nothing to drop
END;
/

CREATE USER autokolcsonzo IDENTIFIED BY "kolcsonzoJelszo"
  DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO autokolcsonzo;
-- needed for dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO autokolcsonzo;
```

- `WHEN OTHERS THEN NULL` would hide ORA-01940 (user is connected). With the named exception the script stops there visibly: `ORA-01940: cannot drop a user who is currently connected`. Disconnect the schema's sessions, then re-run.

```sql
-- @tag:mock-g  solution 2 — from here on run as AUTOKOLCSONZO
CREATE TABLE ugyfel (
  ugyfel_id         NUMBER         NOT NULL,
  nev               VARCHAR2(100)  NOT NULL,
  jogositvany_szam  VARCHAR2(20)   NOT NULL,
  tipus_kod         CHAR(1)        NOT NULL,
  telefonszam       VARCHAR2(20)
);

CREATE TABLE jarmu (
  jarmu_id   NUMBER        NOT NULL,
  rendszam   VARCHAR2(10)  NOT NULL,
  modell     VARCHAR2(50)  NOT NULL,
  kategoria  VARCHAR2(30)  NOT NULL,
  napi_dij   NUMBER(8,2)   NOT NULL,
  allapot    VARCHAR2(10)  NOT NULL
);

CREATE TABLE berles (
  berles_id  NUMBER        NOT NULL,
  ugyfel_id  NUMBER        NOT NULL,
  jarmu_id   NUMBER        NOT NULL,
  kezdet     DATE          NOT NULL,
  veg        DATE,
  napok      NUMBER(5),
  vegosszeg  NUMBER(10,2),
  statusz    VARCHAR2(10)  NOT NULL
);

ALTER TABLE ugyfel ADD CONSTRAINT ugyfel_ugyfel_id_pk        PRIMARY KEY (ugyfel_id);
ALTER TABLE ugyfel ADD CONSTRAINT ugyfel_jogositvany_szam_uk UNIQUE (jogositvany_szam);
ALTER TABLE ugyfel ADD CONSTRAINT ugyfel_tipus_kod_ck        CHECK (tipus_kod IN ('M', 'C'));

ALTER TABLE jarmu  ADD CONSTRAINT jarmu_jarmu_id_pk          PRIMARY KEY (jarmu_id);
ALTER TABLE jarmu  ADD CONSTRAINT jarmu_rendszam_uk          UNIQUE (rendszam);
ALTER TABLE jarmu  ADD CONSTRAINT jarmu_napi_dij_ck          CHECK (napi_dij > 0);
ALTER TABLE jarmu  ADD CONSTRAINT jarmu_allapot_ck           CHECK (allapot IN ('SZABAD', 'KIADVA', 'SZERVIZ'));

ALTER TABLE berles ADD CONSTRAINT berles_berles_id_pk        PRIMARY KEY (berles_id);
ALTER TABLE berles ADD CONSTRAINT berles_ugyfel_id_fk        FOREIGN KEY (ugyfel_id) REFERENCES ugyfel (ugyfel_id);
ALTER TABLE berles ADD CONSTRAINT berles_jarmu_id_fk         FOREIGN KEY (jarmu_id)  REFERENCES jarmu (jarmu_id);
ALTER TABLE berles ADD CONSTRAINT berles_statusz_ck          CHECK (statusz IN ('AKTIV', 'LEZART', 'TOROLT'));
ALTER TABLE berles ADD CONSTRAINT berles_veg_ck              CHECK (veg >= kezdet);
ALTER TABLE berles ADD CONSTRAINT berles_statusz_veg_ck
  CHECK (   (statusz = 'AKTIV'  AND veg IS NULL)
         OR (statusz = 'LEZART' AND veg IS NOT NULL)
         OR  statusz = 'TOROLT');

-- @tag:mock-g  solution 3
CREATE SEQUENCE ugyfel_seq START WITH 3000  INCREMENT BY 1  NOCACHE;
CREATE SEQUENCE jarmu_seq  START WITH 500   INCREMENT BY 10 NOCACHE;
CREATE SEQUENCE berles_seq START WITH 90000 INCREMENT BY 1  NOCACHE;

CREATE OR REPLACE TRIGGER ugyfel_bi_trg
  BEFORE INSERT ON ugyfel FOR EACH ROW
BEGIN
  IF :new.ugyfel_id IS NULL THEN :new.ugyfel_id := ugyfel_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER jarmu_bi_trg
  BEFORE INSERT ON jarmu FOR EACH ROW
BEGIN
  IF :new.jarmu_id IS NULL THEN :new.jarmu_id := jarmu_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER berles_bi_trg
  BEFORE INSERT ON berles FOR EACH ROW
BEGIN
  IF :new.berles_id IS NULL THEN :new.berles_id := berles_seq.NEXTVAL; END IF;
END;
/

-- run insert.sql, then test:
SELECT 'ugyfel' AS tabla, MIN(ugyfel_id) AS min_id, MAX(ugyfel_id) AS max_id, COUNT(*) AS db FROM ugyfel
UNION ALL
SELECT 'jarmu',  MIN(jarmu_id),  MAX(jarmu_id),  COUNT(*) FROM jarmu
UNION ALL
SELECT 'berles', MIN(berles_id), MAX(berles_id), COUNT(*) FROM berles;

-- violates berles_statusz_veg_ck: closed rental without an end date
INSERT INTO berles (ugyfel_id, jarmu_id, kezdet, statusz) VALUES (3000, 500, DATE '2026-12-20', 'LEZART');
-- output:
--   TABLA      MIN_ID     MAX_ID         DB
--   ------ ---------- ---------- ----------
--   ugyfel       3000       3004          5
--   jarmu         500        550          6
--   berles      90000      90008          9
--   ORA-02290: check constraint (AUTOKOLCSONZO.BERLES_STATUSZ_VEG_CK) violated
```

- `NOCACHE` matters: cached sequence values can be lost (shared pool flush, restart), and the hard-coded parent ids in insert.sql then hit ORA-02291.
- `CHECK (veg >= kezdet)` is satisfied when `veg` is NULL (UNKNOWN passes), so the "closed needs an end date" rule must test `IS NOT NULL` explicitly.
- If insert.sql has to be re-run, drop and recreate the sequences too (or re-run tasks 1–3); deleting rows does not reset them.

</details>

<details>
<summary><b>Tasks 4–5 (view, archive MERGE, history trigger)</b></summary>

```sql
-- @tag:mock-g  solution 4
CREATE OR REPLACE VIEW vw_jarmu_kihasznaltsag AS
SELECT t.rendszam
      ,t.kategoria
      ,NVL(t.ugyfel_nev, 'Nem volt bérlés')                                      AS utolso_ugyfel
      ,t.kezdet                                                                  AS utolso_kezdet
      ,t.jarmu_bevetel
      ,t.kategoria_bevetel
      ,NVL(ROUND(100 * t.jarmu_bevetel / NULLIF(t.kategoria_bevetel, 0), 2), 0)  AS reszesedes_szazalek
FROM  (SELECT j.rendszam
             ,j.kategoria
             ,u.nev AS ugyfel_nev
             ,b.kezdet
             ,NVL(SUM(b.vegosszeg) OVER (PARTITION BY j.jarmu_id),  0) AS jarmu_bevetel
             ,NVL(SUM(b.vegosszeg) OVER (PARTITION BY j.kategoria), 0) AS kategoria_bevetel
             ,ROW_NUMBER() OVER (PARTITION BY j.jarmu_id
                                 ORDER BY b.kezdet DESC, b.berles_id DESC) AS rn
       FROM   jarmu j
              LEFT JOIN berles b ON b.jarmu_id = j.jarmu_id AND b.statusz <> 'TOROLT'
              LEFT JOIN ugyfel u ON u.ugyfel_id = b.ugyfel_id) t
WHERE  t.rn = 1;

-- test:
SELECT * FROM vw_jarmu_kihasznaltsag ORDER BY rendszam;
-- output:
--   RENDSZAM   KATEGORIA       UTOLSO_UGYFEL           UTOLSO_KEZ JARMU_BEVETEL KATEGORIA_BEVETEL RESZESEDES_SZ
--   ---------- --------------- ----------------------- ---------- ------------- ----------------- -------------
--   AA-BC-101  Kisautó         Kovács Gergely          2026-11-20        132000            132000           100
--   AA-BC-202  Középkategória  Kovács Gergely          2026-12-15      129503.5          163503.5         79.21
--   AA-DE-303  Középkategória  Szabó Eszter            2026-11-02         34000          163503.5         20.79
--   AA-FG-404  Kisbusz         Pannon Logisztika Kft.  2026-12-10             0                 0             0
--   AA-HI-505  Kisautó         Nem volt bérlés                                0            132000             0
--   AA-JK-606  Prémium         Nem volt bérlés                                0                 0             0
```

- `b.statusz <> 'TOROLT'` belongs in the `ON` clause. In `WHERE` it would remove the never-rented vehicles (NULL status).
- The analytic sums are computed in the inline view, before `rn = 1` filters; in the outer query they would see only the latest rental of each vehicle.
- `NULLIF(…, 0)` avoids ORA-01476 for Kisbusz and Prémium (category revenue 0).
- Rentals 90004 and 90005 start on the same day; `berles_id DESC` makes the choice deterministic.

```sql
-- @tag:mock-g  solution 5
CREATE TABLE berles_archiv AS
SELECT b.*, SYSDATE AS szinkron_ido FROM berles b WHERE 1 = 0;

ALTER TABLE berles_archiv ADD CONSTRAINT berles_archiv_berles_id_pk PRIMARY KEY (berles_id);

CREATE SEQUENCE berles_statusz_naplo_seq START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE berles_statusz_naplo (
  naplo_id      NUMBER        NOT NULL,
  berles_id     NUMBER        NOT NULL,
  regi_statusz  VARCHAR2(10)  NOT NULL,
  uj_statusz    VARCHAR2(10)  NOT NULL,
  felhasznalo   VARCHAR2(128) DEFAULT USER    NOT NULL,
  modositva     DATE          DEFAULT SYSDATE NOT NULL
);

ALTER TABLE berles_statusz_naplo ADD CONSTRAINT berles_stat_naplo_id_pk PRIMARY KEY (naplo_id);

CREATE OR REPLACE TRIGGER berles_statusz_trg
  AFTER UPDATE OF statusz ON berles
  FOR EACH ROW
  WHEN (old.statusz <> new.statusz)          -- no colon in the WHEN clause
BEGIN
  INSERT INTO berles_statusz_naplo (naplo_id, berles_id, regi_statusz, uj_statusz)
  VALUES (berles_statusz_naplo_seq.NEXTVAL, :old.berles_id, :old.statusz, :new.statusz);
END;
/

CREATE OR REPLACE PROCEDURE prc_berles_archival IS
BEGIN
  MERGE INTO berles_archiv a
  USING (SELECT b.berles_id, b.ugyfel_id, b.jarmu_id, b.kezdet, b.veg, b.napok, b.vegosszeg, b.statusz
         FROM   berles b
         WHERE  b.statusz = 'LEZART') f
  ON (a.berles_id = f.berles_id)
  WHEN MATCHED THEN UPDATE
    SET a.ugyfel_id    = f.ugyfel_id
       ,a.jarmu_id     = f.jarmu_id
       ,a.kezdet       = f.kezdet
       ,a.veg          = f.veg
       ,a.napok        = f.napok
       ,a.vegosszeg    = f.vegosszeg
       ,a.statusz      = f.statusz
       ,a.szinkron_ido = SYSDATE
    WHERE DECODE(a.ugyfel_id, f.ugyfel_id, 0, 1) = 1     -- DECODE: NULL = NULL counts as equal
       OR DECODE(a.jarmu_id,  f.jarmu_id,  0, 1) = 1
       OR DECODE(a.kezdet,    f.kezdet,    0, 1) = 1
       OR DECODE(a.veg,       f.veg,       0, 1) = 1
       OR DECODE(a.napok,     f.napok,     0, 1) = 1
       OR DECODE(a.vegosszeg, f.vegosszeg, 0, 1) = 1
       OR DECODE(a.statusz,   f.statusz,   0, 1) = 1
  WHEN NOT MATCHED THEN
    INSERT (berles_id, ugyfel_id, jarmu_id, kezdet, veg, napok, vegosszeg, statusz, szinkron_ido)
    VALUES (f.berles_id, f.ugyfel_id, f.jarmu_id, f.kezdet, f.veg, f.napok, f.vegosszeg, f.statusz, SYSDATE);

  dbms_output.put_line('Szinkronizált sorok: ' || SQL%ROWCOUNT);
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_berles_archival');
    RAISE;
END;
/

-- test:
BEGIN
  prc_berles_archival;                       -- first run: 6 new rows
  prc_berles_archival;                       -- nothing changed
  UPDATE berles SET vegosszeg = 35000 WHERE berles_id = 90000;
  prc_berles_archival;                       -- 1 changed row

  UPDATE berles SET statusz = statusz;       -- trigger: WHEN is false, no history rows
  UPDATE berles SET statusz = 'TOROLT' WHERE berles_id IN (90007, 90008);
  FOR r IN (SELECT n.berles_id, n.regi_statusz, n.uj_statusz
            FROM berles_statusz_naplo n ORDER BY n.berles_id) LOOP
    dbms_output.put_line(r.berles_id || ': ' || r.regi_statusz || ' -> ' || r.uj_statusz);
  END LOOP;
  ROLLBACK;                                  -- keep the supplied data for the next tasks
END;
/
-- output:
--   Szinkronizált sorok: 6
--   Szinkronizált sorok: 0
--   Szinkronizált sorok: 1
--   90007: AKTIV -> TOROLT
--   90008: AKTIV -> TOROLT

-- error path: make the MERGE fail (every archived id would violate the temporary constraint)
ALTER TABLE berles_archiv ADD CONSTRAINT teszt_ck CHECK (berles_id < 0);
EXEC prc_berles_archival
ALTER TABLE berles_archiv DROP CONSTRAINT teszt_ck;
-- output:
--   Hiba: ORA-02290: check constraint (AUTOKOLCSONZO.TESZT_CK) violated | prc_berles_archival
--   ORA-02290: check constraint (AUTOKOLCSONZO.TESZT_CK) violated
--   ORA-06512: at "AUTOKOLCSONZO.PRC_BERLES_ARCHIVAL", line 32
--   ORA-06512: at "AUTOKOLCSONZO.PRC_BERLES_ARCHIVAL", line 3
--   ORA-06512: at line 1
```

- `a.veg <> f.veg` is UNKNOWN if one side is NULL, so the change would be missed; `DECODE(a, b, 0, 1)` treats two NULLs as equal.
- The `ON` column (`berles_id`) cannot appear in `SET` (ORA-38104).
- CTAS copies the NOT NULL constraints but not PK / FK / CHECK / DEFAULT, so the archive PK is added separately.
- In the trigger `WHEN` clause it is `old.` / `new.`, in the body `:old.` / `:new.`.

</details>

<details>
<summary><b>Task 6 (OUT parameters, REF CURSOR, associative array, CASE)</b></summary>

```sql
-- @tag:mock-g  solution 6
CREATE OR REPLACE PROCEDURE prc_ugyfel_ertekel(p_ugyfel_id IN  NUMBER
                                              ,p_lista     OUT VARCHAR2
                                              ,p_szint     OUT VARCHAR2
                                              ,p_berlesek  OUT SYS_REFCURSOR) IS
  CURSOR c_berles IS
    SELECT j.rendszam, NVL(b.napok, 0) AS napok
    FROM   berles b
           JOIN jarmu j ON j.jarmu_id = b.jarmu_id
    WHERE  b.ugyfel_id = p_ugyfel_id
    AND    b.statusz <> 'TOROLT'
    ORDER  BY b.berles_id;

  TYPE ty_nap_tomb IS TABLE OF NUMBER INDEX BY VARCHAR2(10);
  v_napok   ty_nap_tomb;
  v_kulcs   VARCHAR2(10);
  v_ossz    NUMBER := 0;
  v_letezik NUMBER;
BEGIN
  -- opened before the existence check: the caller always gets a fetchable cursor
  OPEN p_berlesek FOR
    SELECT b.berles_id, j.rendszam, b.kezdet, b.veg, b.statusz
    FROM   berles b
           JOIN jarmu j ON j.jarmu_id = b.jarmu_id
    WHERE  b.ugyfel_id = p_ugyfel_id
    AND    b.statusz <> 'TOROLT'
    ORDER  BY b.kezdet, b.berles_id;

  SELECT COUNT(*) INTO v_letezik FROM ugyfel u WHERE u.ugyfel_id = p_ugyfel_id;
  IF v_letezik = 0 THEN
    dbms_output.put_line('Nem létező ügyfél | prc_ugyfel_ertekel | p_ugyfel_id=' || p_ugyfel_id);
    p_lista := '-';
    p_szint := 'Nem létező ügyfél';
    RETURN;
  END IF;

  FOR r IN c_berles LOOP
    IF v_napok.EXISTS(r.rendszam) THEN
      v_napok(r.rendszam) := v_napok(r.rendszam) + r.napok;
    ELSE
      v_napok(r.rendszam) := r.napok;
    END IF;
  END LOOP;

  v_kulcs := v_napok.FIRST;
  WHILE v_kulcs IS NOT NULL LOOP
    p_lista := p_lista || CASE WHEN p_lista IS NOT NULL THEN ' | ' END
                       || v_kulcs || ': ' || v_napok(v_kulcs) || ' nap';
    v_ossz  := v_ossz + v_napok(v_kulcs);
    v_kulcs := v_napok.NEXT(v_kulcs);
  END LOOP;
  p_lista := NVL(p_lista, '-');

  CASE
    WHEN v_napok.COUNT = 0 THEN p_szint := 'Nincs bérlés';
    WHEN v_ossz >= 10      THEN p_szint := 'Arany';
    WHEN v_ossz >= 5       THEN p_szint := 'Ezüst';
    ELSE                        p_szint := 'Bronz';
  END CASE;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | prc_ugyfel_ertekel | p_ugyfel_id=' || p_ugyfel_id);
    IF p_berlesek%ISOPEN THEN
      CLOSE p_berlesek;
    END IF;
    RAISE;
END;
/

-- test:
DECLARE
  v_lista     VARCHAR2(4000);
  v_szint     VARCHAR2(50);
  v_cur       SYS_REFCURSOR;
  v_berles_id berles.berles_id%TYPE;
  v_rendszam  jarmu.rendszam%TYPE;
  v_kezdet    berles.kezdet%TYPE;
  v_veg       berles.veg%TYPE;
  v_statusz   berles.statusz%TYPE;
BEGIN
  FOR i IN 3000 .. 3005 LOOP                 -- 3003: no rental, 3004: cancelled only, 3005: no such customer
    prc_ugyfel_ertekel(i, v_lista, v_szint, v_cur);
    dbms_output.put_line(i || ' [' || v_szint || '] ' || v_lista);
    LOOP
      FETCH v_cur INTO v_berles_id, v_rendszam, v_kezdet, v_veg, v_statusz;
      EXIT WHEN v_cur%NOTFOUND;
      dbms_output.put_line('   ' || v_berles_id || ' ' || v_rendszam || ' '
                           || TO_CHAR(v_kezdet, 'YYYY-MM-DD') || ' .. '
                           || NVL(TO_CHAR(v_veg, 'YYYY-MM-DD'), 'nyitott') || ' ' || v_statusz);
    END LOOP;
    CLOSE v_cur;                             -- closing is the caller's job
  END LOOP;
END;
/
-- output:
--   3000 [Ezüst] AA-BC-101: 5 nap | AA-BC-202: 0 nap
--      90000 AA-BC-101 2026-10-01 .. 2026-10-04 LEZART
--      90005 AA-BC-101 2026-11-20 .. 2026-11-22 LEZART
--      90008 AA-BC-202 2026-12-15 .. nyitott AKTIV
--   3001 [Arany] AA-BC-101: 5 nap | AA-BC-202: 7 nap | AA-FG-404: 0 nap
--      90001 AA-BC-202 2026-10-05 .. 2026-10-12 LEZART
--      90002 AA-BC-101 2026-10-10 .. 2026-10-15 LEZART
--      90007 AA-FG-404 2026-12-10 .. nyitott AKTIV
--   3002 [Bronz] AA-BC-101: 1 nap | AA-DE-303: 2 nap
--      90003 AA-DE-303 2026-11-02 .. 2026-11-04 LEZART
--      90004 AA-BC-101 2026-11-20 .. 2026-11-20 LEZART
--   3003 [Nincs bérlés] -
--   3004 [Nincs bérlés] -
--   Nem létező ügyfél | prc_ugyfel_ertekel | p_ugyfel_id=3005
--   3005 [Nem létező ügyfél] -

-- error path: the OUT buffer of the caller is too small
DECLARE
  v_lista VARCHAR2(5);
  v_szint VARCHAR2(50);
  v_cur   SYS_REFCURSOR;
BEGIN
  prc_ugyfel_ertekel(3000, v_lista, v_szint, v_cur);
END;
/
-- output:
--   Hiba: ORA-06502: PL/SQL: value or conversion error: character string buffer too small | prc_ugyfel_ertekel | p_ugyfel_id=3000
--   ORA-06502: PL/SQL: value or conversion error: character string buffer too small
--   ORA-06512: at "AUTOKOLCSONZO.PRC_UGYFEL_ERTEKEL", line 65
--   ORA-06512: at "AUTOKOLCSONZO.PRC_UGYFEL_ERTEKEL", line 46
--   ORA-06512: at line 6
```

- `FIRST` / `NEXT` return the string keys in sort order, not insertion order: for 3002 the rental of `AA-DE-303` was read first, but `AA-BC-101` is listed first.
- `FOR i IN 1 .. v_napok.COUNT` does not work with a VARCHAR2 index.
- Reading a missing key raises NO_DATA_FOUND, hence the `EXISTS` check before adding.
- If the procedure returned without opening `p_berlesek`, the caller's `FETCH` would raise ORA-01001.

</details>

<details>
<summary><b>Task 7 (error package, row lock with timeout, savepoint)</b></summary>

```sql
-- @tag:mock-g  solution 7
CREATE OR REPLACE PACKAGE pkg_berles_hiba IS
  gc_altalanos          CONSTANT NUMBER := -20400;
  gc_nem_letezo_berles  CONSTANT NUMBER := -20401;
  gc_nem_aktiv_berles   CONSTANT NUMBER := -20402;
  gc_ervenytelen_datum  CONSTANT NUMBER := -20403;

  e_altalanos           EXCEPTION;
  e_nem_letezo_berles   EXCEPTION;
  e_nem_aktiv_berles    EXCEPTION;
  e_ervenytelen_datum   EXCEPTION;
  e_zarolas_idotullepes EXCEPTION;
  e_eroforras_foglalt   EXCEPTION;

  -- EXCEPTION_INIT accepts only a numeric literal, not the constants above
  PRAGMA EXCEPTION_INIT(e_altalanos,           -20400);
  PRAGMA EXCEPTION_INIT(e_nem_letezo_berles,   -20401);
  PRAGMA EXCEPTION_INIT(e_nem_aktiv_berles,    -20402);
  PRAGMA EXCEPTION_INIT(e_ervenytelen_datum,   -20403);
  PRAGMA EXCEPTION_INIT(e_zarolas_idotullepes, -30006);   -- WAIT n expired
  PRAGMA EXCEPTION_INIT(e_eroforras_foglalt,   -54);      -- NOWAIT; newest versions: WAIT n too
END pkg_berles_hiba;
/

CREATE OR REPLACE PACKAGE pkg_berles IS
  PROCEDURE prc_visszavetel(p_berles_id IN NUMBER
                           ,p_veg       IN DATE DEFAULT SYSDATE);
END pkg_berles;
/

CREATE OR REPLACE PACKAGE BODY pkg_berles IS

  PROCEDURE prc_visszavetel(p_berles_id IN NUMBER
                           ,p_veg       IN DATE DEFAULT SYSDATE) IS
    v_kezdet    berles.kezdet%TYPE;
    v_statusz   berles.statusz%TYPE;
    v_jarmu_id  jarmu.jarmu_id%TYPE;
    v_napi_dij  jarmu.napi_dij%TYPE;
    v_napok     berles.napok%TYPE;
    v_osszeg    berles.vegosszeg%TYPE;

    PROCEDURE hiba_kiir IS
    BEGIN
      dbms_output.put_line('Hiba: ' || SQLERRM);
      dbms_output.put_line('  Hely: pkg_berles.prc_visszavetel');
      dbms_output.put_line('  Paraméterek: p_berles_id=' || p_berles_id
                           || ', p_veg=' || TO_CHAR(p_veg, 'YYYY-MM-DD'));
    END hiba_kiir;
  BEGIN
    SAVEPOINT sp_visszavetel;                -- first statement: valid in every handler

    BEGIN
      SELECT b.kezdet, b.statusz, j.jarmu_id, j.napi_dij
      INTO   v_kezdet, v_statusz, v_jarmu_id, v_napi_dij
      FROM   berles b
             JOIN jarmu j ON j.jarmu_id = b.jarmu_id
      WHERE  b.berles_id = p_berles_id
      FOR UPDATE OF b.statusz, j.allapot WAIT 3;   -- locks the row in both tables
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(pkg_berles_hiba.gc_nem_letezo_berles
                               ,'A bérlés nem létezik: ' || p_berles_id);
    END;

    IF v_statusz <> 'AKTIV' THEN
      raise_application_error(pkg_berles_hiba.gc_nem_aktiv_berles
                             ,'A bérlés nem aktív, státusza: ' || v_statusz);
    END IF;

    IF p_veg IS NULL OR TRUNC(p_veg) < TRUNC(v_kezdet) THEN
      raise_application_error(pkg_berles_hiba.gc_ervenytelen_datum
                             ,'A visszavétel dátuma hiányzik vagy korábbi a kezdetnél ('
                              || TO_CHAR(v_kezdet, 'YYYY-MM-DD') || ')');
    END IF;

    v_napok  := GREATEST(TRUNC(p_veg) - TRUNC(v_kezdet), 1);
    v_osszeg := v_napok * v_napi_dij;

    UPDATE berles b
    SET    b.veg = p_veg, b.napok = v_napok, b.vegosszeg = v_osszeg, b.statusz = 'LEZART'
    WHERE  b.berles_id = p_berles_id;

    UPDATE jarmu j
    SET    j.allapot = 'SZABAD'
    WHERE  j.jarmu_id = v_jarmu_id;

    dbms_output.put_line('Visszavéve: ' || p_berles_id || ', ' || v_napok || ' nap, ' || v_osszeg || ' Ft');
  EXCEPTION
    WHEN pkg_berles_hiba.e_nem_letezo_berles
      OR pkg_berles_hiba.e_nem_aktiv_berles
      OR pkg_berles_hiba.e_ervenytelen_datum THEN
      hiba_kiir;
      ROLLBACK TO sp_visszavetel;
      RAISE;
    WHEN pkg_berles_hiba.e_zarolas_idotullepes
      OR pkg_berles_hiba.e_eroforras_foglalt THEN
      hiba_kiir;
      ROLLBACK TO sp_visszavetel;
      raise_application_error(pkg_berles_hiba.gc_altalanos
                             ,'A bérlést vagy a járművet más tranzakció zárolja: ' || p_berles_id, TRUE);
    WHEN OTHERS THEN
      hiba_kiir;
      dbms_output.put_line('  Backtrace: ' || dbms_utility.format_error_backtrace);
      ROLLBACK TO sp_visszavetel;
      raise_application_error(pkg_berles_hiba.gc_altalanos
                             ,'Váratlan hiba a visszavétel során', TRUE);
  END prc_visszavetel;

END pkg_berles;
/

-- test:
-- success (90007: 2026-12-10, 32000 Ft/day), then the three custom errors
BEGIN
  pkg_berles.prc_visszavetel(90007, DATE '2026-12-14');
  COMMIT;
END;
/
EXEC pkg_berles.prc_visszavetel(90007, DATE '2026-12-14')
EXEC pkg_berles.prc_visszavetel(99999)
EXEC pkg_berles.prc_visszavetel(90008, DATE '2026-12-01')

SELECT b.statusz, b.napok, b.vegosszeg, j.allapot
FROM   berles b JOIN jarmu j ON j.jarmu_id = b.jarmu_id
WHERE  b.berles_id = 90007;
-- output:
--   Visszavéve: 90007, 4 nap, 128000 Ft
--   Hiba: ORA-20402: A bérlés nem aktív, státusza: LEZART
--     Hely: pkg_berles.prc_visszavetel
--     Paraméterek: p_berles_id=90007, p_veg=2026-12-14
--   ORA-20402: A bérlés nem aktív, státusza: LEZART
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 64
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 36
--   ORA-06512: at line 1
--   Hiba: ORA-20401: A bérlés nem létezik: 99999
--     Hely: pkg_berles.prc_visszavetel
--     Paraméterek: p_berles_id=99999, p_veg=2026-12-28
--   ORA-20401: A bérlés nem létezik: 99999
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 64
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 31
--   ORA-06512: at line 1
--   Hiba: ORA-20403: A visszavétel dátuma hiányzik vagy korábbi a kezdetnél (2026-12-15)
--     Hely: pkg_berles.prc_visszavetel
--     Paraméterek: p_berles_id=90008, p_veg=2026-12-01
--   ORA-20403: A visszavétel dátuma hiányzik vagy korábbi a kezdetnél (2026-12-15)
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 64
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 41
--   ORA-06512: at line 1
--   STATUSZ         NAPOK  VEGOSSZEG ALLAPOT
--   ---------- ---------- ---------- ----------
--   LEZART              4     128000 SZABAD

-- unexpected error in the SECOND update: a temporary constraint forbids SZABAD for new changes
ALTER TABLE jarmu ADD CONSTRAINT teszt_ck CHECK (allapot <> 'SZABAD') ENABLE NOVALIDATE;

DECLARE
  v_statusz berles.statusz%TYPE;
  v_tel     ugyfel.telefonszam%TYPE;
BEGIN
  UPDATE ugyfel SET telefonszam = '+36700000000' WHERE ugyfel_id = 3003;   -- caller's own earlier work
  BEGIN
    pkg_berles.prc_visszavetel(90008, DATE '2026-12-18');
  EXCEPTION
    WHEN pkg_berles_hiba.e_altalanos THEN
      dbms_output.put_line('--- a hívó által kapott hiba:');
      dbms_output.put_line(dbms_utility.format_error_stack);
  END;
  SELECT b.statusz     INTO v_statusz FROM berles b WHERE b.berles_id = 90008;
  SELECT u.telefonszam INTO v_tel     FROM ugyfel u WHERE u.ugyfel_id = 3003;
  dbms_output.put_line('berles 90008: ' || v_statusz || ', ugyfel 3003: ' || v_tel);
  ROLLBACK;
END;
/

ALTER TABLE jarmu DROP CONSTRAINT teszt_ck;
-- output:
--   Hiba: ORA-02290: check constraint (AUTOKOLCSONZO.TESZT_CK) violated
--     Hely: pkg_berles.prc_visszavetel
--     Paraméterek: p_berles_id=90008, p_veg=2026-12-18
--     Backtrace: ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 53
--   --- a hívó által kapott hiba:
--   ORA-20400: Váratlan hiba a visszavétel során
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 75
--   ORA-02290: check constraint (AUTOKOLCSONZO.TESZT_CK) violated
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 53
--   berles 90008: AKTIV, ugyfel 3003: +36700000000
```

Lock timeout, two concurrent sessions (`dbms_lock.sleep` needs the EXECUTE grant from task 1):

```sql
-- @tag:mock-g  test 7 — lock timeout
-- session 1: holds the lock for 10 seconds
UPDATE jarmu SET allapot = allapot WHERE jarmu_id = 510;
EXEC dbms_lock.sleep(10)
ROLLBACK;

-- session 2, started while session 1 is sleeping
DECLARE
  v_start NUMBER := dbms_utility.get_time;
BEGIN
  pkg_berles.prc_visszavetel(90008, DATE '2026-12-18');
EXCEPTION
  WHEN pkg_berles_hiba.e_altalanos THEN
    dbms_output.put_line('Várakozás: ' || ROUND((dbms_utility.get_time - v_start) / 100) || ' mp');
    dbms_output.put_line(dbms_utility.format_error_stack);
END;
/
-- output:
--   Hiba: ORA-00054: Failed to acquire a lock (…)
--   ORA-40097: Failure to acquire row lock, currently held by transaction ID 5.25.632
--     Hely: pkg_berles.prc_visszavetel
--     Paraméterek: p_berles_id=90008, p_veg=2026-12-18
--   Várakozás: 3 mp
--   ORA-20400: A bérlést vagy a járművet más tranzakció zárolja: 90008
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 69
--   ORA-00054: Failed to acquire a lock (…)
--   ORA-40097: Failure to acquire row lock, currently held by transaction ID 5.25.632
--   ORA-06512: at "AUTOKOLCSONZO.PKG_BERLES", line 23
```

- Error number of an expired `WAIT n`: documented as ORA-30006, but the 26ai test DB raised ORA-00054, also for a plain single-table `FOR UPDATE WAIT 3`. The handler therefore names both; with only `e_zarolas_idotullepes` this run would have ended in `WHEN OTHERS`.
- `FOR UPDATE OF` names columns, but locks the whole row of the table each column belongs to. Without `OF`, every table in the join is locked.
- `ROLLBACK TO` undoes only the work after the savepoint and releases the row locks taken since; a plain `ROLLBACK` would also discard the caller's `UPDATE ugyfel`.
- Print the message and backtrace **before** `raise_application_error`. Its third parameter `TRUE` keeps ORA-02290 in the stack; the default `FALSE` replaces the stack with ORA-20400 only.
- The custom errors need their own handler before `WHEN OTHERS`, otherwise the caller gets -20400 instead of -20401 … -20403.

</details>

<details>
<summary><b>Task 8 (object list, DBMS_SQL search)</b></summary>

```sql
-- @tag:mock-g  solution 8
CREATE OR REPLACE TYPE ty_berles_talalat AS OBJECT (
  berles_id   NUMBER,
  rendszam    VARCHAR2(10),
  ugyfel_nev  VARCHAR2(100),
  kezdet      DATE,
  vegosszeg   NUMBER
);
/

CREATE OR REPLACE TYPE ty_berles_talalat_list AS TABLE OF ty_berles_talalat;
/

CREATE OR REPLACE FUNCTION fnc_berles_kereso(p_kategoria IN VARCHAR2 DEFAULT NULL
                                            ,p_statusz   IN VARCHAR2 DEFAULT NULL
                                            ,p_tol       IN DATE     DEFAULT NULL
                                            ,p_ig        IN DATE     DEFAULT NULL)
  RETURN ty_berles_talalat_list IS
  v_sql        VARCHAR2(4000);
  v_cur        INTEGER;
  v_dummy      INTEGER;
  v_lista      ty_berles_talalat_list := ty_berles_talalat_list();
  v_berles_id  NUMBER;
  v_rendszam   VARCHAR2(10);
  v_nev        VARCHAR2(100);
  v_kezdet     DATE;
  v_vegosszeg  NUMBER;
BEGIN
  v_sql := 'SELECT b.berles_id, j.rendszam, u.nev, b.kezdet, b.vegosszeg'
        || ' FROM berles b'
        || ' JOIN jarmu j ON j.jarmu_id = b.jarmu_id'
        || ' JOIN ugyfel u ON u.ugyfel_id = b.ugyfel_id'
        || ' WHERE 1 = 1';
  IF p_kategoria IS NOT NULL THEN v_sql := v_sql || ' AND j.kategoria = :b_kategoria';  END IF;
  IF p_statusz   IS NOT NULL THEN v_sql := v_sql || ' AND b.statusz = :b_statusz';      END IF;
  IF p_tol       IS NOT NULL THEN v_sql := v_sql || ' AND b.kezdet >= TRUNC(:b_tol)';   END IF;
  IF p_ig        IS NOT NULL THEN v_sql := v_sql || ' AND b.kezdet < TRUNC(:b_ig) + 1'; END IF;
  v_sql := v_sql || ' ORDER BY b.kezdet, b.berles_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);

  -- the same conditions again: binding a name that is not in the text raises ORA-01006
  IF p_kategoria IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_kategoria', p_kategoria); END IF;
  IF p_statusz   IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_statusz',   p_statusz);   END IF;
  IF p_tol       IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_tol',       p_tol);       END IF;
  IF p_ig        IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_ig',        p_ig);        END IF;

  dbms_sql.define_column(v_cur, 1, v_berles_id);
  dbms_sql.define_column(v_cur, 2, v_rendszam, 10);      -- VARCHAR2: the size is mandatory
  dbms_sql.define_column(v_cur, 3, v_nev, 100);
  dbms_sql.define_column(v_cur, 4, v_kezdet);
  dbms_sql.define_column(v_cur, 5, v_vegosszeg);

  v_dummy := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_berles_id);
    dbms_sql.column_value(v_cur, 2, v_rendszam);
    dbms_sql.column_value(v_cur, 3, v_nev);
    dbms_sql.column_value(v_cur, 4, v_kezdet);
    dbms_sql.column_value(v_cur, 5, v_vegosszeg);
    v_lista.EXTEND;
    v_lista(v_lista.LAST) := ty_berles_talalat(v_berles_id, v_rendszam, v_nev, v_kezdet, v_vegosszeg);
  END LOOP;

  dbms_sql.close_cursor(v_cur);
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Hiba: ' || SQLERRM || ' | fnc_berles_kereso | p_kategoria=' || p_kategoria
                         || ', p_statusz=' || p_statusz
                         || ', p_tol=' || TO_CHAR(p_tol, 'YYYY-MM-DD')
                         || ', p_ig='  || TO_CHAR(p_ig,  'YYYY-MM-DD'));
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    RAISE;
END;
/

-- test:
SELECT COUNT(*) AS osszes FROM TABLE(fnc_berles_kereso());

SELECT * FROM TABLE(fnc_berles_kereso(p_kategoria => 'Kisautó', p_statusz => 'LEZART'
                                     ,p_tol => DATE '2026-10-10', p_ig => DATE '2026-11-20'));

SELECT * FROM TABLE(fnc_berles_kereso(p_tol => DATE '2026-12-01'));

-- injection attempt: only a value, no rows
SELECT COUNT(*) AS talalat FROM TABLE(fnc_berles_kereso(p_kategoria => 'x'' OR ''1''=''1'));
-- output:
--       OSSZES
--   ----------
--            9
--    BERLES_ID RENDSZAM   UGYFEL_NEV              KEZDET      VEGOSSZEG
--   ---------- ---------- ----------------------- ---------- ----------
--        90002 AA-BC-101  Pannon Logisztika Kft.  2026-10-10      60000
--        90004 AA-BC-101  Szabó Eszter            2026-11-20      12000
--        90005 AA-BC-101  Kovács Gergely          2026-11-20      24000
--    BERLES_ID RENDSZAM   UGYFEL_NEV              KEZDET      VEGOSSZEG
--   ---------- ---------- ----------------------- ---------- ----------
--        90006 AA-DE-303  Varga Réka              2026-12-01
--        90007 AA-FG-404  Pannon Logisztika Kft.  2026-12-10     128000
--        90008 AA-BC-202  Kovács Gergely          2026-12-15
--      TALALAT
--   ----------
--            0

-- error path: the table disappears under the dynamic SQL
ALTER TABLE berles RENAME TO berles_tmp;

DECLARE
  v_lista ty_berles_talalat_list;
BEGIN
  v_lista := fnc_berles_kereso(p_statusz => 'LEZART', p_tol => DATE '2026-10-01');
END;
/

-- leak check: more failing calls than the open_cursors limit; a leak would end in ORA-01000
DECLARE
  v_lista ty_berles_talalat_list;
  v_942   NUMBER := 0;
  v_egyeb NUMBER := 0;
BEGIN
  dbms_output.disable;
  FOR i IN 1 .. 2000 LOOP
    BEGIN
      v_lista := fnc_berles_kereso();
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -942 THEN v_942 := v_942 + 1; ELSE v_egyeb := v_egyeb + 1; END IF;
    END;
  END LOOP;
  dbms_output.enable;
  dbms_output.put_line('ORA-00942: ' || v_942 || ', egyéb: ' || v_egyeb);
END;
/

ALTER TABLE berles_tmp RENAME TO berles;
-- output:
--   Hiba: ORA-00942: table or view "AUTOKOLCSONZO"."BERLES" does not exist | fnc_berles_kereso | p_kategoria=, p_statusz=LEZART, p_tol=2026-10-01, p_ig=
--   ORA-00942: table or view "AUTOKOLCSONZO"."BERLES" does not exist
--   ORA-06512: at "AUTOKOLCSONZO.FNC_BERLES_KERESO", line 64
--   ORA-06512: at "SYS.DBMS_SQL", line 1251
--   ORA-06512: at "AUTOKOLCSONZO.FNC_BERLES_KERESO", line 28
--   ORA-06512: at line 4
--   ORA-00942: 2000, egyéb: 0
```

- `:b_ig` is inclusive: `kezdet <= :b_ig` would lose rentals starting later than 00:00 on the last day, hence `< TRUNC(:b_ig) + 1`.
- `define_column` goes after `parse` and before `execute` / `fetch_rows`; the position numbers and types must match the select list.
- `is_open(NULL)` is avoided by the `v_cur IS NOT NULL` check (error before `open_cursor`).
- Use `RAISE`, not `raise_application_error`: the task asks for the original exception (ORA-00942 reaches the caller).
- A `DBMS_SQL` cursor is not closed when the block ends. The 2000 failing calls run with `open_cursors = 300`; without `close_cursor` in the handler they would hit ORA-01000.

</details>

[↑ back to top](#toc)

---

<a id="mock-h"></a>
## 17. Mock test H — Futárszolgálat (`FUTARSZOLGALAT`)

`-- @tag:mock-h`

Mixed final: same 8-task shape and skills as the two real exams (schema, constraints, auto ids, view, set-based DML, procedure with cursor + collection, locking package + trigger, dynamic SQL).
Differences: one extra requirement per task, e.g. cross-column CHECK, sequence step 10, division by zero in the view, distinct list, a capacity rule that needs two row locks, named vs positional binds.
Order: tasks 1–3, then `insert.sql`, then 4–8. The expected outputs assume the test calls run in this order.

### Insert script (insert.sql — do not modify)

```sql
-- @tag:mock-h  insert
-- 1. Futárok (várható azonosítók: 300, 310, 320, 330, 340)
INSERT INTO futar (nev, telefonszam, korzet, jarmu_kod, alapber)
VALUES ('Nagy Ádám', '+36301110001', 'Észak', 'A', 420000);

INSERT INTO futar (nev, telefonszam, korzet, jarmu_kod, alapber)
VALUES ('Kiss Bence', '+36301110002', 'Dél', 'M', 390000);

INSERT INTO futar (nev, telefonszam, korzet, jarmu_kod, alapber)
VALUES ('Farkas Nóra', '+36301110003', 'Észak', 'K', 360000);

INSERT INTO futar (nev, telefonszam, korzet, jarmu_kod, alapber)
VALUES ('Balogh Márk', '+36301110004', 'Dél', 'A', 410000);

INSERT INTO futar (nev, telefonszam, korzet, jarmu_kod, alapber)
VALUES ('Simon Petra', '+36301110005', 'Kelet', 'M', 380000);

-- 2. Címzettek (várható azonosítók: 4000 .. 4004)
INSERT INTO cimzett (nev, email, varos)
VALUES ('Hegedűs Anna', 'hegedus.anna@mail.hu', 'Pécs');

INSERT INTO cimzett (nev, email, varos)
VALUES ('Lakatos Péter', 'lakatos.peter@mail.hu', 'Budapest');

INSERT INTO cimzett (nev, email, varos)
VALUES ('Orsós Júlia', 'orsos.julia@mail.hu', 'Pécs');

INSERT INTO cimzett (nev, email, varos)
VALUES ('Vincze Tamás', 'vincze.tamas@mail.hu', 'Szeged');

INSERT INTO cimzett (nev, email, varos)
VALUES ('Zentai Kft.', 'iroda@zentaikft.hu', 'Győr');

-- 3. Csomagok (várható azonosítók: 50000 .. 50009)
INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (300, 4000, 2.50, 3500, 'KIOSZTVA', DATE '2026-12-01', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (300, 4001, 12.00, 7200, 'UTON', DATE '2026-12-02', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (300, 4002, 0.80, 3500, 'KIOSZTVA', DATE '2026-12-03', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (300, 4003, 5.25, 4800, 'KEZBESITVE', DATE '2026-11-20', DATE '2026-11-23');

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (310, 4001, 22.40, 9800, 'UTON', DATE '2026-12-04', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (310, 4004, 1.10, 2100, 'KEZBESITVE', DATE '2026-11-25', DATE '2026-11-26');

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (320, 4003, 7.75, 5500, 'KIOSZTVA', DATE '2026-12-05', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (NULL, 4004, 31.50, 12500, 'UJ', DATE '2026-12-06', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (NULL, 4000, 1.20, 1900, 'UJ', DATE '2026-12-07', NULL);

INSERT INTO csomag (futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
VALUES (NULL, 4003, 3.00, 5000, 'UJ', DATE '2026-12-08', NULL);

COMMIT;
```

### Feladatok (8 feladat, 90 perc)

| # | Pont | Feladat |
|---|---|---|
| 1 | beugró | **Séma.** Hozz létre egy `FUTARSZOLGALAT` nevű sémát `futarJelszo` jelszóval, és add meg a fejlesztéshez szükséges jogokat (csatlakozás, tábla, nézet, szekvencia, tárolt eljárás, trigger, típus). Ha a séma már létezik, előtte dobd el; a szkript bármennyiszer hiba nélkül újrafuttatható legyen. Kizárólag a „nem létező felhasználó” hibát nyelheti el, minden más hiba maradjon látható. |
| 2 | 5 | **Táblák.** Hozd létre a `futar`, `cimzett` és `csomag` táblát; a tábla- és oszlopnevek az insert.sql szerintiek, az azonosítók neve `futar_id`, `cimzett_id`, `csomag_id`. A `jarmu_kod` fix 1 karakteres (nem varchar2), a `suly` legfeljebb 5 számjegyű, 2 tizedessel. A `csomag.futar_id` és a `kezbesites_datum` lehet üres, minden más oszlop kötelező. A megszorításokat (a NOT NULL kivételével) utólag, ALTER TABLE utasítással add hozzá, `tábla_oszlop_pk/fk/uk/ck` alakú egyedi névvel: elsődleges és idegen kulcsok; egyedi telefonszám és e-mail; `alapber`, `suly`, `dij` > 0; `jarmu_kod` értéke `A`, `M` vagy `K`; `statusz` értéke `UJ`, `KIOSZTVA`, `UTON` vagy `KEZBESITVE`. A `kezbesites_datum` pontosan akkor legyen kitöltve, ha a státusz `KEZBESITVE`, és ne legyen korábbi a feladás dátumánál. |
| 3 | 4 | **Azonosítók.** Az azonosítók automatikusan kerüljenek kitöltésre: a `futar` tábláé 300-tól tízesével, a `cimzett` tábláé 4000-től, a `csomag` tábláé 50000-től egyesével. Ezután az insert.sql módosítás nélkül fusson le. |
| 4 | 5 | **Nézet.** `vw_futar_statisztika`: minden futár minden csomagja külön sorban, a csomag nélküli futárok is. Oszlopok: futár azonosítója, neve, körzete; csomag azonosítója (`Nincs csomag`, ha nincs); díj (0, ha nincs); a futár csomagjainak száma; a futár körzetéhez tartozó csomagok díjainak összege; futáronkénti sorszám díj szerint csökkenően (egyezésnél csomagazonosító szerint); a futár részesedése a körzet összdíjából százalékban, 2 tizedesre (0, ha a körzetnek nincs bevétele); a csomag díjának eltérése a futár átlagos csomagdíjától (0, ha nincs csomag). Az összesített értékek minden sorban jelenjenek meg. |
| 5 | 5 | **Szétválogatás és szinkronizálás.** a) Hozd létre a `csomag_kiemelt` és a `csomag_kiosztatlan` táblát a `csomag` szerkezetének üres másolataként, oszlopfelsorolás nélkül. Egyetlen SQL utasítással töltsd fel őket: a legalább 5000 díjú csomagok a kiemelt, a futárhoz nem rendelt csomagok a kiosztatlan táblába kerüljenek; ha mindkét feltétel igaz, mindkettőbe. b) Hozd létre a `csomag_archivum` táblát (a `csomag` oszlopai + `archivalva`, alapértéke az aktuális időpont, kötelező), és írj `prc_csomag_szinkron` eljárást, amely egyetlen utasítással, azonosító alapján átmásolja a még nem archivált `KEZBESITVE` státuszú csomagokat; a meglévő archív sorok nem változhatnak. DELETE, TRUNCATE és sima INSERT…SELECT nem használható; az eljárás bármennyiszer futtatható. Írd ki az új sorok számát; váratlan hiba esetén írd ki a hibát a konzolra, majd dobd tovább. |
| 6 | 9 | **Eljárás.** `prc_futar_ertekel(p_futar_id IN, p_varosok OUT, p_szint OUT)`: explicit kurzorral (a kurzor kezelését az Oracle végezze) járd be a futár csomagjait a címzettekkel együtt, és tölts fel egy lokális asszociatív tömböt (szöveges index = csomag azonosítója, érték = a címzett városa). A tömböt bejárva fűzd össze a városokat ` \| ` elválasztóval a kulcsok sorrendjében úgy, hogy minden város csak egyszer szerepeljen (`-`, ha nincs csomag). A szint a csomagok összdíja alapján, CASE-szel (nem IF-fel): 0 → `Inaktív`, 10000 alatt → `Kezdő`, 15000 alatt → `Haladó`, egyébként `Kiemelt`. Nem létező futár esetén beszédes üzenet a konzolra (eljárásnév, paraméter), a kimenet `-` és `Nem létező futár`, az eljárás ne dobjon hibát. Váratlan hiba: konzol (hiba, eljárásnév, paraméter), majd továbbdobás. |
| 7 | 12 | **Csomag és trigger.** Hozz létre hívásnaplózó táblát (`hivas_naplo`: időpont – alapértéke az aktuális –, eljárás neve, paraméterek, státusz; mind kötelező). `pkg_csomag.csomag_kiosztas(p_csomag_id, p_futar_id)`: kérdezd le a csomag, majd a futár sorát sor típusú változóba, zárolással; ha nem léteznek: `nem_letezo_csomag`, illetve `nem_letezo_futar` saját kivétel. Ezután várakozz 5 másodpercet (párhuzamos hívás szimulálása). Ha a csomag státusza nem `UJ`: `mar_kiosztott_csomag`; ha a futárnál már 3 nem `KEZBESITVE` státuszú csomag van: `futar_megtelt`. A korlát párhuzamos hívások esetén se legyen túlléphető. Siker esetén állítsd be a futárt és a `KIOSZTVA` státuszt, és írj `OK` bejegyzést a naplóba. Minden hiba: konzol (üzenet, csomag.eljárás, paraméterek), a módosítás ne maradjon meg, majd továbbdobás. Írj triggert is a `csomag` táblára: a `futar_id` és a `statusz` oszlop közvetlen UPDATE-je `tiltott_modositas` saját kivételt dobjon, csak a csomagon keresztül legyen módosítható; a többi oszlop módosításakor a trigger ne fusson le. |
| 8 | 10 | **Dinamikus SQL.** Hozd létre a `ty_csomag` objektumtípust (csomag azonosítója, címzett neve, város, státusz, súly) és a `ty_csomag_list` listát. `csomag_keres(p_statusz, p_varos, p_min_suly)`: dinamikus SQL-lel adja vissza a feltételeknek megfelelő csomagokat (státusz és város egyezik, a súly legalább `p_min_suly`), azonosító szerint rendezve; csak a ténylegesen megadott (nem null) feltételekre szűrjön. Az értékeket NÉV szerint bindold, ne pozíció szerint és ne szövegösszefűzéssel. Hiba esetén: konzol (hiba, név, paraméterek), a kurzor lezárása, az eredeti kivétel továbbdobása. Készítsd el ugyanezt `csomag_keres_ref` néven natív dinamikus SQL-lel, ref kurzorral (`OPEN … FOR … USING`). |

<a id="mock-h-solutions"></a>
### Mock H — solutions

Outputs are from SQL*Plus with `SET SERVEROUTPUT ON`.

<details>
<summary><b>Tasks 1–3 (schema, tables, auto ids)</b></summary>

```sql
-- @tag:mock-h  solution 1   (as SYS)
DECLARE
  e_nincs_user EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_nincs_user, -1918);
BEGIN
  EXECUTE IMMEDIATE 'DROP USER futarszolgalat CASCADE';
EXCEPTION
  WHEN e_nincs_user THEN NULL;      -- first run; every other error (e.g. ORA-01940) stays visible
END;
/
CREATE USER futarszolgalat IDENTIFIED BY "futarJelszo"
  DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO futarszolgalat;
-- needed for dbms_lock.sleep
GRANT EXECUTE ON sys.dbms_lock TO futarszolgalat;

-- @tag:mock-h  solution 2   (from here on connected as FUTARSZOLGALAT)
CREATE TABLE futar (
  futar_id     NUMBER,
  nev          VARCHAR2(100)  NOT NULL,
  telefonszam  VARCHAR2(20)   NOT NULL,
  korzet       VARCHAR2(50)   NOT NULL,
  jarmu_kod    CHAR(1)        NOT NULL,
  alapber      NUMBER         NOT NULL
);
CREATE TABLE cimzett (
  cimzett_id   NUMBER,
  nev          VARCHAR2(100)  NOT NULL,
  email        VARCHAR2(150)  NOT NULL,
  varos        VARCHAR2(60)   NOT NULL
);
CREATE TABLE csomag (
  csomag_id         NUMBER,
  futar_id          NUMBER,                  -- NULL = not yet assigned
  cimzett_id        NUMBER        NOT NULL,
  suly              NUMBER(5,2)   NOT NULL,
  dij               NUMBER        NOT NULL,
  statusz           VARCHAR2(20)  NOT NULL,
  feladas_datum     DATE          NOT NULL,
  kezbesites_datum  DATE
);
ALTER TABLE futar   ADD CONSTRAINT futar_futar_id_pk     PRIMARY KEY (futar_id);
ALTER TABLE cimzett ADD CONSTRAINT cimzett_cimzett_id_pk PRIMARY KEY (cimzett_id);
ALTER TABLE csomag  ADD CONSTRAINT csomag_csomag_id_pk   PRIMARY KEY (csomag_id);
ALTER TABLE csomag  ADD CONSTRAINT csomag_futar_id_fk    FOREIGN KEY (futar_id)   REFERENCES futar (futar_id);
ALTER TABLE csomag  ADD CONSTRAINT csomag_cimzett_id_fk  FOREIGN KEY (cimzett_id) REFERENCES cimzett (cimzett_id);
ALTER TABLE futar   ADD CONSTRAINT futar_telefonszam_uk  UNIQUE (telefonszam);
ALTER TABLE cimzett ADD CONSTRAINT cimzett_email_uk      UNIQUE (email);
ALTER TABLE futar   ADD CONSTRAINT futar_jarmu_kod_ck    CHECK (jarmu_kod IN ('A', 'M', 'K'));
ALTER TABLE futar   ADD CONSTRAINT futar_alapber_ck      CHECK (alapber > 0);
ALTER TABLE csomag  ADD CONSTRAINT csomag_suly_ck        CHECK (suly > 0);
ALTER TABLE csomag  ADD CONSTRAINT csomag_dij_ck         CHECK (dij > 0);
ALTER TABLE csomag  ADD CONSTRAINT csomag_statusz_ck
  CHECK (statusz IN ('UJ', 'KIOSZTVA', 'UTON', 'KEZBESITVE'));
ALTER TABLE csomag  ADD CONSTRAINT csomag_kezbesites_datum_ck
  CHECK (   (statusz =  'KEZBESITVE' AND kezbesites_datum IS NOT NULL AND kezbesites_datum >= feladas_datum)
         OR (statusz <> 'KEZBESITVE' AND kezbesites_datum IS NULL));

-- @tag:mock-h  solution 3   (before insert.sql)
CREATE SEQUENCE futar_seq   START WITH 300   INCREMENT BY 10 NOCACHE;
CREATE SEQUENCE cimzett_seq START WITH 4000  INCREMENT BY 1  NOCACHE;
CREATE SEQUENCE csomag_seq  START WITH 50000 INCREMENT BY 1  NOCACHE;
CREATE OR REPLACE TRIGGER futar_bi_trg
  BEFORE INSERT ON futar FOR EACH ROW
BEGIN
  IF :new.futar_id IS NULL THEN :new.futar_id := futar_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER cimzett_bi_trg
  BEFORE INSERT ON cimzett FOR EACH ROW
BEGIN
  IF :new.cimzett_id IS NULL THEN :new.cimzett_id := cimzett_seq.NEXTVAL; END IF;
END;
/
CREATE OR REPLACE TRIGGER csomag_bi_trg
  BEFORE INSERT ON csomag FOR EACH ROW
BEGIN
  IF :new.csomag_id IS NULL THEN :new.csomag_id := csomag_seq.NEXTVAL; END IF;
END;
/

-- run insert.sql, then check:
SELECT 'futar' AS tabla, MIN(futar_id) AS min_id, MAX(futar_id) AS max_id, COUNT(*) AS db FROM futar
UNION ALL SELECT 'cimzett', MIN(cimzett_id), MAX(cimzett_id), COUNT(*) FROM cimzett
UNION ALL SELECT 'csomag',  MIN(csomag_id),  MAX(csomag_id),  COUNT(*) FROM csomag;
-- cross-column CHECK: a KIOSZTVA parcel cannot have a delivery date
UPDATE csomag SET kezbesites_datum = SYSDATE WHERE csomag_id = 50000;
-- TABLA       MIN_ID     MAX_ID         DB
-- ------- ---------- ---------- ----------
-- futar          300        340          5
-- cimzett       4000       4004          5
-- csomag       50000      50009         10
-- UPDATE csomag SET kezbesites_datum = SYSDATE WHERE csomag_id = 50000
-- *
-- ERROR at line 1:
-- ORA-02290: check constraint (FUTARSZOLGALAT.CSOMAG_KEZBESITES_DATUM_CK) violated
```

- Task 1: `WHEN OTHERS THEN NULL` would hide ORA-01940 (user still connected); the following `CREATE USER` then fails with a misleading ORA-01920. Disconnect the schema's sessions before a re-run.
- Task 2: a CHECK passes when the condition is NULL (unknown). Without the explicit `IS NOT NULL`, a `KEZBESITVE` row with an empty date would be accepted.
- Task 3: if `insert.sql` failed halfway, the sequences have already advanced and the hard-coded ids no longer match. Restart from task 1.

</details>

<details>
<summary><b>Tasks 4–5 (view, set-based DML)</b></summary>

```sql
-- @tag:mock-h  solution 4
CREATE OR REPLACE VIEW vw_futar_statisztika AS
SELECT f.futar_id
      ,f.nev                                                        AS futar_nev
      ,f.korzet
      ,NVL(TO_CHAR(cs.csomag_id), 'Nincs csomag')                   AS csomag
      ,NVL(cs.dij, 0)                                               AS dij
      ,COUNT(cs.csomag_id) OVER (PARTITION BY f.futar_id)           AS csomag_db
      ,NVL(SUM(cs.dij) OVER (PARTITION BY f.korzet), 0)             AS korzet_ossz_dij
      ,ROW_NUMBER() OVER (PARTITION BY f.futar_id
                          ORDER BY cs.dij DESC NULLS LAST, cs.csomag_id) AS sorszam
      ,NVL(ROUND(100 * SUM(cs.dij) OVER (PARTITION BY f.futar_id)
                 / NULLIF(SUM(cs.dij) OVER (PARTITION BY f.korzet), 0), 2), 0) AS reszesedes_szazalek
      ,NVL(ROUND(cs.dij - AVG(cs.dij) OVER (PARTITION BY f.futar_id), 2), 0)   AS elteres_atlagtol
FROM   futar f
       LEFT JOIN csomag cs ON cs.futar_id = f.futar_id;

SELECT * FROM vw_futar_statisztika ORDER BY futar_id, sorszam;
--   FUTAR_ID FUTAR_NEV    KORZET CSOMAG              DIJ  CSOMAG_DB KORZET_OSSZ_DIJ    SORSZAM RESZESEDES_SZAZALEK ELTERES_ATLAGTOL
-- ---------- ------------ ------ ------------ ---------- ---------- --------------- ---------- ------------------- ----------------
--        300 Nagy Ádám    Észak  50001              7200          4           24500          1               77.55             2450
--        300 Nagy Ádám    Észak  50003              4800          4           24500          2               77.55               50
--        300 Nagy Ádám    Észak  50000              3500          4           24500          3               77.55            -1250
--        300 Nagy Ádám    Észak  50002              3500          4           24500          4               77.55            -1250
--        310 Kiss Bence   Dél    50004              9800          2           11900          1                 100             3850
--        310 Kiss Bence   Dél    50005              2100          2           11900          2                 100            -3850
--        320 Farkas Nóra  Észak  50006              5500          1           24500          1               22.45                0
--        330 Balogh Márk  Dél    Nincs csomag          0          0           11900          1                   0                0
--        340 Simon Petra  Kelet  Nincs csomag          0          0               0          1                   0                0
```

- `COUNT(*)` would give 1 for a courier without parcels; `COUNT(cs.csomag_id)` gives 0.
- `NULLIF(…, 0)` + outer `NVL`: 340 is alone in its district, so the district sum is NULL there. `NULLIF` also covers a zero sum (ORA-01476).
- `DESC` sorts NULLs first by default, hence `NULLS LAST`. It has no effect in this data, because a NULL fee only occurs on the single row of a courier without parcels (whose `sorszam` is 1).

```sql
-- @tag:mock-h  solution 5a
CREATE TABLE csomag_kiemelt     AS SELECT * FROM csomag WHERE 1 = 0;
CREATE TABLE csomag_kiosztatlan AS SELECT * FROM csomag WHERE 1 = 0;
INSERT ALL
  WHEN dij >= 5000      THEN INTO csomag_kiemelt
  WHEN futar_id IS NULL THEN INTO csomag_kiosztatlan
SELECT * FROM csomag;
COMMIT;

SELECT 'kiemelt' AS tabla, csomag_id, dij FROM csomag_kiemelt
UNION ALL
SELECT 'kiosztatlan', csomag_id, dij FROM csomag_kiosztatlan
ORDER BY 1, 2;
-- TABLA        CSOMAG_ID        DIJ
-- ----------- ---------- ----------
-- kiemelt          50001       7200
-- kiemelt          50004       9800
-- kiemelt          50006       5500
-- kiemelt          50007      12500
-- kiemelt          50009       5000
-- kiosztatlan      50007      12500
-- kiosztatlan      50008       1900
-- kiosztatlan      50009       5000

-- @tag:mock-h  solution 5b
CREATE TABLE csomag_archivum AS SELECT * FROM csomag WHERE 1 = 0;
ALTER TABLE csomag_archivum ADD (archivalva DATE DEFAULT SYSDATE NOT NULL);
ALTER TABLE csomag_archivum ADD CONSTRAINT csomag_archivum_csomag_id_pk PRIMARY KEY (csomag_id);

CREATE OR REPLACE PROCEDURE prc_csomag_szinkron IS
BEGIN
  MERGE INTO csomag_archivum a
  USING csomag cs
  ON (a.csomag_id = cs.csomag_id)
  WHEN NOT MATCHED THEN
    INSERT (csomag_id, futar_id, cimzett_id, suly, dij, statusz, feladas_datum, kezbesites_datum)
    VALUES (cs.csomag_id, cs.futar_id, cs.cimzett_id, cs.suly, cs.dij, cs.statusz, cs.feladas_datum, cs.kezbesites_datum)
    WHERE cs.statusz = 'KEZBESITVE';
  dbms_output.put_line('prc_csomag_szinkron: ' || SQL%ROWCOUNT || ' új sor');
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('prc_csomag_szinkron hiba: ' || SQLERRM);
    RAISE;
END prc_csomag_szinkron;
/

BEGIN
  prc_csomag_szinkron;
  prc_csomag_szinkron;      -- re-run: nothing to insert
  COMMIT;
END;
/
-- error path: temporary constraint that every new archive row violates
ALTER TABLE csomag_archivum ADD CONSTRAINT teszt_ck CHECK (dij < 0) ENABLE NOVALIDATE;
BEGIN
  UPDATE csomag SET statusz = 'KEZBESITVE', kezbesites_datum = SYSDATE WHERE csomag_id = 50006;
  prc_csomag_szinkron;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('hívó: ' || SQLCODE);
    ROLLBACK;
END;
/
ALTER TABLE csomag_archivum DROP CONSTRAINT teszt_ck;
-- prc_csomag_szinkron: 2 új sor
-- prc_csomag_szinkron: 0 új sor
-- prc_csomag_szinkron hiba: ORA-02290: check constraint (FUTARSZOLGALAT.TESZT_CK) violated
-- hívó: -2290
```

- `INSERT ALL` evaluates every `WHEN` (50007 and 50009 go to both tables); `INSERT FIRST` would stop at the first match.
- CTAS copies column types and explicit NOT NULLs, but not PK, FK, CHECK or DEFAULT. The archive therefore gets its own PK.
- The status filter is in the `WHERE` of the insert branch. In the `ON` clause it would make already archived rows count as not matched.
- No COMMIT in the procedure: the caller controls the transaction. Run this test before task 7, afterwards the trigger blocks its UPDATE.

</details>

<details>
<summary><b>Task 6 (procedure, cursor, associative array)</b></summary>

```sql
-- @tag:mock-h  solution 6
CREATE OR REPLACE PROCEDURE prc_futar_ertekel(
  p_futar_id IN  NUMBER,
  p_varosok  OUT VARCHAR2,
  p_szint    OUT VARCHAR2
) IS
  CURSOR cur_csomagok IS
    SELECT cs.csomag_id, cs.dij, ci.varos
    FROM   csomag cs
           JOIN cimzett ci ON ci.cimzett_id = cs.cimzett_id
    WHERE  cs.futar_id = p_futar_id;
  TYPE ty_varos_tomb IS TABLE OF cimzett.varos%TYPE INDEX BY VARCHAR2(40);
  TYPE ty_latott     IS TABLE OF BOOLEAN            INDEX BY VARCHAR2(60);
  v_varosok  ty_varos_tomb;           -- csomag_id as text -> city
  v_latott   ty_latott;               -- cities already in the list
  v_kulcs    VARCHAR2(40);
  v_lista    VARCHAR2(4000);
  v_ossz_dij NUMBER := 0;
  v_db       NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_db FROM futar WHERE futar_id = p_futar_id;
  IF v_db = 0 THEN
    dbms_output.put_line('prc_futar_ertekel: nem létező futár, p_futar_id=' || p_futar_id);
    p_varosok := '-';
    p_szint   := 'Nem létező futár';
    RETURN;
  END IF;
  FOR r IN cur_csomagok LOOP          -- Oracle does OPEN / FETCH / CLOSE
    v_varosok(TO_CHAR(r.csomag_id)) := r.varos;
    v_ossz_dij := v_ossz_dij + r.dij;
  END LOOP;
  v_kulcs := v_varosok.FIRST;         -- NULL if the array is empty
  WHILE v_kulcs IS NOT NULL LOOP
    IF NOT v_latott.EXISTS(v_varosok(v_kulcs)) THEN
      v_latott(v_varosok(v_kulcs)) := TRUE;
      v_lista := v_lista || CASE WHEN v_lista IS NOT NULL THEN ' | ' END || v_varosok(v_kulcs);
    END IF;
    v_kulcs := v_varosok.NEXT(v_kulcs);
  END LOOP;
  p_varosok := NVL(v_lista, '-');
  p_szint := CASE
               WHEN v_ossz_dij = 0     THEN 'Inaktív'
               WHEN v_ossz_dij < 10000 THEN 'Kezdő'
               WHEN v_ossz_dij < 15000 THEN 'Haladó'
               ELSE                         'Kiemelt'
             END;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('prc_futar_ertekel hiba: ' || SQLERRM || ' | p_futar_id=' || p_futar_id);
    RAISE;
END prc_futar_ertekel;
/

DECLARE
  v_varosok VARCHAR2(4000);
  v_szint   VARCHAR2(50);
BEGIN
  FOR r IN (SELECT futar_id AS id FROM futar WHERE futar_id <= 330
            UNION ALL SELECT 999 FROM dual ORDER BY 1) LOOP
    prc_futar_ertekel(r.id, v_varosok, v_szint);
    dbms_output.put_line(r.id || ': ' || v_varosok || ' -> ' || v_szint);
  END LOOP;
END;
/
-- error path: OUT variable of the caller is too short
DECLARE
  v_varosok VARCHAR2(5);
  v_szint   VARCHAR2(50);
BEGIN
  prc_futar_ertekel(300, v_varosok, v_szint);
EXCEPTION
  WHEN OTHERS THEN dbms_output.put_line('hívó: ' || SQLCODE);
END;
/
-- 300: Pécs | Budapest | Szeged -> Kiemelt
-- 310: Budapest | Győr -> Haladó
-- 320: Szeged -> Kezdő
-- 330: - -> Inaktív
-- prc_futar_ertekel: nem létező futár, p_futar_id=999
-- 999: - -> Nem létező futár
-- prc_futar_ertekel hiba: ORA-06502: PL/SQL: value or conversion error: character string buffer too small | p_futar_id=300
-- hívó: -6502
```

- VARCHAR2 keys are traversed in text order: `'999'` comes after `'1000'`. Here all ids have 5 digits, so text order = numeric order.
- The second array (`v_latott`, city as index) gives DISTINCT through `EXISTS`. `INSTR(v_lista, varos)` is wrong: it finds a city name inside a longer one.
- A searched CASE stops at the first true branch, so the ranges need only upper bounds in ascending order.

</details>

<details>
<summary><b>Task 7 (package, locking, trigger)</b></summary>

```sql
-- @tag:mock-h  solution 7
CREATE TABLE hivas_naplo (
  idopont      DATE DEFAULT SYSDATE  NOT NULL,
  eljaras      VARCHAR2(100)         NOT NULL,
  parameterek  VARCHAR2(500)         NOT NULL,
  statusz      VARCHAR2(20)          NOT NULL
);

CREATE OR REPLACE PACKAGE pkg_csomag IS
  nem_letezo_csomag    EXCEPTION;  PRAGMA EXCEPTION_INIT(nem_letezo_csomag,    -20201);
  nem_letezo_futar     EXCEPTION;  PRAGMA EXCEPTION_INIT(nem_letezo_futar,     -20202);
  mar_kiosztott_csomag EXCEPTION;  PRAGMA EXCEPTION_INIT(mar_kiosztott_csomag, -20203);
  futar_megtelt        EXCEPTION;  PRAGMA EXCEPTION_INIT(futar_megtelt,        -20204);
  tiltott_modositas    EXCEPTION;  PRAGMA EXCEPTION_INIT(tiltott_modositas,    -20205);

  PROCEDURE csomag_kiosztas(p_csomag_id IN NUMBER, p_futar_id IN NUMBER);
  FUNCTION  modositas_engedelyezett RETURN BOOLEAN;     -- read by the trigger
END pkg_csomag;
/
CREATE OR REPLACE PACKAGE BODY pkg_csomag IS
  gc_max_csomag    CONSTANT PLS_INTEGER := 3;
  gv_engedelyezett BOOLEAN := FALSE;                    -- private: callers cannot set it

  FUNCTION modositas_engedelyezett RETURN BOOLEAN IS
  BEGIN
    RETURN gv_engedelyezett;
  END modositas_engedelyezett;

  PROCEDURE csomag_kiosztas(p_csomag_id IN NUMBER, p_futar_id IN NUMBER) IS
    gc_eljaras CONSTANT VARCHAR2(100) := 'pkg_csomag.csomag_kiosztas';
    v_param    VARCHAR2(500) := 'p_csomag_id=' || p_csomag_id || ', p_futar_id=' || p_futar_id;
    v_csomag   csomag%ROWTYPE;
    v_futar    futar%ROWTYPE;
    v_db       PLS_INTEGER;
  BEGIN
    SAVEPOINT sp_kiosztas;
    BEGIN
      SELECT * INTO v_csomag FROM csomag WHERE csomag_id = p_csomag_id FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20201, 'Nem létező csomag');
    END;
    BEGIN                                               -- serialises the capacity check per courier
      SELECT * INTO v_futar FROM futar WHERE futar_id = p_futar_id FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        raise_application_error(-20202, 'Nem létező futár');
    END;
    dbms_lock.sleep(5);                                 -- needs EXECUTE on dbms_lock (18c+: dbms_session.sleep)
    IF v_csomag.statusz <> 'UJ' THEN
      raise_application_error(-20203, 'A csomag már ki van osztva, státusza: ' || v_csomag.statusz);
    END IF;
    SELECT COUNT(*) INTO v_db
    FROM   csomag
    WHERE  futar_id = p_futar_id
    AND    statusz <> 'KEZBESITVE';
    IF v_db >= gc_max_csomag THEN
      raise_application_error(-20204, v_futar.nev || ' futárnál már ' || v_db || ' kézbesítetlen csomag van');
    END IF;
    gv_engedelyezett := TRUE;
    UPDATE csomag
    SET    futar_id = p_futar_id
          ,statusz  = 'KIOSZTVA'
    WHERE  csomag_id = p_csomag_id;
    gv_engedelyezett := FALSE;
    INSERT INTO hivas_naplo (eljaras, parameterek, statusz) VALUES (gc_eljaras, v_param, 'OK');
  EXCEPTION
    WHEN OTHERS THEN
      gv_engedelyezett := FALSE;                        -- otherwise the trigger stays open in this session
      dbms_output.put_line(gc_eljaras || ' hiba: ' || SQLERRM || ' | ' || v_param);
      ROLLBACK TO sp_kiosztas;
      RAISE;
  END csomag_kiosztas;
END pkg_csomag;
/
CREATE OR REPLACE TRIGGER csomag_vedelem_trg
  BEFORE UPDATE OF futar_id, statusz ON csomag
BEGIN
  IF NOT pkg_csomag.modositas_engedelyezett THEN
    raise_application_error(-20205, 'A futar_id és a statusz csak a pkg_csomag csomagon keresztül módosítható');
  END IF;
END;
/

-- every checked error, then a successful call
DECLARE
  PROCEDURE teszt(p_csomag_id NUMBER, p_futar_id NUMBER) IS
  BEGIN
    pkg_csomag.csomag_kiosztas(p_csomag_id, p_futar_id);
    dbms_output.put_line('siker: ' || p_csomag_id || ' -> ' || p_futar_id);
  EXCEPTION
    WHEN pkg_csomag.nem_letezo_csomag    THEN dbms_output.put_line('hívó: nem_letezo_csomag');
    WHEN pkg_csomag.nem_letezo_futar     THEN dbms_output.put_line('hívó: nem_letezo_futar');
    WHEN pkg_csomag.mar_kiosztott_csomag THEN dbms_output.put_line('hívó: mar_kiosztott_csomag');
    WHEN pkg_csomag.futar_megtelt        THEN dbms_output.put_line('hívó: futar_megtelt');
  END teszt;
BEGIN
  teszt(99999, 310);
  teszt(50008, 999);
  teszt(50000, 310);
  teszt(50008, 300);
  teszt(50007, 320);
  COMMIT;
END;
/
SELECT eljaras, parameterek, statusz FROM hivas_naplo;
-- pkg_csomag.csomag_kiosztas hiba: ORA-20201: Nem létező csomag | p_csomag_id=99999, p_futar_id=310
-- hívó: nem_letezo_csomag
-- pkg_csomag.csomag_kiosztas hiba: ORA-20202: Nem létező futár | p_csomag_id=50008, p_futar_id=999
-- hívó: nem_letezo_futar
-- pkg_csomag.csomag_kiosztas hiba: ORA-20203: A csomag már ki van osztva, státusza: KIOSZTVA | p_csomag_id=50000, p_futar_id=310
-- hívó: mar_kiosztott_csomag
-- pkg_csomag.csomag_kiosztas hiba: ORA-20204: Nagy Ádám futárnál már 3 kézbesítetlen csomag van | p_csomag_id=50008, p_futar_id=300
-- hívó: futar_megtelt
-- siker: 50007 -> 320
-- ELJARAS                     PARAMETEREK                        STATUSZ
-- --------------------------- ---------------------------------- ----------
-- pkg_csomag.csomag_kiosztas  p_csomag_id=50007, p_futar_id=320  OK

-- direct update of a protected column
UPDATE csomag SET futar_id = 330 WHERE csomag_id = 50008;
-- not a protected column: the trigger does not fire
UPDATE csomag SET suly = 1.3 WHERE csomag_id = 50008;
SELECT csomag_id, suly FROM csomag WHERE csomag_id = 50008;
BEGIN
  UPDATE csomag SET statusz = 'UTON' WHERE csomag_id = 50000;
EXCEPTION
  WHEN pkg_csomag.tiltott_modositas THEN dbms_output.put_line('hívó: tiltott_modositas');
END;
/
ROLLBACK;
-- UPDATE csomag SET futar_id = 330 WHERE csomag_id = 50008
--        *
-- ERROR at line 1:
-- ORA-20205: A futar_id és a statusz csak a pkg_csomag csomagon keresztül módosítható
-- ORA-06512: at "FUTARSZOLGALAT.CSOMAG_VEDELEM_TRG", line 3
-- ORA-04088: error during execution of trigger 'FUTARSZOLGALAT.CSOMAG_VEDELEM_TRG'
--  CSOMAG_ID       SULY
-- ---------- ----------
--      50008        1.3
-- hívó: tiltott_modositas
```

Concurrency test: 320 holds 2 undelivered parcels. Start session B about 1 second after session A.

```sql
-- @tag:mock-h  solution 7 — session A
DECLARE
  v_start NUMBER := dbms_utility.get_time;
BEGIN
  BEGIN
    pkg_csomag.csomag_kiosztas(50008, 320);
    dbms_output.put_line('siker');
  EXCEPTION
    WHEN pkg_csomag.futar_megtelt THEN dbms_output.put_line('hívó: futar_megtelt');
  END;
  COMMIT;
  dbms_output.put_line('eltelt: ' || ROUND((dbms_utility.get_time - v_start) / 100) || ' mp');
END;
/
-- siker
-- eltelt: 5 mp

-- @tag:mock-h  solution 7 — session B (same block with 50009)
DECLARE
  v_start NUMBER := dbms_utility.get_time;
BEGIN
  BEGIN
    pkg_csomag.csomag_kiosztas(50009, 320);
    dbms_output.put_line('siker');
  EXCEPTION
    WHEN pkg_csomag.futar_megtelt THEN dbms_output.put_line('hívó: futar_megtelt');
  END;
  COMMIT;
  dbms_output.put_line('eltelt: ' || ROUND((dbms_utility.get_time - v_start) / 100) || ' mp');
END;
/
-- pkg_csomag.csomag_kiosztas hiba: ORA-20204: Farkas Nóra futárnál már 3 kézbesítetlen csomag van | p_csomag_id=50009, p_futar_id=320
-- hívó: futar_megtelt
-- eltelt: 9 mp

-- 320 is full now; the failed call left no trace
SELECT csomag_id, futar_id, statusz FROM csomag WHERE csomag_id >= 50006 ORDER BY csomag_id;
SELECT parameterek, statusz FROM hivas_naplo ORDER BY parameterek;
--  CSOMAG_ID   FUTAR_ID STATUSZ
-- ---------- ---------- ----------
--      50006        320 KIOSZTVA
--      50007        320 KIOSZTVA
--      50008        320 KIOSZTVA
--      50009            UJ
-- PARAMETEREK                        STATUSZ
-- ---------------------------------- ----------
-- p_csomag_id=50007, p_futar_id=320  OK
-- p_csomag_id=50008, p_futar_id=320  OK
```

- B's 9 s = about 4 s waiting for A's lock on courier 320 + its own 5 s sleep. The two calls lock different parcels, so locking only the parcel row would let both pass the count check and give 320 four parcels.
- The count runs after the lock is acquired, so it sees A's committed row. The lock is held until COMMIT/ROLLBACK, which is the caller's job.
- `raise_application_error` + `PRAGMA EXCEPTION_INIT` on the same code gives both a readable message and a name to catch. A plain `RAISE futar_megtelt` has no message text.
- `ROLLBACK TO` the savepoint undoes the UPDATE even if the naplo INSERT fails and the caller swallows the exception.
- `UPDATE OF futar_id, statusz` fires when the column is in the SET list, even if the value does not change.

</details>

<details>
<summary><b>Task 8 (object type, dynamic SQL)</b></summary>

```sql
-- @tag:mock-h  solution 8
CREATE OR REPLACE TYPE ty_csomag AS OBJECT (
  csomag_id    NUMBER,
  cimzett_nev  VARCHAR2(100),
  varos        VARCHAR2(60),
  statusz      VARCHAR2(20),
  suly         NUMBER(5,2)
);
/
CREATE OR REPLACE TYPE ty_csomag_list AS TABLE OF ty_csomag;
/
CREATE OR REPLACE FUNCTION csomag_keres(
  p_statusz  IN VARCHAR2,
  p_varos    IN VARCHAR2,
  p_min_suly IN NUMBER
) RETURN ty_csomag_list IS
  v_sql     VARCHAR2(4000);
  v_cur     INTEGER;
  v_db      INTEGER;
  v_lista   ty_csomag_list := ty_csomag_list();
  v_id      NUMBER;
  v_nev     VARCHAR2(100);
  v_varos   VARCHAR2(60);
  v_statusz VARCHAR2(20);
  v_suly    NUMBER;
BEGIN
  v_sql := 'SELECT cs.csomag_id, ci.nev, ci.varos, cs.statusz, cs.suly
              FROM csomag cs JOIN cimzett ci ON ci.cimzett_id = cs.cimzett_id
             WHERE 1 = 1';
  IF p_statusz  IS NOT NULL THEN v_sql := v_sql || ' AND cs.statusz = :b_statusz'; END IF;
  IF p_varos    IS NOT NULL THEN v_sql := v_sql || ' AND ci.varos = :b_varos';     END IF;
  IF p_min_suly IS NOT NULL THEN v_sql := v_sql || ' AND cs.suly >= :b_min_suly';  END IF;
  v_sql := v_sql || ' ORDER BY cs.csomag_id';

  v_cur := dbms_sql.open_cursor;
  dbms_sql.parse(v_cur, v_sql, dbms_sql.native);
  IF p_statusz  IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_statusz',  p_statusz);  END IF;
  IF p_varos    IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_varos',    p_varos);    END IF;
  IF p_min_suly IS NOT NULL THEN dbms_sql.bind_variable(v_cur, ':b_min_suly', p_min_suly); END IF;
  dbms_sql.define_column(v_cur, 1, v_id);
  dbms_sql.define_column(v_cur, 2, v_nev, 100);         -- VARCHAR2 needs the max size
  dbms_sql.define_column(v_cur, 3, v_varos, 60);
  dbms_sql.define_column(v_cur, 4, v_statusz, 20);
  dbms_sql.define_column(v_cur, 5, v_suly);
  v_db := dbms_sql.execute(v_cur);
  WHILE dbms_sql.fetch_rows(v_cur) > 0 LOOP
    dbms_sql.column_value(v_cur, 1, v_id);
    dbms_sql.column_value(v_cur, 2, v_nev);
    dbms_sql.column_value(v_cur, 3, v_varos);
    dbms_sql.column_value(v_cur, 4, v_statusz);
    dbms_sql.column_value(v_cur, 5, v_suly);
    v_lista.EXTEND;
    v_lista(v_lista.COUNT) := ty_csomag(v_id, v_nev, v_varos, v_statusz, v_suly);
  END LOOP;
  dbms_sql.close_cursor(v_cur);
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('csomag_keres hiba: ' || SQLERRM || ' | p_statusz=' || p_statusz
                         || ', p_varos=' || p_varos || ', p_min_suly=' || p_min_suly);
    IF v_cur IS NOT NULL AND dbms_sql.is_open(v_cur) THEN
      dbms_sql.close_cursor(v_cur);
    END IF;
    RAISE;
END csomag_keres;
/
-- native dynamic SQL: positional binds, so the number of placeholders must be constant
CREATE OR REPLACE FUNCTION csomag_keres_ref(
  p_statusz  IN VARCHAR2,
  p_varos    IN VARCHAR2,
  p_min_suly IN NUMBER
) RETURN ty_csomag_list IS
  v_sql   VARCHAR2(4000);
  v_rc    SYS_REFCURSOR;
  v_lista ty_csomag_list;
BEGIN
  v_sql := 'SELECT ty_csomag(cs.csomag_id, ci.nev, ci.varos, cs.statusz, cs.suly)
              FROM csomag cs JOIN cimzett ci ON ci.cimzett_id = cs.cimzett_id
             WHERE '
        || CASE WHEN p_statusz  IS NOT NULL THEN 'cs.statusz = :1'   ELSE ':1 IS NULL' END || ' AND '
        || CASE WHEN p_varos    IS NOT NULL THEN 'ci.varos = :2'     ELSE ':2 IS NULL' END || ' AND '
        || CASE WHEN p_min_suly IS NOT NULL THEN 'cs.suly >= :3'     ELSE ':3 IS NULL' END
        || ' ORDER BY cs.csomag_id';
  OPEN v_rc FOR v_sql USING p_statusz, p_varos, p_min_suly;
  FETCH v_rc BULK COLLECT INTO v_lista;
  CLOSE v_rc;
  RETURN v_lista;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('csomag_keres_ref hiba: ' || SQLERRM || ' | p_statusz=' || p_statusz
                         || ', p_varos=' || p_varos || ', p_min_suly=' || p_min_suly);
    IF v_rc%ISOPEN THEN CLOSE v_rc; END IF;
    RAISE;
END csomag_keres_ref;
/

SELECT * FROM TABLE(csomag_keres('UTON', NULL, 10));
SELECT * FROM TABLE(csomag_keres_ref(NULL, 'Szeged', NULL));
SELECT (SELECT COUNT(*) FROM TABLE(csomag_keres(NULL, NULL, NULL)))              AS mind
      ,(SELECT COUNT(*) FROM TABLE(csomag_keres_ref(NULL, NULL, NULL)))          AS mind_ref
      ,(SELECT COUNT(*) FROM TABLE(csomag_keres('x'' OR 1=1 --', NULL, NULL)))   AS injection
FROM   dual;
--  CSOMAG_ID CIMZETT_NEV    VAROS     STATUSZ          SULY
-- ---------- -------------- --------- ---------- ----------
--      50001 Lakatos Péter  Budapest  UTON               12
--      50004 Lakatos Péter  Budapest  UTON             22.4
--  CSOMAG_ID CIMZETT_NEV    VAROS     STATUSZ          SULY
-- ---------- -------------- --------- ---------- ----------
--      50003 Vincze Tamás   Szeged    KEZBESITVE       5.25
--      50006 Vincze Tamás   Szeged    KIOSZTVA         7.75
--      50009 Vincze Tamás   Szeged    UJ                  3
--       MIND   MIND_REF  INJECTION
-- ---------- ---------- ----------
--         10         10          0

-- error path: the table disappears under the dynamic SQL
ALTER TABLE cimzett RENAME TO cimzett_x;
DECLARE
  v_lista ty_csomag_list;
BEGIN
  BEGIN
    v_lista := csomag_keres('UJ', NULL, 1);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('hívó: ' || SQLCODE);
  END;
  BEGIN
    v_lista := csomag_keres_ref('UJ', NULL, 1);
  EXCEPTION
    WHEN OTHERS THEN dbms_output.put_line('hívó: ' || SQLCODE);
  END;
END;
/
ALTER TABLE cimzett_x RENAME TO cimzett;
ALTER PROCEDURE prc_futar_ertekel COMPILE;
-- csomag_keres hiba: ORA-00942: table or view "FUTARSZOLGALAT"."CIMZETT" does not exist | p_statusz=UJ, p_varos=, p_min_suly=1
-- hívó: -942
-- csomag_keres_ref hiba: ORA-00942: table or view "FUTARSZOLGALAT"."CIMZETT" does not exist | p_statusz=UJ, p_varos=, p_min_suly=1
-- hívó: -942
```

- `DBMS_SQL` binds by name: the set of binds can vary at run time, and a placeholder used twice is bound once. `USING` binds by position: `… futar_id = :x OR csomag_id = :x` with one value raises ORA-01008.
- `:n IS NULL` in the ELSE branches keeps the number of placeholders at 3, so a single `USING` list fits all 8 combinations.
- Dynamic SQL is not checked at compile time: a wrong column name appears only at run time, so call the function with each parameter set.
- The ORA-00942 text is shorter on 19c/21c (`table or view does not exist`).

</details>

[↑ back to top](#toc)
