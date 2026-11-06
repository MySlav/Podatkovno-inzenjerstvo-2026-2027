-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 6: primjeri s prezentacije (Osnove SQL-a)
--  Baza: transactional.  Upit označite mišem i pokrenite tipkom F5.
-- =====================================================================================


-- -------------------------------------------------------------------------------------
-- Priprema – prvi upit
-- -------------------------------------------------------------------------------------

-- prvi upit: radi li sve?
SELECT count(*) AS broj_kupaca
FROM customer;


-- -------------------------------------------------------------------------------------
-- SELECT, alias (AS) i DISTINCT
-- -------------------------------------------------------------------------------------

-- svi stupci
SELECT *
FROM customer;

-- odabrani stupci, s aliasom
SELECT first_name AS ime,
       last_name  AS prezime,
       city       AS grad
FROM customer;

-- svaka država samo jednom
SELECT DISTINCT country
FROM customer;


-- -------------------------------------------------------------------------------------
-- WHERE i operatori usporedbe
-- -------------------------------------------------------------------------------------

SELECT product_name, price
FROM product
WHERE price > 1000;


-- -------------------------------------------------------------------------------------
-- AND, OR, NOT i zagrade
-- -------------------------------------------------------------------------------------

-- kupci iz Hrvatske koji žive u Splitu ili Rijeci
SELECT first_name, last_name, city, country
FROM customer
WHERE country = 'Croatia'
  AND (city = 'Split' OR city = 'Rijeka');

-- ISTO, ali bez zagrada
SELECT first_name, last_name, city, country
FROM customer
WHERE country = 'Croatia'
  AND city = 'Split' OR city = 'Rijeka';


-- -------------------------------------------------------------------------------------
-- NULL – kad vrijednost ne postoji
-- -------------------------------------------------------------------------------------

-- kupci bez e-mail adrese
SELECT first_name, last_name, phone
FROM customer
WHERE email IS NULL;

-- NE RADI: usporedba s NULL nikad nije TRUE
SELECT first_name, last_name, phone
FROM customer
WHERE email = NULL;      -- 0 redaka, bez greške!;


-- -------------------------------------------------------------------------------------
-- LIKE i ILIKE – uzorci u tekstu
-- -------------------------------------------------------------------------------------

-- naziv počinje s Apple
SELECT product_name, price
FROM product
WHERE product_name LIKE 'Apple%';

-- drugo i treće slovo prezimena su "ar"
SELECT first_name, last_name
FROM customer
WHERE last_name LIKE '_ar%';

-- ILIKE ne razlikuje velika i mala slova
SELECT count(*)
FROM customer
WHERE city ILIKE 'zagreb';


-- -------------------------------------------------------------------------------------
-- IN, BETWEEN i datumi
-- -------------------------------------------------------------------------------------

-- IN = kraći zapis za više OR uvjeta
SELECT first_name, last_name, city
FROM customer
WHERE city IN ('Split', 'Rijeka', 'Zadar');

-- BETWEEN uključuje obje granice
SELECT product_name, price
FROM product
WHERE price BETWEEN 100 AND 150;


-- -------------------------------------------------------------------------------------
-- IN, BETWEEN i datumi – zamka s BETWEEN
-- -------------------------------------------------------------------------------------

SELECT count(*) FROM customer_order
WHERE order_date BETWEEN '2024-09-01' AND '2024-09-30';

SELECT count(*) FROM customer_order
WHERE order_date >= '2024-09-01'
  AND order_date <  '2024-10-01';


-- -------------------------------------------------------------------------------------
-- ORDER BY i LIMIT
-- -------------------------------------------------------------------------------------

-- tri najskuplja proizvoda
SELECT product_name, price
FROM product
ORDER BY price DESC
LIMIT 3;

-- sortiranje po dva stupca
SELECT first_name, last_name, country, city
FROM customer
ORDER BY country, city;


-- -------------------------------------------------------------------------------------
-- Agregatne funkcije
-- -------------------------------------------------------------------------------------

SELECT count(*)             AS broj_proizvoda,
       min(price)           AS najniza,
       max(price)           AS najvisa,
       round(avg(price), 2) AS prosjek
FROM product;

SELECT count(*)                AS svi,
       count(email)            AS s_emailom,
       count(phone)            AS s_telefonom,
       count(DISTINCT country) AS drzava
FROM customer;


-- -------------------------------------------------------------------------------------
-- GROUP BY
-- -------------------------------------------------------------------------------------

-- broj narudžbi po statusu
SELECT status,
       count(*) AS broj_narudzbi
FROM customer_order
GROUP BY status
ORDER BY broj_narudzbi DESC;


-- -------------------------------------------------------------------------------------
-- HAVING – uvjet za grupe
-- -------------------------------------------------------------------------------------

SELECT carrier,
       count(*) AS broj_posiljaka
FROM shipment
WHERE status = 'delivered'     -- 1. filtrira RETKE
GROUP BY carrier               -- 2. grupira
HAVING count(*) > 100          -- 3. filtrira GRUPE
ORDER BY broj_posiljaka DESC;


-- -------------------------------------------------------------------------------------
-- INNER JOIN – primjer
-- -------------------------------------------------------------------------------------

SELECT o.id_customer_order, o.order_date,
       c.first_name, c.last_name
FROM customer_order o
JOIN customer c ON o.customer_id = c.id_customer
ORDER BY o.id_customer_order
LIMIT 5;

-- stavke narudžbe br. 1
SELECT p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS iznos
FROM order_item oi
JOIN product p ON oi.product_id = p.id_product
WHERE oi.customer_order_id = 1;


-- -------------------------------------------------------------------------------------
-- Više tablica: prihod po kategoriji
-- -------------------------------------------------------------------------------------

SELECT c.category_name,
       sum(oi.quantity * oi.unit_price) AS prihod
FROM order_item oi
JOIN product p  ON oi.product_id  = p.id_product
JOIN category c ON p.category_id  = c.id_category
GROUP BY c.category_name
ORDER BY prihod DESC;


-- -------------------------------------------------------------------------------------
-- LEFT JOIN – i ono čega nema
-- -------------------------------------------------------------------------------------

-- proizvodi koji se nikad nisu prodali
SELECT p.id_product, p.product_name
FROM product p
LEFT JOIN order_item oi
       ON oi.product_id = p.id_product
WHERE oi.id_order_item IS NULL;


-- -------------------------------------------------------------------------------------
-- Podupiti
-- -------------------------------------------------------------------------------------

-- 1) podupit vraća JEDNU vrijednost
SELECT product_name, price
FROM product
WHERE price > (SELECT avg(price)
               FROM product);         -- 17 proizvoda

-- 2) podupit vraća POPIS vrijednosti
SELECT first_name, last_name
FROM customer
WHERE id_customer IN (SELECT customer_id
                      FROM customer_order
                      WHERE status = 'returned');


-- -------------------------------------------------------------------------------------
-- Skupovni operatori
-- -------------------------------------------------------------------------------------

-- kupci bez narudžbi
SELECT id_customer FROM customer
EXCEPT
SELECT customer_id FROM customer_order
ORDER BY 1;
