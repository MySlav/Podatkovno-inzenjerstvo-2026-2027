# Okruženje za vježbe

Sve tehnologije pokrećemo u **Podman** podovima, pa svi rade u istom okruženju kao na nastavi.
Upute za instalaciju (WSL 2, Podman Desktop, Git) dobili ste na početku semestra na platformi kolegija.

| Datoteka | Što pokreće | Za koje vježbe |
|---|---|---|
| [`anaconda_jupyter.yaml`](anaconda_jupyter.yaml) | Jupyter Notebook s Anaconda distribucijom (pandas, numpy, matplotlib, seaborn, scikit-learn …) | EX_5, EX_7 |
| [`sql_pod.yaml`](sql_pod.yaml) | PostgreSQL 18 (baze `transactional` i `dwh` s podacima web-trgovine) i pgAdmin 4 | EX_6 i dalje |

## Pokretanje Jupyter poda

1. Preuzmite `anaconda_jupyter.yaml` na računalo (na GitHubu: otvorite datoteku → gumb **Download raw file**).
2. **Podman Desktop → Pods → Play Kubernetes YAML** → odaberite datoteku → **Play**.
   (Ili u terminalu: `podman kube play anaconda_jupyter.yaml`.)
3. Prvo pokretanje preuzima sliku od nekoliko GB – pričekajte da završi.
4. **Containers → jupyter-notebook-anaconda → Logs**: kopirajte adresu oblika `http://127.0.0.1:8888/tree?token=…` i otvorite je u pregledniku.

Datoteke se spremaju u Podman volumen `notebook-storage-pvc` (mapa `/opt/notebooks` u spremniku),
pa ostaju sačuvane i kad zaustavite i ponovno pokrenete pod.

Sljedeći put pod samo pokrenete (**Pods → jupyter-notebook-anaconda → Start**) i ponovno uzmete adresu s tokenom iz Logs.

Kako u pod preuzeti materijale s ovog repozitorija, opisano je u [glavnom README-u](../README.md#prvi-put-preuzimanje-repozitorija).

## Pokretanje SQL poda

1. Preuzmite `sql_pod.yaml` na računalo (na GitHubu: otvorite datoteku → gumb **Download raw file**).
2. **Podman Desktop → Pods → Play Kubernetes YAML** → odaberite datoteku → **Play**.
   (Ili u terminalu: `podman kube play sql_pod.yaml`.)
3. Prvo pokretanje preuzima slike `postgres:18` i `dpage/pgadmin4` i puni bazu podacima – pričekajte minutu-dvije.
4. Otvorite **pgAdmin** na <http://localhost:8081> i prijavite se s `admin@admin.com` / `admin`.
5. Poslužitelj **Algebra Bernays - Data Engineering** je već upisan. Kod prvog spajanja upišite lozinku baze `mypassword` (možete označiti *Save password*).
6. Databases → **`transactional`** → desni klik → **Query Tool**.

| Što | Vrijednost |
|---|---|
| pgAdmin | <http://localhost:8081>, `admin@admin.com` / `admin` |
| PostgreSQL s vašeg računala (DBeaver, VS Code …) | `localhost:5433`, korisnik `myuser`, lozinka `mypassword` |
| PostgreSQL iz drugog poda (npr. Jupyter) | `postgres-pgadmin-pod:5432` (ili IP računala) – `localhost:5433` iz spremnika ne radi |
| Baze | `transactional` (shema `public` = web-trgovina, shema `raw` = sirovi podaci), `dwh` (star shema) |

Podaci su u Podman volumenu `de-postgres18-data`, a spremljene skripte iz pgAdmina u `de-pgadmin-data` – ostaju sačuvani kad zaustavite i ponovno pokrenete pod.
Sljedeći put pod samo pokrenete: **Pods → postgres-pgadmin-pod → Start**.

Ako želite bazu vratiti na početno stanje: zaustavite i obrišite pod, obrišite volumen `de-postgres18-data` (Podman Desktop → Volumes) i ponovno pokrenite YAML.
Tada ponovno pokrenite i `EX_6_priprema.sql`.
