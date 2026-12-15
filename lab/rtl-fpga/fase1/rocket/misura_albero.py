"""Misura tempo e memoria di un comando con tutti i suoi figli (S8k).

`resource.getrusage(RUSAGE_CHILDREN)` dà la memoria del figlio più grande, non la somma dei processi accesi insieme
(per esempio i compilatori in parallelo di Verilator). Qui si somma l'RSS di tutto l'albero dei processi ogni 0,2 s
leggendo /proc; il picco della somma è il numero da confrontare con il tetto. Due limiti, scritti nei risultati:
un picco più corto di 0,2 s può sfuggire, e le pagine condivise fra processi (librerie, memoria condivisa) si contano
una volta per processo, quindi la somma può essere più alta del vero (direzione prudente). Il tetto si controlla
sulla memoria usata da tutta la macchina, che non ha questo secondo limite.

Tetto (revisore S8k): con `--tetto GB` la memoria usata da tutta la macchina (MemTotal - MemAvailable, quindi anche
gli altri lavori) si controlla a ogni campione; appena la supera, l'albero si chiude (SIGKILL al gruppo) e l'uscita
è 99 con "fermato dal tetto". Così la prova non passa mai il tetto per più di un campione.

Uso: python3 misura_albero.py [--tetto GB] comando [argomenti...]
"""
import os
import signal
import subprocess
import sys
import time

PAGINA = os.sysconf("SC_PAGE_SIZE")


def figli_di():
    figli = {}
    for d in os.listdir("/proc"):
        if not d.isdigit():
            continue
        try:
            with open(f"/proc/{d}/stat") as f:
                campi = f.read().rsplit(")", 1)[1].split()
            figli.setdefault(int(campi[1]), []).append(int(d))
        except (OSError, IndexError):
            continue
    return figli


def rss_albero(radice):
    figli, totale, coda = figli_di(), 0, [radice]
    while coda:
        p = coda.pop()
        try:
            with open(f"/proc/{p}/statm") as f:
                totale += int(f.read().split()[1]) * PAGINA
        except (OSError, IndexError):
            pass
        coda.extend(figli.get(p, ()))
    return totale


def _muori_con_il_padre():
    """Nel figlio, prima di exec: SIGKILL quando misura_albero muore anche con SIGKILL (prctl PR_SET_PDEATHSIG = 1).
    Vale solo per il figlio diretto; i nipoti restano nel gruppo, che chiudi() chiude negli altri casi."""
    import ctypes
    ctypes.CDLL(None, use_errno=True).prctl(1, signal.SIGKILL, 0, 0, 0)


def usata_macchina():
    info = {}
    with open("/proc/meminfo") as f:
        for riga in f:
            k, v = riga.split(":", 1)
            info[k] = int(v.split()[0]) * 1024
    return info["MemTotal"] - info["MemAvailable"]


def main():
    argv, tetto = sys.argv[1:], None
    if argv[:1] == ["--tetto"]:
        if len(argv) < 2:
            sys.exit("uso: misura_albero.py [--tetto GB] comando [argomenti...]")
        tetto, argv = float(argv[1]) * 1e9, argv[2:]
    if not argv:
        sys.exit("uso: misura_albero.py [--tetto GB] comando [argomenti...]")
    t = time.time()
    proc = subprocess.Popen(argv, start_new_session=True, preexec_fn=_muori_con_il_padre)

    def chiudi(_segnale=None, _quadro=None):
        # review S8k/S8l: se misura_albero viene fermato, il gruppo misurato non deve restare acceso senza tetto
        try:
            os.killpg(proc.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        if _segnale is not None:
            sys.exit(128 + _segnale)

    for sg in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
        signal.signal(sg, chiudi)
    picco = picco_macchina = 0
    fermato = False
    try:
        while proc.poll() is None:
            picco = max(picco, rss_albero(proc.pid))
            macchina = usata_macchina()
            picco_macchina = max(picco_macchina, macchina)
            if tetto is not None and macchina > tetto:
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait()
                fermato = True
                break
            time.sleep(0.2)
    finally:
        if proc.poll() is None:
            chiudi()
            proc.wait()
    uscita = 99 if fermato else proc.returncode
    print(f"MISURA_ALBERO: uscita {uscita}{' (fermato dal tetto)' if fermato else ''}, {time.time() - t:.0f} s, "
          f"picco della memoria di tutti i processi insieme {picco / 1e9:.2f} GB, picco della macchina "
          f"{picco_macchina / 1e9:.2f} GB (campioni ogni 0,2 s)", flush=True)
    sys.exit(uscita)


if __name__ == "__main__":
    main()
