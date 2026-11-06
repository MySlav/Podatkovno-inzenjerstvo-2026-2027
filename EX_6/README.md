# Vježba 6 – Osnove SQL-a u PostgreSQL-u

Vezano uz predavanja: **4. prezentacija – SQL osnove** i **5. prezentacija – Napredni SQL (JOIN, skupovni operatori, podupiti)**.
Okruženje: [SQL pod](../okruzenje/README.md#pokretanje-sql-poda) (PostgreSQL 18 + pgAdmin 4), baza **`transactional`** (web-trgovina).

## Nakon vježbe znat ćete

* napisati upit sa `SELECT`, `FROM`, `WHERE`, `ORDER BY` i `LIMIT` te dati stupcima nove nazive (`AS`),
* kombinirati uvjete (`AND`, `OR`, `NOT`, zagrade) i koristiti `LIKE`, `ILIKE`, `IN`, `BETWEEN` i `IS NULL`,
* izračunati sažetke s agregatnim funkcijama (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), grupirati s `GROUP BY` i filtrirati grupe s `HAVING`,
* spojiti dvije ili tri tablice (`JOIN`, `LEFT JOIN`) i pronaći retke bez para,
* koristiti jednostavne podupite i skupovne operatore (`UNION`, `INTERSECT`, `EXCEPT`).

## Sadržaj mape

| Datoteka | Opis |
|---|---|
| `EX_6_priprema.sql` | stvara funkciju `provjeri` u bazi `transactional` – pokrenite **jednom** prije zadataka |
| `EX_6_zadaci.sql` | pokazni primjeri i zadaci, po cjelinama |
| `EX_6_primjeri_s_prezentacije.sql` | svi upiti s prezentacije, redom – za ponavljanje |

## Kako krenuti

1. **Pokrenite SQL pod**: Podman Desktop → **Pods** → `postgres-pgadmin-pod` → **Start**.
   Ako ga još nemate, upute su u [`okruzenje/README.md`](../okruzenje/README.md#pokretanje-sql-poda).
2. Otvorite **pgAdmin** na <http://localhost:8081> (prijava `admin@admin.com` / `admin`).
   Servers → *Algebra Bernays - Data Engineering* (lozinka baze: `mypassword`) → Databases → **`transactional`** → desni klik → **Query Tool**.
3. **Priprema (jednom):** na GitHubu otvorite [`EX_6_priprema.sql`](EX_6_priprema.sql) → gumb **Copy raw file** (iznad koda) →
   zalijepite u Query Tool → **F5**. Mora se ispisati `✅ Funkcija provjeri je spremna.`
4. **Zadaci:** na isti način kopirajte [`EX_6_zadaci.sql`](EX_6_zadaci.sql) u (novi) Query Tool i odmah ga spremite kao
   **`EX_6_zadaci_moj_rad.sql`** (ikona diskete → Save As). Datoteka se sprema u pgAdmin (volumen poda) i ostaje i nakon ponovnog pokretanja.

> Repozitorij ne treba klonirati za ovu vježbu – pgAdmin radi u pregledniku, pa je kopiranje skripte s GitHuba najbrže.
> Tko radi s klonom repozitorija na računalu, skriptu može otvoriti i u pgAdminu: Query Tool → **Open File** → ikona **Upload**.

## Kako rješavati zadatke

* **▶️ PRIMJER** – označite upit mišem i pritisnite **F5**. F5 bez oznake izvršava cijelu skriptu.
* **🧩 ZADATAK** – svoj upit napišite između `$$` i `$$`:
  ```sql
  SELECT provjeri('2.3', $$

      SELECT first_name, last_name, email
      FROM customer
      WHERE phone IS NULL

  $$);
  ```
  * samo rezultat: označite **samo svoj upit** (retke između `$$` i `$$`) → F5,
  * provjera: označite **cijeli blok** od `SELECT provjeri(` do `$$);` → F5.
* Provjera ispisuje `✅ točno`, `❌` s objašnjenjem (krivi broj redaka, krive vrijednosti, greška u upitu) ili `🟡` ako su retci točni, ali redoslijed nije.
  Nazivi stupaca (`AS`) nisu bitni, ali stupci moraju biti **točno oni iz zadatka, tim redoslijedom**.
* **✏️ PITANJE** – odgovor napišite u komentar (redak koji počinje s `--`).

Funkcija `provjeri` samo čita podatke i uspoređuje sažetke (md5) rezultata – točna rješenja nisu zapisana u bazi.

## Cjeline

| # | Cjelina | Zadaci | ≈ min |
|---|---|---|---|
| 0 | Priprema – provjera veze i funkcije `provjeri` | 0 | 5 |
| 1 | `SELECT`, alias (`AS`) i `DISTINCT` | 1.1 – 1.3 | 8 |
| 2 | `WHERE`, `AND` / `OR` / `NOT` i `NULL` | 2.1 – 2.4 | 10 |
| 3 | `LIKE`, `IN`, `BETWEEN`, `ORDER BY` i `LIMIT` | 3.1 – 3.4 | 12 |
| 4 | Agregatne funkcije, `GROUP BY` i `HAVING` | 4.1 – 4.5 | 14 |
| 5 | Spajanje tablica (`JOIN`) | 5.1 – 5.4 | 14 |
| 6 | Podupiti i skupovni operatori | 6.1 – 6.3 | 10 |
| 7 | ⭐ Dodatni zadaci | 7.1 – 7.4 | za brže ili doma |

Zadaci ne ovise jedan o drugome – ako zapnete, prijeđite na sljedeći. Zadaci s ⭐ nisu obavezni i ne predaju se.

## Baza `transactional`

Generirani (ali za sve jednaki) podaci web-trgovine: 10 kategorija, 50 proizvoda, 104 kupca, 512 narudžbi (1. 1. 2024. – 30. 9. 2026.), 1333 stavke, uplate i pošiljke.
Dio podataka je namjerno „neuredan” (npr. države i gradovi pisani na više načina) – to ćemo čistiti na idućim vježbama.

| Tablica | Stupci |
|---|---|
| `category` | `id_category` PK, `category_name` |
| `product` | `id_product` PK, `category_id` FK, `sku`, `product_name`, `price`, `active`, `created_at` |
| `customer` | `id_customer` PK, `first_name`, `last_name`, `email`, `phone`, `address`, `city`, `country`, `created_at`, `updated_at` |
| `customer_order` | `id_customer_order` PK, `customer_id` FK, `order_date`, `status` |
| `order_item` | `id_order_item` PK, `customer_order_id` FK, `product_id` FK, `quantity`, `unit_price` |
| `payment` | `id_payment` PK, `customer_order_id` FK, `payment_date`, `payment_method`, `amount`, `status` |
| `shipment` | `id_shipment` PK, `customer_order_id` FK, `shipment_date`, `delivery_date`, `carrier`, `tracking_number`, `status` |
