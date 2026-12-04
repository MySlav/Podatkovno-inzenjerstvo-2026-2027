-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 9: PRIPREMA (pokrenite JEDNOM, u bazi transactional)
-- =====================================================================================
--  pgAdmin: Servers → Algebra Bernays - Data Engineering → Databases → transactional
--           → desni klik → Query Tool → zalijepite cijelu ovu datoteku → F5.
--  Rezultat: redak „✅ Priprema je gotova: …”
--
--  Skripta:
--   1) stvara dvije nove tablice – supplier (dobavljači) i employee (zaposlenici),
--   2) uključuje proširenje tablefunc (funkcija crosstab za PIVOT),
--   3) stvara funkciju provjeri9(zadatak, upit) koja izvrši vaš upit i usporedi rezultat s očekivanim.
--      Uspoređuju se samo sažeci (md5) – točan rezultat nije zapisan ovdje. Funkcija samo čita podatke.
--  Ostale tablice ostaju netaknute. Ponovno pokretanje vraća supplier i employee u početno stanje.
--  (Funkcija provjeri iz vježbe 6 i dalje radi – ovo je nova funkcija s drugim imenom.)
-- =====================================================================================

-- -------------------------------------------------------------------------------------
-- 1) Nove tablice za vježbu: dobavljači i zaposlenici web-trgovine
--    Ponovno pokretanje briše ove dvije tablice i stvara ih iznova (vraća početne podatke).
-- -------------------------------------------------------------------------------------
DROP TABLE IF EXISTS public.employee;
DROP TABLE IF EXISTS public.supplier;

-- Dobavljači: grad i država; category_id = kategorija proizvoda koju dobavljač isporučuje (NULL = još nije dodijeljena)
CREATE TABLE public.supplier (
    id_supplier    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name  varchar(100) NOT NULL,
    city           varchar(50)  NOT NULL,
    country        varchar(50)  NOT NULL,
    category_id    integer REFERENCES category (id_category)
);

INSERT INTO public.supplier (supplier_name, city, country, category_id) VALUES
    ('TechDistri d.o.o.',        'Zagreb',    'Croatia',                1),
    ('EuroGadgets GmbH',         'München',   'Germany',                2),
    ('Adria Mobile d.o.o.',      'Split',     'Croatia',                2),
    ('Kvarner Audio d.o.o.',     'Rijeka',    'Croatia',                5),
    ('Alpen Electronics GmbH',   'Wien',      'Austria',                4),
    ('Ljubljana Tech d.o.o.',    'Ljubljana', 'Slovenia',               6),
    ('Zagreb Components d.o.o.', 'Zagreb',    'Croatia',                6),
    ('Mostar Digital d.o.o.',    'Mostar',    'Bosnia and Herzegovina', 7),
    ('Panonija Smart d.o.o.',    'Čakovec',   'Croatia',                8),
    ('Budapest Net Kft.',        'Budapest',  'Hungary',                NULL);

-- Zaposlenici: manager_id pokazuje na nadređenog u ISTOJ tablici (hijerarhija; direktorica nema nadređenog)
CREATE TABLE public.employee (
    id_employee  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name   varchar(50) NOT NULL,
    last_name    varchar(50) NOT NULL,
    job_title    varchar(50) NOT NULL,
    department   varchar(30) NOT NULL,
    manager_id   integer REFERENCES employee (id_employee),
    hire_date    date NOT NULL,
    salary       numeric(8, 2) NOT NULL
);

INSERT INTO public.employee (first_name, last_name, job_title, department, manager_id, hire_date, salary) VALUES
    ('Vesna',    'Horvat',   'CEO',                     'Management', NULL, '2019-03-01', 6500),
    ('Marko',    'Babić',    'Head of Sales',           'Sales',      1,    '2019-06-01', 4200),
    ('Petra',    'Jurić',    'Head of Logistics',       'Logistics',  1,    '2020-01-15', 3900),
    ('Goran',    'Kralj',    'Head of IT',              'IT',         1,    '2019-09-01', 4500),
    ('Ivana',    'Marić',    'Sales Representative',    'Sales',      2,    '2021-02-01', 2100),
    ('Luka',     'Novak',    'Sales Representative',    'Sales',      2,    '2022-05-16', 1950),
    ('Ema',      'Perić',    'Customer Support Agent',  'Sales',      5,    '2024-03-01', 1500),
    ('Tomislav', 'Šarić',    'Customer Support Agent',  'Sales',      5,    '2025-01-13', 1450),
    ('Josip',    'Tomić',    'Warehouse Manager',       'Logistics',  3,    '2020-04-01', 2300),
    ('Sara',     'Vuković',  'Delivery Coordinator',    'Logistics',  3,    '2021-09-01', 1900),
    ('Filip',    'Radić',    'Warehouse Worker',        'Logistics',  9,    '2023-06-01', 1300),
    ('Klara',    'Knežević', 'Warehouse Worker',        'Logistics',  9,    '2025-10-01', 1300),
    ('Lana',     'Grgić',    'Data Engineer',           'IT',         4,    '2022-10-03', 3200),
    ('Dario',    'Pavić',    'Database Administrator',  'IT',         4,    '2021-03-01', 4600),
    ('Mia',      'Lovrić',   'Data Engineering Intern', 'IT',         13,   '2026-07-01', 900);

