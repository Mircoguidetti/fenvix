# Revisione gstack `review` (full, `--all-specialists`), giro 3: correzioni di CAPACITA.md e calcoli/ (17/12/2026)

Cosa ho rivisto: le correzioni `git diff addf79b 78516b8 -- docs/rtl-fpga/capacita/` e il documento intero nel suo
stato finale (`CAPACITA.md`, `calcoli/dati.txt`, `capacita.py`, `capacita.awk`, `risultato_capacita.txt`,
`risultato_capacita_awk.txt`). Non ho cambiato nessun file del repository e non ho fatto commit né push. Ho scritto
solo questo rapporto. I miei conti di controllo sono in `/tmp/rev3/verifica3.py` (fuori dal repo).

## Verdetto

**PULITO**: 0 CRITICO e 0 ALTO provati.

- Il rilievo ALTO del giro 2 (R1 del revisore esterno: carico 2.825 a 1 FPGA presentato come "oggi" su 8 FPGA) è
  **corretto** per le 8 FPGA. Ne resta una parte sul lato di una sola FPGA: è un errore di etichetta, MEDIO (rilievo M2).
- Tutti gli altri rilievi del giro 2 sono corretti davvero.
- Restano **4 rilievi provati: 2 MEDI e 2 BASSI**. Nessuno cambia una conclusione del §1.

Nel formato della skill: `Pre-Landing Review: 4 issues (0 critical, 4 informational)`. Per le regole della skill il
registro è INCOMPLETO (`completed: false`): gli specialisti non sono partiti come sotto-agenti e Codex non c'è. Ho fatto
tutti i controlli io, in linea (vedi "Passi della skill").
`Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`.

## Controlli fatti (con il risultato)

1. **Programmi rilanciati**, in `calcoli/`:
   - `python3 -I capacita.py dati.txt` (uscita 0): `diff` con `risultato_capacita.txt` non trova **nessuna differenza**.
   - `awk -f capacita.awk dati.txt` (uscita 0): `diff` con `risultato_capacita_awk.txt` non trova **nessuna differenza**.
2. **Dato nuovo `r64_parole_core_max 1292`.** Le righe 74-81 di `lab/rtl-fpga/fase2/risultati/catene-mux.txt` sono
   le FPGA 0-7 della corsa "Rocket a 64 core, F = 8, k 256 per FPGA, con le catene". I valori "per core max" sono
   1282, **1292** (riga 75, FPGA 1), 1226, 1268, 1272, 1284, 1246, 1233: il massimo è 1292. Il dato è giusto.
   - È la quantità giusta. In `compilatore/compila.py` riga 160 c'è `'istruzioni': {c: len(p) ...}`, cioè le parole
     di programma del core, NOP compresi (riga 158: i NOP sono contati dentro `prog`). `contratti/ISA.md` riga 109
     dice: "un'attesa lunga occupa una sola parola di programma (il limite è 4.096 parole)". Quindi il limite è
     sulle parole, non sul VCPL (2.583 nella FPGA 1).
   - "Prima dello spostamento" è scritto giusto: `analisi/fpga_lenta.py` chiama `compila_fpga(..., sposta=False)`.
     La FPGA 1 ha lo stesso VCPL, 2.583, prima e dopo lo spostamento (`catene-mux.txt` riga 75 e
     `sposta-64core-cpp.txt` riga 2). Lo spostamento ha cambiato solo la FPGA 3 (da 3.394 a 2.927).
3. **Il tetto nuovo del programma a 8 FPGA, rifatto a parte** (`/tmp/rev3/verifica3.py`, dai numeri grezzi):
   - costo delle 8 FPGA: 1,1071;
   - carico: 718,2 (riesce) e 2.298,2 (si ferma);
   - tetto: 4.096 × 718,2 / 1.292 = **2.276,9**.
   - Il limite di oggi è 4,89 / 5,88 M operazioni, cioè 18,2-23,8 / 21,9-28,6 M porte e 213 / 256 core. Il tetto C3
     è 4,85 / 5,83 M operazioni, cioè 18,1-23,5 / 21,7-28,3 M porte e 211 / 254 core. lr10 chiede 1.934-2.296 (a 266
     core per FPGA) e 1.608-1.908 (a 320). Tutto è uguale alle due uscite e a CAPACITA.md.
   - Con lo stesso modello lineare, a 2.298 servono 4.134 parole, sopra 4.096. Quindi è coerente che il tetto C3
     (2.277) stia appena sotto il carico della corsa k 80.
