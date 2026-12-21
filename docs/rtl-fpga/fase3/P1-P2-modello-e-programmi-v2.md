# Fase 3, P1 e P2: modello e programmi portati all'ISA v2 (banco diviso)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, 21/12/2026, questa macchina): le prove elencate sotto, con i comandi.
- Revisione giro 1: gstack `review` completa (`gstack/04-review-P1-P2.md`) PULITO, 1 MEDIO e 3 BASSO; revisore esterno (`gstack/revisore-esterno-P1-P2-giro1.md`) PULITO, 3 BASSO. Correzioni nella tabella in fondo, rilette dal giro 2.
- NON verificato ancora:
  Rocket piccolo (installazione bloccata da Maven 429, si riprova).

## Cosa c'è

Copie nella cartella della fase 3; gli originali in `lab/rtl-fpga/fase2/` non sono toccati.

- `lab/rtl-fpga/fase3/modello/`: `modello_rif.py`, `motore.cpp`, `veloce.py`, `esporta.py`, `isa.py`, `corri.cpp`, copiati da fase 2 e portati alla v2.
  - Documento `isa: 2` con parametro `Rn` (potenza di 2, 1..R/2). Un documento v1 continua a funzionare.
  - Regola delle due parti al caricamento: la pipeline scrive solo 0..R−Rn−1, il SEND scrive solo R−Rn..R−1. Errore con core e ciclo, nel Python e nel C++.
  - Traccia degli effetti per ciclo (visibile, core, tipo p/n/m/x, registro/indirizzo/slot, valore, riporto), in Python e in C++ (veloce e controllato). Serve al banco del core RTL (P4).
- `lab/rtl-fpga/fase3/programmi/compila_v2.py`: usa il compilatore di fase 2 da fuori e cambia solo l'assegnazione dei registri (due parti: pipeline e rete), dentro la chiamata, poi rimette l'originale.
- `lab/rtl-fpga/fase3/programmi/prova_v2.py`: compila v1 e v2 con lo stesso k e controlla che le istruzioni siano le stesse (cambiano solo i registri), poi fa girare il modello C++ v2 contro l'interprete.

## Risultati (MISURATO)

Le prove sono funzioni `prova_*` lanciate dal file stesso (non da pytest). Python: `/home/claude/strumenti/venv/bin/python`,
dopo `source /home/claude/strumenti/ambiente.sh`, dalla cartella `lab/rtl-fpga/fase3/modello`.

| Prova | Comando | Esito |
|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate (7 solo v1, riscritte in test_v2) |
| test_v2 | `python test/test_v2.py` | 26 passate |
| test_isa | `python test/test_isa.py` | 7 passate |
| test_doppio (Python = C++) | `python test/test_doppio.py` e `FNX_ISA=2 python test/test_doppio.py` | 38 e 31 passate |
| test_corri | `python test/test_corri.py` | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2710 programmi (515 senza errore), 0 differenze Python/C++, traccia compresa |
| fuzz v1 | `FNX_ISA=1 python test/test_fuzz.py 1000 2` (senza `FNX_ISA=1` gira la v2) | 0 differenze |
| guasti Python | `python test/test_guasti.py` | 80 guasti su 80 presi |
| guasti C++ | `python test/test_guasti_cpp.py` | 101 guasti su 101 presi (il guasto "casella fuori tabella non controllata" a volte è preso facendo cadere la libreria: 1 volta nei giri 1-2, 0 nel giro 3) |

P2, PicoRV32 (FNX-IR rigenerato oggi da `fase1/prova_pico.py`, sha256 42c73f1085104117…):

- v1: k = 8 (toro 3×3), VCPL 587, al massimo 163 registri per core.
- v2 (Rn = 256): stesso k, stesso VCPL, stesse istruzioni core per core; registro più alto della pipeline r118, dei SEND r1835.
- 3000 cicli: modello C++ v2 uguale all'interprete.
- Corsa completa del firmware (`python programmi/prova_v2.py /tmp/prova_pico/pico.fnx --pico /tmp/prova_pico/fw/firmware.bin`, da `lab/rtl-fpga/fase3`): 621.533 cicli, stato per nome del modello C++ v2 uguale all'interprete a ogni ciclo; firmware "ok", valore di fine 3331305460, come la fase 1. Circa 8.100 Vcycle/s del modello.

## Limiti dichiarati

- Il compilatore v2 è solo l'assegnazione dei registri; il compilatore vero v2 resta fuori dalla fase 3 (PROGETTO-fase3.md §5).
- F = 1 solo (un'emissione per ciclo per core), come in fase 2.

## Rilievi della revisione, giro 1

| Rilievo | Voto | Correzione |
|---|---|---|
| gstack R1: i comandi pytest non eseguono prove | MEDIO | tabella con `python test/NOME.py` |
| gstack R2: prova_v2 esce con 0 se il firmware è diverso al tetto dei cicli | BASSO | esce con 1 a ogni esito diverso |
| gstack R3 = esterno B2: tetto Rn ≤ R/2 nel C++ senza prova | BASSO | in `prova_fnxm_fatto_a_mano` un file con Rn = R; nuovo guasto in test_guasti_cpp |
| gstack R4: il C++ non dice core e ciclo | BASSO | messaggio "core X ciclo Y: registro di un'emissione (ISA v2, parti)", provato in test_v2 |
| esterno B1: commento di compila_v2 su "ripara" | BASSO | commento corretto |
| esterno B3: riga citata in PROGETTO-fase3.md §2 | BASSO | citate le righe dell'originale e della copia |

## Rilievi della revisione, giro 2

| Rilievo | Voto | Correzione |
|---|---|---|
| gstack G1 = esterno M1: il comando "fuzz v1" fa girare la v2 | MEDIO | `FNX_ISA=1` nel comando |
| gstack G2 = esterno B3: il C++ scrive la posizione del core, non il suo nome | BASSO | `fc_testo(p, e.core)`: "core (0, 3)" come il Python |
| esterno B1: guasto `Rn < R` non preso | BASSO | prova con R = 24 e Rn = 16 in `prova_fnxm_fatto_a_mano`; guasto nella lista |
| esterno B2: nella prova del messaggio ciclo e core coincidono con altri numeri | BASSO | prova con il core (0, 3) al secondo posto, ciclo 4, campo a = 5; il Python dà lo stesso core e ciclo; due guasti nuovi nella lista |
