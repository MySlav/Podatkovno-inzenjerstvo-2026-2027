-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 10: primjeri s prezentacije (window funkcije, ROLLUP / CUBE, EXPLAIN)
--  Baza: transactional (prije toga pokrenite EX_10_priprema.sql).  Upit označite mišem i pokrenite tipkom F5.
-- =====================================================================================


-- -------------------------------------------------------------------------------------
-- GROUP BY ili window funkcija
-- -------------------------------------------------------------------------------------

SELECT regija,
       sum(iznos) AS ukupno_regija
FROM prodaja
GROUP BY regija;

SELECT prodavac, regija, mjesec, iznos,
       sum(iznos) OVER (PARTITION BY regija)
         AS ukupno_regija
FROM prodaja;


-- -------------------------------------------------------------------------------------
-- OVER () i kumulativni zbroj
-- -------------------------------------------------------------------------------------

SELECT prodavac, regija, mjesec, iznos,
       sum(iznos) OVER () AS ukupno,
       round(100.0 * iznos
             / sum(iznos) OVER (), 2) AS udio_posto
FROM prodaja;

SELECT prodavac, mjesec, iznos,
       sum(iznos) OVER (PARTITION BY prodavac
                        ORDER BY mjesec)
         AS kumulativno
FROM prodaja
ORDER BY prodavac, mjesec;


-- -------------------------------------------------------------------------------------
-- Window funkcija nad GROUP BY
-- -------------------------------------------------------------------------------------

SELECT regija,
       sum(iznos) AS ukupno_regija,
       round(100.0 * sum(iznos)
             / sum(sum(iznos)) OVER (), 2) AS udio_posto
FROM prodaja
GROUP BY regija;


-- -------------------------------------------------------------------------------------
-- Funkcije rangiranja
-- -------------------------------------------------------------------------------------

SELECT customer_id,
       count(*) AS broj_narudzbi,
       row_number() OVER (ORDER BY count(*) DESC)
         AS row_number,
       rank()       OVER (ORDER BY count(*) DESC)
         AS rank,
       dense_rank() OVER (ORDER BY count(*) DESC)
         AS dense_rank
FROM customer_order
GROUP BY customer_id
ORDER BY broj_narudzbi DESC
LIMIT 9;


-- -------------------------------------------------------------------------------------
-- Top N po skupini
-- -------------------------------------------------------------------------------------

WITH rangirano AS (
    SELECT c.category_name, p.product_name, p.price,
           row_number() OVER (PARTITION BY c.category_name
                              ORDER BY p.price DESC) AS rbr
    FROM product p
    JOIN category c ON p.category_id = c.id_category
)
SELECT category_name, product_name, price
FROM rangirano
WHERE rbr = 1;   -- najskuplji u svakoj kategoriji;


-- -------------------------------------------------------------------------------------
-- Uklanjanje duplikata s ROW_NUMBER
-- -------------------------------------------------------------------------------------

WITH numerirano AS (
    SELECT load_id, full_name, email,
           row_number() OVER (PARTITION BY lower(trim(email))
                              ORDER BY load_id) AS rbr
    FROM raw.customer_signup
)
SELECT *
FROM numerirano
WHERE rbr > 1;      -- duplikati (rbr = 1 → zadržimo);


-- -------------------------------------------------------------------------------------
-- LAG i LEAD
-- -------------------------------------------------------------------------------------

SELECT prodavac, mjesec, iznos,
       lag(iznos) OVER (PARTITION BY prodavac
                        ORDER BY mjesec) AS prethodni_mjesec,
       iznos - lag(iznos) OVER (PARTITION BY prodavac
                                ORDER BY mjesec) AS promjena
FROM prodaja
ORDER BY prodavac, mjesec;


-- -------------------------------------------------------------------------------------
-- FIRST_VALUE i LAST_VALUE
-- -------------------------------------------------------------------------------------

SELECT product_name, price,
       first_value(product_name)
         OVER (ORDER BY price DESC) AS first_value,
       last_value(product_name)
         OVER (ORDER BY price DESC) AS last_value
FROM product
WHERE category_id = 5;          -- Audio;


-- -------------------------------------------------------------------------------------
-- ROLLUP: međuzbrojevi i ukupni zbroj
-- -------------------------------------------------------------------------------------

SELECT regija, mjesec,
       sum(iznos) AS ukupno
FROM prodaja
GROUP BY ROLLUP (regija, mjesec)
ORDER BY regija, mjesec;


-- -------------------------------------------------------------------------------------
-- CUBE i GROUPING SETS
-- -------------------------------------------------------------------------------------

SELECT regija, mjesec, sum(iznos) AS ukupno
FROM prodaja
GROUP BY CUBE (regija, mjesec)
ORDER BY regija, mjesec;

SELECT mjesec, sum(iznos) AS ukupno
FROM prodaja
GROUP BY GROUPING SETS ((mjesec), ())
ORDER BY mjesec;


-- -------------------------------------------------------------------------------------
-- GROUPING(): oznake umjesto NULL
-- -------------------------------------------------------------------------------------

SELECT CASE WHEN GROUPING(regija) = 1
            THEN 'SVE REGIJE' ELSE regija END AS regija,
       CASE WHEN GROUPING(mjesec) = 1
            THEN 'UKUPNO' ELSE mjesec END AS mjesec,
       sum(iznos) AS ukupno
FROM prodaja
GROUP BY ROLLUP (regija, mjesec)
ORDER BY GROUPING(regija), prodaja.regija,
         GROUPING(mjesec), prodaja.mjesec;


-- -------------------------------------------------------------------------------------
-- EXPLAIN i EXPLAIN ANALYZE
-- -------------------------------------------------------------------------------------

EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2026-03-14 10:00'
  AND event_time <  '2026-03-14 12:00';


-- -------------------------------------------------------------------------------------
-- Indeks: od Seq Scan do Index Scan
-- -------------------------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS idx_web_log_event_time
    ON web_log (event_time);

EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2026-03-14 10:00'
  AND event_time <  '2026-03-14 12:00';

-- uvjet vraća gotovo cijelu tablicu – Seq Scan i s indeksom
EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2024-03-01';
