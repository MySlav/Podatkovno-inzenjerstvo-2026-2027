# Vježba 9 – Napredni SQL: JOIN, podupiti, CTE, rekurzija i PIVOT

Vezano uz predavanje: **5. prezentacija – Napredni SQL (1., 2. i 3. dio)** i radni list *Napredni SQL*.
Okruženje: [SQL pod](../okruzenje/README.md#pokretanje-sql-poda) (PostgreSQL 18 + pgAdmin 4), baza **`transactional`** (web-trgovina, ista kao na vježbi 6).

## Nakon vježbe znat ćete

* ponoviti `INNER` i `LEFT JOIN`, podupit s `IN` i skupovne operatore (`UNION`, `INTERSECT`, `EXCEPT`) s vježbe 6,
* koristiti `RIGHT JOIN` i `FULL JOIN` te spojiti tablicu samu sa sobom (self-join),
* pronaći apsolutnu razliku dvaju skupova (`EXCEPT` + `UNION` ili `FULL JOIN`),
* napisati korelirani podupit, podupit u `FROM` i `SELECT` te koristiti `EXISTS` / `NOT EXISTS`,
* objasniti razliku između `IN` i `EXISTS` i izbjeći zamke `IN`-a (`NOT IN` i NULL, krivi naziv stupca u podupitu),
* rastaviti upit na korake s CTE-om (`WITH`),
* obići hijerarhiju rekurzivnim CTE-om (`WITH RECURSIVE`),
* pretvoriti retke u stupce (PIVOT) uvjetnom agregacijom (`FILTER`) i funkcijom `crosstab`.

## Sadržaj mape

| Datoteka | Opis |
|---|---|
| `EX_9_priprema.sql` | stvara nove tablice `supplier` i `employee`, uključuje proširenje `tablefunc` i stvara funkciju `provjeri9` – pokrenite **jednom** prije zadataka |
| `EX_9_zadaci.sql` | pokazni primjeri i zadaci, po cjelinama |
| `EX_9_primjeri_s_prezentacije.sql` | svi upiti s prezentacije, redom – za ponavljanje |

## Kako krenuti

1. **Pokrenite SQL pod**: Podman Desktop → **Pods** → `postgres-pgadmin-pod` → **Start**.
   Ako ga još nemate, upute su u [`okruzenje/README.md`](../okruzenje/README.md#pokretanje-sql-poda).
2. Otvorite **pgAdmin** na <http://localhost:8081> (prijava `admin@admin.com` / `admin`).
   Servers → *Algebra Bernays - Data Engineering* (lozinka baze: `mypassword`) → Databases → **`transactional`** → desni klik → **Query Tool**.
3. **Priprema (jednom):** na GitHubu otvorite [`EX_9_priprema.sql`](EX_9_priprema.sql) → gumb **Copy raw file** (iznad koda) →
   zalijepite u Query Tool → **F5**. Mora se ispisati `✅ Priprema je gotova: 10 dobavljača, 15 zaposlenika, funkcija provjeri9 je spremna.`
4. **Zadaci:** na isti način kopirajte [`EX_9_zadaci.sql`](EX_9_zadaci.sql) u (novi) Query Tool i odmah ga spremite kao
   **`EX_9_zadaci_moj_rad.sql`** (ikona diskete → Save As).

> Pripremu smijete pokrenuti i više puta – tablice `supplier` i `employee` svaki se put stvore iznova (s početnim podacima).
> Ostale tablice (`customer`, `customer_order`, `product` …) priprema ne dira. Funkcija `provjeri` s vježbe 6 i dalje radi.

## Kako rješavati zadatke

Isto kao na vježbi 6, samo se funkcija zove **`provjeri9`**:

* **▶️ PRIMJER** – označite upit mišem i pritisnite **F5**. F5 bez oznake izvršava cijelu skriptu.
* **🧩 ZADATAK** – svoj upit napišite između `$$` i `$$`:
  ```sql
  SELECT provjeri9('0', $$

      SELECT (SELECT count(*) FROM supplier) AS broj_dobavljaca,
             (SELECT count(*) FROM employee) AS broj_zaposlenika

  $$);
  ```
  * samo rezultat: označite **samo svoj upit** (retke između `$$` i `$$`) → F5,
  * provjera: označite **cijeli blok** od `SELECT provjeri9(` do `$$);` → F5.
* **Predložak** – kod zadataka 4.1, 5.2 i 6.2 između `$$` i `$$` već je kostur upita. Zamijenite svaki `___` svojim kodom.
* Provjera ispisuje `✅ točno`, `❌` s objašnjenjem (krivi broj redaka, krive vrijednosti, greška u upitu), `🟡` ako su retci točni, ali redoslijed nije,
  ili `✏️` ako upita još nema ili u predlošku još ima `___`.
  Nazivi stupaca (`AS`) nisu bitni, ali stupci moraju biti **točno oni iz zadatka, tim redoslijedom**.
* **✏️ PITANJE** – odgovor napišite u komentar (redak koji počinje s `--`).

Funkcija `provjeri9` samo čita podatke i uspoređuje sažetke (md5) rezultata – točna rješenja nisu zapisana u bazi.

> **`crosstab` i navodnici:** upit unutar `crosstab(...)` je tekst, pa ga pišemo između `$src$` i `$src$`.
> To su PostgreSQL navodnici s imenom – ne sudaraju se s `$$` oko vašeg rješenja.

## Cjeline

| # | Cjelina | Radni list | Zadaci | ≈ min |
|---|---|---|---|---|
| 0 | Priprema – nove tablice i funkcija `provjeri9` | | 0 | 5 |
| 1 | `INNER` i `LEFT JOIN` (ponavljanje), `RIGHT`, `FULL JOIN` i self-join | RL 1 | 1.1 – 1.4 | 12 |
| 2 | Skupovni operatori (ponavljanje) i apsolutna razlika | RL 2 | 2.1 – 2.3 | 8 |
| 3 | Podupiti: `IN` (ponavljanje), korelirani podupit, `EXISTS` i zamke `IN`-a | RL 3 | 3.1 – 3.4 | 14 |
| 4 | CTE (`WITH`) | RL 4 (1–2) | 4.1 – 4.2 | 10 |
| 5 | Rekurzivni CTE: hijerarhija zaposlenika | RL 4 (3–6) | 5.1 – 5.3 | 12 |
| 6 | PIVOT: `FILTER` i `crosstab` | – | 6.1 – 6.2 | 8 |
| 7 | ⭐ Dodatni zadaci | | 7.1 – 7.4 | za brže ili doma |

Zadaci ne ovise jedan o drugome – ako zapnete, prijeđite na sljedeći. Zadaci s ⭐ nisu obavezni i ne predaju se.

## Baza `transactional`

Tablice web-trgovine s vježbe 6 (10 kategorija, 50 proizvoda, 104 kupca, 512 narudžbi, 1333 stavke, uplate i pošiljke) i **dvije nove**:

| Tablica | Stupci |
|---|---|
| `supplier` **(novo)** | `id_supplier` PK, `supplier_name`, `city`, `country`, `category_id` FK → `category` (kategorija koju dobavljač isporučuje; NULL = još nije dodijeljena) |
| `employee` **(novo)** | `id_employee` PK, `first_name`, `last_name`, `job_title`, `department`, `manager_id` FK → `employee`, `hire_date`, `salary` |
| `category` | `id_category` PK, `category_name` |
| `product` | `id_product` PK, `category_id` FK, `sku`, `product_name`, `price`, `active`, `created_at` |
| `customer` | `id_customer` PK, `first_name`, `last_name`, `email`, `phone`, `address`, `city`, `country`, `created_at`, `updated_at` |
| `customer_order` | `id_customer_order` PK, `customer_id` FK, `order_date`, `status` |
| `order_item` | `id_order_item` PK, `customer_order_id` FK, `product_id` FK, `quantity`, `unit_price` |
| `payment` | `id_payment` PK, `customer_order_id` FK, `payment_date`, `payment_method`, `amount`, `status` |
| `shipment` | `id_shipment` PK, `customer_order_id` FK, `shipment_date`, `delivery_date`, `carrier`, `tracking_number`, `status` |

`employee.manager_id` pokazuje na nadređenog u **istoj** tablici (direktorica nema nadređenog – NULL), pa tablica opisuje hijerarhiju od 4 razine.
Gradovi kupaca (`customer.city`) upisani su neuredno (`' Zagreb'`, `'ZAGREB'`, `'zagreb'`) – prije usporedbe s gradovima dobavljača očistite ih s `initcap(trim(city))`.
