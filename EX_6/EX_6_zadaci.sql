-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 6: Osnove SQL-a u PostgreSQL-u
--  Baza: transactional (web-trgovina iz SQL poda)      Alat: pgAdmin → Query Tool
-- =====================================================================================
--
--  KAKO RADITI
--   1. Jednom pokrenite EX_6_priprema.sql (u bazi transactional) – stvara funkciju provjeri.
--   2. ▶️ PRIMJER: označite upit mišem i pritisnite F5 (ili ▶ u alatnoj traci). Pogledajte rezultat.
--   3. 🧩 ZADATAK: svoj upit napišite između $$ i $$.
--        – samo rezultat:  označite SAMO retke svog upita (između $$ i $$) → F5
--        – provjera:       označite CIJELI blok od  SELECT provjeri(  do  $$);  → F5
--      Provjera ispisuje ✅ ili objašnjava što ne valja. Nazivi stupaca (AS) nisu bitni,
--      ali stupci moraju biti točno oni navedeni pod „Stupci”, tim redoslijedom.
--   4. ✏️ PITANJE: odgovor napišite u komentar (redak koji počinje s --).
--   5. Spremite svoj rad: ikona diskete (Save) → EX_6_zadaci_moj_rad.sql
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
--                    status: in_transit, delivered, returned
-- =====================================================================================



-- #####################################################################################
-- 0. Priprema – provjera veze i funkcije provjeri   (≈ 5 min)
-- #####################################################################################
--   • Baza: transactional. Funkcija provjeri nastaje kad pokrenete EX_6_priprema.sql (samo jednom).

-- ▶️ PRIMJER 0.a  Koliko kupaca ima naša trgovina?
SELECT count(*) AS broj_kupaca
FROM customer;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 0
--    Probni zadatak: rješenje je već upisano. Označite cijeli blok (od SELECT provjeri do $$);) i pritisnite F5.
--    Ako piše ✅, sve radi.
--    Stupci: broj_kupaca
SELECT provjeri('0', $$
SELECT count(*) AS broj_kupaca
FROM customer
$$);


-- #####################################################################################
-- 1. SELECT, alias (AS) i DISTINCT   (≈ 8 min)
-- #####################################################################################
--   • SELECT stupci FROM tablica;   * = svi stupci
--   • AS daje stupcu novi naziv u rezultatu (alias)
--   • DISTINCT uklanja retke koji se ponavljaju

-- ▶️ PRIMJER 1.a  Ime, prezime i grad svih kupaca
SELECT first_name, last_name, city
FROM customer;

-- ▶️ PRIMJER 1.b  Isto, s hrvatskim nazivima stupaca (alias)
SELECT first_name AS ime,
       last_name  AS prezime,
       city       AS grad
FROM customer;

