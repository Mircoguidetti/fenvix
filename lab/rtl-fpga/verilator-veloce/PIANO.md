# Verilator su una macchina più veloce: le macchine gratuite di GitHub Actions (17/12/2026)

**Cosa vendiamo e a chi** (regola di CLAUDE.md): un servizio a ore che fa girare la simulazione RTL di un chip molto
più veloce di Verilator, per startup di chip che usano Verilator. Qui si misura solo la velocità di Verilator, il
termine di confronto; i nostri numeri restano quelli STIMATI in `docs/rtl-fpga/fase2/NUMERI.md` §2, senza cambiarli.

## Perché
La tabella di `NUMERI.md` §2 confronta il nostro motore (STIMATO) con Verilator MISURATO su questa macchina: Xeon a
2,3 GHz in macchina virtuale, 4 core. È una CPU lenta: il rapporto noi/Verilator ne esce gonfiato. Il repository è
pubblico (dal 15/12/2026), quindi le macchine standard di GitHub Actions sono gratis (0 €) e più moderne.

## Cosa fa
Un workflow (`.github/workflows/verilator-veloce.yml`) che parte da solo a ogni push di questa cartella o del
workflow, sul ramo `claude/agenti`, e lancia `misura.sh`:
1. annota la macchina: modello di CPU (`lscpu`, `/proc/cpuinfo`), core, memoria, versione dell'immagine, g++;
2. installa gli strumenti con `installa.sh` e `installa-rocket.sh` così come sono (Verilator 5.054 da sorgente,
   firtool 1.165.0, rocket-chip 052ab7b, stesso programma di prova), in `$HOME/strumenti`;
3. genera il FIRRTL del Rocket a 64 core con lo stesso comando di `fase1/rocket/misura_core.sh` (`FNX_CORE=64`,
   `FnxMultiProvaConfig`, ROM `rom-prova64`);
4. lancia `fase2/numeri/istruzioni_verilator.py` così com'è, sui 4 chip (PicoRV32, Rocket piccolo, Rocket grande,
   Rocket a 64 core), stesso Verilog, stesse opzioni, stessi cicli, stessi controlli (a), (b), guasto, fine programma;
5. `rapporto.py` (rifatto in `rapporto.awk`) prende i cicli al secondo misurati e li divide per le nostre velocità
   STIMATE di `NUMERI.md` §2.

Tutti e 4 i chip sulla stessa macchina, uno dopo l'altro. Più corse in parallelo (matrice `corsa: [1, 2, 3]`; la
prima versione ne aveva 2), ognuna su una macchina GitHub diversa: 5 macchine in tutto, per vedere quanto cambia il
numero da una macchina all'altra (rilievo 3 del revisore: 2 non bastano).

## Revisione (gstack plan-eng-review + revisore esterno, giro 1, 17/12 16:38 UTC)
Revisore esterno: **PULITO** (0 ALTO, 3 MEDIO, 3 BASSO). Confermati: stesse opzioni, cicli e FIRRTL del 64 core
(le modifiche al programma di prova dopo il 15/12 sono tutte dentro `#ifdef FPU`); velocità STIMATE copiate giuste;
conti del rapporto rifatti (103,84 / 65,58 / 121,48 sul file vecchio). Corretti:
1. MEDIO, sha256 del 64 core può cambiare per i localizzatori `@[...]` (`fase1/risultati/installa-rocket.txt`):
   sha intero, confronto scritto, sha anche senza localizzatori; la prova decisiva è il punto 2.
2. MEDIO, confronto delle istruzioni per ciclo mancante: ora nel rapporto, in tutti e due i modi, con lo scarto.
3. MEDIO, due corse poche: tre per giro, cinque macchine in tutto.
4. BASSO, job verde con un chip fallito: ora fallisce se un ESITO non è "tutti i controlli passati".
5. BASSO, due decimali: ora 3 cifre.
6. BASSO, `llvm-objcopy` e disco non verificati: li verifica la corsa (installa-rocket.sh si ferma se manca).

## Scelte
- **S1. Stesso metodo, niente di nuovo:** un thread, `-O3` di Verilator e del C++, mediana di 3 corse. Non si prova
  Verilator multithread qui (non è nella tabella; resta un lavoro dopo, scritto in RISULTATI).
- **S2. Stessa immagine del compilatore:** `ubuntu-24.04` (g++ 13.3 e clang 18, come questa macchina).
- **S3. Controllo che il chip sia lo stesso:** sha256 del `rocket.sv` del 64 core contro `5d28d25a5a77259a...` (fase 2);
  istruzioni per ciclo (callgrind) contro quelle di `fase2/risultati/istruzioni-verilator.txt`: se il binario è lo
  stesso devono essere quasi uguali; una differenza grande vuol dire un chip o un compilatore diverso.
- **S4. Niente file del motore, del compilatore, dell'interprete o della fase 2 toccati.** Un solo aggiustamento da
  fuori: `fase1/rocket/compila.sh` cerca la cache di coursier in `/root/.cache`; sulla macchina GitHub l'utente è
  `runner`, quindi il workflow collega `/root/.cache/coursier` alla cache vera (il file non si cambia).

## Rischi e piano B (tutti a 0 €)
- 64 core: g++ oltre i 16 GB della macchina → `--lavori 2`, poi 1.
- Oltre le 6 ore di un job → due job: strumenti salvati in cache, il 64 core da solo.
- Download di mill/rocket-chip che fallisce → si rilancia (sono a versione fissa con sha256).
- Disco pieno (14 GB liberi) → si tolgono dalla macchina i pacchetti preinstallati che non servono (dotnet, android).
- Se la macchina GitHub risulta più lenta di questa: si scrive così com'è e si prova la seconda strada (il computer
  di Mirco) solo con il suo sì.

## Stima (da senior, STIMATO)
Strumenti sulla macchina GitHub: Verilator 10 min, rocket-chip e dipendenze 15 min, resto 5 min. PicoRV32, Rocket
piccolo e grande: 5 min in tutto. 64 core: verilator 2 min, g++ circa 20-30 min (qui 31 min con 3 lavori su una CPU
più lenta), modello VPI della fase 1 (C++ -O1) 15-25 min, callgrind e corse 3 min. Totale circa 1,5 h di macchina
per corsa. Scrittura 1 h; revisioni 1 h.