4. **Prova con dati cambiati** (passo QA, su una copia in `/tmp/rev3`): con `r64_parole_core_max` 1500 e la corsa
   `r64_no` a k 90, Python e awk danno gli stessi numeri nuovi:
   - tetto 1.961;
   - limite 4.347.191 / 5.229.703;
   - tetto8 4.173.303 / 5.020.515.

   Quindi il tetto nuovo e il limite sono calcolati davvero dai dati, nei due modi.
5. **Ogni numero di CAPACITA.md contro le uscite.** Ho controllato §1 punti 1-8, la tabella del §4 (tutte le 8 righe),
   le note del §4, il §3 (tetto 8 FPGA), il §7 (tabella e conclusione) e O2. Tutti i numeri coincidono con le uscite,
   salvo "6,6" nel §1 punto 4, che viene dalla riga C2 e non dai carichi (vedi M1).
6. **Numeri vecchi altrove.** Ho cercato nei `.md` di `docs/` (con `grep`) queste stringhe: "129-284", "3,0-6,5",
   "20-30 milioni", "Oggi, Rocket", "2.141-2.542", "1.780-2.113" e "59-154". Fuori da `gstack/` non resta niente.
   "108-154" compare solo nella riga B3, ora chiamata "Dopo salvataggio registri".
   `PIANO-v4.md`, cambiato nello stesso commit, non cita questi numeri.
7. **Frase di NUMERI.md.** CAPACITA.md righe 117-119 citano "4.290-5.112 istruzioni sul core più carico a 256-266
   core per FPGA, prima delle catene". È la frase di `fase2/NUMERI.md` riga 99, riportata giusta.

## Rilievi del giro 2: corretti davvero?

| Rilievo del giro 2 | Stato | Prova |
| --- | --- | --- |
| Est. R1 ALTO: 2.825 a 1 FPGA come "oggi" su 8 FPGA | **corretto per le 8 FPGA**; resta una parte sul lato di 1 FPGA (M2, MEDIO) | §1 punto 2 (righe 41-44): "meno di 4,89-5,88 milioni [...] meno di 213-256 core", dalla corsa k 80. Riga 131 "Limite di oggi". Righe 141-143: le righe con il carico a 1 FPGA "non sono provate a 8 FPGA". Le righe B ora si chiamano "Dopo salvataggio registri". §7 righe 214 e 221-223. `grep "Oggi, Rocket"`: nessun risultato |
| Est. R2 BASSO: fonte Samsung | corretto | `dati.txt` riga 52 cita l'articolo con la frase "An Automotive chipset and an Exynos Premium Mobile SoC". Lo stesso in §7 riga 215 |
| Est. R3 BASSO: "lo stesso intervallo" | corretto | riga 162: "intervalli che si sovrappongono (4,09-4,86 e 3,73-4,42)" |
| Est. A1: stime di NUMERI.md non citate | corretto | righe 117-119. Il tetto C3 usa il core più pieno, quindi ha dentro lo sbilanciamento 1,136 della FPGA |
| gstack giro 2, n. 1 MEDIO: "20-30 milioni ci sta" | corretto | §7 righe 220-223: "oggi [...] provato [...] 5,5-7,1 milioni; dopo il salvataggio [...] 18-28 milioni (tetto dal 64 core)". 18,1-28,3 M nelle uscite |
| gstack giro 2, n. 2 BASSO: dieci numeri solo da Python | corretto | l'uscita awk ora ha: "somma/chip 1.0767, max/media 1.0282"; "ist/op 1.384, max/media 1.030" e "1.763 [...] 1.088"; "core in piu: 22830 dopo C0, 23530 prima; registri 4.25 KiB"; "lr10 operazioni 4115756-4885496" |
| gstack giro 2, nota: "non ancora provato" | corretto | riga 131 (limite misurato) e righe 141-143 |

## Rilievi (ognuno con la prova)

### M1. MEDIO: come capacità massima il documento usa ancora la riga C2 (32,3 M porte), ma dice anche che quella riga non vale a 8 FPGA

