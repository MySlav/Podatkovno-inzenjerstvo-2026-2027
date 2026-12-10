-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 10: Napredni SQL – window funkcije, ROLLUP / CUBE i plan izvršavanja
--  Baza: transactional (web-trgovina iz SQL poda)      Alat: pgAdmin → Query Tool
-- =====================================================================================
--
--  KAKO RADITI
--   1. Jednom pokrenite EX_10_priprema.sql (u bazi transactional) – stvara tablice prodaja i web_log
--      i funkciju provjeri10.
--   2. ▶️ PRIMJER: označite upit mišem i pritisnite F5 (ili ▶ u alatnoj traci). Pogledajte rezultat.
--   3. 🧩 ZADATAK: svoj upit napišite između $$ i $$.
--        – samo rezultat:  označite SAMO retke svog upita (između $$ i $$) → F5
--        – provjera:       označite CIJELI blok od  SELECT provjeri10(  do  $$);  → F5
--      Provjera ispisuje ✅ ili objašnjava što ne valja. Nazivi stupaca (AS) nisu bitni,
--      ali stupci moraju biti točno oni navedeni pod „Stupci”, tim redoslijedom.
--      Kod nekih zadataka između $$ i $$ već je predložak – zamijenite svaki ___ svojim kodom.
--   4. ✏️ PITANJE: odgovor napišite u komentar (redak koji počinje s --).
--   5. Spremite svoj rad: ikona diskete (Save) → EX_10_zadaci_moj_rad.sql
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
--    raw.customer_signup (load_id PK, loaded_at, source_file, full_name, email, phone, city, country, signup_date, channel)
--                    sirove prijave kupaca iz CSV datoteka (shema raw, vježba 4) – ima duplikata
--  NOVO na ovoj vježbi (stvara ih EX_10_priprema.sql):
--    prodaja        (id_prodaja PK, prodavac, regija, mjesec, iznos)       – tablica s predavanja (8 redaka)
--    web_log        (id_log PK, customer_id, event_time, page, device, response_ms)   – 200 000 posjeta
--                    page: home, search, product, cart, checkout   device: desktop, mobile, tablet
-- =====================================================================================



-- #####################################################################################
-- 0. Priprema – nove tablice i funkcija provjeri10   (≈ 5 min)
-- #####################################################################################
--   • EX_10_priprema.sql (pokrenut jednom) stvara tablice prodaja i web_log i funkciju provjeri10.
--   • prodaja = tablica s predavanja (radni listovi 1–3) – rezultate možete usporediti s onim što ste računali ručno.
--   • web_log = 200 000 posjeta stranicama trgovine – za plan izvršavanja (EXPLAIN) i indekse u cjelini 5.
--   • Ostale tablice (customer, customer_order, product …) iste su kao na vježbama 6 i 9.

-- ▶️ PRIMJER 0.a  Tablica prodaja s predavanja
SELECT *
FROM prodaja;

-- ▶️ PRIMJER 0.b  Tablica web_log (prvih 10 od 200 000 redaka)
SELECT *
FROM web_log
ORDER BY id_log
LIMIT 10;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 0
--    Probni zadatak: rješenje je već upisano. Označite cijeli blok (od SELECT provjeri10 do $$);) i pritisnite F5.
--    Ako piše ✅, sve radi.
--    Stupci: broj_prodaja, broj_posjeta
SELECT provjeri10('0', $$
SELECT (SELECT count(*) FROM prodaja) AS broj_prodaja,
       (SELECT count(*) FROM web_log) AS broj_posjeta
$$);


-- #####################################################################################
-- 1. Agregatne window funkcije: SUM, AVG, COUNT … OVER   (≈ 14 min)
-- #####################################################################################
--   • funkcija(stupac) OVER (PARTITION BY …)  – izračun nad skupinom redaka, ali SVAKI redak ostaje u rezultatu
--   • GROUP BY sažme skupinu u JEDAN redak;  window funkcija samo DODA stupac uz svaki redak
--   • PARTITION BY regija – svaka regija je zaseban „prozor”;  OVER () bez ičega – cijela tablica je jedan prozor
--   • ORDER BY unutar OVER – zbroj se računa od prvog do trenutnog retka = kumulativni (tekući) zbroj
--   • window funkcija nad rezultatom GROUP BY:  sum(sum(iznos)) OVER ()  – unutarnji sum je od GROUP BY, vanjski je window
--   • prihod = sum(oi.quantity * oi.unit_price) na ISPORUČENIM narudžbama (status 'delivered'), kao na vježbi 9

