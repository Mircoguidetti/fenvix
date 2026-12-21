# Fase 3, P1 e P2: modello e programmi portati all'ISA v2 (banco diviso)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, 21/12/2026, questa macchina): le prove elencate sotto, con i comandi.
- NON verificato ancora: revisione gstack `review` completa e revisore esterno (in corso, il risultato va in `gstack/`);
  la corsa completa del firmware PicoRV32 con il modello v2 (in corso); Rocket piccolo (installazione bloccata da Maven 429, si riprova).

## Cosa c'è

Copie nella cartella della fase 3; gli originali in `lab/rtl-fpga/fase2/` non sono toccati.

- `lab/rtl-fpga/fase3/modello/`: `modello_rif.py`, `motore.cpp`, `veloce.py`, `esporta.py`, `isa.py`, `corri.cpp`, copiati da fase 2 e portati alla v2.
  - Documento `isa: 2` con parametro `Rn` (potenza di 2, 1..R/2). Un documento v1 continua a funzionare.
  - Regola delle due parti al caricamento: la pipeline scrive solo 0..R−Rn−1, il SEND scrive solo R−Rn..R−1. Errore con core e ciclo.
  - Traccia degli effetti per ciclo (visibile, core, tipo p/n/m/x, registro/indirizzo/slot, valore, riporto), in Python e in C++ (veloce e controllato). Serve al banco del core RTL (P4).
- `lab/rtl-fpga/fase3/programmi/compila_v2.py`: usa il compilatore di fase 2 da fuori e cambia solo l'assegnazione dei registri (due parti: pipeline e rete), dentro la chiamata, poi rimette l'originale.
- `lab/rtl-fpga/fase3/programmi/prova_v2.py`: compila v1 e v2 con lo stesso k e controlla che le istruzioni siano le stesse (cambiano solo i registri), poi fa girare il modello C++ v2 contro l'interprete.

## Risultati (MISURATO)

| Prova | Comando (da `lab/rtl-fpga/fase3/modello`) | Esito |
|---|---|---|
| test_modello v1 | `python -m pytest test/test_modello.py` | 27 passate |
| test_modello v2 | `FNX_ISA=2 python -m pytest test/test_modello.py` | 20 passate (7 solo v1, riscritte in test_v2) |
| test_v2 | `python -m pytest test/test_v2.py` | 26 passate |
| test_isa | `python -m pytest test/test_isa.py` | 7 passate |
| test_doppio (Python = C++) | v1 e `FNX_ISA=2` | 38 e 31 passate |
| test_corri | `python -m pytest test/test_corri.py` | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2710 programmi (515 senza errore), 0 differenze Python/C++, traccia compresa |
| fuzz v1 | `python test/test_fuzz.py 1000 2` | 0 differenze |
| guasti Python | `python test/test_guasti.py` | 80 guasti su 80 presi |
| guasti C++ | `python test/test_guasti_cpp.py` | 97 guasti su 97 presi, 0 crash |

P2, PicoRV32 (FNX-IR rigenerato oggi da `fase1/prova_pico.py`, sha256 42c73f1085104117…):

- v1: k = 8 (toro 3×3), VCPL 587, al massimo 163 registri per core.
- v2 (Rn = 256): stesso k, stesso VCPL, stesse istruzioni core per core; registro più alto della pipeline r118, dei SEND r1835.
- 3000 cicli: modello C++ v2 uguale all'interprete.
- Corsa completa del firmware: in corso (si aggiorna qui).

## Limiti dichiarati

- Il compilatore v2 è solo l'assegnazione dei registri; il compilatore vero v2 resta fuori dalla fase 3 (PROGETTO-fase3.md §5).
- F = 1 solo (un'emissione per ciclo per core), come in fase 2.