- **Dove:**
  - `CAPACITA.md` righe 59-61 (§1 punto 6: "31-181 volte", "118-345 volte");
  - riga 215-216 (§7);
  - righe 51-52 (§1 punto 4: "3,0-6,6 milioni");
  - `capacita.py` riga 210 (`pmin, pmax = o8min * g_min, o8tet * g_max`) e riga 153 (`o8tet = max(...)`);
  - `capacita.awk` riga 82 (`cmax = tmax8 * gmax`).
- **La contraddizione.** Il massimo della tabella è la riga C2: "Tetto programma da 1 FPGA, Rocket bus 128", 6,64 M
  operazioni e 32,3 M porte (uscita Python: "massimo della tabella [...] (tetto C2): 6.64 M operazioni, 32.3 M porte").
  Le righe 141-143, nuove in questo commit, dicono però: "per i chip di core Rocket su 8 FPGA vale la riga del tetto
  da 8 FPGA (2.277)". Il massimo che il documento stesso ammette a 8 FPGA è quindi 28,3 M (C3). Anche il "limite di
  oggi" è più basso: 28,6 M. Il 32,3 M non vale né oggi né dopo, per i chip di core Rocket. Per gli altri chip del
  documento (Gemmini) il massimo è 24,0 M (C1).
- **Il conto** (`/tmp/rev3/verifica3.py`), con il massimo del documento stesso (C3, 28,3 M):
  - SoC da 1 miliardo: **35-91** volte (il documento scrive 31-91);
  - SoC da 2 miliardi: 71-181 (il documento scrive 62-181);
  - ZeBu: **134-344** volte (il documento scrive 118-345).
- **Stesso problema nel §1 punto 4.** La frase dice "con i carichi misurati a 1 FPGA portati a 8 [...] 3,0-6,6
  milioni di operazioni". Ma i carichi misurati (righe B) danno 2,96-6,53 M ("riassunto livello B [...] 8 FPGA
  2.96-6.53 M operazioni"): il 6,6 viene dal tetto C2, che è STIMATO.
- **Impatto.** La conclusione "un chip da miliardi di porte non ci sta" non cambia. Cambiano i numeri esatti dei
  rapporti, di circa il 12% sul lato basso.
- **Correzione.** Calcolare i rapporti con il massimo C3, o con il limite di oggi (28,6 M). Scrivere "3,0-6,5" nel
  §1 punto 4, oppure dire che 6,6 è il tetto C2.

### M2. MEDIO: "Su una FPGA, oggi [...] STIMATO solo il numero di core per FPGA" è un'etichetta troppo forte (resto di R1)

- **Dove:** `CAPACITA.md` riga 45 (§1 punto 3) e riga 139 (§4: "Una FPGA, oggi").
- **Cosa dice il documento.** 0,41-0,90 M operazioni e 18-39 core Rocket su una FPGA, con 266-320 core, "oggi". Come
  stimato indica solo il numero di core per FPGA.
- **La prova.** Nella tabella del §3 tutte le corse a 1 FPGA hanno k da 8 a 80, e il chip più grande ha 123.145
  operazioni. Il massimo, 0,90 M operazioni (Rocket, 320 core), è un chip 27 volte il `rocket128` da cui viene il
  carico 2.825 (33.898 operazioni, k 12). È anche 7 volte il chip più grande mai compilato su 1 FPGA. Quindi anche il
  carico a 266-320 core per FPGA è un'estensione, non una misura. In più, l'unico chip misurato fatto di molti core
  Rocket (il 64 core) si ferma sui registri a 2.298, sotto 2.825. È vero che quella corsa è a 8 FPGA, quindi la misura
  non smentisce il numero a 1 FPGA. Ma lo rende incerto. Il revisore del giro 2 (R1) aveva chiesto di scrivere 2.825
  come valido "solo per un chip piccolo a 1 FPGA".
- **Perché MEDIO e non ALTO.** Nessuna misura smentisce il numero a 1 FPGA: l'errore è nell'etichetta, non nel numero.
- **Correzione.** Scrivere "STIMATO: carichi misurati su chip fino a 123 mila operazioni e k ≤ 80, estesi a 266-320
  core; per chip di molti core Rocket non provato (il 64 core a 8 FPGA si ferma a 2.298)".

