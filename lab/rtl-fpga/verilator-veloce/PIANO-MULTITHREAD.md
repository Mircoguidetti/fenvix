# Verilator con più thread sulla pipeline GitHub (21/12/2026, sì di Mirco del 21/12)

**Cosa vendiamo e a chi:** simulazione RTL più veloce di Verilator per startup di chip. Il cliente userà Verilator
con più thread sui chip grandi: il confronto onesto è con quello (Parendi: 85 volte un core, 4,13 volte il miglior
Verilator multithread, HANDOFF §3, RIPORTATO). I nostri numeri restano gli STIMATI di NUMERI.md §2.

## Cosa fa
`misura.sh` (stesso workflow, 3 macchine) dopo la misura a un thread lancia `multithread.py` sul Rocket grande e sul
Rocket a 64 core, con 2 e 4 thread:
1. modello Verilator con le stesse opzioni di `fase2/numeri/istruzioni_verilator.py` (`-O3` di Verilator e del C++,
   `--x-assign 0 --x-initial 0`, stesso Verilog, stesso `vl_misura.cpp`) più `--threads N`. Il programma della fase 2
   si usa da fuori (import), non si cambia;
2. controllo: l'impronta (registri di ogni core e MMIO) ai cicli 1.200 e alla fine è uguale a quella del binario a un
   thread della stessa macchina (stesso lavoro simulato); se no il job fallisce;
3. tempo: 3 corse, mediana, cicli al secondo, anche per il binario a un thread nella stessa corsa (stessa macchina,
   stesso momento).
Il rapporto noi/Verilator si rifà con il migliore dei thread.

## Limiti, scritti prima
- La macchina GitHub gratis ha 4 vCPU (`lscpu`: 2 core con 2 thread, topologia virtuale). 4 thread usano anche i
  thread gemelli. Un cliente con una workstation da 16-32 core avrà di più: questa misura dice come scala Verilator su
  questo chip fino a 4, non il suo massimo. Piano B a 0 €: le macchine GitHub più grandi sono a pagamento, quindi
  oltre 4 thread si stima con la curva 1-2-4 (STIMATO) o si misura sul computer di Mirco con il suo sì.
- Il callgrind non serve qui (le istruzioni non dicono il tempo con più thread).
- Rischio: compilazione del 64 core con `--threads` più lunga (2 modelli in più, circa 25 min ciascuno): dentro le
  6 ore del job.

## Stima (da senior, STIMATO)
Script 1 h; corsa circa 1 h 45 min (45 min come prima più 2 compilazioni del 64 core); revisioni 1 h.

## Revisione del piano (revisore esterno, giro 1, 21/12): PULITO (0 alti, 3 medi, 1 basso), tutti corretti
1. MEDIO: il main non chiama `ctx->threads(N)`, quindi Verilator non assegna i thread ai core (`verilated.cpp`:
   `m_useNumaAssign` solo in `VerilatedContext::threads`). Corretto: per 2 e 4 thread si misurano due varianti, il main
   così com'è e una copia del main con la sola riga del contesto cambiata (`ctx->threads(N)`), fatta da
   `multithread.py` al momento; il file della fase 2 non si tocca. Si prende la migliore.
2. MEDIO: il rapporto con il migliore dei thread non era nel codice. Corretto: `riassunto_mt.py`, rifatto in
   `riassunto_mt.awk`, provati su un file finto (stessa scelta del migliore, stesso rapporto).
3. MEDIO: corse del Rocket grande troppo corte (0,18 s). Corretto: 200.000 cicli sul grande e 6.000 sul 64 core.
4. BASSO: impronta controllata solo nell'ultima corsa. Corretto: in tutte e 3.
La prima corsa (run 50785964682) è stata annullata per far partire questa versione.

## Giro 2 (revisore esterno nuovo, sulle correzioni del giro 1): PULITO (0 alti, 1 medio, 2 bassi), corretti
1. MEDIO: a 2 thread la variante "fissa" non assegna i thread ai core (`verilated_threads.cpp`: con meno di 2 worker
   "too few threads"; i worker sono N − 1). A 2 thread la differenza fra le due varianti è solo il numero di worker
   del pool (3 contro 1, perché il contesto di serie parte con 4 thread su 4 vCPU). Scritto nel codice e qui; la misura
   non cambia, cambia come si legge.
2. BASSO: un chip fuori da `CICLI_MT` fermava `misura.sh` con `set -u`: ora usa i cicli della fase 2.
3. BASSO: nome della variante migliore in `riassunto_mt.awk` con i due punti: corretto.
Correzioni di testo, commit con `[skip ci]`: la corsa 50786558745 (codice del commit 509cde6d) resta valida perché con
i valori predefiniti fa le stesse cose.

## Giro 3: revisore esterno nuovo sulle correzioni del giro 2: **PULITO** (0 rilievi).
