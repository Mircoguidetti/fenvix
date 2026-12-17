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
