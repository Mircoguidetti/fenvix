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
| 2 | A (ALTO), B ed esterno (MEDIO) | una copia con bit sopra la larghezza dava "copia diversa dal padrone" invece di "bit accesi sopra la larghezza" | la copia passa da `valore()` prima del confronto, come `_valore` in Python; il fuzz genera copie (anche a più parole e larghezze 1, 5, 17, 32); guasto: preso. Il codice di prima fallisce sul fuzz nuovo al seme 2 (MISURATO: programma 14 con il generatore di quel momento, 15 con quello finale, rifatto dal gruppo B nel giro 2) |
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

## Giro 2 (passata completa sul diff `c74328c..83d8fda`, solo i file di T4; specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL** (A: 7 BASSI; B: 7 BASSI). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Nessuna differenza di stato o di testo fra il C++ e modello_rif. Rifatti da loro: tutte le prove (32, fuzz
semi 1-3 con gli stessi conti del file, 63 guasti, `test_corri`, `test_compilati` anche a 100 cicli), Rocket piccolo e
grande e PicoRV32 (esterno: stessi hash finali), ASan e UBSan; fuzz indipendenti (A 24.000 programmi con F fino a 3 e
scritture dell'host fra i Vcycle; B 45.000; esterno 12.800 più il confronto tutto nel modo veloce dal Vcycle 0); 30
(A), 2 (B) e 7 (esterno) guasti nuovi, presi tutti tranne i 3 dei rilievi 4 e 5.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | A e B (BASSO) | il lettore `.fnxm` non controllava `base` delle emissioni e le larghezze di ingressi, registri, uscite e memorie (UBSan: shift negativo, overflow con un file fatto a mano) | `limite()` anche su `base <= W`, `16 (parole − 1) < w <= 16 parole` per ingressi, registri, uscite e memorie, `L <= 2^24`; `test_corri` con un'uscita di 40 bit su una parola |
| 2 | A e B (BASSO) | `corri` tagliava al NUL il testo degli errori; `prova_rocket_cpp.py` non decodificava i surrogati | `corri` scrive i messaggi con la loro lunghezza; `surrogatepass` in `prova_rocket_cpp.py`; `test_corri` confronta il testo intero di modello_rif con tre nomi strani |
| 3 | A (BASSO) | un registro e una memoria con lo stesso nome danno un hash diverso fra `corri` e `hash_stato` | `forma_stato` si ferma con un errore se un nome è sia di un registro sia di una memoria (la forma per nome non li distingue; la FNX-IR ha nomi unici) |
| 4 | A (BASSO) | guasto "SUBB senza il prestito in ingresso nel confronto" non preso dalle prove dei guasti | `prova_subb_con_prestito_e_operandi_uguali`; guasto aggiunto: preso |
| 5 | A (BASSO) | larghezze con resto 15 mai generate: guasti `alti < 15` non presi | il fuzz usa anche 15 e 31; prova a mano e due guasti: presi |
| 6 | A (BASSO) | la riga ASan dei risultati non diceva `ASAN_OPTIONS=detect_leaks=0` (`corri` non libera la macchina) | scritto nell'intestazione della sezione dei risultati |
| 7 | A e B (BASSO) | "29 prove" nel commento di `test_guasti_cpp.py` | ora "tutte le sue prove" (il numero lo stampa `test_doppio`) |
| 8 | B (BASSO) | un'istruzione in più in `isa.csv` fermava il caricamento nel C++, modello_rif la rifiuta solo quando la esegue | il C++ accetta un nome che non conosce e si ferma solo quando lo esegue, con lo stesso testo ("senza semantica"); `prova_istruzione_che_il_modello_non_conosce`; guasto: preso |
| 9 | B (BASSO) | `test_compilati --fase1` girava a 20 cicli senza dirlo | ora 100, il valore di serie di `test_compila_fase1` |
| 10 | B (BASSO) | "programma 14" nella riga 2 del giro 1: con il generatore finale è il 15 | testo corretto |
| 11 | B (BASSO) | §6 diceva "ogni regola stretta nei due modi" ma mancavano i guasti "indirizzo dell'`LST` nel modo controllato" e "riporto letto in volo" | aggiunti: presi |
| 12 | esterno (BASSO) | con VCPL oltre 2^24 o L vicino a 2^31 il C++ rifiuta o dà un altro errore (in un caso overflow di un `int`) | limite scritto (DICHIARATO) in §6: il C++ accetta VCPL e L fino a 2^24 e oltre dice "parametro fuori dai limiti" al caricamento; con L <= 2^24 nessun conto trabocca. I programmi veri hanno L = 14 e VCPL sotto 2.000 (MISURATO, M-GEN) |

Le correzioni vanno a un revisore nuovo (giro 3).

## Giro 3 (passata completa sul diff `c74328c..0104cd4`, file di T4; specialista con i 12 specialisti e revisore esterno nuovi)
Pre-Landing Review: **1 CRITICAL** (MEDIO) e 4 INFORMATIONAL (BASSI). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI,
1 MEDIO (lo stesso), 1 BASSO. Per la regola del progetto il giro è pulito (0 critici e 0 alti provati). Rifatti da loro:
34 prove, fuzz (semi 1, 5, 9 e un fuzz con l'ordine dei core mescolato, 20.000 programmi), `test_corri`, 17 prove del
compilatore, 69 guasti più 4 loro (presi), ASan e UBSan, Rocket piccolo e grande e PicoRV32 (stessi hash finali), ogni
conto di §6 e dei risultati. Le 12 correzioni del giro 2 sono giuste, tranne le due dei rilievi 1 e 4.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialista ed esterno (MEDIO) | la correzione 1 del giro 2 (`base <= W` nel lettore) faceva rifiutare al caricamento un `LLD`/`LST` con base oltre W, che modello_rif carica e ferma al Vcycle con "fuori dalla memoria locale" | tetto del lettore = campo dell'ISA (0x7FFF); `prova_base_oltre_la_memoria` (`LLD` base 100 e `LST` base 0x7FFF con W = 64, testo intero uguale); guasto "base limitata a W nel lettore": preso |
| 2 | specialista ed esterno (BASSO) | tetto di 4.096 parole per nome non dichiarato | scritto in §6 fra i limiti DICHIARATI |
| 3 | specialista (BASSO) | `corri` non aveva il controllo dei nomi doppi di `forma_stato` | `corri` si ferma con lo stesso motivo; `test_corri` lo prova |
| 4 | specialista (BASSO) | `esporta.py` e §2 (R8) dicevano ancora "il C++ rifiuta un nome che non conosce" | testi aggiornati; la differenza dal piano scritta in §6 |
| 5 | specialista (BASSO) | con un file fatto a mano con W oltre 1.000.003 la chiave degli indirizzi in volo si sovrappone | il lettore usa i tetti di modello_rif: F <= 8, R <= 2.048, W <= 32.768 |

Le correzioni vanno a un revisore nuovo (giro 4).

## Giro 4 (passata completa sul diff `c74328c..eda48fe`, file di T4; specialista con i 12 specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL (BASSO). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 2 MEDI,
2 BASSI, tutti sulle prove: nessun programma su cui il C++ dia uno stato o un testo diverso da modello_rif. Rifatti da
loro: 35 prove, fuzz (semi 7, 33 e un fuzz con L fino a 14, scritture dell'host e 10 Vcycle, 45.000 programmi, di cui
circa 7.500 con un errore dopo il primo Vcycle), `test_corri`, 17 prove del compilatore, ASan e UBSan, Rocket piccolo
(stesso hash, 138 volte il Python con la macchina carica) e PicoRV32 (stesso hash), tutti i conti; 5 casi di `base` ×
3 W × LLD/LST con indirizzi che cambiano coi dati (0 differenze); 9 guasti nuovi dell'esterno (presi tranne i rilievi).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialista (BASSO) | il lettore tronca a `int` i numeri prima del controllo (W = 2^32 + 8 gira come W = 8) e il controllo della memoria ha un overflow di `int`; memoria con profondità 0 accettata; niente tetti su NX·NY e sui core della sezione `CORE` | ogni numero del file deve stare in un `int` (altrimenti "fuori dai limiti"); `prof >= 1`, NX·NY <= 2.048 e core (f, c) dentro F e NX·NY, senza doppi (i tetti di modello_rif); `ppv <= 4096` (tetto nostro, non di modello_rif: corretto e dichiarato al giro 5); `test_corri` con W = 2^32 + 8; guasto "numeri del file troncati a int": preso |
| 2 | esterno (MEDIO) | gli ingressi di `corri` non arrivavano mai nello stato nelle prove: due guasti in `corri.cpp` (parole lette da 3 cifre, riporto non azzerato) passavano | `ingressi_letti` in `test_corri`: un ingresso di 20 bit su due parole sommato e il suo riporto letto con GETC; `test_guasti_cpp` mette guasti anche in `corri.cpp` (4: quei due, larghezza non controllata, nomi doppi) e li prova con `test_corri`: presi |
| 3 | esterno (MEDIO) | nessuna prova vedeva la lista degli LST in volo non svuotata fra un Vcycle e l'altro nel modo veloce | `prova_lst_di_un_vcycle_non_resta_in_volo` (il controesempio dell'esterno: [0, 0, 7, 7]); guasto: preso |
| 4 | esterno (BASSO) | guasto "FSHR legge prima a" preso solo dal fuzz lungo | `prova_fshr_legge_prima_b`; guasto: preso dalle prove dei guasti |
| 5 | esterno (BASSO) | §3.1 del piano diceva "numerato prima" (l'ordine di R3 è il contrario; la prova era giusta) | testo corretto, segnato come correzione |

Le correzioni vanno a un revisore nuovo (giro 5, l'ultimo prima di fermarsi per la regola dei 5 giri).

## Giro 5 (passata completa sul diff `c74328c..0431eab`, file di T4; specialista con i 12 specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 5 INFORMATIONAL (BASSI). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
3 BASSI. Nessuna differenza di stato o di testo fra C++ e modello_rif trovata sui programmi veri o a caso.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialista (BASSO) | il lettore rifiuta P >= 2^31 (istruzioni per core; il motivo scritto qui al giro 5, "cicli fatti che una corsa lunga raggiunge", era sbagliato: corretto al giro 6) | P letto senza tetto (`n_largo`, `long`); `test_corri`: un `.fnxm` con P oltre un int si carica |
| 2 | specialista (BASSO) | tabelle, valori iniziali e `SET v` oltre 16 bit accettati dal lettore e troncati in silenzio | il lettore li ferma ("fuori dai limiti"); `test_corri` con init 65.541 e tabella 70.000; guasti "valori iniziali oltre 16 bit" e "tabella oltre 16 bit": presi |
| 3 | specialista (BASSO) | i controlli nuovi del lettore del giro 4 non avevano guasti | 4 guasti nel lettore (core fuori da F e NX·NY, NX·NY senza tetto, profondità 0, parole per voce senza tetto) con i casi rovinati in `test_corri`: presi |
| 4 | specialista (BASSO) | nel modo solo-veloce il testo dell'errore di `XSEND` su una casella mancante non aveva il prefisso dell'istruzione | prefisso `e.chi` come nel modo controllato; il secondo giro di `test_doppio` ora vuole il testo intero di ogni errore uguale a modello_rif (prima solo il pezzo cercato) |
| 5 | specialista (BASSO) | docstring di `test_guasti_cpp.py` non aggiornata ai tipi `corri` e `lettore` | aggiornata |
| 6 | esterno (BASSO) | `test_corri` scriveva l'ingresso a ogni ciclo: un `corri` che non tiene il valore fra un cambio e l'altro passava | `ingressi_letti` scrive solo quando il valore cambia (valori tenuti 1-3 cicli); guasto "corri: ingresso non tenuto fra i cambi": preso |
| 7 | esterno (BASSO) | il tetto di 4.096 parole per voce di memoria non era dichiarato (modello_rif arriva a W) e la tabella del giro 4 lo chiamava "tetto di modello_rif" | dichiarato in `MODELLO-CPP.md` §6; tabella del giro 4 corretta |
| 8 | esterno (BASSO) | `m.V[fc]` del C++ non si comportava come la lista di modello_rif (niente `len`, indici negativi, `list()` senza fine) | `_Core` con `__len__`, indici negativi, iterazione e `IndexError`; `prova_registri_come_la_lista` in `test_doppio` (passa su tutti e due i modelli) |

Prove dopo le correzioni (MISURATE): `test_doppio` 38 prove, `test_corri` 200 programmi, i 7 guasti nuovi presi; corsa
completa in `risultati/modello-cpp.txt`. Le correzioni vanno a un revisore nuovo (rilettura).

## Giro 6 (rilettura delle correzioni del giro 5, diff `0431eab..2eaa107`; specialista con i 12 specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL (BASSO). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Rifatti da loro: `test_doppio` (38), fuzz (semi 5 e 77), `test_corri` (semi 1 e 91), tutti gli 84 guasti, 3
guasti neutri (non presi, quindi le prese contano), 5 guasti nuovi loro (presi), 3.000 programmi per 26 Vcycle con
registri cambiati dall'host fra un Vcycle e l'altro (nessuna differenza), tutti i conti di `modello-cpp.txt`. Le
correzioni 1-8 del giro 5 sono giuste e complete.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialista ed esterno (BASSO) | P è il numero di istruzioni per core (ISA.md riga 37), non i cicli fatti: il motivo del rilievo 1 del giro 5 era sbagliato (la correzione resta innocua) | testo corretto in §6 e nella tabella del giro 5 |
| 2 | esterno (BASSO) | `m.V[fc]` del C++ ancora diverso dalla lista su fette, indice bool, `==` (False senza avviso), `index` | `_Core` è una `Sequence` con fette in lettura, bool, `==`, `index`, `count`, `in`; `prova_registri_come_la_lista` le prova sui due modelli; rifatti `test_doppio`, `test_fuzz 2000 5`, i guasti: passati |

Le correzioni (solo testi e `veloce.py`) vanno a un revisore nuovo (rilettura breve).

## Giro 7 (rilettura delle correzioni del giro 6, diff `2eaa107..a7921b1`; specialista con i 12 specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 0 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.
Rifatti da loro: `test_doppio` (38), fuzz (semi 5, 9 e 11), tutti gli 84 guasti, sha di `veloce.py` uguale a
`modello-cpp.txt`, 26 operazioni su `m.V` confrontate fra i due modelli.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno (BASSO) | §6 diceva "registri letti come la lista", ma `+`, `*`, `<`, `copy`, `__index__`, `del`, `sort` danno errore nel C++ (nessun chiamante le usa) | testo di §6: "nelle operazioni elencate in `_Core`", con le altre dichiarate assenti. Solo testo: si rilegge nella revisione di fine fase 2 |

Fine della revisione di T4: giri 2-7 puliti; tutti i rilievi provati corretti.