-- ▶️ PRIMJER 1.a  Radni list 1, zadatak 1: uz svaki redak ukupna prodaja regije
SELECT prodavac, regija, mjesec, iznos,
       sum(iznos) OVER (PARTITION BY regija) AS ukupno_regija
FROM prodaja;

-- ▶️ PRIMJER 1.b  Isto s GROUP BY: samo 2 retka – prodavač i mjesec se izgube
SELECT regija, sum(iznos) AS ukupno_regija
FROM prodaja
GROUP BY regija;

-- ▶️ PRIMJER 1.c  OVER () – cijela tablica je jedan prozor: udio svake prodaje u ukupnoj (u %)
SELECT prodavac, regija, mjesec, iznos,
       sum(iznos) OVER () AS ukupno,
       round(100.0 * iznos / sum(iznos) OVER (), 2) AS udio_posto
FROM prodaja;

-- ▶️ PRIMJER 1.d  ORDER BY unutar OVER: kumulativni zbroj po prodavaču (Siječanj je abecedno prije Veljače)
SELECT prodavac, mjesec, iznos,
       sum(iznos) OVER (PARTITION BY prodavac ORDER BY mjesec) AS kumulativno
FROM prodaja
ORDER BY prodavac, mjesec;

-- ▶️ PRIMJER 1.e  Window funkcija nad GROUP BY: udio svake regije u ukupnoj prodaji
SELECT regija,
       sum(iznos) AS ukupno_regija,
       round(100.0 * sum(iznos) / sum(sum(iznos)) OVER (), 2) AS udio_posto
