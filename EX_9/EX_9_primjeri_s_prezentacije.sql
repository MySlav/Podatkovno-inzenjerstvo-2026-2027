-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 9: primjeri s prezentacije (Napredni SQL)
--  Baza: transactional (prije toga pokrenite EX_9_priprema.sql).  Upit označite mišem i pokrenite tipkom F5.
-- =====================================================================================


-- -------------------------------------------------------------------------------------
-- Ponavljanje: INNER i LEFT JOIN
-- -------------------------------------------------------------------------------------

-- INNER JOIN: narudžbe s imenom kupca
SELECT o.id_customer_order, c.first_name, c.last_name
FROM customer_order o
JOIN customer c ON o.customer_id = c.id_customer;

-- LEFT JOIN + IS NULL (anti join): kupci bez narudžbi
SELECT c.id_customer, c.first_name, c.last_name
FROM customer c
LEFT JOIN customer_order o
       ON o.customer_id = c.id_customer
WHERE o.id_customer_order IS NULL;


-- -------------------------------------------------------------------------------------
-- Četiri vrste JOIN-a na istim tablicama
-- -------------------------------------------------------------------------------------

SELECT c.category_name, s.supplier_name
FROM category c
FULL JOIN supplier s
       ON s.category_id = c.id_category
ORDER BY c.category_name;


-- -------------------------------------------------------------------------------------
-- Self-join: zaposlenik i nadređeni
-- -------------------------------------------------------------------------------------

SELECT e.first_name, e.last_name,
       m.first_name AS nadredeni_ime,
       m.last_name  AS nadredeni_prezime
FROM employee e                -- zaposlenik
LEFT JOIN employee m           -- nadređeni
       ON e.manager_id = m.id_employee;


-- -------------------------------------------------------------------------------------
-- Skupovni operatori i apsolutna razlika
-- -------------------------------------------------------------------------------------

-- apsolutna razlika: gradovi samo kod jednih
(SELECT initcap(trim(city)) FROM customer
 EXCEPT
 SELECT city FROM supplier)
UNION
(SELECT city FROM supplier
 EXCEPT
 SELECT initcap(trim(city)) FROM customer);


-- -------------------------------------------------------------------------------------
-- Ponavljanje: podupit u WHERE i IN
-- -------------------------------------------------------------------------------------

-- 1) podupit vraća JEDNU vrijednost → usporedba
SELECT product_name, price
FROM product
WHERE price > (SELECT avg(price) FROM product);   -- 17

-- 2) podupit vraća POPIS → IN
SELECT first_name, last_name
FROM customer
WHERE id_customer IN (SELECT customer_id
                      FROM customer_order
                      WHERE status = 'returned');      -- 30;


-- -------------------------------------------------------------------------------------
-- Gdje sve može biti podupit
-- -------------------------------------------------------------------------------------

-- u WHERE: usporedba s jednom vrijednošću
SELECT first_name, last_name, salary
FROM employee
WHERE salary > (SELECT avg(salary) FROM employee);

-- u FROM: izvedena tablica (obavezan alias!)
SELECT round(avg(n.iznos), 2) AS prosjek_narudzbe
FROM (SELECT customer_order_id,
             sum(quantity * unit_price) AS iznos
      FROM order_item
      GROUP BY customer_order_id) AS n;

-- u SELECT: jedna vrijednost po retku
SELECT c.category_name,
       (SELECT count(*)
        FROM supplier s
        WHERE s.category_id = c.id_category)
         AS broj_dobavljaca
FROM category c;


-- -------------------------------------------------------------------------------------
-- Korelirani podupit
-- -------------------------------------------------------------------------------------

-- plaća veća od prosjeka SVOG odjela
SELECT e.first_name, e.last_name,
       e.department, e.salary
FROM employee e
WHERE e.salary > (SELECT avg(e2.salary)
                  FROM employee e2
                  WHERE e2.department = e.department);


-- -------------------------------------------------------------------------------------
-- EXISTS i NOT EXISTS
-- -------------------------------------------------------------------------------------

-- kategorije koje IMAJU dobavljača
SELECT c.category_name
FROM category c
WHERE EXISTS (SELECT 1
              FROM supplier s
              WHERE s.category_id = c.id_category);

-- kategorije koje NEMAJU dobavljača
SELECT c.category_name
FROM category c
WHERE NOT EXISTS (SELECT 1
                  FROM supplier s
                  WHERE s.category_id = c.id_category);


-- -------------------------------------------------------------------------------------
-- IN ili EXISTS? Razlika i opasnosti IN
-- -------------------------------------------------------------------------------------

-- OPASNOST 1: NOT IN + NULL u podupitu
SELECT category_name
FROM category c
WHERE c.id_category NOT IN
      (SELECT category_id FROM supplier);
-- 0 redaka (očekujemo 3);

-- OPASNOST 2: krivi naziv stupca
SELECT category_name
FROM category c
WHERE c.id_category IN
      (SELECT id_category FROM supplier);
-- 10 umjesto 7, bez greške!;


-- -------------------------------------------------------------------------------------
-- CTE – imenovani podupit (WITH)
-- -------------------------------------------------------------------------------------

WITH iznos_narudzbe AS (                  -- 1. korak
    SELECT customer_order_id,
           sum(quantity * unit_price) AS iznos
    FROM order_item
    GROUP BY customer_order_id
)
SELECT count(*) AS iznad_prosjeka         -- 2. korak
FROM iznos_narudzbe
WHERE iznos > (SELECT avg(iznos) FROM iznos_narudzbe);


-- -------------------------------------------------------------------------------------
-- Rekurzivni CTE – kako radi
-- -------------------------------------------------------------------------------------

WITH RECURSIVE brojevi AS (
    SELECT 1 AS n     -- sidro
    UNION ALL
    SELECT n + 1      -- rekurzivni dio
    FROM brojevi
    WHERE n < 5       -- uvjet zaustavljanja
)
SELECT n FROM brojevi;


-- -------------------------------------------------------------------------------------
-- Rekurzija: hijerarhija zaposlenika
-- -------------------------------------------------------------------------------------

WITH RECURSIVE podredeni AS (
    SELECT id_employee, first_name, last_name, 1 AS razina
    FROM employee
    WHERE manager_id = 3                -- sidro: Petrini izravni
    UNION ALL
    SELECT e.id_employee, e.first_name, e.last_name, p.razina + 1
    FROM employee e
    JOIN podredeni p ON e.manager_id = p.id_employee
)
SELECT * FROM podredeni;


-- -------------------------------------------------------------------------------------
-- PIVOT – retci postaju stupci
-- -------------------------------------------------------------------------------------

SELECT payment_method,
       count(*) FILTER (WHERE status = 'success')  AS success,
       count(*) FILTER (WHERE status = 'failed')   AS failed,
       count(*) FILTER (WHERE status = 'refunded') AS refunded
FROM payment
GROUP BY payment_method;


-- -------------------------------------------------------------------------------------
-- PIVOT u PostgreSQL-u: crosstab
-- -------------------------------------------------------------------------------------

SELECT *
FROM crosstab(
    $src$ SELECT payment_method, status, count(*)
          FROM payment
          GROUP BY payment_method, status
          ORDER BY 1, 2 $src$,
    $cat$ VALUES ('success'), ('failed'),
                 ('refunded') $cat$
) AS ct(payment_method varchar,
        success bigint, failed bigint,
        refunded bigint);
