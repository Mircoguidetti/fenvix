# Review del codice dello spostamento di alberi (voce C), 17/12/2026

## Cosa ha verificato / cosa NON ha verificato
- Verificato: la review gstack `review` in modalità completa con `--all-specialists` sul diff `dd28282..5dc02fe`
  (`compilatore/sposta.py`, `compila.py`, `compila_fpga.py`, `mgen.py`, `analisi/misura_fra_fpga.py`,
  `analisi/sposta_regressione.py`, `test/test_sposta.py`, `test/test_guasti_sposta.py`); le correzioni con le prove
  rifatte (righe sotto).
- NON verificato qui: le misure sul Rocket e sul 64 core intero (passo dopo); il revisore esterno (sotto, quando c'è).

## Giro 1
Dispatching 10 specialists: testing, maintainability, security, performance, data-migration, api-contract,
simplification, state-machines, reliability, cross-cutting; più l'audit dei casi limite (agente "defensive-security
and chaos engineer"). Codex non installato (CODEX_MODE: not_installed): la seconda opinione è il revisore esterno.

| specialista | esito |
|---|---|
| performance, data-migration, reliability, cross-cutting, casi limite | NO FINDINGS |
| api-contract | 1 CRITICAL: `analisi/fpga_lenta.py` conta le FPGA dalle chiamate a `compila.compila`; con lo spostamento di serie le chiamate in più spostano le etichette (anche `limite_calendario.py`, `attese.py`, `collo_core.py`: INFORMATIONAL). Corretto: `sposta=False` esplicito in quei programmi e in `salva_fpga.py` (misurano il calendario prima dello spostamento). |
| state-machines | 1 INFORMATIONAL: con F = 1 e scansione, se lo spostamento tiene passi solo sul minimo di Jackson (VCPL uguale) il risultato non si tiene ma `info['sposta']` diceva passi tenuti. Corretto: `info['sposta']['applicato']`. |
| testing | 3 INFORMATIONAL: commento vecchio su `SP_`; la scansione con `sposta=False` non confrontata bit per bit con la base; la regressione diceva "ok" senza pickle. Corretti (30 confronti con la scansione; uscita con errore se nessun pickle). |
| maintainability, simplification | 1 INFORMATIONAL (lo stesso): l'insieme critico di `jackson` non serve. Tolto. |
| security | 1 INFORMATIONAL: pickle letto da `/tmp`. Corretto: si legge solo un file di questo utente. |

Guasti (`test_guasti_sposta.py`, 13): al primo giro 12 presi, 1 non preso ("gruppo spezzato": gli alberi di prova
avevano solo gruppi di un'istruzione). Corretto: alberi a 32 bit con somme (catene di riporto) e una prova che conta
le catene spostate intere (almeno 20).

Trovato anche, prima di questo lavoro: in `test_guasti_compila.py` il guasto "L ignorata nella ricerca di k" cercava
un testo che non c'era più dal commit T7 (`compila_k(..., esporta)`), quindi la prova dei guasti si fermava.
Corretto il testo del guasto.

Prove dopo le correzioni (MISURATO): `test_sposta.py` passa (123-152 s); `test_guasti_sposta.py` 13 guasti presi;
`test_compila.py` 17 prove; `test_compila_fase1.py` 275 compilazioni uguali (come prima); `test_guasti_fpga.py` 35 su
35; regressione sui pickle 2.083 e 2.927 (`risultati/sposta-regressione.txt`).

## Revisore esterno, giro 1 (nuovo, solo diff e domanda): PULITO
1 MEDIO: con F > 1 nessuna prova arrivava a uno spostamento tenuto (tolta la riga `risultati[p] = r2` le prove
passavano). 1 BASSO: il guasto "core fuori da quelli usati" era preso da un `KeyError`, non dalla regola. Nota: la
forma di `sposta()` diversa da quella scritta nel §4.
Correzioni: 4 alberi grandi con F 2 e 4 in cui lo spostamento viene tenuto (2 FPGA tenute, `vcpl_fpga` uguale a
`vcpl_dopo`, programma uguale all'interprete); guasto nuovo "risultato spostato non sostituito"; un guasto preso solo
da un errore di Python non conta; guasto "core fuori" riscritto; §4 aggiornato. In più, `test_guasti_compila.py`
ora che il guasto "L ignorata" gira davvero non lo prendeva (lo spostamento del k scelto con la L giusta lo
nascondeva): `prova_regola_di_k` controlla ogni k della ricerca con la L data.
Dopo: `test_guasti_sposta.py` 14 guasti, tutti presi; `test_guasti_compila.py` 70 guasti, tutti presi.

## Revisore esterno, giro 2 (nuovo): PULITO, 0 rilievi
Ha applicato a mano i guasti nuovi e cambiati: presi dalle prove, non da errori di Python. Nota: la prova F > 1 ha
esattamente 2 FPGA tenute contro la soglia 2 (deterministica, seme 7).

Esito: review gstack completa (10 specialisti + casi limite) e 2 giri di revisore esterno, ultimo PULITO.

## Misure del codice vero (review gstack sui file prodotti + revisore esterno)
Dispatching 3 specialists: testing, maintainability, cross-cutting, più l'audit dei casi limite (diff di soli
documenti e risultati, sotto 200 righe: gli specialisti del codice non si applicano; *deciso da Claude, da rivedere*).
Rilievi: testing 2 CRITICAL (rapporto col cammino esteso a F 2 senza dato; −0,8% confrontato con il −14,2% di una
FPGA sola) e 3 INFORMATIONAL; maintainability 6 INFORMATIONAL (intestazione e "Prossimo passo" vecchi, base dei tempi
non citata, F 2/8 del Rocket piccolo mancanti); cross-cutting 7 INFORMATIONAL (NUMERI.md e FRA-FPGA.md col 3.394, causa
del −0,8% non provata, calo di Vcycle/s non spiegato); casi limite 2 INFORMATIONAL (istruzioni per Vcycle "uguali" ma
+339; file grezzi senza comando e sha). Tutti corretti; misurati in più il Rocket piccolo F 2/8 e il Rocket grande F 8
k 8 (−14,2% sul chip intero, due FPGA spostate).

Revisore esterno, giro 1 (misure e controllo da capo delle voci del §4, perché il lavoro è finito molto prima della
stima): PULITO, 2 MEDIO (intestazione non aggiornata al Rocket piccolo; la prova "passo oltre P_MAX" non provava
niente) e 4 BASSO (frase su k non misurata; determinismo su un caso senza passi; file dei guasti sbagliato nel §4;
`applicato` falso con F > 1). Nessuna voce del §4 mancante nel codice. Corretti.
Giro 2: NON PULITO, 1 ALTO: la prova nuova di `applicato` con F > 1 non prendeva l'errore (nessun caso esercitato).
Corretto con una prova deterministica su `sposta_piu_lente` e un guasto nuovo.
Giro 3: PULITO, 0 rilievi (ha tolto la riga in una copia: la prova fallisce; copia intatta: passa).
Guasti: 15 su 15 presi (test_guasti_sposta.py, ultima corsa).
