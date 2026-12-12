"""Quanta memoria torna dalla zram a ogni turno, e quanto del tempo l'agente aspetta il modello.
Cosa si conta (prove compresse sq1-3):
  - pagine riportate in RAM per turno = colonna 'swapins' delle righe work_cost di squeeze.tsv (pagine da 4 KB);
  - MB per turno = pagine * 4096 / 1e6;
  - quota di attesa = somma dei wait_ms / durata della sessione, da phases.log.
Uso: python3 -I analisi_ritorno.py <cartella risultati>"""
import sys, statistics as st
R = sys.argv[1]
for run in ("sq1", "sq2", "sq3"):
    sw = [int(l.split()[8]) for l in open(f"{R}/{run}/squeeze.tsv") if l.startswith("work_cost") and l.split()[8] != "-"]
    sw = [x for x in sw if x > 0]
    ph = [l.split() for l in open(f"{R}/{run}/phases.log")]
    waits = [int(p[4].split("=")[1]) for p in ph if p[1] == "wait"]
    t0 = int(ph[0][0]); t1 = int(ph[-1][0])
    print(f"{run}: turni con ritorno {len(sw)}, MB riportati per turno media {st.mean(sw)*4096/1e6:.1f} "
          f"(min {min(sw)*4096/1e6:.1f}, max {max(sw)*4096/1e6:.1f}); attesa media {st.mean(waits)/1000:.1f} s; "
          f"quota del tempo in attesa {sum(waits)/(t1-t0)*100:.0f}%")
