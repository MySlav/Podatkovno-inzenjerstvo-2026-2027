# Vježba 11 – Standardizacija, normalizacija, clipping, scrubbing i binning

Vezano uz predavanje: **7. prezentacija – Standardizacija i normalizacija podataka, Clipping, Binning i Scrubbing** i radne listove 1–4 uz nju.
Trajanje: 90 minuta. Okruženje: [Jupyter pod](../okruzenje/README.md).

## Nakon vježbe znat ćete

* razlikovati **standardizaciju podataka** (ujednačavanje zapisa: formati, nazivi, tipovi) od **normalizacije** (promjena skale: min-max, Z-score, logaritam) i od normalizacije baze podataka (1NF–3NF),
* standardizirati nazive (kategorijska dosljednost) i datume iz više izvora te izbjeći zamke `format="mixed"` i izgubljenih vodećih nula,
* primijeniti min-max, Z-score i logaritamsko skaliranje (`log1p` kod nula) i objasniti razliku između populacijske i uzoračke standardne devijacije (`ddof`),
* ograničiti ekstremne vrijednosti (*clipping*) i razlikovati to od čišćenja pogrešaka (*scrubbing*),
* binirati podatke: jednaka širina (`pd.cut`), jednaka učestalost (`pd.qcut`), prilagođeni binovi s oznakama,
* izabrati i obrazložiti metodu za zadani problem,
* ⭐ napraviti iste transformacije u SQL-u (window funkcije, `CASE`) i primijeniti spremljene parametre na nove podatke.

## Sadržaj mape

| Datoteka / mapa | Opis |
|---|---|
| `EX_11_Standardizacija_normalizacija_binning.ipynb` | bilježnica s teorijom, demo kodom i zadacima |
| `provjere.py` | provjere zadataka koje bilježnica poziva u ćelijama ✅ (ne treba je otvarati ni mijenjati) |
| `podaci/kupci_adrespro.csv` | izmišljeni kupci tvrtke AdresPro iz radnog lista 1 (prošireno), iz tri izvora |
| `podaci/cars.csv` | tehnički podaci i cijene automobila (isti kao na vježbi 7) |
| `podaci/titanic.csv` | putnici Titanica (`train.csv` s vježbe 7) |

## Kako krenuti

1. Povucite novosti (`git pull`) – vidi [glavni README](../README.md#prije-svake-vježbe-povlačenje-novosti).
2. Otvorite `EX_11_Standardizacija_normalizacija_binning.ipynb` i odmah ga spremite kao **`EX_11_moj_rad.ipynb`** (File → Save Notebook As…).
3. Pokrenite ćelije cjeline 0 – učitavaju biblioteke, provjere i podatke. Ništa se ne instalira.
4. Ćelije pokrećite redom. Upute su u bilježnici:
   * 📖 teorija (s brojem slajda s predavanja),
   * ▶️ demo,
   * 🧩 zadatak – zamijenite `...` svojim kodom,
   * ✅ provjera – ispisuje ✅ ili objašnjava što ne valja,
   * ✏️ odgovor u markdown ćeliji,
   * ⭐ dodatni zadatak.

## Cjeline

| # | Cjelina | Podaci | ≈ min |
|---|---|---|---|
| 0 | Priprema okruženja | – | 5 |
| 1 | Standardizacija podataka: formati, nazivi, tipovi | kupci tvrtke AdresPro | 15 |
| 2 | Scrubbing – podsjetnik na vježbu 7 | ocjene studenata (radni list 4) | 6 |
| 3 | Normalizacija: linearno skaliranje (min-max) i Z-score | radni list 2, automobili | 15 |
| 4 | Logaritamsko skaliranje | radni list 3, automobili, Titanic | 12 |
| 5 | Clipping | radni list 4, automobili | 7 |
| 6 | Binning (diskretizacija) | radni list 4, Titanic | 13 |
| 7 | Koju metodu odabrati i zašto? | scenariji | 8 |
| 8 | ⭐ Most prema SQL-u: iste transformacije u SQL-u | automobili (SQLite) | doma |
| 9 | ⭐ Završni zadatak: parametri transformacija u cjevovodu | automobili | doma |

Cjeline 8 i 9 nisu obavezne na satu – dovršite ih samostalno kod kuće. Ne predaju se; ćelije s provjerom ispisuju je li rješenje točno.

## Izvori podataka

* Automobili – [Kaggle: Car Features and MSRP](https://www.kaggle.com/datasets/CooperUnion/cardataset), CooperUnion
* Titanic – [Kaggle: Titanic – Machine Learning from Disaster](https://www.kaggle.com/c/titanic)
* Kupci AdresPro – izmišljeni podaci, prema radnom listu 1 uz 7. predavanje
