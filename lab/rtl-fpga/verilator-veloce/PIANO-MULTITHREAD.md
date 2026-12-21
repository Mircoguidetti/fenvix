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
