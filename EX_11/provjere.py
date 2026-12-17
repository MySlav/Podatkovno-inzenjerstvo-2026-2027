"""Provjere zadataka za Vježbu 11.

Bilježnica poziva funkcije iz ove datoteke u ćelijama "✅ Provjera".
Očekivani rezultati spremljeni su kao sažeci (hash), a ne kao brojevi – rješenje morate izračunati sami.
Ako nakon `git pull` dobijete novu verziju ove datoteke, ponovno pokrenite ćelije cjeline 0.
"""
import hashlib

import numpy as np
import pandas as pd

_OCEKIVANO = {'z1': '7d7d00828e921e69',
 'z10': '20b3aa3696432201',
 'z11_p': 'cbf4169725f9771c',
 'z11_r': '9e9fee8e4938f6f8',
 'z11_t': '9663ac63eeea04b9',
 'z2': '3a16321c5b9225f6',
 'z3_ciste': '16ff5862c0f9f3c5',
 'z3_dup': '39974c2a8ac83f33',
 'z3_izvan': '39974c2a8ac83f33',
 'z4_mm': '31aeb3139006a6d3',
 'z4_mm_ab': 'df10b343ebea2a97',
 'z4_z': '9b9f359980f9dd43',
 'z5_inf': 'b1970a4345fba19d',
 'z5_ln': '3aa2e32ecd8a593c',
 'z5_log1p': 'be8c65c38275c8e5',
 'z5_skew': '487f0a4e2c0743b5',
 'z6_broj': '800ee2fc88d23a65',
 'z6_clip': 'fd4d2463096eafb0',
 'z6_granica': 'ec2b7974262b1bb9',
 'z6_soba': 'ff84965f610e8fc4',
 'z7_pril': '9b3f5dbbb510d021',
 'z7_sir': '8c6c9219046aa496',
 'z8_dob': 'ab8d619febc24ddf',
 'z8_frekv': '2c46db632b7596f1',
 'z8_prez': '60d17ea54ac5cae8',
 'z8_sir': '722b1ca6f47481d3'}


# ---------------------------------------------------------------- pomoćne funkcije

def _norm(x):
    if isinstance(x, (list, tuple, np.ndarray, pd.Series)):
        return "(" + ",".join(_norm(v) for v in list(x)) + ")"
    if isinstance(x, (bool, np.bool_)):
        return str(bool(x))
    if isinstance(x, (int, float, np.integer, np.floating)):
        v = float(x)
        if v != v:
            return "nan"
        return f"{round(v, 3) + 0.0:.3f}"
    return str(x)


def _sazetak(x):
    return hashlib.sha256(("ex11|" + _norm(x)).encode("utf-8")).hexdigest()[:16]


def _tocno(kljuc, vrijednost):
    try:
        return _sazetak(vrijednost) == _OCEKIVANO[kljuc]
    except Exception:
        return False


def _nije_rijeseno(*vrijednosti):
    if any(v is ... for v in vrijednosti):
        raise AssertionError("❌ Zadatak još nije riješen – zamijeni `...` svojim kodom i ponovno pokreni ćeliju zadatka.")


def _provjeri(uvjet, poruka_greske, poruka_ok="✅ Točno!"):
    if not uvjet:
        raise AssertionError("❌ " + poruka_greske)
    print(poruka_ok)


def _sigurno(test):
    try:
        return bool(test())
    except Exception:
        return False


def _sigurno_ispis(f):
    try:
        return f()
    except Exception:
        return "(ne može se ispisati)"


def _brojevi(x):
    """Pretvara rezultat (Series, lista, skalar) u listu float vrijednosti."""
    return [float(v) for v in np.ravel(np.asarray(x, dtype=float))]


# ---------------------------------------------------------------- 1. standardizacija

def zadatak_1(kupci_std):
    _nije_rijeseno(kupci_std["drzava"].iloc[0])
    drzava = kupci_std["drzava"]
    if drzava.isna().any():
        nedostaje = kupci_std.loc[drzava.isna(), "ime"].tolist()
        raise AssertionError(f"❌ Neki kupci nemaju državu ({', '.join(nedostaje)}) – njihova varijanta nije u rječniku. "
                             "Pogledaj kupci['drzava'] u tim retcima (malim slovima, bez razmaka).")
    _provjeri(set(drzava) == {"Hrvatska", "SAD", "Njemačka"},
              f"Dopuštene su samo vrijednosti Hrvatska, SAD i Njemačka, a imaš: {sorted(set(drzava))}.")
    _provjeri(_tocno("z1", sorted(drzava.value_counts().items())),
              "Broj kupaca po državi nije dobar – je li neka varijanta prevedena u krivu državu?",
              "✅ Točno! Umjesto 13 različitih zapisa sada imamo 3 države.")


