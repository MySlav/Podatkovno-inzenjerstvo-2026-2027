-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 10: PRIPREMA (pokrenite JEDNOM, u bazi transactional)
-- =====================================================================================
--  pgAdmin: Servers → Algebra Bernays - Data Engineering → Databases → transactional
--           → desni klik → Query Tool → zalijepite cijelu ovu datoteku → F5.
--  Rezultat: redak „✅ Priprema je gotova: …” (traje nekoliko sekundi)
--
--  Skripta:
--   1) stvara dvije nove tablice – prodaja (tablica s predavanja) i web_log (200 000 posjeta stranicama),
--   2) stvara funkciju provjeri10(zadatak, upit) koja izvrši vaš upit i usporedi rezultat s očekivanim.
--      Uspoređuju se samo sažeci (md5) – točan rezultat nije zapisan ovdje. Funkcija samo čita podatke.
--  Ostale tablice ostaju netaknute. Ponovno pokretanje vraća prodaja i web_log u početno stanje
--  (i briše indekse koje ste na web_log napravili u cjelini 5).
--  (Funkcije provjeri i provjeri9 s vježbi 6 i 9 i dalje rade – ovo je nova funkcija s drugim imenom.)
-- =====================================================================================

-- -------------------------------------------------------------------------------------
-- 1) Nove tablice za vježbu
--    Ponovno pokretanje briše ove dvije tablice (i indekse na njima) i stvara ih iznova.
-- -------------------------------------------------------------------------------------
DROP TABLE IF EXISTS public.prodaja;
DROP TABLE IF EXISTS public.web_log;

-- Tablica „Prodaja” s predavanja (radni listovi 1–3): 4 prodavača, 2 regije, 2 mjeseca
CREATE TABLE public.prodaja (
    id_prodaja  integer PRIMARY KEY,
    prodavac    varchar(30) NOT NULL,
    regija      varchar(30) NOT NULL,
    mjesec      varchar(20) NOT NULL,
    iznos       integer     NOT NULL          -- €
);

INSERT INTO public.prodaja (id_prodaja, prodavac, regija, mjesec, iznos) VALUES
    (1, 'Ana',   'Sjever', 'Siječanj', 500),
    (2, 'Ana',   'Sjever', 'Veljača',  700),
    (3, 'Marko', 'Sjever', 'Siječanj', 400),
    (4, 'Marko', 'Sjever', 'Veljača',  650),
    (5, 'Iva',   'Jug',    'Siječanj', 300),
    (6, 'Iva',   'Jug',    'Veljača',  550),
    (7, 'Petar', 'Jug',    'Siječanj', 620),
    (8, 'Petar', 'Jug',    'Veljača',  480);

-- Web log trgovine: 200 000 posjeta stranicama (2024 – 2026) – dovoljno velika tablica za EXPLAIN i indekse.
-- Podaci su izračunati (ne slučajni), pa svi dobiju iste rezultate.
CREATE TABLE public.web_log (
    id_log       integer PRIMARY KEY,
    customer_id  integer     NOT NULL,        -- id kupca (customer.id_customer)
    event_time   timestamp   NOT NULL,        -- vrijeme posjeta
    page         varchar(20) NOT NULL,        -- home, search, product, cart, checkout
    device       varchar(10) NOT NULL,        -- desktop, mobile, tablet
    response_ms  integer     NOT NULL         -- vrijeme odgovora poslužitelja u ms
);

INSERT INTO public.web_log (id_log, customer_id, event_time, page, device, response_ms)
SELECT g,
       1 + (g * 7919) % 104,
       timestamp '2024-01-01' + g * interval '433 seconds' + ((g * 37) % 300) * interval '1 second',
       (ARRAY['home', 'search', 'product', 'product', 'product', 'cart', 'checkout'])[1 + (g * 13) % 7],
       (ARRAY['desktop', 'mobile', 'mobile', 'mobile', 'tablet'])[1 + (g * 3) % 5],
       40 + (g * 97) % 400 + CASE WHEN (g * 13) % 7 = 6 THEN 250 ELSE 0 END
FROM generate_series(1, 200000) AS g;

-- bez paralelnog čitanja (Gather / Parallel Seq Scan), da planovi u cjelini 5 budu jednostavniji
ALTER TABLE public.web_log SET (parallel_workers = 0);

ANALYZE public.prodaja;
ANALYZE public.web_log;

COMMENT ON TABLE public.prodaja IS 'Sales table from the lecture worksheets (Exercise 10)';
COMMENT ON TABLE public.web_log IS 'Web shop page visits, 200 000 rows (Exercise 10, EXPLAIN and indexes)';

-- -------------------------------------------------------------------------------------
-- 2) Funkcija za provjeru zadataka
-- -------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.provjeri10(zadatak text, upit text)
RETURNS text
LANGUAGE plpgsql
AS $fn$
DECLARE
    q    text;
    n    bigint;
    h    text;
    hr   text;
    e    record;
