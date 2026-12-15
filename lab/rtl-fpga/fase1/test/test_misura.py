"""Prove di rocket/misura_albero.py (S8k): il tetto ferma l'albero con uscita 99, altrimenti passa l'uscita del
comando; la somma conta i processi figli accesi insieme.
Uso: python3 -I test/test_misura.py
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
MISURA = os.path.join(QUI, "..", "rocket", "misura_albero.py")


def corri(*arg):
    return subprocess.run([sys.executable, MISURA, *arg], capture_output=True, text=True)


def main():
    esito, falliti = [], 0
    casi = [
        ("tetto_ferma", corri("--tetto", "0.001", "sleep", "5"),
         lambda r: r.returncode == 99 and "fermato dal tetto" in r.stdout),
        ("uscita_passata", corri("sh", "-c", "exit 3"), lambda r: r.returncode == 3),
        ("somma_figli", corri(sys.executable, "-c",
                              "import subprocess,sys;c='x=bytearray(300*10**6);import time;time.sleep(1.5)';"
                              "p=[subprocess.Popen([sys.executable,'-c',c]) for _ in range(2)];[q.wait() for q in p]"),
         lambda r: r.returncode == 0 and float(r.stdout.split("insieme ")[1].split(" GB")[0]) >= 0.6),
        ("uso_senza_valore", corri("--tetto"), lambda r: r.returncode != 0 and "uso:" in r.stderr),
    ]
    # misura_albero fermato con SIGTERM: il comando misurato deve morire con lui
    import time
    p = subprocess.Popen([sys.executable, MISURA, "sleep", "30"], stdout=subprocess.DEVNULL)
    time.sleep(1)
    figli = subprocess.run(["pgrep", "-P", str(p.pid)], capture_output=True, text=True).stdout.split()
    p.terminate()
    p.wait()
    time.sleep(0.5)
    vivi = [f for f in figli if os.path.exists(f"/proc/{f}")]
    casi.append(("sigterm_chiude_il_gruppo", subprocess.CompletedProcess([], 0 if figli and not vivi else 1, "", ""),
                 lambda r: r.returncode == 0))
    for nome, r, ok in casi:
        if ok(r):
            esito.append(f"ok       {nome}: uscita {r.returncode} {r.stdout.strip()[:120]}")
        else:
            esito.append(f"FALLITO  {nome}: uscita {r.returncode} {r.stdout.strip()[:120]} {r.stderr.strip()[:120]}")
            falliti += 1
        print(esito[-1])
    print(f"{len(casi) - falliti} su {len(casi)} casi con l'esito atteso")
    return 1 if falliti else 0


if __name__ == "__main__":
    sys.exit(main())