COMMENT ON TABLE public.supplier IS 'Suppliers of the web shop (Exercise 9); category_id = product category they deliver';
COMMENT ON TABLE public.employee IS 'Employees of the web shop (Exercise 9); manager_id references employee (hierarchy)';

-- -------------------------------------------------------------------------------------
-- 2) Proširenje tablefunc – funkcija crosstab za PIVOT (cjelina 6)
-- -------------------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS tablefunc;

-- -------------------------------------------------------------------------------------
-- 3) Funkcija za provjeru zadataka
-- -------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.provjeri9(zadatak text, upit text)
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
        ('0', 1, 'c9d1aef0d27839cd0eeef2a1f88eb3eb', NULL),
        ('1.1', 9, '1c75e3f400bddd4b968bdec0c152e6bf', NULL),
        ('1.2', 10, '44551f9830d2d9cd3a9ab6631f325465', NULL),
        ('1.3', 3, '2ee059031de25885074083a0d441e8ec', NULL),
        ('1.4', 4, '7f7dc43c20d28ec988ad6a938a2dafef', NULL),
        ('2.1', 5, 'dde7c9bebb09a49942dff0fb29c14a9b', NULL),
        ('2.2', 4, '1db1f7126275b8984fa68cfbe1c77adc', NULL),
        ('2.3', 13, 'f8367ac1c9f834545384bc7c8af32c94', NULL),
        ('3.1', 10, '8e10e008cff86182b4d8aa4226d8f105', NULL),
        ('3.2', 1, 'c83cbfa28481d08b8268cf58fd1b16bd', NULL),
        ('3.3', 18, '45f4cb50d6329751b2173c95369a5c9e', NULL),
        ('3.4', 7, 'b4f2a8df67a03d63c710af96ea737297', NULL),
        ('4.1', 5, '6b7395fd4c38ec3c31ba7d4b9be64cc1', 'ed7a59956aba2bc58b5a23965f44a5b5'),
        ('4.2', 3, '497cba17b50f8ae2abd9e725f317eba2', '497cba17b50f8ae2abd9e725f317eba2'),
        ('5.1', 1, 'fad3d57b4bef0f4ad55dff54679164a3', NULL),
        ('5.2', 15, '1841636d8dd738037230e94393341a2f', '0223755cc86668b503eb62f90865e3fe'),
        ('5.3', 4, 'cb17c0600ed567fe694e0f388ea98774', NULL),
        ('6.1', 10, '791be7c7ea934500f425bb51e450e22f', 'ba51ebd3a88abe61c6b6530fdffddc9e'),
        ('6.2', 6, '7b8a74c95f8c655f8972a65909f7eb5e', NULL),
        ('7.1', 1, 'adea9b522e60d991ed246df7a55e7ffc', NULL),
        ('7.2', 4, '1734c99a9bca6e96e2a183a988e1f20e', NULL),
        ('7.3', 18, '86e8ed69c8e9b24ca446f44e64b241fa', '7599ba509a5542bb4295cecd04a1b17f'),
        ('7.4', 3, '70a1f0840836f5adde39f356f4c83133', '70a1f0840836f5adde39f356f4c83133')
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

    BEGIN
        EXECUTE format($q$SELECT count(*), md5(coalesce(string_agg(r, E'\n' ORDER BY r COLLATE "C"), '')),
       md5(coalesce(string_agg(r, E'\n' ORDER BY rn), ''))
FROM (SELECT t::text AS r, row_number() OVER () AS rn FROM (%s
) t) x$q$, q) INTO n, h, hr;
    EXCEPTION WHEN OTHERS THEN
        RETURN '❌ Zadatak ' || zadatak || ': upit javlja grešku – ' || SQLERRM;
    END;

    IF n <> e.broj_redaka THEN
        RETURN format('❌ Zadatak %s: upit vraća %s redaka, a očekuje se %s. Provjerite uvjete (WHERE, HAVING, JOIN, uvjet spajanja u rekurziji) i DISTINCT.',
                      zadatak, n, e.broj_redaka);
    ELSIF h <> e.sazetak THEN
        RETURN format('❌ Zadatak %s: broj redaka je dobar (%s), ali vrijednosti nisu. Provjerite stupce (točno oni iz zadatka, istim redoslijedom), uvjete i zaokruživanje.',
                      zadatak, n);
    ELSIF e.sazetak_redom IS NOT NULL AND hr <> e.sazetak_redom THEN
        RETURN '🟡 Zadatak ' || zadatak || ': retci su točni, ali redoslijed nije. Provjerite ORDER BY (ASC / DESC).';
    END IF;
    RETURN '✅ Zadatak ' || zadatak || ': točno!';
END
$fn$;

SELECT '✅ Priprema je gotova: ' || (SELECT count(*) FROM supplier) || ' dobavljača, '
       || (SELECT count(*) FROM employee) || ' zaposlenika, funkcija provjeri9 je spremna.' AS poruka;
