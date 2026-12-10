# Vježba 10 – Napredni SQL: window funkcije, ROLLUP / CUBE i plan izvršavanja

Vezano uz predavanje: **6. prezentacija – Napredni SQL (4. i 5. dio)** i radne listove *Window funkcije i proširenja GROUP BY*.
Okruženje: [SQL pod](../okruzenje/README.md#pokretanje-sql-poda) (PostgreSQL 18 + pgAdmin 4), baza **`transactional`** (web-trgovina, ista kao na vježbama 6 i 9).

## Nakon vježbe znat ćete

* objasniti razliku između `GROUP BY` i window funkcije (`OVER`) i koristiti `PARTITION BY` i `ORDER BY` unutar `OVER`,
* izračunati udio u ukupnom (`sum(…) OVER ()`) i kumulativni zbroj (`sum(…) OVER (ORDER BY …)`),
* rangirati retke s `ROW_NUMBER`, `RANK` i `DENSE_RANK` i objasniti razliku kod jednakih vrijednosti,
* pronaći „top N u svakoj skupini” i ukloniti duplikate (rang u CTE-u, pa `WHERE`),
* usporediti redak s prethodnim i sljedećim (`LAG`, `LEAD`) i dohvatiti prvu vrijednost u skupini (`FIRST_VALUE`),
* objasniti zašto window funkcija ne smije u `WHERE` (logički redoslijed izvršavanja upita),
* napraviti međuzbrojeve i ukupne zbrojeve s `ROLLUP`, `CUBE` i `GROUPING SETS` te ih označiti s `GROUPING()`,
* pokrenuti i pročitati plan izvršavanja (`EXPLAIN`, `EXPLAIN ANALYZE`) i vidjeti učinak indeksa.

## Sadržaj mape

| Datoteka | Opis |
|---|---|
| `EX_10_priprema.sql` | stvara nove tablice `prodaja` i `web_log` i funkciju `provjeri10` – pokrenite **jednom** prije zadataka |
| `EX_10_zadaci.sql` | pokazni primjeri i zadaci, po cjelinama |
| `EX_10_primjeri_s_prezentacije.sql` | svi upiti s prezentacije, redom – za ponavljanje |

## Kako krenuti

1. **Pokrenite SQL pod**: Podman Desktop → **Pods** → `postgres-pgadmin-pod` → **Start**.
   Ako ga još nemate, upute su u [`okruzenje/README.md`](../okruzenje/README.md#pokretanje-sql-poda).
2. Otvorite **pgAdmin** na <http://localhost:8081> (prijava `admin@admin.com` / `admin`).
   Servers → *Algebra Bernays - Data Engineering* (lozinka baze: `mypassword`) → Databases → **`transactional`** → desni klik → **Query Tool**.
3. **Priprema (jednom):** na GitHubu otvorite [`EX_10_priprema.sql`](EX_10_priprema.sql) → gumb **Copy raw file** (iznad koda) →
   zalijepite u Query Tool → **F5**. Nakon nekoliko sekundi mora se ispisati
   `✅ Priprema je gotova: 8 prodaja, 200000 posjeta u web_log, funkcija provjeri10 je spremna.`
4. **Zadaci:** na isti način kopirajte [`EX_10_zadaci.sql`](EX_10_zadaci.sql) u (novi) Query Tool i odmah ga spremite kao
   **`EX_10_zadaci_moj_rad.sql`** (ikona diskete → Save As).

> Pripremu smijete pokrenuti i više puta – tablice `prodaja` i `web_log` svaki se put stvore iznova, a s njima nestanu i indeksi
> koje ste na `web_log` napravili u cjelini 5 (korisno ako želite ponoviti EXPLAIN „prije indeksa”).
> Ostale tablice (`customer`, `customer_order`, `product` …) priprema ne dira. Funkcije `provjeri` (vježba 6) i `provjeri9` (vježba 9) i dalje rade.

## Kako rješavati zadatke

Isto kao na vježbama 6 i 9, samo se funkcija zove **`provjeri10`**:

* **▶️ PRIMJER** – označite upit mišem i pritisnite **F5**. F5 bez oznake izvršava cijelu skriptu.
* **🧩 ZADATAK** – svoj upit napišite između `$$` i `$$`:
  ```sql
  SELECT provjeri10('0', $$

      SELECT (SELECT count(*) FROM prodaja) AS broj_prodaja,
             (SELECT count(*) FROM web_log) AS broj_posjeta

  $$);
  ```
  * samo rezultat: označite **samo svoj upit** (retke između `$$` i `$$`) → F5,
  * provjera: označite **cijeli blok** od `SELECT provjeri10(` do `$$);` → F5.
* **Predložak** – kod zadataka 1.3, 2.2 i 4.4 između `$$` i `$$` već je kostur upita. Zamijenite svaki `___` svojim kodom.
* Provjera ispisuje `✅ točno`, `❌` s objašnjenjem (krivi broj redaka, krive vrijednosti, greška u upitu), `🟡` ako su retci točni, ali redoslijed nije,
  ili `✏️` ako upita još nema ili u predlošku još ima `___`.
  Nazivi stupaca (`AS`) nisu bitni, ali stupci moraju biti **točno oni iz zadatka, tim redoslijedom**.
* **✏️ PITANJE** – odgovor napišite u komentar (redak koji počinje s `--`).

Funkcija `provjeri10` samo čita podatke i uspoređuje sažetke (md5) rezultata – točna rješenja nisu zapisana u bazi.

> **EXPLAIN (cjelina 5):** upite s `EXPLAIN` / `EXPLAIN ANALYZE` pokrećete **sami** (označite → F5) i rezultat čitate u Data Outputu.
> U `provjeri10` ide samo upit **bez** `EXPLAIN`. pgAdmin prikazuje rezultat **zadnje** naredbe – ako je označeno više naredbi, vidjet ćete samo zadnju.
> Vremena (`Execution Time`) kod svakoga su malo drukčija – gledamo red veličine.

## Cjeline

| # | Cjelina | Radni list | Zadaci | ≈ min |
|---|---|---|---|---|
| 0 | Priprema – nove tablice i funkcija `provjeri10` | | 0 | 5 |
| 1 | Agregatne window funkcije: `SUM`, `AVG`, `COUNT` … `OVER` | RL 1 | 1.1 – 1.4 | 14 |
| 2 | Rangiranje: `ROW_NUMBER`, `RANK`, `DENSE_RANK`; top N i duplikati | RL 2 (1–3) | 2.1 – 2.4 | 15 |
| 3 | Vrijednosti iz drugih redaka: `LAG`, `LEAD`, `FIRST_VALUE` | RL 2 (4–6) | 3.1 – 3.4 | 12 |
| 4 | Proširenja `GROUP BY`: `ROLLUP`, `CUBE`, `GROUPING SETS` | RL 3 (1–4) | 4.1 – 4.4 | 14 |
| 5 | Plan izvršavanja (`EXPLAIN`), indeksi i dobre prakse | RL 3 (5–6) | 5.1 – 5.3 | 12 |
| 6 | ⭐ Dodatni zadaci | | 6.1 – 6.4 | za brže ili doma |

Zadaci ne ovise jedan o drugome – ako zapnete, prijeđite na sljedeći. Zadaci s ⭐ nisu obavezni i ne predaju se.

## Baza `transactional`

Tablice web-trgovine s vježbe 6 (10 kategorija, 50 proizvoda, 104 kupca, 512 narudžbi, 1333 stavke, uplate i pošiljke) i **dvije nove**:

| Tablica | Stupci |
|---|---|
| `prodaja` **(novo)** | `id_prodaja` PK, `prodavac`, `regija`, `mjesec`, `iznos` – tablica „Prodaja” iz radnih listova (8 redaka) |
| `web_log` **(novo)** | `id_log` PK, `customer_id`, `event_time`, `page` (home, search, product, cart, checkout), `device` (desktop, mobile, tablet), `response_ms` – 200 000 posjeta stranicama |
| `category` | `id_category` PK, `category_name` |
| `product` | `id_product` PK, `category_id` FK, `sku`, `product_name`, `price`, `active`, `created_at` |
| `customer` | `id_customer` PK, `first_name`, `last_name`, `email`, `phone`, `address`, `city`, `country`, `created_at`, `updated_at` |
| `customer_order` | `id_customer_order` PK, `customer_id` FK, `order_date`, `status` |
| `order_item` | `id_order_item` PK, `customer_order_id` FK, `product_id` FK, `quantity`, `unit_price` |
| `payment` | `id_payment` PK, `customer_order_id` FK, `payment_date`, `payment_method`, `amount`, `status` |
| `raw.customer_signup` | sirove prijave kupaca iz CSV datoteka (shema `raw`, vježba 4) – neke su učitane dvaput (zadatak 2.4) |

**Prihod** u zadacima uvijek znači `sum(oi.quantity * oi.unit_price)` na **isporučenim** narudžbama (`status = 'delivered'`), kao na vježbi 9.
Stupac `mjesec` u tablici `prodaja` je tekst – sortiranje radi jer je „Siječanj” abecedno prije „Veljače”.
