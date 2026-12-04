-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 9: Napredni SQL – JOIN, podupiti, CTE, rekurzija i PIVOT
--  Baza: transactional (web-trgovina iz SQL poda)      Alat: pgAdmin → Query Tool
-- =====================================================================================
--
--  KAKO RADITI
--   1. Jednom pokrenite EX_9_priprema.sql (u bazi transactional) – stvara tablice supplier i employee
--      i funkciju provjeri9.
--   2. ▶️ PRIMJER: označite upit mišem i pritisnite F5 (ili ▶ u alatnoj traci). Pogledajte rezultat.
--   3. 🧩 ZADATAK: svoj upit napišite između $$ i $$.
--        – samo rezultat:  označite SAMO retke svog upita (između $$ i $$) → F5
--        – provjera:       označite CIJELI blok od  SELECT provjeri9(  do  $$);  → F5
--      Provjera ispisuje ✅ ili objašnjava što ne valja. Nazivi stupaca (AS) nisu bitni,
--      ali stupci moraju biti točno oni navedeni pod „Stupci”, tim redoslijedom.
--      Kod nekih zadataka između $$ i $$ već je predložak – zamijenite svaki ___ svojim kodom.
--   4. ✏️ PITANJE: odgovor napišite u komentar (redak koji počinje s --).
--   5. Spremite svoj rad: ikona diskete (Save) → EX_9_zadaci_moj_rad.sql
--
--  Ako zapnete, prijeđite na sljedeći zadatak – zadaci ne ovise jedan o drugome.
--
--  TABLICE (baza transactional, shema public)            PK = primarni ključ, FK = strani ključ
--    category       (id_category PK, category_name)
--    product        (id_product PK, category_id FK, sku, product_name, price, active, created_at)
--    customer       (id_customer PK, first_name, last_name, email, phone, address, city, country, created_at, updated_at)
--    customer_order (id_customer_order PK, customer_id FK, order_date, status)
--                    status: created, paid, shipped, delivered, cancelled, returned
--    order_item     (id_order_item PK, customer_order_id FK, product_id FK, quantity, unit_price)
--    payment        (id_payment PK, customer_order_id FK, payment_date, payment_method, amount, status)
--                    payment_method: Credit Card, PayPal, Bank Transfer   status: success, failed, refunded
--    shipment       (id_shipment PK, customer_order_id FK, shipment_date, delivery_date, carrier, tracking_number, status)
--  NOVO na ovoj vježbi (stvara ih EX_9_priprema.sql):
--    supplier       (id_supplier PK, supplier_name, city, country, category_id FK → category)
--    employee       (id_employee PK, first_name, last_name, job_title, department, manager_id FK → employee, hire_date, salary)
--                    department: Management, Sales, Logistics, IT;  manager_id = id_employee nadređenog (direktorica: NULL)
-- =====================================================================================



-- #####################################################################################
-- 0. Priprema – nove tablice i funkcija provjeri9   (≈ 5 min)
-- #####################################################################################
--   • EX_9_priprema.sql (pokrenut jednom) stvara tablice supplier i employee i funkciju provjeri9.
--   • Ostale tablice (customer, customer_order, product …) iste su kao na vježbi 6.

-- ▶️ PRIMJER 0.a  Nova tablica: dobavljači
SELECT *
FROM supplier;

-- ▶️ PRIMJER 0.b  Nova tablica: zaposlenici (manager_id = id_employee nadređenog)
SELECT *
FROM employee;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 0
--    Probni zadatak: rješenje je već upisano. Označite cijeli blok (od SELECT provjeri9 do $$);) i pritisnite F5.
--    Ako piše ✅, sve radi.
--    Stupci: broj_dobavljaca, broj_zaposlenika
SELECT provjeri9('0', $$
SELECT (SELECT count(*) FROM supplier) AS broj_dobavljaca,
       (SELECT count(*) FROM employee) AS broj_zaposlenika
$$);


-- #####################################################################################
-- 1. JOIN: INNER i LEFT (ponavljanje), RIGHT, FULL i self-join   (≈ 12 min)
-- #####################################################################################
--   • INNER JOIN – samo retci s parom;  LEFT JOIN – svi iz lijeve;  RIGHT JOIN – svi iz desne;
--   • FULL JOIN – svi retci iz obje tablice; gdje para nema, stupci druge tablice su NULL
--   • uvjet spajanja: strani ključ = primarni ključ, npr. ON s.category_id = c.id_category
--   • LEFT JOIN + WHERE desna.kljuc IS NULL = retci BEZ para (anti join)
--   • A RIGHT JOIN B daje isto što i B LEFT JOIN A – u praksi gotovo uvijek pišemo LEFT JOIN
--   • self-join: tablica spojena sama sa sobom, s dva aliasa (employee e = zaposlenik, employee m = nadređeni)

