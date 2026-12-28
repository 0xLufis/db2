# Adatbázisok 2 (Oracle SQL + PL/SQL) — Study Guide, Cheat Sheet & Mock Tests

> Built from the three test blocks in this repo: **ZH1** (`ZH1/EXAMPLES` — tables, constraints, views, indexes, analytic functions), **ZH2** (`zh2_próba` — object types, functions, packages, cursors, exceptions) and **ZH3** (`zh3_próba` — sequences/auto IDs, error packages, row locking, dynamic SQL, scheduled jobs).
>
> **Heads-up:** none of the code here was run against a live Oracle instance while writing (no database was available). The patterns are standard, but compile everything yourself — that is the practice anyway. If something fails, check [Debugging compile errors](#debug).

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
  - [3.9 Collections (short)](#zh2-collections)
- **ZH3 — sequences, triggers, errors, locking, dynamic SQL, jobs**
  - [4.1 Sequences & auto-filled IDs](#zh3-sequences)
  - [4.2 Triggers](#zh3-triggers)
  - [4.3 Custom error package](#zh3-error-package)
  - [4.4 Raising, logging and re-raising errors](#zh3-raise)
  - [4.5 Transactions & row locking (FOR UPDATE)](#zh3-locking)
  - [4.6 Dynamic SQL](#zh3-dynamic-sql)
  - [4.7 Scheduled jobs (DBMS_SCHEDULER)](#zh3-jobs)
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

---

<a id="how-to"></a>
## 0. How to use this document

Every code snippet starts with a comment tag of the form `-- @tag:name`. Press **Ctrl+F** and type `@tag:` plus the keyword to jump straight to a pattern.

| Tag | What it finds | Section |
|---|---|---|
| `@tag:grant` | user creation, privileges | [1](#setup) |
| `@tag:create-table` | table definitions | [2.1](#zh1-create-table) |
| `@tag:pk` `@tag:fk` `@tag:uk` `@tag:ck` | constraints | [2.2](#zh1-constraints) |
| `@tag:alter` | add / rename / modify / drop column | [2.3](#zh1-alter) |
| `@tag:dml` `@tag:merge` | insert, update, delete, merge | [2.4](#zh1-dml) |
| `@tag:view` | views | [2.5](#zh1-views) |
| `@tag:index` | indexes | [2.6](#zh1-indexes) |
| `@tag:join` `@tag:group-by` `@tag:listagg` | queries | [2.7](#zh1-select) |
| `@tag:analytic` | `OVER (PARTITION BY …)` | [2.8](#zh1-analytic) |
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

Seeing output from `dbms_output.put_line`:

```sql
-- @tag:serveroutput
SET SERVEROUTPUT ON;          -- SQL*Plus / SQL Developer / SQLcl
-- PL/SQL Developer: use a Test Window or the "Output" tab of the SQL window
```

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

```sql
-- @tag:join
SELECT b.nev, t.megnevezes, bt.egysegar
FROM   bolt b
       JOIN bolt_termek bt ON bt.bolt_id = b.id          -- inner
       JOIN termek t       ON t.id = bt.termek_id;

SELECT t.megnevezes, bt.keszlet
FROM   termek t
       LEFT JOIN bolt_termek bt ON bt.termek_id = t.id;  -- keeps products sold nowhere

-- @tag:group-by
SELECT b.nev, COUNT(*) AS termek_db, SUM(bt.keszlet * bt.egysegar) AS keszlet_ertek
FROM   bolt b JOIN bolt_termek bt ON bt.bolt_id = b.id
GROUP BY b.nev
HAVING COUNT(*) > 1
ORDER BY keszlet_ertek DESC;

-- @tag:listagg  concatenate rows into one string, sorted
SELECT LISTAGG(t.megnevezes, ',') WITHIN GROUP (ORDER BY t.megnevezes) AS nevek
FROM   termek t JOIN bolt_termek bt ON bt.termek_id = t.id
WHERE  bt.bolt_id = 12300;                               -- 'Kenyér,Tej'
```

Handy functions: `NVL(x, default)`, `COALESCE(a, b, c)`, `DECODE(x, 1,'a', 2,'b', 'else')`, `CASE WHEN … THEN … ELSE … END`, `UPPER/LOWER/INITCAP`, `SUBSTR(s, pos, len)`, `INSTR`, `LENGTH`, `TRIM`, `LPAD`, `REPLACE`, `ROUND/TRUNC/MOD`, `GREATEST/LEAST`, string concat `||`.

Top-N: `FETCH FIRST 3 ROWS ONLY` (12c+) or `WHERE ROWNUM <= 3` around an ordered subquery.

[↑ back to top](#toc)

<a id="zh1-analytic"></a>
## 2.8 Analytic (window) functions

`PARTITION BY` groups like `GROUP BY` but **does not collapse the rows** — every row stays and gets the group's value next to it.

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

| Function | Meaning |
|---|---|
| `ROW_NUMBER()` | 1,2,3,… no ties |
| `RANK()` | ties share a rank, gaps after (1,1,3) |
| `DENSE_RANK()` | ties share a rank, no gaps (1,1,2) |
| `COUNT/SUM/AVG/MIN/MAX(...) OVER (PARTITION BY …)` | group aggregate on every row |
| `SUM(x) OVER (PARTITION BY g ORDER BY d)` | running total |
| `LAG(x) / LEAD(x) OVER (ORDER BY d)` | previous / next row's value |

```sql
-- @tag:analytic  "latest row per group" pattern
SELECT *
FROM  (SELECT v.*, ROW_NUMBER() OVER (PARTITION BY v.dog_id ORDER BY v.date_of_vacc DESC) AS rn
       FROM   vacc v)
WHERE  rn = 1;
```

You cannot use an analytic function in `WHERE` directly — wrap it in a subquery as above.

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
EXEC some_procedure_without_out_params(1);     -- SQL*Plus shorthand
```

Parameter modes: `IN` (read-only, default), `OUT` (write), `IN OUT` (both). A procedure without parameters is declared and called **without** parentheses.

[↑ back to top](#toc)

<a id="zh2-cursors"></a>
## 3.7 Cursors

```sql
-- @tag:cursor  cursor FOR loop — opens, fetches and closes for you (preferred)
DECLARE
  CURSOR cur_boltok IS
    SELECT b.id, b.nev FROM bolt b ORDER BY b.nev;
BEGIN
  FOR r IN cur_boltok LOOP
    dbms_output.put_line(r.id || ': ' || r.nev);
  END LOOP;
END;
/

-- @tag:cursor  inline query, no declaration at all
BEGIN
  FOR r IN (SELECT megnevezes FROM termek ORDER BY 1) LOOP
    dbms_output.put_line(r.megnevezes);
  END LOOP;
END;
/

-- @tag:cursor-param  parameterised cursor
DECLARE
  CURSOR cur_termek_boltok(cp_termek_id NUMBER) IS
    SELECT b.nev
    FROM   bolt b JOIN bolt_termek bt ON bt.bolt_id = b.id
    WHERE  bt.termek_id = cp_termek_id
    ORDER BY b.nev;
BEGIN
  FOR r IN cur_termek_boltok(9000) LOOP
    dbms_output.put_line(r.nev);
  END LOOP;
END;
/

-- @tag:cursor  manual OPEN / FETCH / CLOSE
DECLARE
  CURSOR cur IS SELECT id, nev FROM bolt;
  v_row cur%ROWTYPE;
BEGIN
  OPEN cur;
  LOOP
    FETCH cur INTO v_row;
    EXIT WHEN cur%NOTFOUND;            -- right after FETCH
    dbms_output.put_line(v_row.nev);
  END LOOP;
  dbms_output.put_line('Sorok: ' || cur%ROWCOUNT);
  CLOSE cur;
EXCEPTION
  WHEN OTHERS THEN
    IF cur%ISOPEN THEN CLOSE cur; END IF;   -- always release it
    RAISE;
END;
/
```

Cursor attributes: `%FOUND`, `%NOTFOUND`, `%ISOPEN`, `%ROWCOUNT`. For implicit DML use the `SQL%` prefix (`SQL%ROWCOUNT`).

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
## 3.9 Collections (short)

```sql
-- @tag:collection  schema-level nested table of objects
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

SELECT * FROM TABLE(get_termekek);          -- query the collection like a table

-- looping a collection
FOR i IN 1 .. v_list.COUNT LOOP
  dbms_output.put_line(v_list(i).megnevezes);
END LOOP;
```

PL/SQL-only variant: `TYPE t_nums IS TABLE OF NUMBER INDEX BY PLS_INTEGER;` (associative array). Methods: `.COUNT`, `.FIRST`, `.LAST`, `.EXTEND`, `.EXISTS(i)`, `.DELETE`.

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

-- @tag:auto-id  (B) sequence as column DEFAULT — Oracle 12c+, no trigger privilege needed
ALTER TABLE brigad MODIFY (brigad_id DEFAULT brigad_seq.NEXTVAL);

-- @tag:auto-id  (C) identity column — 12c+, only when you CREATE the table/column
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
-- FOR UPDATE WAIT 5;       -- waits max 5 seconds, then ORA-30006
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

The SQL text is a string built at run time. **Values go in through bind variables (`:name` + `USING`)**, never through `||` concatenation — that is what "a paramétereket ne közvetlen szövegösszefűzéssel égesd bele" means (SQL injection + hard parsing).

```sql
-- @tag:dynamic-sql  DDL from PL/SQL (DDL is impossible as static SQL)
EXECUTE IMMEDIATE 'DROP USER dog_manager CASCADE';
EXECUTE IMMEDIATE 'CREATE SEQUENCE tmp_seq START WITH 1';

-- @tag:dynamic-sql @tag:bind  single-row query: INTO + USING
EXECUTE IMMEDIATE
  'SELECT COUNT(*) FROM projekt WHERE statusz = :b_statusz AND koltseg > :b_koltseg'
  INTO  v_count
  USING p_statusz, p_min_koltseg;          -- matched by POSITION, not by name

-- @tag:dynamic-sql @tag:bind  DML with binds
EXECUTE IMMEDIATE
  'UPDATE projekt SET statusz = :b1 WHERE projekt_id = :b2'
  USING p_statusz, p_projekt_id;
dbms_output.put_line(SQL%ROWCOUNT || ' sor modosult');
```

Multi-row dynamic query → **ref cursor** with `OPEN … FOR … USING`:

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

Alternative when the result is small: `EXECUTE IMMEDIATE v_sql BULK COLLECT INTO v_list USING …;`

Rules of thumb:

- No `;` at the end of a SQL statement inside the string (`ORA-00911`). A PL/SQL block in a string *does* end with `END;`.
- Quotes inside strings are doubled (`'… = ''LEZART'''`) or use q-quoting: `q'[ … = 'LEZART' ]'`.
- Bind variables can replace **values only**. Table names, column names, `ASC/DESC` cannot be bound — if they must be dynamic, validate against a whitelist (`CASE`) or use `dbms_assert.simple_sql_name(p_name)` before concatenating.
- In a dynamic **SQL** statement each placeholder occurrence needs its own `USING` value, even when the same name repeats.
- A ref cursor can be returned to the caller: `PROCEDURE get_list(p_cur OUT SYS_REFCURSOR)`.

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

Trigger-free alternative (no extra grant): `ALTER TABLE brigad MODIFY (brigad_id DEFAULT brigad_seq.NEXTVAL);` for each table.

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
-- @tag:mock-b  solution 1 — sequence as column DEFAULT (12c+, needs no CREATE TRIGGER)
CREATE SEQUENCE ugyfel_seq   START WITH 500   INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE auto_seq     START WITH 2000  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE munkalap_seq START WITH 70000 INCREMENT BY 1 NOCACHE;

ALTER TABLE ugyfel   MODIFY (ugyfel_id   DEFAULT ugyfel_seq.NEXTVAL);
ALTER TABLE auto     MODIFY (auto_id     DEFAULT auto_seq.NEXTVAL);
ALTER TABLE munkalap MODIFY (munkalap_id DEFAULT munkalap_seq.NEXTVAL);

-- equivalent trigger version (needs GRANT CREATE TRIGGER TO autoszerviz_zh as SYS):
-- CREATE OR REPLACE TRIGGER ugyfel_bi_trg
--   BEFORE INSERT ON ugyfel FOR EACH ROW
-- BEGIN
--   IF :new.ugyfel_id IS NULL THEN :new.ugyfel_id := ugyfel_seq.NEXTVAL; END IF;
-- END;
-- /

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