def zadatak_2(kupci_std):
    datum = kupci_std["datum_registracije"]
    _provjeri(pd.api.types.is_datetime64_any_dtype(datum),
              "Stupac datum_registracije nije tipa datetime – jesi li svaki dio pretvorio s pd.to_datetime(…, format=fmt)?")
    _provjeri(datum.notna().all() and len(datum) == len(kupci_std),
              "Neki datumi nedostaju – je li svaki izvor (web, telefon, partner) dodan u listu dijelovi?")
    _provjeri(_tocno("z2", datum.dt.strftime("%Y-%m-%d").tolist()),
              "Neki datum je pogrešan – provjeri da svaki izvor koristi SVOJ format iz rječnika formati.",
              "✅ Točno! John Smith registrirao se 12. kolovoza 2025., a Ana Kovač 5. ožujka 2026.")


# ---------------------------------------------------------------- 2. scrubbing

def zadatak_3(broj_duplikata, broj_izvan_raspona, ocjene_ciste):
    _nije_rijeseno(broj_duplikata, broj_izvan_raspona, ocjene_ciste)
    _provjeri(_tocno("z3_dup", broj_duplikata), "a) Broj duplikata nije dobar – duplicated() označava ponovljene retke, a zbroji ih sum().")
    _provjeri(_tocno("z3_izvan", broj_izvan_raspona),
              "b) Broj ocjena izvan raspona nije dobar – ~ocjene['Ocjena'].between(1, 5), pa sum().")
    _provjeri(_sigurno(lambda: _tocno("z3_ciste", [len(ocjene_ciste), ocjene_ciste["Ocjena"].isna().sum(),
                                                   ocjene_ciste["Ocjena"].sum()])),
              "c) Očišćena tablica nije dobra – treba imati 5 redaka (bez duplikata), a ocjene 7 i 0 trebaju postati NaN (redci ostaju).",
              "✅ Točno! Duplikati su uklonjeni, a pogrešne ocjene označene kao nedostajuće – njih treba provjeriti u izvoru.")


# ---------------------------------------------------------------- 3. min-max i Z-score

def zadatak_4(min_max, z_score):
    dob = pd.Series([25, 30, 45, 50, 22, 60, 35, 28])
    rezultati = pd.Series([65, 70, 75, 80, 60])
    temp = pd.Series([-10, 0, 15, 40])
    _nije_rijeseno(min_max(dob), z_score(rezultati))
    _provjeri(_sigurno(lambda: _tocno("z4_mm", _brojevi(min_max(dob)))),
              "min_max(dob) nije dobar – najmanja dob (22) treba dati 0, a najveća (60) 1. Usporedi s radnim listom 2.")
    _provjeri(_sigurno(lambda: _tocno("z4_mm_ab", _brojevi(min_max(temp, -1, 1)))),
              "min_max s rasponom [a, b] nije dobar – za [-1, 1] najmanja vrijednost daje -1, a najveća 1. Jesi li dodao a i pomnožio s (b − a)?")
    z = _sigurno(lambda: _tocno("z4_z", _brojevi(z_score(rezultati))))
    if not z and _sigurno(lambda: np.isclose(_brojevi(z_score(rezultati))[3], 1.265, atol=1e-3)):
        raise AssertionError("❌ z_score koristi UZORAČKU standardnu devijaciju (ddof=1). Radni list računa populacijsku: x.std(ddof=0).")
    _provjeri(z, "z_score nije dobar – (x − x.mean()) / x.std(ddof=0).",
              "✅ Točno! Rezultati odgovaraju radnom listu 2.")


# ---------------------------------------------------------------- 4. logaritam