FROM prodaja
GROUP BY regija;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.1
--    Radni list 1, zadatak 3: uz svaki redak tablice prodaja prikažite prosječnu prodaju regije kojoj redak pripada
--    (zaokruženo na 2 decimale).
--    Stupci: prodavac, regija, mjesec, iznos, prosjek_regije
SELECT provjeri10('1.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Radni list 1, zadatak 4: koliko redaka vraća vaš upit, a koliko bi vratio isti izračun s GROUP BY regija? Zašto?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.2
--    Za svaki proizvod prikažite naziv, kategoriju, cijenu i prosječnu cijenu proizvoda u toj kategoriji (zaokruženo na 2 decimale).
--    Stupci: product_name, category_name, price, prosjek_kategorije
--    Savjet: Spojite product i category; particija je kategorija (PARTITION BY c.category_name ili p.category_id).
SELECT provjeri10('1.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Na vježbi 9 (primjer 3.c) „plaća veća od prosjeka svog odjela” rješavali smo koreliranim podupitom. Što je ovdje jednostavnije?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.3
--    Za svaku kategoriju prikažite prihod isporučenih narudžbi i udio tog prihoda u ukupnom prihodu svih kategorija u %
--    (zaokruženo na 2 decimale). Sortirajte od najvećeg prihoda.
--    Stupci: category_name, prihod, udio_posto
--    Savjet: Ukupni prihod svih kategorija je zbroj zbrojeva: sum(sum(...)) OVER () – kao zadnji primjer 1.e.
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri10('1.3', $$
SELECT c.category_name,
       sum(oi.quantity * oi.unit_price) AS prihod,
       round(100.0 * sum(oi.quantity * oi.unit_price)
             / ___ OVER (), 2) AS udio_posto
FROM order_item oi
JOIN customer_order o ON oi.customer_order_id = o.id_customer_order
JOIN product p        ON oi.product_id = p.id_product
JOIN category c       ON p.category_id = c.id_category
WHERE o.status = 'delivered'
GROUP BY ___
ORDER BY ___
$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 1.4
--    Za svaki mjesec 2025. prikažite prihod isporučenih narudžbi i kumulativni prihod od početka godine.
--    Mjesec = EXTRACT(MONTH FROM o.order_date). Sortirajte po mjesecu.
--    Stupci: mjesec, prihod, kumulativno
--    Savjet: CTE mjesecni (mjesec, prihod) kao na vježbi 9, a zatim sum(prihod) OVER (ORDER BY mjesec).
SELECT provjeri10('1.4', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Maknite ORDER BY mjesec iz OVER (…). Što se dogodilo sa stupcem kumulativno i zašto?
-- Odgovor: 


-- #####################################################################################
-- 2. Rangiranje: ROW_NUMBER, RANK, DENSE_RANK   (≈ 15 min)
-- #####################################################################################
--   • ROW_NUMBER() – 1, 2, 3, 4 … uvijek različiti brojevi (kod jednakih vrijednosti redoslijed je proizvoljan!)
--   • RANK() – jednake vrijednosti dobiju isti rang, a sljedeći se PRESKAČE: 1, 2, 2, 4
--   • DENSE_RANK() – jednake vrijednosti dobiju isti rang, bez preskakanja: 1, 2, 2, 3
--   • ORDER BY unutar OVER je obavezan (po čemu rangiramo);  PARTITION BY – rangiranje kreće od 1 u svakoj skupini
--   • window funkcija NE SMIJE u WHERE (izvršava se nakon WHERE) – zato: CTE s rangom, pa WHERE rbr <= 3 u glavnom upitu
--   • uklanjanje duplikata: row_number() OVER (PARTITION BY ključ ORDER BY …) = 1 – zadržimo po jedan redak za svaki ključ

-- ▶️ PRIMJER 2.a  Radni list 2, zadatak 1: redni broj prodaje unutar regije, od najvećeg iznosa
SELECT regija, prodavac, mjesec, iznos,
       row_number() OVER (PARTITION BY regija ORDER BY iznos DESC) AS rbr
FROM prodaja;

-- ▶️ PRIMJER 2.b  ROW_NUMBER, RANK i DENSE_RANK jedan uz drugi – kupci po broju narudžbi (puno izjednačenja!)
SELECT customer_id,
       count(*) AS broj_narudzbi,
       row_number() OVER (ORDER BY count(*) DESC) AS row_number,
       rank()       OVER (ORDER BY count(*) DESC) AS rank,
       dense_rank() OVER (ORDER BY count(*) DESC) AS dense_rank
FROM customer_order
GROUP BY customer_id
ORDER BY broj_narudzbi DESC
LIMIT 12;

-- ▶️ PRIMJER 2.c  Najskuplji proizvod u svakoj kategoriji: rang u CTE-u, filtar u glavnom upitu
--    (WHERE row_number() OVER (…) = 1 javlja grešku: window functions are not allowed in WHERE)
WITH rangirano AS (
    SELECT c.category_name, p.product_name, p.price,
           row_number() OVER (PARTITION BY c.category_name ORDER BY p.price DESC) AS rbr
    FROM product p
    JOIN category c ON p.category_id = c.id_category
)
SELECT category_name, product_name, price
FROM rangirano
WHERE rbr = 1;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.1
--    Radni list 2, zadatak 3: za svaki mjesec rangirajte prodavače po iznosu prodaje, od najvećeg (RANK).
--    Stupci: mjesec, prodavac, iznos, rang
SELECT provjeri10('2.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Radni list 2, zadatak 3: kada bi RANK() i ROW_NUMBER() ovdje dali različit rezultat?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.2
--    Pomoću DENSE_RANK prikažite kupce s pet najvećih (različitih) brojeva narudžbi: id kupca, ime, prezime, broj narudžbi i rang.
--    Sortirajte po rangu, a unutar ranga po id_customer.
--    Stupci: id_customer, first_name, last_name, broj_narudzbi, gusti_rang
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri10('2.2', $$
WITH rangirano AS (
    SELECT c.id_customer, c.first_name, c.last_name,
           count(*) AS broj_narudzbi,
           ___ OVER (ORDER BY ___) AS gusti_rang
    FROM customer c
    JOIN customer_order o ON o.customer_id = c.id_customer
    GROUP BY c.id_customer, c.first_name, c.last_name
)
SELECT id_customer, first_name, last_name, broj_narudzbi, gusti_rang
FROM rangirano
WHERE ___
ORDER BY gusti_rang, id_customer
$$);
-- ✏️ PITANJE: Koliko biste redaka dobili s RANK() <= 5, a koliko s ROW_NUMBER() <= 5? Zašto je ROW_NUMBER ovdje nepouzdan?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.3
--    Za svaku kategoriju prikažite 3 proizvoda s najvećim prihodom isporučenih narudžbi i njihov redni broj (1 = najveći prihod).
--    Stupci: category_name, product_name, prihod, rbr
--    Savjet: Dva CTE-a: (1) prihod po kategoriji i proizvodu (GROUP BY), (2) row_number() po kategoriji, od najvećeg prihoda. Na kraju WHERE rbr <= 3.
SELECT provjeri10('2.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 2.4
--    Uklanjanje duplikata: u tablici raw.customer_signup ista se osoba prijavila više puta. Za svaku e-mail adresu,
--    zapisanu kao lower(trim(email)), zadržite samo jedan redak – onaj s najmanjim load_id.
--    Stupci: load_id, full_name, email
--    Savjet: row_number() OVER (PARTITION BY lower(trim(email)) ORDER BY load_id) u CTE-u, pa WHERE rbr = 1. Tablica je u shemi raw.
SELECT provjeri10('2.4', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Tablica ima 46 redaka. Koliko ih je ostalo? Zašto ovdje ne pomaže SELECT DISTINCT * ?
-- Odgovor: 


-- #####################################################################################
-- 3. Vrijednosti iz drugih redaka: LAG, LEAD, FIRST_VALUE   (≈ 12 min)
-- #####################################################################################
--   • LAG(stupac) – vrijednost iz PRETHODNOG retka;  LEAD(stupac) – iz SLJEDEĆEG retka (iste particije)
--   • prvi redak nema prethodnika → LAG vraća NULL;  zadnji nema sljedbenika → LEAD vraća NULL
--   • ORDER BY unutar OVER određuje što je „prethodni”;  PARTITION BY – svaki prodavač / kupac zasebno
--   • promjena u odnosu na prethodni mjesec:  prihod - lag(prihod) OVER (ORDER BY mjesec)
--   • FIRST_VALUE(stupac) OVER (PARTITION BY … ORDER BY …) – vrijednost iz prvog retka particije
--   • razlika dva datuma (tip date) je broj dana:  datum - lag(datum) OVER (…)
--   • logički redoslijed: FROM → WHERE → GROUP BY → HAVING → window funkcije → SELECT → ORDER BY

-- ▶️ PRIMJER 3.a  Radni list 2, zadatak 4: iznos iz prethodnog mjeseca za svakog prodavača
SELECT prodavac, mjesec, iznos,
       lag(iznos) OVER (PARTITION BY prodavac ORDER BY mjesec) AS prethodni_mjesec
FROM prodaja
ORDER BY prodavac, mjesec;

-- ▶️ PRIMJER 3.b  Mjesečni prihod 2025. i promjena u odnosu na prethodni mjesec (€ i %)
WITH mjesecni AS (
    SELECT EXTRACT(MONTH FROM o.order_date) AS mjesec,
           sum(oi.quantity * oi.unit_price) AS prihod
    FROM customer_order o
    JOIN order_item oi ON oi.customer_order_id = o.id_customer_order
    WHERE o.status = 'delivered'
      AND EXTRACT(YEAR FROM o.order_date) = 2025
    GROUP BY EXTRACT(MONTH FROM o.order_date)
)
SELECT mjesec, prihod,
       lag(prihod) OVER (ORDER BY mjesec) AS prethodni,
       prihod - lag(prihod) OVER (ORDER BY mjesec) AS promjena,
       round(100.0 * (prihod - lag(prihod) OVER (ORDER BY mjesec))
             / lag(prihod) OVER (ORDER BY mjesec), 1) AS promjena_posto
FROM mjesecni
ORDER BY mjesec;

-- ▶️ PRIMJER 3.c  FIRST_VALUE: uz svaki proizvod naziv najskupljeg proizvoda njegove kategorije
SELECT c.category_name, p.product_name, p.price,
       first_value(p.product_name) OVER (PARTITION BY c.category_name
                                         ORDER BY p.price DESC) AS najskuplji_u_kategoriji
FROM product p
JOIN category c ON p.category_id = c.id_category;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.1
--    Radni list 2, zadatak 6: za svakog prodavača prikažite iznos iz SLJEDEĆEG mjeseca (LEAD).
--    Stupci: prodavac, mjesec, iznos, sljedeci_mjesec
SELECT provjeri10('3.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Radni list 2, zadaci 5 i 6: koju vrijednost LAG vraća za Anin redak u veljači, a koju LEAD za njezin redak u veljači? Zašto?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.2
--    Za svaki mjesec 2026. prikažite broj narudžbi (svi statusi), broj narudžbi u prethodnom mjesecu i razliku.
--    Mjesec = EXTRACT(MONTH FROM order_date). Sortirajte po mjesecu.
--    Stupci: mjesec, broj_narudzbi, prethodni, promjena
--    Savjet: Kao primjer 3.b, samo umjesto prihoda brojite narudžbe (count(*)) i nema uvjeta na status.
SELECT provjeri10('3.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.3
--    Za sve narudžbe kupca s id_customer = 9 prikažite id narudžbe, datum narudžbe, datum njegove prethodne narudžbe
--    i broj dana između njih. Datum = o.order_date::date. Sortirajte po datumu.
--    Stupci: id_customer_order, datum, prethodni_datum, dana_razmaka
--    Savjet: WHERE customer_id = 9 se izvrši PRIJE window funkcije, pa PARTITION BY ne treba. Razlika dvaju datuma (date) je cijeli broj dana.
SELECT provjeri10('3.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 3.4
--    Za svaki proizvod prikažite kategoriju, naziv, cijenu, naziv NAJJEFTINIJEG proizvoda u kategoriji
--    i koliko je proizvod skuplji od njega.
--    Stupci: category_name, product_name, price, najjeftiniji, razlika
--    Savjet: Kao primjer 3.c, ali ORDER BY p.price (uzlazno). Za razliku: p.price - first_value(p.price) OVER (…).
SELECT provjeri10('3.4', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Zašto ne možemo napisati WHERE p.price = first_value(p.price) OVER (…) da dobijemo samo najjeftinije proizvode? Kako biste to napisali?
-- Odgovor: 


-- #####################################################################################
-- 4. Proširenja GROUP BY: ROLLUP, CUBE, GROUPING SETS   (≈ 14 min)
-- #####################################################################################
--   • ROLLUP (a, b)  → skupine (a, b), (a), ()  – hijerarhijski međuzbrojevi i ukupni zbroj
--   • CUBE (a, b)    → (a, b), (a), (b), ()      – sve kombinacije (kao pivot tablica s ukupnim zbrojevima)
--   • GROUPING SETS ((a), ())  → sami birate skupine, npr. samo po a i ukupno
--   • u retku međuzbroja „zbrojeni” stupac je NULL;  GROUPING(stupac) = 1 ako je redak zbroj po tom stupcu
--   • oznaka umjesto NULL:  CASE WHEN GROUPING(stupac) = 1 THEN 'UKUPNO' ELSE stupac END
--   • redoslijed redaka nije zajamčen – dodajte ORDER BY (kod ASC PostgreSQL stavlja NULL na kraj)

-- ▶️ PRIMJER 4.a  Radni list 3, zadatak 1: ROLLUP (regija, mjesec) – međuzbroj po regiji i ukupno
SELECT regija, mjesec, sum(iznos) AS ukupno
FROM prodaja
GROUP BY ROLLUP (regija, mjesec)
ORDER BY regija, mjesec;

-- ▶️ PRIMJER 4.b  Radni list 3, zadatak 3: CUBE (regija, mjesec) – i međuzbroj po mjesecu
SELECT regija, mjesec, sum(iznos) AS ukupno
FROM prodaja
GROUP BY CUBE (regija, mjesec)
ORDER BY regija, mjesec;

-- ▶️ PRIMJER 4.c  Radni list 3, zadatak 4: GROUPING SETS – samo po mjesecu i ukupno
SELECT mjesec, sum(iznos) AS ukupno
FROM prodaja
GROUP BY GROUPING SETS ((mjesec), ())
ORDER BY mjesec;

-- ▶️ PRIMJER 4.d  GROUPING(): oznake umjesto NULL-ova
SELECT CASE WHEN GROUPING(regija) = 1 THEN 'SVE REGIJE' ELSE regija END AS regija,
       CASE WHEN GROUPING(mjesec) = 1 THEN 'UKUPNO' ELSE mjesec END AS mjesec,
       sum(iznos) AS ukupno
FROM prodaja
GROUP BY ROLLUP (regija, mjesec)
ORDER BY GROUPING(regija), prodaja.regija, GROUPING(mjesec), prodaja.mjesec;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.1
--    Prikažite prihod isporučenih narudžbi po godini i kategoriji, s međuzbrojem za svaku godinu i ukupnim zbrojem (ROLLUP).
--    Godina = EXTRACT(YEAR FROM o.order_date).
--    Stupci: godina, category_name, prihod
--    Savjet: Isti spoj kao 1.3; u GROUP BY ROLLUP (godina, c.category_name) smijete koristiti alias godina.
SELECT provjeri10('4.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Radni list 3, zadatak 2: koliko redaka ima rezultat? Koliko je od toga međuzbrojeva po godini, a koliko ukupnih zbrojeva?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.2
--    Prikažite broj narudžbi po statusu i godini, uz SVE međuzbrojeve (po statusu, po godini) i ukupni zbroj (CUBE).
--    Stupci: status, godina, broj_narudzbi
SELECT provjeri10('4.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Radni list 3, zadatak 3: koje retke vraća CUBE (status, godina), a ROLLUP (status, godina) ne bi?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.3
--    Pomoću GROUPING SETS u JEDNOM upitu prikažite broj uplata (payment) po metodi plaćanja, zasebno broj uplata po statusu
--    i ukupni broj uplata – bez kombinacija metoda + status.
--    Stupci: payment_method, status, broj_uplata
--    Savjet: Tri skupine: (payment_method), (status) i () za ukupno. Rezultat ima 7 redaka.
SELECT provjeri10('4.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 4.4
--    Prikažite prihod isporučenih narudžbi po kategoriji i zadnji redak s ukupnim prihodom, u kojem umjesto NULL piše 'UKUPNO'.
--    Kategorije sortirajte od najvećeg prihoda, a redak UKUPNO neka bude zadnji.
--    Stupci: kategorija, prihod
--    Predložak: zamijenite svaki ___ svojim kodom.
SELECT provjeri10('4.4', $$
SELECT CASE WHEN GROUPING(c.category_name) = 1 THEN ___ ELSE c.category_name END AS kategorija,
       sum(oi.quantity * oi.unit_price) AS prihod
FROM order_item oi
JOIN customer_order o ON oi.customer_order_id = o.id_customer_order
JOIN product p        ON oi.product_id = p.id_product
JOIN category c       ON p.category_id = c.id_category
WHERE o.status = 'delivered'
GROUP BY ___ (c.category_name)
ORDER BY GROUPING(c.category_name), ___
$$);


-- #####################################################################################
-- 5. Plan izvršavanja (EXPLAIN) i indeksi   (≈ 12 min)
-- #####################################################################################
--   • EXPLAIN upit – plan koji je baza odabrala (samo PROCJENA, upit se ne izvršava)
--   • EXPLAIN ANALYZE upit – upit se IZVRŠI, uz plan dobijemo stvarno vrijeme (actual time) i stvarni broj redaka
--   • plan je stablo: najuvučeniji čvor izvršava se prvi;  na dnu: Planning Time i Execution Time (ms)
--   • cost=početni..ukupni – procijenjeni trošak (relativne jedinice, ne ms);  rows – procijenjeni broj redaka
--   • Seq Scan – čita cijelu tablicu;  Index Scan – preko indeksa dohvati samo potrebne retke
--   • Bitmap Index Scan + Bitmap Heap Scan – indeks kad treba dohvatiti više (stotine, tisuće) redaka
--   • indeks pomaže kad uvjet izdvaja MALO redaka;  ako uvjet vraća većinu tablice, Seq Scan je brži i baza ga sama izabere
--   • dobre prakse: ne SELECT *, UNION ALL umjesto UNION kad duplikata nema, EXISTS umjesto IN, filtrirati što ranije
--   • upite s EXPLAIN pokrećete sami (F5) – NE stavljajte ih u provjeri10

-- ▶️ PRIMJER 5.a  EXPLAIN: plan za posjete u dva sata – samo procjena, upit se ne izvršava
EXPLAIN
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2026-03-14 10:00'
  AND event_time <  '2026-03-14 12:00';

-- ▶️ PRIMJER 5.b  EXPLAIN ANALYZE: isti upit se izvrši – pogledajte Seq Scan, Rows Removed by Filter i Execution Time
EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2026-03-14 10:00'
  AND event_time <  '2026-03-14 12:00';

-- ▶️ PRIMJER 5.c  Indeks na event_time, pa isti EXPLAIN ANALYZE još jednom – sada Index Scan
--    (označite sve od CREATE do kraja upita → F5; pgAdmin prikaže rezultat zadnje naredbe)
CREATE INDEX IF NOT EXISTS idx_web_log_event_time ON web_log (event_time);

EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2026-03-14 10:00'
  AND event_time <  '2026-03-14 12:00';

-- ▶️ PRIMJER 5.d  Indeks postoji, ali uvjet vraća gotovo cijelu tablicu – baza ipak bira Seq Scan
EXPLAIN ANALYZE
SELECT id_log, customer_id, page, response_ms
FROM web_log
WHERE event_time >= '2024-03-01';

-- ▶️ PRIMJER 5.e  UNION ili UNION ALL: UNION ima dodatni korak (HashAggregate) za uklanjanje duplikata
--    (pgAdmin prikaže samo zadnji rezultat – označite i pokrenite svaki EXPLAIN zasebno)
EXPLAIN ANALYZE
SELECT customer_id FROM web_log WHERE page = 'checkout'
UNION
SELECT customer_id FROM customer_order;

EXPLAIN ANALYZE
SELECT customer_id FROM web_log WHERE page = 'checkout'
UNION ALL
SELECT customer_id FROM customer_order;

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.1
--    Za 14. 3. 2026. od 10:00 do 12:00 (kao u primjerima) prikažite po stranici (page) broj posjeta i prosječno vrijeme odgovora
--    (response_ms, zaokruženo na 1 decimalu). Sortirajte po stranici.
--    Stupci: page, broj_posjeta, prosjek_ms
SELECT provjeri10('5.1', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: Pokrenite EXPLAIN ANALYZE za svoj upit (samo upit, bez provjeri10). Kojim čvorom baza čita web_log i zašto baš tim?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 5.2
--    Za kupca s id 42 prikažite broj posjeta po uređaju (device). Sortirajte po uređaju.
--    Stupci: device, broj_posjeta
SELECT provjeri10('5.2', $$

    -- ovdje napišite svoj upit

$$);
-- ✏️ PITANJE: a) EXPLAIN ANALYZE vašeg upita: koji čvor čita web_log i koliki je Execution Time?
--    b) Napravite indeks:  CREATE INDEX idx_web_log_customer ON web_log (customer_id);
--    c) Ponovno EXPLAIN ANALYZE: koji su čvorovi sada umjesto Seq Scan i koliki je Execution Time? Zašto nije Index Scan?
-- Odgovor: 

-- -------------------------------------------------------------------------------------
-- ✏️ PITANJA 5.3
--    Radni list 3, zadaci 5 i 6 – odgovorite u komentarima (ovdje nema provjere).
--  a) T/N: SELECT * smatra se dobrom praksom jer pojednostavljuje pisanje upita.
--     Odgovor: 
--  b) T/N: EXISTS je u podupitima često učinkovitiji od IN za provjeru postojanja zapisa.
--     Odgovor: 
--  c) T/N: UNION ALL je obično brži od UNION jer ne mora uklanjati duplikate.
--     Odgovor: 
--  d) T/N: Indeksi nemaju utjecaja na brzinu izvršavanja upita.
--     Odgovor: 
--  e) T/N: Seq Scan je obično brži od Index Scan na velikim tablicama sa selektivnim uvjetom.
--     Odgovor: 
--  f) Što nam pokazuje plan izvršavanja (EXPLAIN ANALYZE)? Navedite dvije ključne metrike.
--     Odgovor: 


-- #####################################################################################
-- 6. ⭐ Dodatni zadaci (nisu obavezni – za brže ili doma)
-- #####################################################################################
--   • Kombinirate sve iz cjelina 1–5. Provjera radi isto kao do sada.
--   • okvir prozora: ROWS BETWEEN 2 PRECEDING AND CURRENT ROW = trenutni i dva prethodna retka (pomični prosjek)
--   • LAST_VALUE uz ORDER BY u OVER gleda samo do TRENUTNOG retka – za zadnji redak particije treba
--     ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
--   • NTILE(4) OVER (ORDER BY …) – podijeli retke u 4 skupine (kvartile) jednake veličine

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.1
--    ⭐ Za svaki mjesec 2025. prikažite prihod isporučenih narudžbi i pomični prosjek prihoda za taj i dva prethodna mjeseca
--    (zaokruženo na 2 decimale). Sortirajte po mjesecu.
--    Stupci: mjesec, prihod, pomicni_prosjek
--    Savjet: CTE iz zadatka 1.4, a zatim avg(prihod) OVER (ORDER BY mjesec ROWS BETWEEN 2 PRECEDING AND CURRENT ROW).
SELECT provjeri10('6.1', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.2
--    ⭐ Riješite 3.4 (naziv najjeftinijeg proizvoda u kategoriji) pomoću LAST_VALUE i sortiranja po cijeni SILAZNO.
--    Prikažite kategoriju, naziv, cijenu i naziv najjeftinijeg.
--    Stupci: category_name, product_name, price, najjeftiniji
--    Savjet: Bez okvira ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING last_value vraća naziv iz TRENUTNOG retka – isprobajte!
SELECT provjeri10('6.2', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.3
--    ⭐ Podijelite kupce s barem jednom isporučenom narudžbom u 4 skupine (NTILE) po ukupnoj potrošnji, od najveće.
--    Za svaku skupinu prikažite broj kupaca te najmanju i najveću potrošnju. Sortirajte po skupini.
--    Stupci: skupina, broj_kupaca, najmanja, najveca
--    Savjet: CTE potrosnja (kao 4.1 na vježbi 9, bez uvjeta > 10 000), CTE s ntile(4), pa GROUP BY skupina.
SELECT provjeri10('6.3', $$

    -- ovdje napišite svoj upit

$$);

-- -------------------------------------------------------------------------------------
-- 🧩 ZADATAK 6.4
--    ⭐ Pareto (80/20): kupce sortirajte po potrošnji (isporučene narudžbe) od najveće i izračunajte kumulativni udio u ukupnom prihodu.
--    Koliko kupaca zajedno čini do 80 % prihoda (kumulativni udio <= 80)? Prikažite taj broj, ukupan broj kupaca i postotak kupaca (1 decimala).
--    Stupci: broj_kupaca_80, ukupno_kupaca, posto_kupaca
--    Savjet: Kumulativni udio = 100.0 * sum(ukupno) OVER (ORDER BY ukupno DESC) / sum(ukupno) OVER (). Brojanje s uvjetom: count(*) FILTER (WHERE …).
SELECT provjeri10('6.4', $$

    -- ovdje napišite svoj upit

$$);


-- Kraj. Spremite svoj rad (Save) i zatvorite Query Tool.
