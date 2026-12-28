-- Látogatók (elvárt ID-k: 12500..12504)
INSERT INTO latogato (nev, email, telefonszam, tagsag_kod)
VALUES ('Kovács Anna', 'kovacs.anna@mail.hu', '+36301112233', 'V');

INSERT INTO latogato (nev, email, telefonszam, tagsag_kod)
VALUES ('Nagy Péter', 'nagy.peter@mail.hu', '+36204445566', 'N');

INSERT INTO latogato (nev, email, telefonszam, tagsag_kod)
VALUES ('Szabó Eszter', 'szabo.eszter@mail.hu', '+36707778899', 'V');

INSERT INTO latogato (nev, email, telefonszam, tagsag_kod)
VALUES ('Tóth Gábor', 'toth.gabor@mail.hu', '+36309998877', 'N');

INSERT INTO latogato (nev, email, telefonszam, tagsag_kod)
VALUES ('Varga Réka', 'varga.reka@mail.hu', '+36205556677', 'N');

-- Események (elvárt ID-k: 2000..2004)
INSERT INTO esemeny (esemeny_nev, kategoria, helyszin, jegy_ar, szabad_hely, esemeny_datum)
VALUES ('Tavaszi Szimfónia', 'Koncert', 'Kodály Központ', 15000, 10, DATE '2027-05-15');

INSERT INTO esemeny (esemeny_nev, kategoria, helyszin, jegy_ar, szabad_hely, esemeny_datum)
VALUES ('Hamlet', 'Színház', 'Pécsi Nemzeti Színház', 8500, 3, DATE '2027-06-02');

INSERT INTO esemeny (esemeny_nev, kategoria, helyszin, jegy_ar, szabad_hely, esemeny_datum)
VALUES ('Jazz Est', 'Koncert', 'Zsolnay Negyed', 12000, 20, DATE '2027-06-20');

INSERT INTO esemeny (esemeny_nev, kategoria, helyszin, jegy_ar, szabad_hely, esemeny_datum)
VALUES ('Modern Fotóművészet', 'Kiállítás', 'Művészetek Háza', 4500, 50, DATE '2027-07-10');

INSERT INTO esemeny (esemeny_nev, kategoria, helyszin, jegy_ar, szabad_hely, esemeny_datum)
VALUES ('Stand-up Gála', 'Humor', 'Expo Center', 9000, 0, DATE '2027-05-30');

-- Foglalások (elvárt ID-k: 1000..1005)
INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12500, 2000, 2, 30000, 'UJ', DATE '2026-12-01');

INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12500, 2002, 3, 36000, 'FIZETVE', DATE '2026-12-02');

INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12501, 2000, 1, 15000, 'UJ', DATE '2026-12-03');

INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12501, 2001, 2, 17000, 'TOROLT', DATE '2026-12-04');

INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12504, 2001, 4, 34000, 'FIZETVE', DATE '2026-12-05');

INSERT INTO foglalas (latogato_id, esemeny_id, darabszam, vegosszeg, statusz, foglalas_datum)
VALUES (12502, 2004, 4, 36000, 'TOROLT', DATE '2026-12-06');
