-- =====================================================================================
--  Podatkovno inženjerstvo – Vježba 6: PRIPREMA (pokrenite JEDNOM, u bazi transactional)
-- =====================================================================================
--  pgAdmin: Servers → Algebra Bernays - Data Engineering → Databases → transactional
--           → desni klik → Query Tool → zalijepite cijelu ovu datoteku → F5.
--  Rezultat: poruka „CREATE FUNCTION” i redak „✅ Funkcija provjeri je spremna.”
--
--  Stvara funkciju provjeri(zadatak, upit) koja izvrši vaš upit i usporedi rezultat s očekivanim.
--  Uspoređuju se samo sažeci (md5) – točan rezultat nije zapisan ovdje.
--  Funkcija samo čita podatke; ništa u bazi ne mijenja. Ponovno pokretanje ničemu ne smeta.
-- =====================================================================================

CREATE OR REPLACE FUNCTION public.provjeri(zadatak text, upit text)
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
        ('0', 1, '38ea01c685fc40086150aa5dd65e7b79', NULL),
        ('1.1', 50, '20adce9a24e859b14dce13998c6c2b93', NULL),
        ('1.2', 3, '64ae4f24956d7fa1c131100e60cdcab2', NULL),
        ('1.3', 11, 'ef665ea8a627f57a241b447b87d869e7', NULL),
        ('2.1', 11, '84a047afc9fdf0b275ddf7cb31e092e4', NULL),
        ('2.2', 61, '28cbd129ecee96dc753f9c6a11e81fa4', NULL),
        ('2.3', 11, '5ceaa21510c0d92e2ef1f9a8b6c60009', NULL),
        ('2.4', 6, '8dec9ab10f2577e73db64c4f5af25d29', NULL),
        ('3.1', 4, '56c7d21049e15ff1a10dfea03841a212', 'd5e2b5a84e096573f98085ed5337a17e'),
        ('3.2', 9, 'b73e0d1caa20ee0d70b8cc393d78d266', NULL),
        ('3.3', 43, '695a46a64f2a7f14fd62be6ef8044bfa', '695a46a64f2a7f14fd62be6ef8044bfa'),
        ('3.4', 5, '0f210b435156fe19bf30e818b3a071b9', '2c82629cbc45b4a037e920f32715a9b2'),
        ('4.1', 1, '30e287b4840e867a328192575dd3b754', NULL),
        ('4.2', 3, '0ce2271d66b6ceaa2243ef5ae6f0a184', NULL),
        ('4.3', 9, 'd6dfe015ce9b1054b014c98b559adcbf', NULL),
        ('4.4', 7, 'd30d457fa2a57280bbbc3c25022adcf0', NULL),
        ('4.5', 3, '67ebb2b3d60f7e03db9fa777746698a6', '67ebb2b3d60f7e03db9fa777746698a6'),
        ('5.1', 50, 'a5479e959de3c1d78d6ba75173f4dc6e', NULL),
        ('5.2', 10, 'fdb4ab5f3d7e6e43c2acf94dc1229bea', '581afb953d6e1096c6110388f8c11394'),
        ('5.3', 10, '8d8434783c79cd6adb6a5810ca4b41c4', '819b9f7b307894c0be5b84eb16aaeece'),
        ('5.4', 11, '332ba01b6190002512679ef1564cb17d', NULL),
        ('6.1', 33, 'af0f50ae49dc2af245e84c8986ba6485', NULL),
        ('6.2', 51, '7541539f0ed7bc15ab8cfeb13831fc4b', NULL),
        ('6.3', 3, 'e949257398e7473b18df04183bf215c6', NULL),
        ('7.1', 2, 'fbedabc98900c5e66cc2a8adc2c9c22b', NULL),
        ('7.2', 14, 'f1feb41a96885327daa1d0be5f9e5749', '0f8e190b1e8960c25ac092890b9084d5'),
        ('7.3', 5, '6b7395fd4c38ec3c31ba7d4b9be64cc1', 'ed7a59956aba2bc58b5a23965f44a5b5'),
        ('7.4', 57, '64804d6fbc9a2e5a0b3fd565c6b09aa7', NULL)
    ) AS v(oznaka, broj_redaka, sazetak, sazetak_redom)
    WHERE v.oznaka = trim(zadatak);

    IF NOT FOUND THEN
        RETURN '⚠️ Ne postoji zadatak s oznakom ' || coalesce(zadatak, 'NULL') || '. Oznaka je npr. ''2.1''.';
    END IF;

    q := regexp_replace(coalesce(upit, ''), ';\s*$', '');          -- točka-zarez na kraju nije problem
    IF btrim(regexp_replace(q, '--[^\n]*', '', 'g'), E' \t\r\n') = '' THEN
        RETURN '✏️ Zadatak ' || zadatak || ': između $$ i $$ još nema upita.';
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
        RETURN format('❌ Zadatak %s: upit vraća %s redaka, a očekuje se %s. Provjerite uvjete (WHERE, HAVING, JOIN) i DISTINCT.',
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

SELECT '✅ Funkcija provjeri je spremna.' AS poruka;