def zadatak_5(ln_prodaja, asimetrija_prije, asimetrija_poslije, broj_beskonacnih, log_fare):
    _nije_rijeseno(ln_prodaja, asimetrija_prije, asimetrija_poslije, broj_beskonacnih, log_fare)
    print("ln prodaje:", _sigurno_ispis(lambda: np.round(_brojevi(ln_prodaja), 2).tolist()))
    print("asimetrija MSRP:", _sigurno_ispis(lambda: round(float(asimetrija_prije), 2)), "->",
          _sigurno_ispis(lambda: round(float(asimetrija_poslije), 2)))
    print("-inf nakon np.log(Fare):", broj_beskonacnih, "\n")
    _provjeri(_sigurno(lambda: _tocno("z5_ln", _brojevi(ln_prodaja))),
              "a) Logaritmi nisu dobri – prirodni logaritam je np.log (ne np.log10).")
    _provjeri(_tocno("z5_skew", [asimetrija_prije, asimetrija_poslije]),
              "b) Asimetrija nije dobra – auti_c['MSRP'].skew() i np.log(auti_c['MSRP']).skew().")
    _provjeri(_tocno("z5_inf", broj_beskonacnih),
              "c) Broj -inf nije dobar – np.isinf(np.log(titanic['Fare'])).sum().")
    _provjeri(_sigurno(lambda: np.isfinite(log_fare).all() and _tocno("z5_log1p", float(np.mean(log_fare)))),
              "c) log_fare nije dobar – np.log1p(titanic['Fare']) računa ln(1 + x) i za nulu daje 0.",
              "✅ Točno! Asimetrija cijene pala je s preko 11 na blizu 0, a log1p rješava problem besplatnih karata.")


# ---------------------------------------------------------------- 5. clipping

def zadatak_6(soba_clip, hp_granica, broj_ogranicenih, hp_clip, redaka_prije):
    _nije_rijeseno(soba_clip, hp_granica, broj_ogranicenih, hp_clip)
    print("sobaPoOsobi nakon clippinga:", _sigurno_ispis(lambda: _brojevi(soba_clip)))
    print("granica:", hp_granica, "| ograničeno automobila:", broj_ogranicenih,
          "| redaka prije/poslije:", redaka_prije, _sigurno_ispis(lambda: len(hp_clip)), "\n")
    _provjeri(_sigurno(lambda: _tocno("z6_soba", _brojevi(soba_clip))),
              "a) Niz nije dobar – clip(upper=4.0) mijenja samo vrijednosti iznad 4,0; ostalih 8 ostaje isto.")
    _provjeri(_tocno("z6_granica", hp_granica), "b) Granica nije dobra – auti_c['Engine HP'].quantile(0.99).")
    _provjeri(_tocno("z6_broj", broj_ogranicenih), "c) Broj nije dobar – (auti_c['Engine HP'] > hp_granica).sum().")
    _provjeri(_sigurno(lambda: _tocno("z6_clip", [len(hp_clip), hp_clip.max(), hp_clip.isna().sum()])),
              "d) hp_clip nije dobar – mora imati isti broj redaka kao auti_c (clipping ne briše!) i najveću vrijednost jednaku granici.",
              "✅ Točno! Nijedan redak nije obrisan – samo je snaga najjačih automobila ograničena na granicu.")


# ---------------------------------------------------------------- 6. binning

def _broj_po_binu(x):
    return x.value_counts(sort=False).tolist()


def zadatak_7(temp_prilagodjeni, temp_sirina):
    _nije_rijeseno(temp_prilagodjeni, temp_sirina)
    _provjeri(_sigurno(lambda: list(temp_prilagodjeni.cat.categories) == ["hladno", "ugodno", "vruće"]),
              "a) Oznake binova trebaju biti hladno, ugodno, vruće – parametar labels.")
    _provjeri(_sigurno(lambda: _tocno("z7_pril", _broj_po_binu(temp_prilagodjeni))),
              "a) Raspodjela po binovima nije dobra – granice su bins=[4, 11, 26, 36].")
    _provjeri(_sigurno(lambda: _tocno("z7_sir", _broj_po_binu(temp_sirina))
                       and len(set(np.round([i.length for i in temp_sirina.cat.categories], 0))) == 1),
              "b) Trebaju tri bina jednake širine – pd.cut(temperatura, bins=3).",
              "✅ Točno! Prilagođeni binovi imaju 3, 5 i 4 dana, a binovi jednake širine (oko 10 °C) po 4 dana.")