### B1. BASSO: il §0 non elenca il dato misurato nuovo

- **Dove:** `CAPACITA.md` righe 20-21. La frase "MISURATO (file salvati): [...] 9 corse del compilatore [...]; il
  costo delle 8 FPGA" non nomina le 1.292 parole del core più pieno. Questo dato viene da una decima corsa (64 core,
  k 256, senza spostamento, `catene-mux.txt` riga 75), e il tetto C3 si regge su di esso.
- **Correzione.** Aggiungerlo all'elenco.

### B2. BASSO: in `capacita.py` il "718" del §5b è scritto a mano

- **Dove:** `capacita.py` riga 167: `f"718 riesce, {car['r64_no']:.0f} si ferma, ..."`. Il 2.298 e il tetto sono
  presi dai dati, il 718 no.
- **Effetto.** Oggi il numero è giusto (718,2), ma non segue `dati.txt`. Va contro la regola "ogni numero da un
  programma".
- **Correzione.** Usare `{car['r64']:.0f}`.

## Punti divisi

**Confermati (con il controllo sopra):**
- le due uscite salvate sono identiche ai programmi rilanciati;
- `r64_parole_core_max 1292`: il valore, la riga, la quantità (parole con i NOP) e "prima dello spostamento";
- il tetto C3 2.277 e la sua logica: carico del chip per core a 8 FPGA, con dentro le copie, lo sbilanciamento fra
  FPGA e quello dentro la FPGA;
- il limite di oggi (sotto 2.298): 4,89-5,88 M operazioni, 18,2-28,6 M porte, 213-256 core, 97-139 core di lr10;
- lr10: il bisogno 1.934-2.296 / 1.608-1.908 è confrontato giustamente con i carichi a 8 FPGA (senza 1,107, perché
  il tetto C3 ha già dentro il costo). "Ci sta a 320, al bordo a 266" regge: 1.908 < 2.277, e 2.277 < 2.296;
- la tabella del §4, i numeri a 1 FPGA, il §6, i Gemmini 24-32 copie;
- nessun numero vecchio rimasto nei documenti;
- `gstack-review-read`: nessun rilievo "skipped" nei giri prima, quindi non ho soppresso niente.

**Corretti (con la prova):** tutti i rilievi del giro 2 (tabella sopra). R1 è corretto per le 8 FPGA; il resto è M2.

**Aperti (si decidono con una misura, non sono errori):**
- **A1. Il tetto C3 può essere anche più alto, non solo più basso.** C3 è un'estensione lineare da 718 a 2.277
  (3,2 volte). A carico basso pesano di più due cose:
  - le parole NOP (fino a 119 sulle 1.292 della FPGA 1);
  - lo sbilanciamento dentro la FPGA (1.282 / 1.129 = 1,136 nella FPGA 0), che nelle corse a 1 FPGA a carico alto
    è 1,03-1,10.

  Un secondo modo dà circa 2.330 con sbilanciamento 1,136 e circa 2.570 con 1,03. Lo calcolo così: 2.213.087
  istruzioni per Vcycle (`sposta-64core-cpp.txt`) / 1.583.657 operazioni messe = 1,397 istruzioni per operazione,
  poi × 1,077 × 1,028 × lo sbilanciamento. `NUMERI.md` riga 100 riporta anche una stima più favorevole, "3.934-4.070
  parole a 2.296 operazioni per core", che CAPACITA.md non cita. Il documento dice solo "potrebbe essere più basso".
  Non è un errore: è STIMATO e lo decide O2.
- **A2.** Il massimo dopo lo spostamento non è salvato. Lo spostamento ha cambiato solo la FPGA 3, il cui massimo
  prima era 1.268, sotto 1.292. Non si può provare in nessuna delle due direzioni senza una corsa.
- **A3** (dal giro 2, A4). Non si sa se le "porte" dei SoC Samsung contino le memorie. Il documento dà questa
  avvertenza solo per Parendi e ZeBu.
- Gli aperti O1-O6 del documento.

## Passi della skill: come sono stati fatti