BEGIN
    SELECT * INTO e
    FROM (VALUES
        ('0', 1, 'bd91ccc6ab41f1a46929d93a0a9617b6', NULL),
        ('1.1', 8, '870242cfe0f1d8468580c46531c38cd2', NULL),
        ('1.2', 50, '63b156d4041773e36229d9ac1b48d71f', NULL),
        ('1.3', 10, '0af2e3773b237ea0cb0fec6dfa633c31', '998f55ab7b3e0f6e0d4c1b7e6f6aee81'),
        ('1.4', 12, '33511b56a0b0ef833262b7a4ef0ba898', '712c09f0b446b5f48970fc0cdab7bc6f'),
        ('2.1', 8, '3309e3a1630d5a720f858cd025b37204', NULL),
        ('2.2', 6, '1ebae3ffd90101da689f6296d04d3b91', '1b2dbfe2fc7d1fc702229ee1d97227bc'),
        ('2.3', 30, '1825d545d4fbda1dac6f01751825fe73', NULL),
        ('2.4', 42, 'f303ef801807c5492272cc7d626048e4', NULL),
        ('3.1', 8, '3efe7d9d735c88e16eec06025fb43686', NULL),
        ('3.2', 9, 'c16f969084618554938ac01324ec063b', 'c16f969084618554938ac01324ec063b'),
        ('3.3', 7, '7cbe7a67e7b86f3cc73cf27bc77b38a5', '752541d23db90e94fb2f178fc7b725ab'),
        ('3.4', 50, '2f03e53a511cbe4a543fdd84cab89495', NULL),
        ('4.1', 34, '5c017205fe7a8eb65df22f96fadf4bf1', NULL),
        ('4.2', 22, '4376bcae9e3bc392a79e53ba02742641', NULL),
        ('4.3', 7, '8113e9d80c90cc76aee265f94dedfae2', NULL),
        ('4.4', 11, '0bf34623952723d30b72a23032229bd6', '1611b9fbb0c89746780dcd5e34f02f06'),
        ('5.1', 5, '274426d67dffd8b49eadf9702772356c', '274426d67dffd8b49eadf9702772356c'),
        ('5.2', 3, '00adb4979bbc8ec331d079dbe5e94f32', '00adb4979bbc8ec331d079dbe5e94f32'),
        ('6.1', 12, '3cbe76966ce6cde52bc27179637026a5', 'd21f9ee1cf504ef7532a6374a96aea86'),
        ('6.2', 50, '31256d713cd1c0bfcc9eeb13bbc98915', NULL),
        ('6.3', 4, 'bc1104e524a924b3dd131ec096895802', 'bc1104e524a924b3dd131ec096895802'),
        ('6.4', 1, '7d8f77080774ff3f5b749264c8fb2713', NULL)
    ) AS v(oznaka, broj_redaka, sazetak, sazetak_redom)
    WHERE v.oznaka = trim(zadatak);

    IF NOT FOUND THEN
        RETURN '⚠️ Ne postoji zadatak s oznakom ' || coalesce(zadatak, 'NULL') || '. Oznaka je npr. ''2.1''.';
    END IF;

    q := regexp_replace(coalesce(upit, ''), ';\s*$', '');          -- točka-zarez na kraju nije problem
    IF btrim(regexp_replace(q, '--[^\n]*', '', 'g'), E' \t\r\n') = '' THEN
        RETURN '✏️ Zadatak ' || zadatak || ': između $$ i $$ još nema upita.';
    END IF;
    IF position('___' IN q) > 0 THEN
        RETURN '✏️ Zadatak ' || zadatak || ': u predlošku je još ___ – zamijenite svaki ___ svojim kodom.';
    END IF;
    IF q ~* '^\s*explain' THEN
        RETURN '⚠️ Zadatak ' || zadatak || ': EXPLAIN pokrenite sami (označite samo upit → F5), a u provjeri10 stavite upit BEZ EXPLAIN.';
    END IF;

    BEGIN
        EXECUTE format($q$SELECT count(*), md5(coalesce(string_agg(r, E'\n' ORDER BY r COLLATE "C"), '')),
       md5(coalesce(string_agg(r, E'\n' ORDER BY rn), ''))
FROM (SELECT t::text AS r, row_number() OVER () AS rn FROM (%s
) t) x$q$, q) INTO n, h, hr;
    EXCEPTION WHEN OTHERS THEN
        RETURN '❌ Zadatak ' || zadatak || ': upit javlja grešku – ' || SQLERRM;
    END;

    IF n <> e.broj_redaka THEN
        RETURN format('❌ Zadatak %s: upit vraća %s redaka, a očekuje se %s. Provjerite uvjete (WHERE), PARTITION BY, filtar po rangu i skupine u GROUP BY.',
                      zadatak, n, e.broj_redaka);
    ELSIF h <> e.sazetak THEN
        RETURN format('❌ Zadatak %s: broj redaka je dobar (%s), ali vrijednosti nisu. Provjerite stupce (točno oni iz zadatka, istim redoslijedom), PARTITION BY / ORDER BY unutar OVER i zaokruživanje.',
                      zadatak, n);
    ELSIF e.sazetak_redom IS NOT NULL AND hr <> e.sazetak_redom THEN
        RETURN '🟡 Zadatak ' || zadatak || ': retci su točni, ali redoslijed nije. Provjerite ORDER BY na kraju upita (ASC / DESC).';
    END IF;
    RETURN '✅ Zadatak ' || zadatak || ': točno!';
END
$fn$;

SELECT '✅ Priprema je gotova: ' || (SELECT count(*) FROM prodaja) || ' prodaja, '
       || (SELECT count(*) FROM web_log) || ' posjeta u web_log, funkcija provjeri10 je spremna.' AS poruka;