def zadatak_8(fare_sirina, fare_frekv, dobna_skupina, prezivljavanje_po_skupini):
    _nije_rijeseno(fare_sirina, fare_frekv, dobna_skupina, prezivljavanje_po_skupini)
    for naslov, x in [("a) jednaka širina", fare_sirina), ("b) jednaka učestalost", fare_frekv), ("c) dobne skupine", dobna_skupina)]:
        print(naslov, _sigurno_ispis(lambda: {str(k): v for k, v in x.value_counts(sort=False).items()}))
    print("d) udio preživjelih", _sigurno_ispis(lambda: prezivljavanje_po_skupini.round(3).to_dict()), "\n")
    _provjeri(_sigurno(lambda: _tocno("z8_sir", _broj_po_binu(fare_sirina))),
              "a) Binovi jednake širine nisu dobri – pd.cut(titanic['Fare'], bins=4).")
    _provjeri(_sigurno(lambda: _tocno("z8_frekv", _broj_po_binu(fare_frekv))),
              "b) Binovi jednake učestalosti nisu dobri – pd.qcut(titanic['Fare'], q=4).")
    _provjeri(_sigurno(lambda: _tocno("z8_dob", _broj_po_binu(dobna_skupina))
                       and list(dobna_skupina.cat.categories) == ["dijete", "tinejdžer", "odrasli", "stariji"]),
              "c) Dobne skupine nisu dobre – bins=[0, 12, 17, 64, 100] i oznake dijete, tinejdžer, odrasli, stariji.")
    _provjeri(_sigurno(lambda: _tocno("z8_prez", _brojevi(prezivljavanje_po_skupini))),
              "d) Udjeli nisu dobri – titanic.groupby(dobna_skupina, observed=True)['Survived'].mean().",
              "✅ Točno!")


# ---------------------------------------------------------------- 8. SQL

def zadatak_10(rez10):
    _provjeri(_sigurno(lambda: {"Make", "Model", "MSRP", "razred"} <= set(rez10.columns)),
              "Upit mora vratiti stupce Make, Model, MSRP i razred (… END AS razred).")
    _provjeri(_sigurno(lambda: set(rez10["razred"].dropna()) == {"jeftin", "srednji", "skup", "luksuzni"}
                       and rez10["razred"].notna().all()),
              "Svaki automobil mora dobiti jedan od razreda jeftin, srednji, skup, luksuzni – je li ELSE na kraju?")
    _provjeri(_sigurno(lambda: _tocno("z10", sorted(rez10["razred"].value_counts().items()))),
              "Broj automobila po razredu nije dobar – pazi na granice: 20 000 je već 'srednji' (MSRP < 20000 → jeftin).",
              "✅ Točno! Isti rezultat daje pd.cut s right=False (ćelija ispod).")


# ---------------------------------------------------------------- 9. parametri u cjevovodu

def zadatak_11(nauci_parametre, primijeni, stari, novi):
    p = nauci_parametre(stari)
    _nije_rijeseno(*p.values())
    kljucevi = ["hp_gornja", "hp_min", "hp_max", "log_msrp_sredina", "log_msrp_std"]
    _provjeri(_sigurno(lambda: _tocno("z11_p", [p[k] for k in kljucevi])),
              "Parametri nisu dobri – hp_min i hp_max računaj na snazi nakon clippinga, a log_msrp_std s ddof=0.")
    prije = novi.copy()
    t = primijeni(novi, p)
    _nije_rijeseno(t["hp_skalirano"].iloc[0], t["log_msrp_z"].iloc[0], t["razred"].iloc[0])
    _provjeri(novi.equals(prije) and "hp_skalirano" not in novi.columns,
              "primijeni je promijenio ulaznu tablicu – radi na kopiji (df = df.copy()).")
    _provjeri(_sigurno(lambda: _tocno("z11_t", [t["hp_skalirano"].mean(), t["hp_skalirano"].max(),
                                               t["log_msrp_z"].mean()])),
              "Stupci hp_skalirano ili log_msrp_z nisu dobri – koriste li SPREMLJENE parametre p (a ne min/max/mean nove serije)?")
    _provjeri(_sigurno(lambda: _tocno("z11_r", sorted(t["razred"].astype(str).value_counts().items()))),
              "Stupac razred nije dobar – pd.cut(df['MSRP'], bins=[0, 20000, 40000, 100000, np.inf], right=False, labels=[…]).",
              "✅ Točno! Nova serija transformirana je parametrima naučenim na povijesnim podacima.")
