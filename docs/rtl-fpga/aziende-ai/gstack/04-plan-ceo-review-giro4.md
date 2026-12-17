# Revisione gstack `plan-ceo-review`, giro 4, di `ANALISI.md` (aziende di chip per l'IA)

- **Skill:** gstack `plan-ceo-review` (SKILL.md v1.0.0; letti `sections/preamble.md`, `sections/review-sections.md` per intero, `sections/checklist.md`, `sections/manifest.json`), seguita a mano.
- **Versione di gstack:** 1.112.1.0 (`/root/.claude/skills/gstack/VERSION`).
- **Avvio:** Thu Dec 17 14:20:41 UTC 2026 (`date -u`).
- **Modalità:** HOLD SCOPE (scelta esplicita nella richiesta). Profondità: strategia e verifica dei dati (è un'analisi, non un piano di codice).
- **Documento rivisto:** `docs/rtl-fpga/aziende-ai/ANALISI.md` al commit `713b1a14` ("correzioni del giro 3"), uguale a `origin/claude/agenti`, albero pulito; con `FONTI-GREZZE.md`, `calcoli/`, `gstack/01-`, `02-`, `03-` e `gstack/revisore-esterno.md`.
- **File toccati:** solo questo file nuovo. Nessun file esistente modificato. I due programmi nuovi di questo giro sono scritti qui sotto e sono stati fatti girare da `/tmp/giro4/prog/` (fuori dal repo).
- **Ai punti di decisione** ho scelto la raccomandazione, segnata "deciso da Claude, da rivedere" (eccezione motivata: telemetria, sotto).

## Riepilogo dei rilievi

| Voto | Quanti | Codici |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 2 | A1, A2 |
| MEDIO | 2 | M1, M2 |
| BASSO | 7 | B1-B7 |

In breve:
- **A1 (ALTO):** le due riduzioni della velocità (taglia del blocco e banco del cliente) sono scritte **una per volta**, mai insieme. Il cliente "in mezzo" ha tutte e due: blocchi (più piccoli di lr10) e banco UVM. Con il modello di `STIMA.md` (che il mio programma rifà uguale su lr10: 2,14 / 1,50 / 1,85 / 1,40), alla soglia scritta ("almeno come un Rocket a 5 core") con banco UVM si scende a r = 0,97-1,48: il bordo basso della finestra va da 1,1 h a "mai", e nei casi peggiori supera il bordo alto (7,3 h). La frase "Dentro queste condizioni la finestra è larga" (§6 punto 1) e "È una finestra larga in tutti i casi" (§1 punto 2) non reggono alla soglia. Non chiude il posto "in mezzo": vale per blocchi più grandi o banchi leggeri.
- **A2 (ALTO):** §1 punto 3 dice ancora "potremmo vincere noi per i test corti" e "È un buon margine: un test di regressione dura in genere molto meno". Con il bordo basso scritto in §1 punto 2 (0,25-0,32 h di corsa nostra a 3×, 1,27-1,62 h a 1,4×), sotto quel bordo vince Verilator. Controesempio: test di 10 min in Verilator, Verilator 977 s, noi 2.402-2.911 s. In più le regressioni girano in parallelo (il piano stesso: "regressione con 8 test in parallelo", `PIANO-v4.md:345,418`; Celestial AI "compute farm"): allora la finestra vale **per singolo test**, non per la somma. È il residuo della correzione di A1 del giro 3, che chiedeva di cambiare anche §1 punto 3.
- **M1 (MEDIO):** il criterio di I1 (a N = 8 almeno 4 volte il tempo di N = 1) con i dati del repo è previsto a 3,45-3,87 con il compilatore di oggi (4,33-4,70 con i 107 s vecchi): la prova rischia di dire "non vale" a un'idea che a 64 core darebbe 12-15 volte.
- **M2 (MEDIO):** §7 scrive "corretti tutti" per il giro 3, ma sei correzioni sono a metà (A2, M2 del giro 3 e B1-B4 qui).
- **B1-B7:** titolo di I6, "da senior" contro "di Claude", un secondo conto senza programma salvato, rete fra le tile in I1, dettagli della differenza di compilazione, "4 su 13" contato a mano, intestazioni dei conti.
- **Conti rilanciati:** tutti e sei uguali ai file `risultato_*` e al testo. La formula della finestra è giusta.

---

## Preambolo (cosa è successo con gli script)

- `gstack-skill-start` ha girato: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `BRANCH: claude/agenti`, `SESSION_ID: 538-1797517249-01373762`, `QUESTION_TUNING: false`, `GSTACK_PLAN_MODE: inactive`.
- Blocco "telemetry-prompt" (stesso SESSION_ID): raccomandazione della skill "A, attivare". **Non attivata, configurazione non toccata** (deciso da Claude, da rivedere): mandare dati fuori è un consenso che può dare solo Mirco (CLAUDE.md, Autorizzazione punto 2), e la richiesta vieta di cambiare file esistenti.
- Passo 0 della skill (ramo base): `gh` non usato; `origin/HEAD` e `origin/main` non esistono in questo clone; base usata: `origin/claude/agenti` (= HEAD `713b1a14`).
- Documento di progetto (`gstack-design-doc-find Mircoguidetti-fenvix claude-agenti`): uscita vuota. Offerta di `/office-hours`: **B, saltare** (deciso da Claude, da rivedere: revisione di un documento già scritto, giro 4).
- Apprendimenti: `cross_project_learnings` non impostato; raccomandata A; **deciso da Claude, da rivedere: A, ma la configurazione non l'ho scritta** (file esistenti vietati). `gstack-learnings-search --limit 10`: nessun risultato.
- Contesto "brain": nessuna cache. `gstack-decision-search --scope branch --recent 50`: vuoto. `gstack-review-read`: `NO_REVIEWS`. `gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. Nessun `TODOS.md`.
- Ricerca web: `aside` assente (`NEEDS_ASIDE`); usato WebFetch, solo lettura, senza nomi del progetto: SiliconANGLE su Groq (650 M$, LPU 3 presentata da Nvidia: giusto) e su SambaNova SN50 (tre livelli di memoria, 256 acceleratori, 350 M$ serie E, Intel: giusto).
- Variabili d'ambiente: non lette (come chiesto). Il preflight della voce esterna legge variabili: non l'ho fatto girare; ho usato `command -v codex` (assente) e `gstack-config get --stored codex_reviews` (vuoto, rc 0).
- `gstack-ceo-mode-handoff "HOLD SCOPE" --decisions none` ha stampato: `Mode: HOLD SCOPE; approved decisions: none.`
- Log, telemetria, metriche, task JSONL: **non scritti, non salvati** (file esistenti vietati); i campi sono in fondo.

## Controllo del sistema (prima del passo 0)

- `git log`: `713b1a14` (correzioni del giro 3), `9ba04e41`, `b2fde77a`; `git status` pulito; nessuno stash.
- Letti: `CLAUDE.md`, `PIANO-v4.md` §1-2 (r.30-48), catene (r.265-272, 340-350, 414-422), `testbench-clienti/STIMA.md` r.15-60 e §2 (r.108-140), i file citati dal documento (sezione 5).
- Nessuna interfaccia utente: sezione 11 `SKIPPED (no UI scope)`.
- Retrospettiva: il tipo di errore che torna in quattro giri è lo stesso: **una condizione corretta in un punto e non negli altri**, o **due condizioni scritte una per volta e non insieme**. Giro 3: la finestra senza bordo basso; giro 4: il bordo basso c'è in §1 punto 2 e §6, ma non in §1 punto 3 (A2), e taglia e banco non sono mai combinati (A1).

### Conti rilanciati (richiesti)

```
cd docs/rtl-fpga/aziende-ai/calcoli
python3 -I conta.py aziende.csv  > /tmp/giro4/c1.txt  rc=0  = risultato_conta.txt
awk -f conta.awk aziende.csv     > /tmp/giro4/c2.txt  rc=0  = risultato_conta_awk.txt
awk -f finestra.awk              > /tmp/giro4/f.txt   rc=0  = risultato_finestra_awk.txt
python3 -I ore.py                > /tmp/giro4/o1.txt  rc=0  = risultato_ore.txt
awk -f ore.awk ore.dati          > /tmp/giro4/o2.txt  rc=0  = risultato_ore_awk.txt
(radice) awk -F, -f docs/rtl-fpga/aziende-ai/calcoli/parendi.awk lab/rtl-fpga/dati/parendi_tab3.csv  rc=0  = risultato_parendi_awk.txt
diff -q: tutti uguali
```

Confronto con il testo (tutto uguale):
- Tabella §2 riga per riga contro `aziende.csv`: uguale. Totali di §2 e §1 punto 1: tile 8, HBM 5, più chip 8, UVM 12, UVM richiesto 9 (i 4 esclusi sono Fractile, Enfabrica, Groq, Positron: giusto), cocotb 3, Verilator 2, simulatore commerciale 3, emulatore 11, ZeBu/Palladium 8 (stessi nomi), emulatore o FPGA 12, RISC-V 1, indipendenti 10.
- 21,6 / 50,4 / 71,9 volte; N* 0,75-1,89 miliardi (Parendi), 0,74-1,83 miliardi = 7,4-18,2 h (Rocket a 64 core), 0-1,05 miliardi a 8 h: uguali.
- **Finestra (§1 punto 2), uscita di `conta.py` punto 5 = `finestra.awk`:** r = 3: 0,25-0,32 h / 7,4-18,2 h; r = 2: 0,51-0,65 / 7,3-17,9; r = 1,4: 1,27-1,62 / 7,3-17,8; r = 1,25: 2,03-2,59 / 7,3-17,7. Testo uguale per 3, 2 e 1,4; §6 "da 0,25-1,6 h a 7,3-18,2 h" uguale (r da 3 a 1,4).
- **Formula della finestra, controllata:** tempo = compilazione + cicli/velocità per tutti e due. Contro Verilator vinciamo sopra N_min = (C_n − C_v)/(1/f_v − 1/f_n); in ore nostre N_min/f_n = (C_n − C_v)/(r − 1): non dipende da f_v. Contro l'emulatore sotto N* = (C_e − C_n)/(1/f_n − 1/f_e). Giuste. I due programmi usano due scritture diverse (tempi e frequenze). C_v = 754,9/2 = 377,45 s (una compilazione, STIMATO, `prova_rocket.py:131-137`: due `V.compila`, x_assign 0 e 1, dentro un solo `t_vl`). Il fatto che f_v sia la velocità di lr10 mentre C_n e C_v sono del Rocket a 64 core cambia poco: il bordo basso non dipende da f_v e il bordo alto quasi non dipende da f_n (f_n molto più piccola di f_e).
- Parendi / miglior Verilator: sr2 0,52, lr2 0,49, lr3 0,96, sr3 1,08, lr4 1,31, sr4 1,55, sr5 2,10, lr5 2,13, lr10 4,13: uguali a §1 punto 2.
- Ore: 35-62 nei due modi.
- Punto 6: 2.202 e 2.711,4 s; 11,9-15,0 volte; 8.000 bit per ciclo: uguali al testo. Il secondo modo `risultato_piccoli_awk.txt` dice gli stessi numeri, ma il suo programma non c'è (B3).

---

## Controllo dei rilievi del giro 3 (uno per uno)

| Rilievo | Cosa chiedeva | Stato al giro 4 | Prova |
| --- | --- | --- | --- |
| G3 A1 | finestra con due bordi in §1 p.2, §1 p.3, §6; soglia "almeno circa 2×, Parendi da lr5/sr5" | **a metà**: §1 p.2 e §6 sì, conti in `conta.py` p.5 e `finestra.awk`; §1 p.3 no | §1 p.3 righe 62-68 dicono ancora "vincere noi per i test corti" e "un test di regressione dura in genere molto meno": vedi A2 |
| G3 A2 | banco del cliente e più clock nelle condizioni di §6; riga con 1,4-2,1× | corretto da solo, ma non combinato con la taglia | §6 p.1, §1 p.2 (r = 1,4 nella finestra); vedi A1 |
| G3 M1 | 5 fonti in FONTI-GREZZE | corretto | `FONTI-GREZZE.md`, sezione "Fonti aggiunte dopo il giro 3": Samsung (tab. I, II, IV), TNW, Antmicro, SN50, Groq 650 M$, Marvell |
| G3 M2 | soglia Parendi etichettata STIMATO e "la nostra curva non è misurata (fase 4)" | **a metà**: c'è "è una stima mia (STIMATO)"; non c'è che la nostra curva sta sotto quella di Parendi (3,0 contro 4,13 su lr10) né che si misura in fase 4 | §1 p.2 righe 55-57; vedi A1 (con la curva scalata la soglia sale) |
| G3 B1 | chiusura Celestial AI | corretto | §4.12, Marvell 02/02/2026 |
| G3 B2 | §6 totale: piano B di I3, senza I7 passo 2, di chi sono le ore | **a metà**: §6 sì ("lavoro di Claude"); §5 dice ancora "Le ore sono STIMATE da senior" (righe 334-335) | B2 |
| G3 B3 | I6 "Per chi" con SambaNova | **a metà**: lista sì, titolo no (riga 419) | B1 |
| G3 B4 | rete fra le tile in I1 | **a metà**: frase aggiunta ("il passo 2 la deve contare"), ma passo 2 e criterio non la contano | B4 |
| G3 B5 | dichiarazione Cadence senza fonte | corretto (frase tolta) | `grep "Cadence dichiara"`: 0 |
| G3 B6 | memoria per la compilazione | corretto | §1 p.3: 15 GB contro 256 GB |
| G3 B7 | conti piccoli in un programma, rifatti | **a metà**: `conta.py` punto 6 sì; il secondo modo (`risultato_piccoli_awk.txt`) non ha il programma salvato | B3 |
| Rev. G3 MEDIO 1 | nota su Olix nel file vecchio | corretto | §2, nota sotto i totali; `mappa.py` |
| Rev. G3 MEDIO 2 | 755 s sono due compilazioni | corretto | §1 p.3, 377 s STIMATO; `prova_rocket.py:131-137` |
| Rev. G3 BASSO 1 | 12-15 volte | corretto | I1; `catene-mux.txt` r.29 (168,1 s) e r.34 (157,3 s) |
| Rev. G3 BASSO 2 | somma da corse diverse | corretto | §1 p.3 |
| Rev. G3 BASSO 3 | schede e liste "Per chi" | corretto nelle liste, titolo di I6 no | B1 |

Controllo schede contro liste "Per chi" (tutto il resto uguale): I1 = colonna `tile_ripetute` (8); I5 = `multi_chip` (8); I7 = `cocotb` (3); I3 = FuriosaAI, Cerebras; I6 = Etched, SambaNova, Tenstorrent, Groq, Olix. Schede: 4.1 I1/I5/I6, 4.2 I1/I5/I6, 4.3 I7, 4.4 I7/I1/I5/I6, 4.5 I1/I5, 4.6 I7/I5/I6, 4.7 I1/I3, 4.8 I1/I5/I6, 4.9 I1/I3, 4.11 I1/I5, 4.12 I5: tutte dentro le liste e viceversa.

---

## Passo 0

### 0A. La premessa
- Problema vero: capire se queste 13 aziende sono clienti del prodotto del piano (simulazione RTL più veloce di Verilator, in CI, per startup che non comprano emulatori) e, se no, dove ci possiamo mettere.
- Il documento risponde in modo diretto: 2 su 13 vicine al cliente del piano; per le altre il "posto in mezzo" con una finestra calcolata. La premessa regge; il punto debole è la finestra (A1, A2), non la premessa.
- Costo di non fare niente: Mirco sceglie il messaggio "dalla modifica al risultato prima, sui blocchi" su una finestra disegnata a 3× e su blocchi grandi, mentre i clienti "in mezzo" useranno banchi UVM su blocchi.

### 0B. Cosa c'è già nel repo (e righe REALITY)
Riuso: `STIMA.md` (modello della velocità con il banco), `parendi_tab3.csv` (curva per taglia), `misura-core-64.txt` (tempi nostri e di Verilator), `conta.py`/`finestra.awk` (formula). Il documento li usa tutti, ma non il modello di `STIMA.md` applicato ai blocchi (A1).

Tabella delle premesse (le principali): 27,8 kHz traguardo (`PIANO-v4.md:40-41`, ok); 9,27 kHz lr10 (`parendi_tab3.csv` lr10, ok); 754,9 s due compilazioni (`prova_rocket.py:131-137`, ok); 2.004 s / 2.359 s (`CATENE-MUX.md:25`, `SPOSTA.md:61`, verificati al giro 3); 157,3-168,1 s (`catene-mux.txt:29,34`, ok); 107 s (`COMPILATORE.md:62`, ok); r con banco UVM 1,4-2,1 (`STIMA.md:29-31`, ok); durata tipica di un test di regressione: nessuna fonte (dichiarato STIMATO). unverified=1.

```
REALITY: premise-table finding unverified=1 (durata dei test di regressione: nessuna fonte, dichiarato) ANALISI.md:67
REALITY: already-done pass nessun commit dopo 713b1a14 su origin/claude/agenti per ANALISI.md git log -1 origin/claude/agenti
REALITY: surface-check pass comandi dei conti rilanciati, rc=0, uscite uguali calcoli/risultato_*.txt
REALITY: binding-decisions pass gstack-decision-search vuoto; CLAUDE.md rispettato (niente contatti, 0 €) ANALISI.md:483
REALITY: numbers finding tutti i numeri rifatti e uguali; ma taglia e banco mai combinati (A1) e un secondo modo senza programma (B3) ANALISI.md:47-59
REALITY: deferred-asks pass nessuna issue collegata ANALISI.md:3-4
REALITY: pr-count n/a nessuna PR: analisi, nessun codice ANALISI.md:1
```
`gstack-plan-reality check --phase ceo`: non fatto girare (scriverebbe stato; file esistenti vietati); PLAN_REALITY non disponibile, 7 righe scritte a mano.

### 0C. Dove porta (stato ideale a 12 mesi)
```
  OGGI                          QUESTO DOCUMENTO                       12 MESI
  cliente del piano solo   ---> posto "in mezzo" con finestra    --->  finestra misurata: r per taglia (fase 4),
  "chi usa Verilator"           calcolata a 3x, 2x, 1,4x               r con banco (guscio fase 5), compilazione
                                (taglia e banco separati)              nostra sui blocchi dei clienti; messaggio
                                                                       scritto per taglia e banco insieme
```
Il documento va verso lo stato ideale. Nessuna scelta di approccio da fare (0D non serve): "No new approach decision was needed".

### 0E. Modalità
`Mode: HOLD SCOPE; approved decisions: none.` Applicazione: nessuna aggiunta al perimetro; si cercano errori, condizioni mancanti, conti e fonti. Provenienza: scelta esplicita nella richiesta, nessuna domanda.

### 0G. Analisi HOLD SCOPE
1. Complessità: un documento, un CSV, sei programmi; non serve meno.
2. Correzioni minime: A1 e A2 si correggono con una frase e una riga di conto ciascuna (sotto); nessuna prova nuova serve per scriverle.
3. Invarianti da tenere: ogni numero con etichetta e programma; niente contatti; 0 €; nessuna prova senza il sì di Mirco.

### 0I. Interrogazione nel tempo (per chi correggerà)
- Ora 1: leggere `STIMA.md` §2 (modello del banco) e `parendi_tab3.csv` insieme; i due fattori si combinano nella stessa formula (sotto).
- Ore 2-3: decidere se la finestra si scrive per test o per regressione (A2): la risposta cambia il bordo basso.
- Ore 4-5: rifare la tabella della finestra con righe per taglia (lr5/sr5, lr10) e banco (nessuno, UVM 20%, UVM 50%).
- Ora 6+: cambiare il criterio di I1 (M1) prima che la prova parta.
- Sforzo: persona 2-3 h; Claude con gstack 20-40 min più il giro di revisione.

---

## Sezioni di revisione

### Sezione 1: Architettura (struttura del ragionamento)

```
 FONTI web -> FONTI-GREZZE -> aziende.csv -> conta.py/awk -> §2, §1 p.1, liste "Per chi"      (ok)
 misura-core-64 (C_n 2.202-2.711 s, C_v 377 s) --+
 Samsung (C_e, f_e) -----------------------------+--> finestra(r) in conta.py p.5 / finestra.awk (ok)
 parendi_tab3 (r per taglia) ----> soglia "5 core" ---+
 STIMA.md (r con banco, solo lr10) -------------------+--> §6 p.1: due condizioni SEPARATE
                                                      |
                                                      +--> MANCA: r(taglia, banco) insieme  (A1)
 §1 p.3 "test corti" <-- non aggiornato al bordo basso, finestra per test o per regressione? (A2)
```

**A1 (ALTO). Taglia del blocco e banco del cliente sono scritti uno per volta; insieme, alla soglia scritta, la finestra è stretta o vuota.**
- Dove: §1 punto 2 righe 49-59 ("È una finestra larga in tutti i casi"; "il posto 'in mezzo' vale per blocchi grandi almeno come un Rocket a 5 core"; "con i banchi dei clienti ... scende a 1,4-2,1 volte con UVM"); §6 punto 1 righe 473-476 ("regge solo su blocchi grandi (almeno come un Rocket a 5 core ...), se andiamo davvero più di Verilator anche con il banco del cliente (con UVM 1,4-2,1 volte ...) ... Dentro queste condizioni la finestra è larga").
- Prova 1, il modello del banco è quello di `STIMA.md` §2: "il tempo di un ciclo diventa chip + banco + viaggio host-FPGA. Il banco costa anche a Verilator" (r.115-117), cioè r = (T_v + B)/(T_n + B + viaggio). Il 1,4-2,1× di UVM è calcolato **su lr10**, dove T_v = 107,87 µs (r.117). Su un blocco più piccolo T_v è più corto (Verilator va più veloce) e lo stesso banco pesa di più.
- Prova 2, il conto (STIMATO). Programma (salvato qui, girato da `/tmp/giro4/prog/combinata.py`):

  ```python
  # r = (T_v + B)/(T_n + B + viaggio); T_v = 1e6 / miglior Verilator del design; T_n = T_v / r_taglia
  # r_taglia: Parendi, oppure Parendi * 3,0/4,13 (nostro traguardo su lr10 / Parendi su lr10)
  # B fisso, dai casi UVM di STIMA.md su lr10: 20% -> 0,25*107,87 us; 50% -> 107,87 us
  C_v = 754.9/2
  pall = [(18,600e3),(12,1100e3),(8,1400e3),(18,780e3),(13,1050e3)]
  for nome, fv_khz, rp in [("lr5", 23.56, 2.13), ("sr5", 40.09, 2.10), ("lr10", 9.27, 4.13)]:
      Tv = 1e3/fv_khz
      for etich, rt in [("Parendi", rp), ("scalato 3,0/4,13", rp*3.0/4.13)]:
          Tn = Tv/rt
          for bn, B in [("UVM 20%", 0.25*107.87), ("UVM 50%", 107.87)]:
              rs = []
              for viaggio in (0.0, 10.0):
                  r = (Tv+B)/(Tn+B+viaggio); fn = 1e6/(Tn+B+viaggio)
                  tmin = [((Cn-C_v)/(r-1))/3600 if r > 1 else float("inf") for Cn in (2202.0, 2711.0)]
                  tmax = [max(0.0,(ce*3600-Cn)/(1-fn/fe))/3600 for Cn in (2202.0,2711.0) for ce,fe in pall]
                  rs.append(f"viaggio {viaggio:.0f} us: r={r:.2f}, t_min {min(tmin):.2f}-{max(tmin):.2f} h, t_max {min(tmax):.1f}-{max(tmax):.1f} h")
              print(f"{nome} {etich} (r_taglia {rt:.2f}) {bn}: " + " | ".join(rs))
  ```
  Secondo modo (`combinata.awk`, scritto con le frequenze invece dei tempi): uscite uguali. Prova che il modello è quello di `STIMA.md`: sulla riga lr10 scalata (r_taglia 3,00) esce 2,14 / 1,85 (UVM 20%, viaggio 0 / 10 µs) e 1,50 / 1,40 (UVM 50%), cioè proprio i numeri della tabella di `STIMA.md` r.129-130.

  Uscita (estratto):
  ```
  lr5 Parendi (2,13)        UVM 20%: r=1,48 t_min 1,06-1,35 h | viaggio 10: r=1,22 t_min 2,30-2,95 h   (t_max 7,3-18,0 h)
  lr5 Parendi (2,13)        UVM 50%: r=1,18 t_min 2,88-3,68 h | viaggio 10: r=1,09 t_min 5,58-7,14 h   (t_max 7,3-17,6 h)
  lr5 scalato (1,55)        UVM 20%: r=1,28 t_min 1,84-2,35 h | viaggio 10: r=1,08 t_min 6,51-8,33 h
  lr5 scalato (1,55)        UVM 50%: r=1,11 t_min 4,57-5,84 h | viaggio 10: r=1,03 t_min 14,7-18,8 h  (sopra t_max)
  sr5 Parendi (2,10)        UVM 20%: r=1,34 t_min 1,51-1,93 h | viaggio 10: r=1,06 t_min 8,07-10,3 h
  sr5 scalato (1,53)        UVM 20%: r=1,20 t_min 2,56-3,27 h | viaggio 10: r=0,97 mai
  sr5 scalato (1,53)        UVM 50%: r=1,07 t_min 7,33-9,37 h | viaggio 10: r=0,99 mai
  lr10 scalato (3,00)       UVM 20%: r=2,14 t_min 0,44-0,57 h | viaggio 10: r=1,85 t_min 0,60-0,76 h
  lr10 scalato (3,00)       UVM 50%: r=1,50 t_min 1,01-1,30 h | viaggio 10: r=1,40 t_min 1,26-1,61 h
  ```
- Lettura: alla soglia scritta (Rocket a 5 core) con un banco UVM, r va da 0,97 a 1,48; il bordo basso va da 1,1 h a "mai", e in 5 casi su 16 supera il bordo alto più basso (7,3 h, emulatore che compila in 8 h): finestra vuota. Su lr10 resta larga (da 0,44-1,61 h a 7,3-17,9 h), come dice il documento.
- Il residuo di M2 del giro 3 pesa qui: se la nostra curva per taglia sta sotto quella di Parendi come su lr10 (3,0 contro 4,13, `PIANO-v4.md:40-41` e `parendi_tab3.csv`), a 5 core il nostro r senza banco è 1,53-1,55, non 2,10-2,13 (righe "scalato"). È STIMATO, ma va scritto.
- Limiti della prova (da scrivere accanto): B fisso al variare del blocco è un'ipotesi (il banco UVM dipende dalle porte del blocco, non dalla sua logica interna); r_taglia scalato è un'ipotesi; C_n e C_v sono del Rocket a 64 core, non dei blocchi (su un blocco più piccolo la differenza di compilazione è probabilmente più piccola, a nostro favore: non misurato).
- Perché ALTO: è la condizione della scelta per Mirco (§6 punto 1) e la frase "finestra larga". Non chiude il posto "in mezzo": dice **dove** sta (blocchi più grandi di 5 core, o banchi che toccano il chip di rado: `STIMA.md` r.126-127, ogni 10-100 cicli si resta a 2,5-2,9×).
- Correzione proposta (in attesa del giro di correzione): in §1 punto 2 e §6 punto 1 sostituire le due condizioni separate con una riga sola "taglia e banco insieme", con la tabella sopra; mettere il conto in `conta.py` (punto 7) e in un secondo modo awk; scrivere che la nostra curva per taglia si misura in fase 4.

**A2 (ALTO). §1 punto 3 dice ancora che vinciamo "per i test corti" e che i test durano "molto meno"; sotto il bordo basso vince Verilator, e con le regressioni in parallelo la finestra vale per singolo test.**
- Dove: §1 punto 3 righe 62-68: "Sul tempo dalla modifica al risultato potremmo vincere noi per i test corti ... È un buon margine: un test di regressione dura in genere molto meno (STIMATO ...)". §1 punto 2 riga 45: "regressioni che ripartono a ogni modifica dell'RTL". §6 punto 1: "dalla modifica al risultato prima, sui blocchi".
- Prova 1, il documento stesso: §1 punto 2 righe 47-52, sotto 0,25-0,32 h di corsa nostra (a 3×) o 1,27-1,62 h (a 1,4×) vince Verilator. "Molto meno di 7,4 h" porta proprio sotto quel bordo.
- Prova 2, controesempio con i numeri del documento: test di 10 minuti in Verilator (600 s a f_v), r = 3: Verilator 377,45 + 600 = 977 s; noi 2.202 + 200 = 2.402 s o 2.711 + 200 = 2.911 s. Vince Verilator di 1.425-1.934 s.
- Prova 3, la finestra è per test se i test girano in parallelo: il piano stesso tratta la regressione come test in parallelo ("B: regressione con 8 test in parallelo, uno per FPGA", `PIANO-v4.md:345` e `:418`); Celestial AI chiede "CI" e "compute farm" (§4.12). Con K test in parallelo il tempo dalla modifica al risultato è compilazione + il test più lungo, non la somma: il bordo basso va confrontato con la durata del singolo test. Il documento non dice se N è un test o la regressione.
- Perché ALTO: è il residuo della correzione di A1 del giro 3 (la correzione chiedeva di cambiare anche §1 punto 3) ed è il messaggio di vendita. Non chiude niente: la finestra esiste per test lunghi (da circa 45-57 min di Verilator in su a 3×).
- Correzione proposta (in attesa): in §1 punto 3 togliere "per i test corti" e "un test di regressione dura in genere molto meno", e scrivere "vinciamo per test di durata fra il bordo basso e quello alto (§1 punto 2), misurata sul singolo test se la regressione gira in parallelo"; dire che la durata dei test di queste aziende non è pubblica (già detto) e che quindi la parte di regressione dentro la finestra non è nota.

**Esito sezione 1:** 2 rilievi (A1, A2).

### Sezione 2: Mappa degli errori (dove l'analisi può sbagliare in silenzio)

| Capacità | Cosa può andare storto | Classe | Preso? | Chi lo vede |
| --- | --- | --- | --- | --- |
| condizioni della finestra | due riduzioni scritte una per volta | CONDIZIONI_SEPARATE | **N ← GAP** | nessuno (A1) |
| correzione → altri punti | bordo basso non portato in §1 p.3 | CORREZIONE_PARZIALE | **N ← GAP** | nessuno (A2) |
| unità della finestra | test singolo o regressione intera | UNITA_NON_DETTA | **N ← GAP** | nessuno (A2) |
| criterio di una prova | soglia scelta senza guardare cosa predicono i dati | SOGLIA_NON_CONTROLLATA | N | (M1) |
| stato della revisione | "corretti tutti" con residui | STATO_SBAGLIATO | N | (M2) |
| testo dei conti | numero copiato male | TESTO_DIVERSO_DAL_CONTO | sì | diff e confronto: tutto uguale |
| CSV → tabella e liste | cella o lista diversa | LISTA_A_MANO | sì | tutto uguale; titolo di I6 no (B1) |

Rimedio per i GAP: ogni condizione della finestra scritta in una sola formula con tutti i fattori; ogni correzione cercata con `grep` in tutto il documento (per A2: "test corti", "molto meno").

**Esito sezione 2:** 7 classi, 3 GAP.

### Sezione 3: Sicurezza e minacce
Solo fonti pubbliche, nessun codice, nessuna credenziale; "niente contatti" rispettato (§6 punto 3); le mie ricerche web non contenevano nomi del progetto. No issues found.

### Sezione 4: Flussi dei dati e casi limite

```
 FONTE -> FONTI-GREZZE -> CSV (1/0/n) -> conta.py/awk -> tabella §2 -> liste "Per chi" -> schede
                                                                     | tutte uguali   | titolo I6 (B1)
 misura-core-64 + Samsung + parendi + STIMA -> conta.py p.5 / finestra.awk -> §1 p.2, §6
       ombra "blocco piccolo + banco": non calcolata (A1)
       ombra "test corto / in parallelo": non detta in §1 p.3 (A2)
       ombra "r <= 1": gestita ("a 1 volta non c'è")
       ombra "C_n >= C_e": gestita (max 0, N* = 0 a 8 h)
```
- Ombra "n": contata come non-1 (giusto). Ombra "fonte tolta": dichiarata (Positron, Cerebras).
- Ombra "elaborazione contata solo per noi": B5.

**Esito sezione 4:** casi limite principali in A1 e A2; in più B5.

### Sezione 5: Qualità (coerenza interna, file e fonti citati)

File del repo citati: esistono tutti (21 percorsi con `test -f`: `PIANO-v4.md`, `PIANO.md`, `HANDOFF.md`, `STIMA.md`, `lab/.../testbench-clienti/aziende.csv`, `parendi_tab3.csv`, `misura-core-64.txt`, `CATENE-MUX.md`, `SPOSTA.md`, `COMPILATORE.md`, `catene-mux.txt`, `prova_rocket.py`, `REGISTRO-GSTACK.md`, `PIANO-GEMMINI.md`, `memo-debug-v4.md`, `DEBUG-A.md`, `DEBUG-B.md`, `debug_a.py`, `FNX-IR.md`, `converti.py`, memo `rtl-fpga-verifica-14-12.md`; `idee-fable/RISULTATI-TEST3-DUE-ROCKET.md` e `RISULTATI-RISVEGLIO.md` presenti). Numeri ricontrollati oggi nei file: 157,3 e 168,1 s (`catene-mux.txt:29,34`), 107 s (`COMPILATORE.md:62`), 754,9 s due compilazioni (`prova_rocket.py:131-137`), 54 / 144 / 298,4 s (`misura-core-64.txt`).

Etichette: coerenti con le definizioni dell'intestazione (MISURATO, DICHIARATO, RIPORTATO, STIMATO). Le soglie sopra sono già STIMATO; il residuo è il verso della stima (A1).

Fonti web ricontrollate oggi: SiliconANGLE Groq (650 M$, "Nvidia ... LPU 3, an inference processor that the chip giant debuted in March": giusto); SiliconANGLE SN50 ("three-tier memory", "up to 256 accelerators", 350 M$ serie E, Intel: giusto). Le altre erano state verificate nei giri 1-3.

**M1 (MEDIO). Il criterio di I1 (a N = 8 almeno 4 volte il tempo di N = 1) è previsto sotto la soglia dai dati del repo: la prova può bocciare un'idea buona.**
- Dove: §5 I1 "Criterio: l'idea vale se il tempo di compilazione di oggi a N = 8 è almeno 4 volte quello a N = 1".
- Prova, programma (`/tmp/giro4/prog/i1.py`): se la crescita è a potenza, T(N) = T(1)·N^a, con a ricavato dai dati del documento (64 core contro 1 core), T(8)/T(1) = (T64/T1)^(1/2) perché 8 = 64^(1/2).
  ```python
  import math
  for t64 in (2004.0, 2359.0):
      for t1 in (107.0, 157.3, 168.1):
          a = math.log(t64/t1)/math.log(64)
          print(f"T64 {t64:.0f} s / T1 {t1} s = {t64/t1:.1f} -> a = {a:.3f} -> T(8)/T(1) = {8**a:.2f}")
  ```
  Uscita (secondo modo awk con la radice quadrata: uguale): con il compilatore di oggi (157,3-168,1 s) **3,45-3,87**; con i 107 s di prima 4,33-4,70.
- Lettura: con lo stesso compilatore il criterio è previsto mancato di poco (3,45-3,87 contro 4), mentre a 64 copie il risparmio sarebbe 12-15 volte, e i clienti hanno da 64 a 1.040 tile (SambaNova) o più. La soglia guarda il punto meno favorevole. Le impostazioni sono diverse (1 FPGA contro 8; il 1 core prova tutti i k fino a 256, `COMPILATORE.md:62`): è una stima, ma è quella che il documento stesso usa per dire "crescita meno che lineare".
- Perché MEDIO: non cambia la conclusione di oggi, ma decide se I1, la prova messa al primo posto da §6, viene giudicata buona. La regola di CLAUDE.md ("risultati vicini all'obiettivo") va contro un criterio che boccia a 3,5-3,9.
- Correzione proposta: criterio sulla crescita misurata a N = 1, 2, 4, 8 e portata a N = 64 (per esempio "a stimato da N = 1-8 tale che T(64)/T(1) ≥ 8"), oppure aggiungere N = 16 e 64 al passo 1.

**M2 (MEDIO). §7 dice "corretti tutti" per il giro 3, ma sei correzioni sono a metà.**
- Dove: §7 riga 495, colonne gstack e revisore: "corretti tutti".
- Prova: tabella "Controllo dei rilievi del giro 3" qui sopra: A1 (§1 p.3, ora A2), M2 (verso della soglia, in A1), B2 ("da senior"), B3 (titolo di I6), B4 (rete in passo 2 e criterio), B7 (secondo modo senza programma).
- Perché MEDIO: CLAUDE.md chiede che ogni risultato riporti l'esito dei giri; uno stato sbagliato fa credere a Mirco che i residui non ci siano.
- Correzione: scrivere lo stato vero nella riga del giro 3 o nella riga del giro 4.

**Esito sezione 5:** 2 rilievi (M1, M2) più B1-B3, B6, B7.

### Sezione 6: Prove (le idee della §5 sono provabili come scritte?)

| Idea | Prova che fallirebbe se sbagliata | Fattibile con il codice di oggi? | Ore | Problema |
| --- | --- | --- | --- | --- |
| I1 | sì | passo 1 sì; passo 2 incerto, detto | 8-14 | criterio a N = 8 (M1); rete non contata (B4) |
| I2 | sì (stato uguale ogni ciclo; ≥ 50% a N = 8) | sì, programma per l'hart 0 detto | 5-10 | nessuno |
| I3 | sì (< 10% VCPL) | piano B sì; Gemmini di serie non provato, detto | 4-6 / 8-14 | nessuno |
| I5 | sì (≥ 30% bit in meno a VCPL ≤ +5%) | sì (`fissa`) | 5-8 | nessuno |
| I6 | sì (≥ 5 volte) | dopo Gemmini, detto | 4-7 | titolo (B1) |
| I7 | sì (uguale a Verilator a ogni ciclo) | passo 0 sì; passo 1 dipende dai clock, detto | 1-2 + 8-15 | nessuno |

Prova per la notte tranquilla: tutte confrontano con Verilator ciclo per ciclo. Prova ostile: I5 sul confine TileLink scritto da rocket-chip. Prova del caos: I2 con le interruzioni. Nessuna prova della §5 misura il nostro r per taglia o con il banco, che è l'ingresso più incerto di A1: è lavoro della fase 4 e del guscio di fase 5 del piano, non lo aggiungo (HOLD SCOPE).

**Esito sezione 6:** M1 e B4; nessun altro.

### Sezione 7: Prestazioni
Nessun codice nuovo. I numeri di velocità e compilazione sono in A1, A2, M1 e B5. No other issues found.

### Sezione 8: Osservabilità
Si vede da dove viene ogni numero? Sì per i conti principali (sei programmi, `diff` vuoti); no per il secondo modo dei conti piccoli (B3) e per "4 su 13" (B6).

### Sezione 9: Uscita verso Mirko
- Il documento passa a Mirco una scelta (§6 punto 1). La direzione è giusta; la condizione va scritta con taglia e banco insieme (A1) e il messaggio "test corti" va tolto (A2).
- Ritorno indietro: un nuovo giro sul documento; nessun file del motore toccato.

### Sezione 10: Traiettoria
- Debito: residui di correzione (M2), un secondo modo senza programma (B3).
- Reversibilità: 5/5.
- Fra 12 mesi: chiaro se la finestra è scritta in una formula sola, con taglia e banco, e con l'unità (test o regressione).

### Sezione 11: Design e interfaccia
SKIPPED (no UI scope).

---

## Rilievi BASSI (con prova)

- **B1.** Titolo di I6 (riga 419): "(Etched, Tenstorrent, Groq, Olix)"; la lista "Per chi" (righe 420-421) e la scheda §4.2 hanno anche SambaNova. Residuo di B3 del giro 3.
- **B2.** §5 righe 334-335 "Le ore sono STIMATE da senior, lavoro per lavoro"; §6 punto 2 "35-62 h di lavoro di Claude". Residuo di B2 del giro 3.
- **B3.** `calcoli/risultato_piccoli_awk.txt` ("2202 2711.4 11.9215 14.9968 8000") è il secondo modo dei conti del punto 6, ma nella cartella non c'è il programma che lo ha prodotto (`ls calcoli/`: nessun `piccoli.awk`, e `conta.awk` non fa quei conti). La regola di CLAUDE.md vuole il programma salvato. Residuo di B7 del giro 3.
- **B4.** I1 (righe 347-348) dice "Resta da compilare a parte la rete che collega le tile ... il passo 2 la deve contare", ma il passo 2 (riga 356-357: "compilare la sola tile ... confrontare con il pezzo corrispondente") e il criterio (righe 358-360) non la contano. Residuo di B4 del giro 3.
- **B5.** Differenza di compilazione nella finestra: la nostra parte comprende l'elaborazione (54 s) che serve anche a Verilator, e la conversione comprende firtool, che Verilator usa per avere il SystemVerilog (`prova_rocket.py:120`, `t_conv` comprende `comando_firtool`); il verso è contro di noi ma l'effetto è piccolo (togliendo 54 s, il bordo basso a 3× passa da 0,253-0,324 a 0,246-0,317 h; a 1,4× da 1,267-1,621 a 1,230-1,583 h). Nell'altro verso, dopo una modifica piccola Verilator può ricompilare solo i blocchi cambiati (Antmicro, citato in I1) e noi no. Nessuno dei due versi è scritto accanto alla finestra.
- **B6.** §5 "Più domini di clock ... torna in 4 aziende su 13": conteggio fatto a mano, non c'è una colonna nel CSV né una riga nei programmi (regola: ogni calcolo da un programma).
- **B7.** Intestazione di `ANALISI.md` (righe 5-7): "Conti in `calcoli/conta.py`, rifatti a parte in `calcoli/conta.awk`"; non cita `finestra.awk`, `parendi.awk`, `ore.*`. La docstring di `conta.py` dice "corretti dopo il giro 1" ed elenca "Cosa si conta" 1-4 (5 e 6 solo nei commenti).

---

## Chiusura

### Revisore esterno (Outside Voice)
- `codex` assente (`command -v codex`: niente), `codex_reviews` non impostato (non disabilitato): la skill chiede la riserva nativa con un agente "Plan" in sottofondo, TaskStop e un timer.
- **Outside voice unavailable: Plan agent type not offered** (in questa sessione non ho lo strumento Agent né TaskStop). Fix: lanciare la riserva da una sessione che ha Agent "Plan" e TaskStop. Continuo con le decisioni e la prontezza. (OUTSIDE_VOICE_UNAVAILABLE)
- Per CLAUDE.md il revisore esterno (altra istanza di Claude, solo file e domanda) resta obbligatorio: lo lancia chi mi ha chiamato, come nei giri 1-3. Non l'ho sostituito con una revisione a mano.

### TODO rimasti
HOLD SCOPE: nessuna proposta nuova. Le correzioni A1, A2, M1, M2, B1-B7 restano al giro di correzione (non sono TODO). Nessun `TODOS.md` creato.

### Registro delle decisioni

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione e perimetro |
| --- | --- | --- | --- | --- | --- |
| D-tel (skill) | telemetria della skill | off | A attivare | declined | deciso da Claude, da rivedere: consenso di Mirco (CLAUDE.md Autorizzazione 2) |
| D-oh (skill) | offerta `/office-hours` | - | B saltare | approved | deciso da Claude, da rivedere |
| D-learn (skill) | apprendimenti fra progetti | non impostato | A | approved, non scritto | deciso da Claude, da rivedere; file esistenti vietati |
| D-mode (0E) | modalità | - | HOLD SCOPE | approved | scelta esplicita nella richiesta |
| A1 (giro di correzione) | taglia e banco insieme | separati | tabella combinata in §1 p.2, §6 p.1, `conta.py` p.7 + awk | unresolved | in attesa del giro di correzione |
| A2 (giro di correzione) | §1 p.3 e unità della finestra | "test corti" | frase con i due bordi, per test | unresolved | in attesa |
| M1 (giro di correzione) | criterio I1 | N = 8 ≥ 4× | crescita portata a N = 64 | unresolved | in attesa |
| M2 (giro di correzione) | stato del giro 3 in §7 | "corretti tutti" | stato vero | unresolved | in attesa |

Approval readiness: PASS (D-tel, D-oh, D-learn, D-mode con riferimento sopra; A1, A2, M1, M2 pendenti e non applicati).

---

## Uscite richieste

### Fatti della revisione
Modo HOLD SCOPE; 0 CRITICO, 2 ALTO, 2 MEDIO, 7 BASSO; 0 proposte di perimetro; voce esterna non disponibile; stato `issues_open`.

### Righe REALITY
Vedi 0B (7 righe; `PLAN_REALITY` non calcolato, programma non fatto girare per non scrivere stato).

### Fuori perimetro (NOT in scope)
- Costo per corsa contro Verilator in CI e contro l'emulatore (prezzi del piano v3): la finestra è solo sul tempo. Non aggiunto (HOLD SCOPE); da guardare quando si scrive il messaggio di vendita.
- Misura del nostro r per taglia e con il banco: fase 4 e guscio di fase 5 del piano.

### Cosa esiste già
`STIMA.md` §2 (modello del banco, usato qui per A1); `parendi_tab3.csv`; `misura-core-64.txt`; `conta.py` punto 5 e `finestra.awk` (formula giusta, riusabile per A1).

### Distanza dallo stato ideale
La finestra c'è e i conti sono giusti; manca la combinazione dei fattori (A1) e l'unità (A2). Dopo queste due correzioni il documento è allo stato "stima scritta bene"; lo stato ideale (misurato) dipende dalla fase 4.

### Registro errori e rimedi (per capacità, profondità strategia)

| Capacità | Come fallisce | Effetto per Mirco | Protezione di oggi | Chi deve verificare |
| --- | --- | --- | --- | --- |
| finestra "in mezzo" | fattori non combinati | sceglie un messaggio su una finestra più larga del vero | nessuna (A1) | giro di correzione, poi fase 4 |
| messaggio "test corti" | contraddice il bordo basso | messaggio di vendita sbagliato | nessuna (A2) | giro di correzione |
| criterio I1 | soglia nel punto sfavorevole | idea buona bocciata | nessuna (M1) | prima del sì a I1 |
| stato dei giri | residui non segnati | crede chiusi rilievi aperti | revisore esterno | giro di correzione |
| conti | numero copiato male | - | sei programmi, `diff` vuoti | ok |

### Registro dei modi di fallire

```
  CAPACITÀ           | MODO DI FALLIRE           | PRESO? | PROVA? | COSA VEDE MIRCO        | SCRITTO?
  -------------------|---------------------------|--------|--------|------------------------|---------
  finestra           | taglia+banco separati     | N      | N      | "finestra larga"       | N   <- CRITICAL GAP (A1)
  §1 p.3             | "test corti"              | N      | N      | vinciamo sui corti     | N   <- CRITICAL GAP (A2)
  criterio I1        | soglia a N = 8            | N      | N      | I1 "non vale"          | N   (M1, dopo la prova)
  §7                 | stato dei giri            | N      | N      | "corretti tutti"       | N   (M2)
  conti              | copia sbagliata           | S      | S      | -                      | S
```
Due righe con PRESO=N, PROVA=N e non dette al lettore: le due **CRITICAL GAP** del registro (A1, A2, votate ALTO e non CRITICO perché non ribaltano la conclusione: il posto "in mezzo" resta per blocchi grandi e test lunghi).

### Diagrammi
Architettura del ragionamento (sezione 1), flusso dei dati con ombre (sezione 4), stato ideale (0C), registro dei modi di fallire. Macchina a stati, rilascio, ritorno indietro: non si applicano (documento, nessun codice).

### Controllo dei diagrammi vecchi
`ANALISI.md` non ha diagrammi ASCII. Nessun diagramma vecchio.

## Implementation Tasks
Ricavati dai rilievi; nessuno parte senza il giro di correzione autorizzato.

- [ ] **T1 (P1, persona: ~1h / CC: ~15min)** — ANALISI.md §1 p.2, §6 p.1, calcoli — finestra con taglia e banco insieme
  - Surfaced by: Sezione 1 — A1
  - Files: `docs/rtl-fpga/aziende-ai/ANALISI.md`, `calcoli/conta.py` (punto 7), nuovo awk
  - Verify: su lr10 scalato il programma deve ridare 2,14 / 1,85 / 1,50 / 1,40 di `STIMA.md`; uscita = secondo modo
- [ ] **T2 (P1, persona: ~20min / CC: ~5min)** — ANALISI.md §1 p.3 — togliere "test corti", scrivere l'unità della finestra
  - Surfaced by: Sezione 1 — A2
  - Files: `ANALISI.md`
  - Verify: `grep -n "test corti\|molto meno" ANALISI.md` vuoto o con i due bordi accanto
- [ ] **T3 (P2, persona: ~20min / CC: ~5min)** — I1 — criterio sulla crescita portata a N grande
  - Surfaced by: Sezione 5 — M1
  - Files: `ANALISI.md` §5 I1
  - Verify: con i dati di oggi il criterio non è deciso prima della prova (3,45-4,70 ai due lati)
- [ ] **T4 (P2, persona: ~15min / CC: ~5min)** — §7 e residui B1-B7
  - Surfaced by: Sezione 5 — M2, B1-B7
  - Files: `ANALISI.md`, `calcoli/` (programma del secondo modo dei conti piccoli)
  - Verify: tabella "Controllo dei rilievi del giro 3" di questo rapporto tutta "corretto"

JSONL dei task: non scritto (file esistenti e stato di gstack non toccati).

### Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito 713b1a14; conti tutti uguali  |
  | Step 0               | HOLD SCOPE; nessuna scelta di approccio     |
  | Section 1  (Arch)    | 2 issues found (A1, A2)                     |
  | Section 2  (Errors)  | 7 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 6 edge cases mapped, 2 unhandled (A1, A2)   |
  | Section 5  (Quality) | 2 MEDIO + 5 BASSO                           |
  | Section 6  (Tests)   | Diagram produced, 2 gaps (M1, B4)           |
  | Section 7  (Perf)    | 0 issues found (oltre A1, A2, M1, B5)       |
  | Section 8  (Observ)  | 2 gaps found (B3, B6)                       |
  | Section 9  (Deploy)  | 2 risks flagged (A1, A2 nella scelta)       |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 2 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 2 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex assente; riserva nativa unavailable   |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (architettura, flusso, stato ideale, modi)|
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 4 (A1, A2, M1, M2: correzioni in attesa)    |
  | Reality rows         | 7/7 scritte a mano, PLAN_REALITY n/d, 1 unverified |
  +====================================================================+
```

### Unresolved Decisions
Nessuna domanda rimasta senza risposta; le quattro correzioni A1, A2, M1, M2 aspettano il giro di correzione.

### Review Log (non salvato)
Campi che il log avrebbe: `{"skill":"plan-ceo-review","status":"issues_open","unresolved":4,"critical_gaps":2,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"713b1a14"}`. Non scritto: la richiesta vieta di toccare file esistenti e lo stato di gstack. Voce esterna: `{"skill":"codex-plan-review","status":"unavailable","source":"none","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered"}`, non scritto.

### Dashboard
`gstack-review-read`: `NO_REVIEWS`, `skip_eng_review` = false. Eng Review: 0 corse, NOT CLEARED (mancante). CEO Review: questo giro, non registrato. Outside Voice: unavailable.

### Prossimi passi
`/plan-eng-review` non serve a un documento di analisi; il passo successivo è il giro di correzione e un revisore esterno nuovo (CLAUDE.md). Nessuna domanda: meno di 2 scelte installate che si applicano. Promozione in `docs/designs`: solo nelle modalità di espansione, non qui.

### Apprendimenti (non salvati)
Possibile apprendimento (pitfall, confidenza 8, osservato): "nelle finestre di vantaggio con più fattori (taglia, banco, compilazione), scrivere un solo conto con tutti i fattori; le correzioni vanno cercate con grep in tutto il documento". Non scritto con `gstack-learnings-log` (stato di gstack non toccato).

### Telemetria
Non fatta girare: telemetria spenta e consenso non dato (vedi preambolo). Fine: Thu Dec 17 2026, circa 14:30 UTC.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (questo giro; storico non salvato) | ISSUES OPEN (non salvato) | mode: HOLD_SCOPE, 2 critical gaps; 0 CRITICO, 2 ALTO, 2 MEDIO, 7 BASSO |
| Outside Review | codex (assente) / riserva nativa | Independent 2nd opinion | 0 | unavailable | Plan agent type not offered; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); riserva nativa unavailable (Plan agent type not offered); no completed external review. Il revisore esterno di CLAUDE.md lo lancia chi mi ha chiamato.
- **CROSS-MODEL:** nessun confronto: nessuna revisione esterna completata.
- **VERDICT:** nessuna revisione CLEAR; eng review required (non applicabile a un documento di analisi, da decidere fuori da questa skill).

**UNRESOLVED DECISIONS:**
- A1 (ALTO): taglia e banco UVM mai combinati; alla soglia "Rocket a 5 core" r = 0,97-1,48 e finestra da 1,1 h a vuota (in attesa del giro di correzione)
- A2 (ALTO): §1 punto 3 "vinciamo per i test corti" contro il bordo basso; finestra per test o per regressione non detta (in attesa)
- M1 (MEDIO): criterio di I1 a N = 8 previsto a 3,45-3,87 contro 4 (in attesa)
- M2 (MEDIO): §7 "corretti tutti" per il giro 3 con sei residui (in attesa)