-- ▶️ PRIMJER 1.a  Ponavljanje – INNER JOIN: proizvodi s nazivom kategorije
SELECT p.product_name, c.category_name
FROM product p
JOIN category c ON p.category_id = c.id_category;

-- ▶️ PRIMJER 1.b  Ponavljanje – LEFT JOIN + IS NULL (anti join): kupci bez narudžbi
SELECT c.id_customer, c.first_name, c.last_name
FROM customer c
LEFT JOIN customer_order o ON o.customer_id = c.id_customer
WHERE o.id_customer_order IS NULL;

-- ▶️ PRIMJER 1.c  RIGHT JOIN: broj narudžbi svakog kupca – i kupci bez narudžbi (0)
SELECT c.id_customer, c.first_name, c.last_name,
       count(o.id_customer_order) AS broj_narudzbi
FROM customer_order o
RIGHT JOIN customer c ON o.customer_id = c.id_customer
GROUP BY c.id_customer, c.first_name, c.last_name
ORDER BY broj_narudzbi;

-- ▶️ PRIMJER 1.d  FULL JOIN: sve kategorije i svi dobavljači – i oni bez para
SELECT c.category_name, s.supplier_name
FROM category c
FULL JOIN supplier s ON s.category_id = c.id_category
ORDER BY c.category_name;

-- ▶️ PRIMJER 1.e  Self-join: svaki zaposlenik i njegov nadređeni (LEFT JOIN da ostane i direktorica)
SELECT e.first_name, e.last_name, e.job_title,
       m.first_name AS nadredeni_ime,
       m.last_name  AS nadredeni_prezime
