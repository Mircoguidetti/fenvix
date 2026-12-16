# gstack review (full, --all-specialists): T4, modello C++ del motore

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (log
  `e282892f-94c7-4e01-95d5-4cc09317f9f1`). Diff `c74328c..9a6d1df`: `lab/rtl-fpga/fase2/modello/` (nuovo: `motore.cpp`,
  `veloce.py`, `esporta.py`, `corri.cpp`, `prova_rocket_cpp.py`, `prova_pico_cpp.py`, prove), `test_compila.py`
  (`DOPPIO`), `risultati/modello-cpp.txt`, `MODELLO-CPP.md` §6.
- Specialisti in due agenti: A (checklist, testing, testing-reliability, reliability, state-machines, targeted,
  security), B (checklist, maintainability, performance, api-contract, simplification, cross-cutting, data-migration,
  più il piano contro il codice). Codex non installato: revisore esterno = istanza nuova di Claude (solo file e domanda).
- Il codice è finito molto prima della fascia della stima (44 min contro 3-12 h): per la regola del progetto la
  revisione è "da capo" e chiede anche cosa manca rispetto al piano.
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: A **3 CRITICAL** (1 ALTO, 2 BASSI) e 4 INFORMATIONAL (2 MEDI, 2 BASSI); B **2 CRITICAL** (1 ALTO,
1 MEDIO) e 6 INFORMATIONAL (BASSI). Revisore esterno: **NON PULITO**, 1 ALTO, 1 MEDIO. Rifatti da loro: tutte le prove,
i 55 guasti, Rocket piccolo e grande (hash finali uguali), PicoRV32 (621.533 cicli, firmware uguale), ogni numero di
§6 e dei risultati (veri; velocità entro qualche % con la macchina carica); fuzz esteso (A: 45.000 programmi con copie,
larghezze 1/5/17/32, più destinazioni: solo la classe del rilievo 2).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | B ed esterno (ALTO) | le uscite si leggevano dopo lo scambio fra FPGA, modello_rif prima (ISA §6): con un'uscita su un posto di arrivo dello scambio (solo F > 1, che il compilatore oggi non fa) stato diverso senza errore | `fine()` fotografa registri e uscite prima dello scambio e `stato()` li dà da lì; prova `prova_uscita_su_un_arrivo_dello_scambio`; il fuzz mette uscite e copie sui posti di arrivo; guasto "uscite lette dopo lo scambio": preso |
| 2 | A (ALTO), B ed esterno (MEDIO) | una copia con bit sopra la larghezza dava "copia diversa dal padrone" invece di "bit accesi sopra la larghezza" | la copia passa da `valore()` prima del confronto, come `_valore` in Python; il fuzz genera copie (anche a più parole e larghezze 1, 5, 17, 32); guasto: preso. Il codice di prima fallisce sul nuovo fuzz al programma 14 del seme 2 (MISURATO) |
| 3 | esterno (osservazione) | `test_doppio` controllava solo un pezzo del testo degli errori | primo giro di `test_doppio`: ogni prova gira con modello_rif e con il C++, e i testi interi di tutti gli errori attesi devono essere uguali uno per uno |
| 4 | A (BASSO) | un nome con NUL tagliava il testo dell'errore; un surrogato isolato faceva `UnicodeEncodeError` | errore letto con la lunghezza (`fnxm_errore_lunghezza`), nomi codificati con `surrogatepass` in `esporta.py` e in `hash_stato`; prova `prova_nomi_con_caratteri_strani`; due guasti in `veloce.py`: presi |
| 5 | A (MEDIO), B (BASSO) | `corri` non controllava gli ingressi (valore oltre la larghezza, cifre non esadecimali) | controllo come `scrivi_ingressi`, riga per riga con 3 campi esatti; `test_corri.py` (6 ingressi sbagliati) |
| 6 | A (MEDIO), B (BASSO) | guasti non presi o mancanti: copie solo nella prima parola, scambio solo alla prima destinazione, 4 caselle nel testo, VCPL di `XSEND` | il fuzz fa 2-6 caselle per FPGA con 1-3 destinazioni, quasi tutte scritte da un `XSEND`, e confronta tutti i registri `V` e `C`; prova `prova_molte_caselle_mancanti` (il fuzz nuovo scrive quasi tutte le caselle e non prendeva più "4 nel testo"); 6 guasti nuovi (più i 2 di `veloce.py`): tutti presi, 63 in tutto |
| 7 | A (BASSO) | il lettore `.fnxm` non controllava i limiti (ASan: scrittura fuori in `leggi` con un file fatto a mano); `corri` non prendeva `std::exception` | `limite()` su parametri, emissioni, posti e memorie; `corri` prende `std::exception`; `test_corri.py` con 3 file rovinati |
| 8 | B (BASSO) | nessuna prova veloce dell'hash di `corri` contro `veloce.hash_stato` (R4, R5) | `test_corri.py`: programmi a caso, hash uguali a ogni Vcycle e stesso errore allo stesso Vcycle |
| 9 | B (BASSO) | `fnxm_indice_core` e `fnxm_vcycle_fatti` mai usati | tolti |
| 10 | A e B (BASSO) | "28 prove" e "1-8 core" nei commenti | corretti |
| 11 | B (BASSO) | il piano elenca una funzione C "scrivi un ingresso" che non c'è (si scrive posto per posto) | scritto in §6 come differenza dal piano, con il motivo |
| 12 | B (BASSO) | nel file dei risultati mancava la riga delle 17 prove di `test_compila` | aggiunta |
| 13 | esterno (osservazione) | la funzione `esegui` di `test_compila.py` girava solo in Python | con `DOPPIO` anche il C++, stato uguale |

Le correzioni vanno a un revisore nuovo (giro 2).