-- ▶️ PRIMJER 1.c  U kojim se sve državama nalaze naši kupci? Svaka država samo jednom.
SELECT DISTINCT country
FROM customer;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.1
--    Prikažite naziv i cijenu svih proizvoda. Stupce u rezultatu nazovite naziv i cijena.
--    Stupci: naziv, cijena  (tablica product, stupci product_name, price)
SELECT provjeri('1.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.2
--    Koje se sve metode plaćanja pojavljuju u tablici payment? Svaku prikažite samo jednom.
--    Stupci: payment_method
SELECT provjeri('1.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.3
--    Koje se sve kombinacije prijevoznika i statusa pošiljke pojavljuju u tablici shipment?
--    Stupci: carrier, status
--    Savjet: DISTINCT vrijedi za cijeli redak, tj. za kombinaciju svih navedenih stupaca.
SELECT provjeri('1.3', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 2. WHERE, AND / OR / NOT i NULL   (≈ 10 min)
-- #####################################################################################
--   • WHERE uvjet  – zadržava samo retke za koje je uvjet istinit
--   • operatori: =  <>  <  >  <=  >=   tekst i datumi pišu se u jednostrukim navodnicima: 'Zagreb'
--   • prioritet: NOT, pa AND, pa OR – koristite zagrade
--   • NULL (nema vrijednosti) provjerava se s IS NULL / IS NOT NULL, nikad s = NULL

-- ▶️ PRIMJER 2.a  Proizvodi skuplji od 1000 €
SELECT product_name, price
FROM product
WHERE price > 1000;

-- ▶️ PRIMJER 2.b  Kupci iz Hrvatske koji žive u Splitu ili Rijeci (zagrade su važne!)
SELECT first_name, last_name, city
FROM customer
WHERE country = 'Croatia'
  AND (city = 'Split' OR city = 'Rijeka');

-- ▶️ PRIMJER 2.c  Kupci bez e-mail adrese (naručivali telefonom)
SELECT first_name, last_name, phone
FROM customer
WHERE email IS NULL;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.1
--    Prikažite aktivne proizvode (active = true) koji su skuplji od 500 €.
--    Stupci: product_name, price
SELECT provjeri('2.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.2
--    Prikažite narudžbe koje su otkazane ('cancelled') ili vraćene ('returned').
--    Stupci: id_customer_order, order_date, status
SELECT provjeri('2.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.3
--    Prikažite kupce koji nemaju upisan broj telefona.
--    Stupci: first_name, last_name, email
--    Savjet: Probajte i WHERE phone = NULL – što dobijete i zašto?
SELECT provjeri('2.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.4
--    Prikažite pošiljke koje još nisu dostavljene (nemaju datum dostave – delivery_date).
--    Stupci: id_shipment, customer_order_id, carrier, shipment_date
SELECT provjeri('2.4', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 3. LIKE, IN, BETWEEN, ORDER BY i LIMIT   (≈ 12 min)
-- #####################################################################################
--   • LIKE: % = bilo koliko znakova, _ = točno jedan znak (ILIKE = isto, ali ne razlikuje velika i mala slova)
--   • IN (a, b, c) = kraći zapis za više OR uvjeta;  BETWEEN a AND b uključuje obje granice
--   • datumi: za cijeli mjesec koristite  >= prvi dan  AND  < prvi dan idućeg mjeseca
--   • ORDER BY stupac [ASC | DESC];  LIMIT n = samo prvih n redaka

-- ▶️ PRIMJER 3.a  Svi Apple proizvodi
SELECT product_name, price
FROM product
WHERE product_name LIKE 'Apple%';

-- ▶️ PRIMJER 3.b  Kupci iz Splita, Rijeke ili Zadra
SELECT first_name, last_name, city
FROM customer
WHERE city IN ('Split', 'Rijeka', 'Zadar');

-- ▶️ PRIMJER 3.c  Proizvodi s cijenom od 100 do 150 €, od najjeftinijeg
SELECT product_name, price
FROM product
WHERE price BETWEEN 100 AND 150
ORDER BY price;

-- ▶️ PRIMJER 3.d  Narudžbe iz rujna 2024. (pazite na granicu: BETWEEN '2024-09-01' AND '2024-09-30' propušta 30. 9. nakon ponoći!)
SELECT id_customer_order, order_date
FROM customer_order
WHERE order_date >= '2024-09-01'
  AND order_date <  '2024-10-01'
ORDER BY order_date;

-- ▶️ PRIMJER 3.e  Tri najskuplja proizvoda
SELECT product_name, price
FROM product
ORDER BY price DESC
LIMIT 3;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.1
--    Prikažite sve proizvode čiji naziv počinje sa Samsung, od najskupljeg prema najjeftinijem.
--    Stupci: product_name, price
SELECT provjeri('3.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.2
--    Prikažite kupce iz Ljubljane, Graza ili Münchena. Koristite IN.
--    Stupci: first_name, last_name, city
SELECT provjeri('3.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Pokrenite i  SELECT city FROM customer WHERE city ILIKE '%münchen%';  Jesu li u 3.2 obuhvaćeni svi kupci iz Münchena? Zašto?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.3
--    Prikažite narudžbe iz prosinca 2025., od najstarije prema najnovijoj.
--    Stupci: id_customer_order, order_date
SELECT provjeri('3.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.4
--    Prikažite pet najjeftinijih proizvoda.
--    Stupci: product_name, price
SELECT provjeri('3.4', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 4. Agregatne funkcije, GROUP BY i HAVING   (≈ 14 min)
-- #####################################################################################
--   • COUNT, SUM, AVG, MIN, MAX – od više redaka naprave jednu vrijednost
--   • COUNT(*) broji retke, COUNT(stupac) broji samo retke u kojima stupac NIJE NULL
--   • GROUP BY – jedna grupa = jedan redak rezultata; u SELECT smiju samo stupci iz GROUP BY i agregati
--   • WHERE filtrira retke PRIJE grupiranja, HAVING filtrira grupe NAKON grupiranja
--   • ROUND(x, 2) zaokružuje na 2 decimale;  EXTRACT(YEAR FROM datum) vraća godinu

-- ▶️ PRIMJER 4.a  Broj proizvoda, najniža, najviša i prosječna cijena
SELECT count(*)             AS broj_proizvoda,
       min(price)           AS najniza,
       max(price)           AS najvisa,
       round(avg(price), 2) AS prosjek
FROM product;

-- ▶️ PRIMJER 4.b  Broj narudžbi po statusu
SELECT status, count(*) AS broj_narudzbi
FROM customer_order
GROUP BY status
ORDER BY broj_narudzbi DESC;

-- ▶️ PRIMJER 4.c  Prijevoznici s više od 100 pošiljaka (HAVING)
SELECT carrier, count(*) AS broj_posiljaka
FROM shipment
GROUP BY carrier
HAVING count(*) > 100;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.1
--    Koliko kupaca ima upisanu e-mail adresu? Rezultat je jedan broj.
--    Stupci: broj_kupaca_s_emailom
--    Savjet: Usporedite count(*) i count(email).
SELECT provjeri('4.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.2
--    Za uspješne uplate (status = 'success') prikažite po metodi plaćanja broj uplata i ukupni iznos.
--    Stupci: payment_method, broj_uplata, ukupni_iznos
SELECT provjeri('4.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.3
--    Koliko kupaca imamo u svakoj državi? Sortirajte od države s najviše kupaca.
--    Stupci: country, broj_kupaca
SELECT provjeri('4.3', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Pogledajte nazive država. Što ne valja s podacima i kako bi to utjecalo na izvještaj po državama?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.4
--    Prikažite kupce (customer_id) koji imaju više od 10 narudžbi i broj njihovih narudžbi.
--    Stupci: customer_id, broj_narudzbi
SELECT provjeri('4.4', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.5
--    Koliko je narudžbi bilo u svakoj godini? Sortirajte po godini.
--    Stupci: godina, broj_narudzbi
--    Savjet: Godinu dobijete s EXTRACT(YEAR FROM order_date); isti izraz stavite i u GROUP BY.
SELECT provjeri('4.5', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 5. Spajanje tablica (JOIN)   (≈ 14 min)
-- #####################################################################################
--   • INNER JOIN – samo retci koji imaju par u obje tablice
--   • LEFT JOIN – svi retci lijeve tablice; gdje para nema, stupci desne tablice su NULL
--   • uvjet spajanja: strani ključ = primarni ključ, npr. ON o.customer_id = c.id_customer
--   • alias tablice (customer c) skraćuje pisanje: c.first_name
--   • LEFT JOIN + WHERE desna.kljuc IS NULL = retci BEZ para (anti join)

-- ▶️ PRIMJER 5.a  Narudžbe s imenom i prezimenom kupca
SELECT o.id_customer_order, o.order_date, c.first_name, c.last_name
FROM customer_order o
JOIN customer c ON o.customer_id = c.id_customer;

-- ▶️ PRIMJER 5.b  Stavke narudžbe br. 1 s nazivom proizvoda i iznosom stavke
SELECT p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS iznos
FROM order_item oi
JOIN product p ON oi.product_id = p.id_product
WHERE oi.customer_order_id = 1;

-- ▶️ PRIMJER 5.c  Koliko je puta prodan svaki proizvod – i oni nikad prodani (LEFT JOIN)
SELECT p.product_name, count(oi.id_order_item) AS broj_prodaja
FROM product p
LEFT JOIN order_item oi ON oi.product_id = p.id_product
GROUP BY p.product_name
ORDER BY broj_prodaja;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.1
--    Za svaki proizvod prikažite njegov naziv i naziv kategorije kojoj pripada.
--    Stupci: product_name, category_name
SELECT provjeri('5.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.2
--    Prikažite prosječnu cijenu proizvoda po nazivu kategorije, zaokruženo na 2 decimale, od najveće prema najmanjoj.
--    Stupci: category_name, prosjecna_cijena
SELECT provjeri('5.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.3
--    Koliki je ukupni prihod (quantity * unit_price) po kategoriji? Sortirajte od najvećeg prihoda.
--    Potrebne su tri tablice: order_item → product → category.
--    Stupci: category_name, prihod
SELECT provjeri('5.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.4
--    Prikažite kupce koji još nikad nisu naručili.
--    Stupci: id_customer, first_name, last_name
--    Savjet: LEFT JOIN od customer prema customer_order, pa zadržite retke u kojima narudžba IS NULL.
SELECT provjeri('5.4', $$

    -- ovdje napišite svoj upit

$$);


-- #####################################################################################
-- 6. Podupiti i skupovni operatori (UNION, INTERSECT, EXCEPT)   (≈ 10 min)
-- #####################################################################################
--   • podupit = SELECT unutar drugog upita, u zagradama
--   • WHERE price > (SELECT avg(price) FROM product)  – podupit vraća jednu vrijednost
--   • WHERE id IN (SELECT ...)  – podupit vraća popis vrijednosti
--   • UNION (bez duplikata), UNION ALL (s duplikatima), INTERSECT (u oba), EXCEPT (u prvom, a ne u drugom)
--   • skupovni operatori: isti broj stupaca i slični tipovi u oba upita

-- ▶️ PRIMJER 6.a  Proizvodi skuplji od prosječne cijene
SELECT product_name, price
FROM product
WHERE price > (SELECT avg(price) FROM product)
ORDER BY price;

-- ▶️ PRIMJER 6.b  Kupci koji imaju barem jednu narudžbu sa statusom 'returned' (IN + podupit)
SELECT first_name, last_name
FROM customer
WHERE id_customer IN (SELECT customer_id
                      FROM customer_order
                      WHERE status = 'returned');

-- ▶️ PRIMJER 6.c  Kupci bez narudžbi – drugi način (EXCEPT): svi kupci osim onih koji imaju narudžbu
SELECT id_customer FROM customer
EXCEPT
SELECT customer_id FROM customer_order;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.1
--    Prikažite proizvode čija je cijena NIŽA od prosječne cijene svih proizvoda.
--    Stupci: product_name, price
SELECT provjeri('6.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.2
--    Prikažite narudžbe koje imaju barem jednu neuspjelu uplatu (payment.status = 'failed'). Koristite IN i podupit.
--    Stupci: id_customer_order, status
SELECT provjeri('6.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.3
--    Pomoću EXCEPT pronađite id-eve proizvoda koji nikad nisu prodani (nema ih u order_item).
--    Stupci: id_product
SELECT provjeri('6.3', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Isti rezultat možete dobiti i s LEFT JOIN ... IS NULL (kao u 5.4). Koji vam je način čitljiviji?
-- Odgovor: 


-- #####################################################################################
-- 7. ⭐ Dodatni zadaci (nisu obavezni – za brže ili doma)
-- #####################################################################################
--   • Kombinirate sve iz cjelina 1–6. Provjera radi isto kao do sada.

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.1
--    ⭐ Kvaliteta podataka: pronađite isporučene narudžbe (status 'delivered') koje NEMAJU nijednu uspješnu uplatu ('success').
--    Stupci: id_customer_order, order_date
--    Savjet: NOT IN s podupitom ili LEFT JOIN na payment (uvjet status = 'success' stavite u ON).
SELECT provjeri('7.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.2
--    ⭐ Broj kupaca po gradu nakon čišćenja naziva grada: uklonite razmake na rubovima (TRIM) i ujednačite velika i mala slova (INITCAP).
--    Sortirajte od grada s najviše kupaca, a kod jednakog broja abecedno po gradu.
--    Stupci: grad, broj_kupaca
SELECT provjeri('7.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Usporedite s  SELECT city, count(*) FROM customer GROUP BY city;  Koliko je redaka nestalo i zašto?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.3
--    ⭐ Pet kupaca koji su najviše potrošili na isporučenim narudžbama (status 'delivered'), od najvećeg iznosa.
--    Potrebne su tablice customer, customer_order i order_item.
--    Stupci: first_name, last_name, ukupno
--    Savjet: Grupirajte i po c.id_customer – dvije osobe mogu imati isto ime i prezime.
SELECT provjeri('7.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 7.4
--    ⭐ Pomoću INTERSECT pronađite kupce (customer_id) koji su barem jednom uspješno platili karticom ('Credit Card') I barem jednom PayPalom ('PayPal').
--    Stupci: customer_id
SELECT provjeri('7.4', $$

    -- ovdje napišite svoj upit

$$);


-- Kraj. Spremite svoj rad (Save) i zatvorite Query Tool.
