# Sintesi di prova, giro 10: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 4 BASSI. Istanza di Claude nuova, su `2d80fd0b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: le correzioni dopo il giro 9; fili larghi rifatti con Yosys su codice nuovo e vecchio; banco del ponte con 7 guasti suoi; reset in 24 casi; conti di tempo e costo; `lint_f2.sh`, `test_aws_finto.sh`.
- NON verificato: Vivado, rete 8 × 8, prove lunghe, `test_macchina.sh` con il kit vero, il rapporto dei 112,9 MHz.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il controllo degli ingressi (`larghi`) non può scattare: Yosys mette un `IBUF` su ogni ingresso, e la ricerca parte prima. Sul codice con il difetto del reset dice "nessuno". Il circuito di adesso è a posto (rifatto seguendo l'`IBUF`) | segue l'`IBUF`, si ferma se non trova gli ingressi nella rete, e `stima_yosys.py --prova-larghi` mette 4 fili larghi apposta: deve trovarli tutti |
| B1 | due scritture arrivate un ciclo prima del reset adesso passano (freno, registro di un core a motore in corsa) | la richiesta di quel ciclo si butta (`v_req`); il banco fa il reset in ogni momento |
| B2 | il piano dice di cercare `rnd_reg`, ora si chiama `k_rnd` | corretto |
| B3 | l'avviso "tirata poco" dice una cosa falsa in un caso e manca in un altro | riscritto, con i casi nelle prove |
| B4 | GitHub: esiste un'immagine pronta di Verilator 5.054 | scritto; la scelta resta |