| Passo | Come |
| --- | --- |
| Preambolo, `gstack-skill-load preamble`, `gstack-skill-start` | eseguiti (`SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`). La domanda sulla telemetria non l'ho fatta: niente domande all'utente, e la risposta consigliata manderebbe dati fuori. La telemetria resta `off` e non ho cambiato la configurazione. *Deciso da Claude, da rivedere* |
| Step 0: base | data a mano (`addf79b`, dall'incarico), non da `origin`/PR |
| Step 1: `gstack-contributor-mode`, `gstack-review-log --start` (review ed edge-case-audit), `gstack-review-precision select`, `gstack-gate-diff` | script eseguiti. `CONTRIBUTOR_MODE: off` (nessuna PR). `select --all-specialists`: `multi-agent`, 10 specialisti. Lo script conta `addf79b..HEAD` (833 righe, compresi `ordine-uvm` e `PIANO-v4.md`); a mano ho ristretto l'esame alla cartella `capacita/` |
| Step 1.5: piano e deriva | nessun piano legato al ramo (non c'è `docs/designs/`); l'intento è nel messaggio del commit 78516b8 e nei rilievi del giro 2. Ogni voce del messaggio del commit si ritrova nel diff. Nessuna deriva dentro `capacita/` |
| Step 2: checklist | ACTIVE_CHECKLIST dello script, applicata a mano: state-data, boundaries, sideways sweep, gate, python. Niente concorrenza né sicurezza: due script che leggono un file locale |
| Step 2.5: commenti dei bot | nessuna PR: saltato |
| Step 3.4: `gstack-next-version` | non eseguito: il repository non ha versioni |
| Step 3.5: `gstack-gate-diff`, `gstack-banned-terms` | eseguiti: 0 voci di gate, nessuna lista di parole vietate. Slop scan: non c'è, saltato |
| Step 3.6: learnings, Aside | `gstack-learnings-search`: nessun risultato. `cross_project_learnings` non è impostato: non ho fatto la domanda, i learnings restano del solo progetto (*deciso da Claude, da rivedere*). Aside non c'è (`NEEDS_ASIDE`). Non ho fatto ricerche web: questo giro usa solo file del repo, e le fonti pubbliche non sono cambiate dal giro 2 |
| Step 4: passata principale | a mano: programmi rilanciati, fonti del repo rilette (`catene-mux.txt`, `compila.py`, `fpga_lenta.py`, `ISA.md`, `NUMERI.md`, `sposta-64core-cpp.txt`, `t8-64core-k80.txt`, `compilatore-corsa.txt`), conti rifatti in `/tmp/rev3/verifica3.py` |
| Step 4.7: QA esplorativa | a mano, senza `gstack-qa-evidence` e `gstack-qa-deadline`. Ho letto l'inizio di `qa/sections/exploratory.md`. Prove: rilancio dei due programmi e prova con dati cambiati (1292 diventa 1500, k 80 diventa 90) su una copia in `/tmp/rev3`, confrontando Python e awk. Non c'è un'app da provare |
| Step 4.5: 10 specialisti + cross-cutting | **in linea, senza sotto-agenti** (in questa sessione lo strumento Agent non c'è). Lenti usate: testing (prova con dati cambiati), maintainability e simplification (da qui B2), cross-cutting (coerenza fra le sezioni del documento: da qui M1 e B1). Security, data-migration, api-contract, design, performance, state-machines: nessuna superficie (`SCOPE_STATE_MACHINE=false`) |
| Step 4.8: audit dei casi limite | in linea; nessun rilievo nuovo oltre ai quattro. `CODEX_MODE: not_installed`: nessuna seconda voce esterna |
| `gstack-approval-classes` | non ha letto niente: `origin/addf79b` non esiste in locale |
| `gstack-review-precision gate` | non serve: 0 CRITICAL |
| Step 5: Fix-First | non fatto: per incarico la revisione è in sola lettura. I rilievi restano `open` (*deciso da Claude, da rivedere*) |
| Step 5.0: `gstack-review-read` | eseguito: nessun "skipped" da applicare |
| Step 5.8: registro, `gstack-skill-end` | `gstack-review-log --finish` (review: `issues_found`, 4 informativi, `completed:false`; edge-case-audit: in-host, completato) e `gstack-skill-end`, eseguiti dopo questo file |