FROM employee e
LEFT JOIN employee m ON e.manager_id = m.id_employee;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.1
--    INNER JOIN: prikažite dobavljače i naziv kategorije koju isporučuju (samo dobavljače koji imaju kategoriju).
--    Stupci: supplier_name, city, category_name
SELECT provjeri9('1.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.2
--    LEFT JOIN: prikažite SVE dobavljače s nazivom kategorije – i dobavljača kojemu kategorija još nije dodijeljena.
--    Stupci: supplier_name, city, category_name
SELECT provjeri9('1.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Koliko redaka vraća 1.1, a koliko 1.2 i zašto? Napišite 1.2 s RIGHT JOIN – koju tablicu sada pišete iza FROM?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.3
--    Prikažite kategorije za koje nemamo nijednog dobavljača.
--    Stupci: category_name
--    Savjet: LEFT JOIN od category prema supplier, pa zadržite retke bez para (anti join, kao primjer 1.b).
SELECT provjeri9('1.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.4
--    Pomoću FULL JOIN prikažite samo retke BEZ para: kategorije bez dobavljača i dobavljače bez kategorije.
--    Stupci: category_name, supplier_name
--    Savjet: Krenite od primjera 1.d i dodajte WHERE s dva uvjeta IS NULL povezana s OR.
SELECT provjeri9('1.4', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 2. Skupovni operatori (ponavljanje) i apsolutna razlika   (≈ 8 min)
-- #####################################################################################
--   • UNION – bez duplikata;  UNION ALL – s duplikatima;  INTERSECT – u oba upita;  EXCEPT – u prvom, a ne u drugom
--   • oba upita: isti broj stupaca i slični tipovi; ORDER BY pišemo samo jednom, na kraju
--   • apsolutna razlika = retci koji su samo u jednom od dva upita:  (A EXCEPT B) UNION (B EXCEPT A)
--   • gradovi kupaca upisani su neuredno (' Zagreb', 'ZAGREB', 'zagreb') – očistite ih s initcap(trim(city))

-- ▶️ PRIMJER 2.a  UNION bez čišćenja – pogledajte Zagreb, Rijeku i Pulu
SELECT city FROM customer
UNION
SELECT city FROM supplier
ORDER BY city;

-- ▶️ PRIMJER 2.b  UNION s očišćenim gradovima kupaca
SELECT initcap(trim(city)) AS grad FROM customer
UNION
SELECT city FROM supplier
ORDER BY grad;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.1
--    Pomoću INTERSECT prikažite gradove u kojima imamo i kupce i dobavljače.
--    Stupci: grad
SELECT provjeri9('2.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: U primjeru 2.b zamijenite UNION s UNION ALL. Koliko je sada redaka i zašto?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.2
--    Pomoću EXCEPT prikažite gradove dobavljača u kojima nemamo nijednog kupca.
--    Stupci: grad
--    Savjet: Pazite na redoslijed upita: EXCEPT vraća ono što je u PRVOM upitu, a nema ga u drugom.
SELECT provjeri9('2.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.3
--    Apsolutna razlika: prikažite gradove koji se pojavljuju SAMO kod kupaca ili SAMO kod dobavljača (ne kod oboje).
--    Stupci: grad
--    Savjet: (A EXCEPT B) UNION (B EXCEPT A) – svaki EXCEPT stavite u zagrade.
SELECT provjeri9('2.3', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Pokrenite svoje rješenje bez initcap(trim(...)). Koliko redaka dobijete i zašto?
-- Odgovor: 


-- #####################################################################################
-- 3. Podupiti: IN (ponavljanje), korelirani podupit i EXISTS   (≈ 14 min)
-- #####################################################################################
--   • podupit može biti u WHERE (filtar), u FROM (izvor podataka – mora imati alias) i u SELECT (jedna vrijednost po retku)
--   • x IN (podupit) – je li x u popisu koji vrati podupit;  podupit s usporedbom (=, >) mora vratiti JEDNU vrijednost
--   • običan (nekorelirani) podupit ne ovisi o vanjskom upitu – izvrši se jednom
--   • korelirani podupit koristi stupac vanjskog upita (npr. e.department) – izvršava se za SVAKI redak vanjskog upita
--   • EXISTS (podupit) je istinit ako podupit vrati barem jedan redak;  NOT EXISTS – ako ne vrati nijedan
--   • IN uspoređuje vrijednost s POPISOM;  EXISTS samo pita „postoji li redak?” (zato se piše SELECT 1)
--   • OPASNOSTI IN: NOT IN vraća 0 redaka ako podupit vrati NULL;  krivi naziv stupca u podupitu tiho uzme stupac vanjskog upita
--   • za „nema …” radije NOT EXISTS ili LEFT JOIN … IS NULL

-- ▶️ PRIMJER 3.a  Ponavljanje – IN s podupitom: kupci s barem jednom vraćenom narudžbom
SELECT first_name, last_name
FROM customer
WHERE id_customer IN (SELECT customer_id
                      FROM customer_order
                      WHERE status = 'returned');

-- ▶️ PRIMJER 3.b  Nekorelirani: zaposlenici s plaćom većom od prosjeka SVIH zaposlenika
SELECT first_name, last_name, department, salary
FROM employee
WHERE salary > (SELECT avg(salary) FROM employee);

-- ▶️ PRIMJER 3.c  Korelirani: zaposlenici s plaćom većom od prosjeka SVOG odjela
SELECT e.first_name, e.last_name, e.department, e.salary
FROM employee e
WHERE e.salary > (SELECT avg(e2.salary)
                  FROM employee e2
                  WHERE e2.department = e.department);   -- veza s vanjskim upitom

-- ▶️ PRIMJER 3.d  EXISTS: kategorije koje imaju barem jednog dobavljača (isto bi dalo IN)
SELECT c.category_name
FROM category c
WHERE EXISTS (SELECT 1
              FROM supplier s
              WHERE s.category_id = c.id_category);

-- ▶️ PRIMJER 3.e  OPASNOST 1 – NOT IN i NULL: kategorije BEZ dobavljača … vraća 0 redaka! (supplier.category_id sadrži NULL)
SELECT c.category_name
FROM category c
WHERE c.id_category NOT IN (SELECT category_id FROM supplier);

-- ispravno: NOT EXISTS (3 retka)
SELECT c.category_name
FROM category c
WHERE NOT EXISTS (SELECT 1
                  FROM supplier s
                  WHERE s.category_id = c.id_category);

-- ▶️ PRIMJER 3.f  OPASNOST 2 – krivi naziv stupca: supplier NEMA stupac id_category, pa baza uzme c.id_category iz vanjskog upita
--    → uvjet je uvijek istinit i vraća SVE kategorije, bez greške
SELECT c.category_name
FROM category c
WHERE c.id_category IN (SELECT id_category FROM supplier);   -- 10 umjesto 7 redaka!

-- ▶️ PRIMJER 3.g  Podupit u FROM: prvo iznos svake narudžbe, zatim prosjek tih iznosa
SELECT round(avg(n.iznos), 2) AS prosjecna_vrijednost_narudzbe
FROM (SELECT customer_order_id, sum(quantity * unit_price) AS iznos
      FROM order_item
      GROUP BY customer_order_id) AS n;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.1
--    Pomoću IN i podupita prikažite proizvode iz kategorija koje isporučuje neki dobavljač iz Zagreba.
--    Stupci: product_name, price
--    Savjet: Podupit vraća popis category_id-eva dobavljača iz Zagreba; vanjski upit zadrži proizvode čija je kategorija u tom popisu.
SELECT provjeri9('3.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.2
--    Kojem je kupcu naplaćena najveća pojedinačna uplata (payment.amount)? Prikažite ime i prezime kupca i iznos.
--    Stupci: first_name, last_name, amount
--    Savjet: payment → customer_order → customer; u WHERE usporedite amount s podupitom koji vraća max(amount).
SELECT provjeri9('3.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.3
--    Pomoću EXISTS prikažite kupce koji imaju barem jednu otkazanu narudžbu (status 'cancelled').
--    Stupci: id_customer, first_name, last_name
SELECT provjeri9('3.3', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Napišite isti upit s IN. Po čemu se IN i EXISTS razlikuju? Zašto je za „kupci BEZ otkazane narudžbe” sigurnije NOT EXISTS nego NOT IN?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.4
--    Pomoću koreliranog podupita u WHERE prikažite kupce koji imaju više od 10 narudžbi.
--    Stupci: first_name, last_name
--    Savjet: Podupit broji narudžbe (count(*)) u kojima je o.customer_id jednak c.id_customer iz vanjskog upita.
SELECT provjeri9('3.4', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Što podupit u 3.4 čini koreliranim? Koliko bi se puta (logički) izvršio?
-- Odgovor: 


-- #####################################################################################
-- 4. CTE (WITH)   (≈ 10 min)
-- #####################################################################################
--   • WITH naziv AS (upit) SELECT … FROM naziv  – CTE je imenovani podupit: „privremena tablica” koja postoji samo za taj upit
--   • više CTE-ova odvajamo zarezom:  WITH a AS (…), b AS (…) SELECT …
--   • upit se čita odozgo prema dolje, korak po korak; isti CTE možemo koristiti više puta u istom upitu

-- ▶️ PRIMJER 4.a  CTE: iznos svake narudžbe – koliko je narudžbi iznad prosjeka?
WITH iznos_narudzbe AS (
    SELECT customer_order_id, sum(quantity * unit_price) AS iznos
    FROM order_item
    GROUP BY customer_order_id
)
SELECT count(*) AS broj_narudzbi_iznad_prosjeka
FROM iznos_narudzbe
WHERE iznos > (SELECT avg(iznos) FROM iznos_narudzbe);

-- ▶️ PRIMJER 4.b  Primjer 3.c napisan s CTE-om (prosjek svakog odjela izračunamo jednom)
WITH prosjek_odjela AS (
    SELECT department, avg(salary) AS prosjek
    FROM employee
    GROUP BY department
)
SELECT e.first_name, e.last_name, e.department, e.salary,
       round(p.prosjek, 2) AS prosjek_odjela
FROM employee e
JOIN prosjek_odjela p ON p.department = e.department
WHERE e.salary > p.prosjek;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.1
--    Pomoću CTE-a potrosnja (customer_id i ukupno = zbroj quantity * unit_price na ISPORUČENIM narudžbama, status 'delivered')
--    prikažite kupce koji su potrošili više od 10 000 €, od najvećeg iznosa prema manjem.
--    Stupci: first_name, last_name, ukupno
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri9('4.1', $$
WITH potrosnja AS (
    SELECT o.customer_id, ___ AS ukupno
    FROM customer_order o
    JOIN order_item oi ON ___
    WHERE ___
    GROUP BY ___
)
SELECT c.first_name, c.last_name, p.ukupno
FROM potrosnja p
JOIN customer c ON ___
WHERE ___
ORDER BY ___
$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.2
--    Za svaku godinu prikažite broj narudžbi i prosječnu vrijednost narudžbe (zaokruženo na 2 decimale), sortirano po godini.
--    Stupci: godina, broj_narudzbi, prosjecna_vrijednost
--    Savjet: Iskoristite CTE iznos_narudzbe iz primjera 4.a i spojite ga s customer_order (zbog datuma). Godina: EXTRACT(YEAR FROM o.order_date).
SELECT provjeri9('4.2', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 5. Rekurzivni CTE: hijerarhija zaposlenika   (≈ 12 min)
-- #####################################################################################
--   • WITH RECURSIVE naziv AS ( sidro  UNION ALL  rekurzivni dio )  SELECT … FROM naziv
--   • sidro (početni upit) izvrši se jednom – npr. izravni podređeni ili direktorica
--   • rekurzivni dio spaja tablicu s CTE-om (JOIN naziv …) i ponavlja se sve dok ne vrati 0 novih redaka
--   • u PostgreSQL-u je ključna riječ RECURSIVE obavezna;  rekurzija mora završiti (uvjet u WHERE ili hijerarhija bez petlji)

-- ▶️ PRIMJER 5.a  Najjednostavniji rekurzivni CTE: brojevi od 1 do 5
WITH RECURSIVE brojevi AS (
    SELECT 1 AS n                -- sidro
    UNION ALL
    SELECT n + 1                 -- rekurzivni dio
    FROM brojevi
    WHERE n < 5                  -- uvjet zaustavljanja
)
SELECT n FROM brojevi;

-- ▶️ PRIMJER 5.b  Svi podređeni Petre Jurić (id 3) – izravni i neizravni, s razinom
WITH RECURSIVE podredeni AS (
    SELECT id_employee, first_name, last_name, 1 AS razina
    FROM employee
    WHERE manager_id = 3                               -- sidro: izravni podređeni
    UNION ALL
    SELECT e.id_employee, e.first_name, e.last_name, p.razina + 1
    FROM employee e
    JOIN podredeni p ON e.manager_id = p.id_employee   -- podređeni već pronađenih
)
SELECT * FROM podredeni;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.1
--    Koliko ukupno podređenih (izravnih i neizravnih) ima Marko Babić (id_employee = 2)? Rezultat je jedan broj.
--    Stupci: broj_podredenih
--    Savjet: Prilagodite primjer 5.b, a u glavnom upitu umjesto SELECT * napišite SELECT count(*).
SELECT provjeri9('5.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Što javi PostgreSQL ako izostavite riječ RECURSIVE? A što bi se dogodilo u primjeru 5.a bez WHERE n < 5? (to nemojte pokretati)
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.2
--    Prikažite cijelu hijerarhiju od direktorice prema dolje: za svakog zaposlenika razinu (direktorica = 1), ime i prezime.
--    Sortirajte po razini, a unutar razine po prezimenu.
--    Stupci: razina, first_name, last_name
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri9('5.2', $$
WITH RECURSIVE hijerarhija AS (
    SELECT id_employee, first_name, last_name, 1 AS razina
    FROM employee
    WHERE ___                                -- sidro: direktorica (nema nadređenog)
    UNION ALL
    SELECT e.id_employee, e.first_name, e.last_name, ___
    FROM employee e
    JOIN hijerarhija h ON ___
)
SELECT razina, first_name, last_name
FROM hijerarhija
ORDER BY ___
$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.3
--    Prikažite lanac nadređenih PREMA GORE za Miu Lovrić (id_employee = 15): nju, njezinog nadređenog, njegovog nadređenog … sve do direktorice.
--    Stupci: first_name, last_name, job_title
--    Savjet: Sidro je sama Mia. U rekurzivnom dijelu uvjet spajanja je obrnut: tražimo zaposlenika čiji je id_employee jednak manager_id-u već pronađenog (e.id_employee = l.manager_id). Zato CTE mora sadržavati i stupac manager_id.
SELECT provjeri9('5.3', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 6. PIVOT: retci u stupce   (≈ 8 min)
-- #####################################################################################
--   • PIVOT – vrijednosti iz jednog stupca postaju zasebni stupci (npr. godine 2024, 2025, 2026)
--   • uvjetna agregacija:  sum(iznos) FILTER (WHERE godina = 2024)  – u drugim bazama:  sum(CASE WHEN godina = 2024 THEN iznos END)
--   • PostgreSQL ima i crosstab(izvorni_upit, upit_kategorija) iz proširenja tablefunc (uključila ga je priprema)
--   • izvorni upit vraća 3 stupca: redak, kategorija (budući stupac), vrijednost – sortiran po 1. i 2. stupcu (ORDER BY 1, 2)
--   • iza crosstab(…) obavezno  AS ct(…)  s nazivima i tipovima SVIH stupaca rezultata
--   • tekst upita unutar crosstab pišemo između $src$ i $src$ (to su navodnici koji se ne sudaraju s $$ oko vašeg rješenja)

-- ▶️ PRIMJER 6.a  Broj uplata po metodi plaćanja (retci) i statusu (stupci) – uvjetna agregacija
SELECT payment_method,
       count(*) FILTER (WHERE status = 'success')  AS success,
       count(*) FILTER (WHERE status = 'failed')   AS failed,
       count(*) FILTER (WHERE status = 'refunded') AS refunded
FROM payment
GROUP BY payment_method
ORDER BY payment_method;

-- ▶️ PRIMJER 6.b  Isto pomoću crosstab
SELECT *
FROM crosstab(
    $src$ SELECT payment_method, status, count(*)
          FROM payment
          GROUP BY payment_method, status
          ORDER BY 1, 2 $src$,
    $cat$ VALUES ('success'), ('failed'), ('refunded') $cat$
) AS ct(payment_method varchar, success bigint, failed bigint, refunded bigint);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.1
--    Prikažite prihod (quantity * unit_price) ISPORUČENIH narudžbi (status 'delivered') po kategoriji (retci) i godini (stupci 2024, 2025 i 2026).
--    Sortirajte po nazivu kategorije.
--    Stupci: category_name, g2024, g2025, g2026
--    Savjet: Spojite order_item, customer_order, product i category (kao 5.3 na vježbi 6), a za svaku godinu napišite jedan sum(...) FILTER (WHERE EXTRACT(YEAR FROM o.order_date) = …).
SELECT provjeri9('6.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.2
--    Pomoću crosstab prikažite broj narudžbi po statusu (retci) i godini narudžbe (stupci 2024, 2025 i 2026).
--    Stupci: status, g2024, g2025, g2026
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri9('6.2', $$
SELECT *
FROM crosstab(
    $src$ SELECT status, EXTRACT(YEAR FROM order_date)::int, ___
          FROM customer_order
          GROUP BY ___
          ORDER BY 1, 2 $src$,
    $cat$ VALUES (2024), (2025), (2026) $cat$
) AS ct(status varchar, g2024 bigint, ___, ___)
$$);
-- ✏️ PITANJE: Neke ćelije u rezultatu su prazne (NULL). Usporedite primjere 6.a i 6.b: zašto FILTER daje 0, a crosstab NULL?
-- Odgovor: 


-- #####################################################################################
-- 7. ⭐ Dodatni zadaci (nisu obavezni – za brže ili doma)
-- #####################################################################################
--   • Kombinirate sve iz cjelina 1–6. Provjera radi isto kao do sada.

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.1
--    ⭐ Self-join: prikažite zaposlenike koji imaju veću plaću od svog nadređenog.
--    Stupci: first_name, last_name, salary, placa_nadredenog
SELECT provjeri9('7.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.2
--    ⭐ Prikažite dobavljače iz gradova u kojima imamo više od 5 kupaca (grad kupca očistite s initcap(trim(city))).
--    Stupci: supplier_name, city
--    Savjet: IN s podupitom koji grupira kupce po očišćenom gradu i zadržava grupe s HAVING.
SELECT provjeri9('7.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.3
--    ⭐ Za svaki grad (iz bilo koje od dvije tablice) prikažite broj kupaca i broj dobavljača; gdje ih nema, upišite 0. Sortirajte po gradu.
--    Stupci: grad, broj_kupaca, broj_dobavljaca
--    Savjet: Dva CTE-a (kupci po gradu, dobavljači po gradu) spojena s FULL JOIN; coalesce(a, b) vraća prvu vrijednost koja nije NULL.
SELECT provjeri9('7.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.4
--    ⭐ Za svaku godinu prikažite mjesec s najvećim prihodom isporučenih narudžbi (status 'delivered') i taj prihod. Sortirajte po godini.
--    Stupci: godina, mjesec, prihod
--    Savjet: CTE s prihodom po godini i mjesecu, pa korelirani podupit kao u primjeru 3.c (najveći prihod u istoj godini).
SELECT provjeri9('7.4', $$

    -- ovdje napišite svoj upit

$$);


-- Kraj. Spremite svoj rad (Save) i zatvorite Query Tool.
