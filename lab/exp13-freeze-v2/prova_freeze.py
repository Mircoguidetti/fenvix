"""Prova: il congelamento di cgroup v2 (`cgroup.freeze`) funziona su questa macchina? Quanto ci mette?

Contesto: docs/memos/prova-b-in-locale.md, punto 1 della proposta. Confronto con il congelatore v1 (`freezer.state`),
quello usato dalla prova 6.

Regole di sicurezza (CLAUDE.md, sezione "Autorizzazione", versione del 13/12/2026, commit "CLAUDE.md: passi gratis
e reversibili in autonomia"):
- si creano solo cgroup nuovi: /sys/fs/cgroup/unified/fenvix-prova-<pid> e /sys/fs/cgroup/freezer/fenvix-prova-<pid>;
- dentro ci va solo il processo "carico" creato da questa prova, mai questa shell;
- un timer scongela da solo dopo LIMITE secondi; alla fine (anche con errori) si scongela, si chiude il carico e si
  tolgono i cgroup.

Uso: python3 prova_freeze.py [ripetizioni] [MB del carico]   -> stampa JSON e lo salva in risultato.json
"""
import json
import os
import signal
import statistics
import subprocess
import sys
import threading
import time

QUI = os.path.dirname(os.path.abspath(__file__))
V2 = "/sys/fs/cgroup/unified"
V1 = "/sys/fs/cgroup/freezer"
LIMITE = 10.0          # secondi: oltre, il timer scongela da solo
ATTESA_MAX = 5.0       # secondi per aspettare che lo stato cambi
FINESTRA = 0.3         # secondi per controllare che il processo sia fermo o lavori
CICLI_CONTROLLO = 5    # cicli congela/scongela in cui si controlla che il processo si fermi davvero
QUOTA_MEMORIA = 0.8    # CLAUDE.md: memoria usata sotto l'80% del tetto della sessione

CARICO = r"""
import os, sys, time
mb = int(sys.argv[1]); conta = sys.argv[2]
blocchi = [bytearray(1 << 20) for _ in range(mb)]
for b in blocchi:
    for i in range(0, len(b), 4096):
        b[i] = 1                      # tocca ogni pagina: memoria vera, non solo promessa
n = 0
while True:
    n += 1
    if n % 20000 == 0:
        with open(conta + ".tmp", "w") as f:   # scrittura atomica: chi legge non vede mai il file vuoto
            f.write(str(n))
        os.replace(conta + ".tmp", conta)
"""


def scrivi(p, v):
    with open(p, "w") as f:
        f.write(v)


def leggi(p):
    with open(p) as f:
        return f.read()


def p99(v):
    v = sorted(v)
    return v[max(0, -(-len(v) * 99 // 100) - 1)]


class Gruppo:
    """Un cgroup di prova, v2 o v1, con congela/scongela e attesa dello stato."""

    def __init__(self, tipo):
        self.tipo = tipo
        base = V2 if tipo == "v2" else V1
        self.dir = os.path.join(base, f"fenvix-prova-{os.getpid()}")
        os.mkdir(self.dir)
        self.timer = None
        self.guardia = None

    def avvia_guardia(self, pid_carico):
        """Guardia esterna, in un processo a parte: se questo script muore (anche con SIGKILL), scongela, chiude il
        carico e toglie il cgroup."""
        if self.tipo == "v2":
            sciogli = f"echo 0 > {self.dir}/cgroup.freeze"
        else:
            sciogli = f"echo THAWED > {self.dir}/freezer.state"
        script = (f"while kill -0 {os.getpid()} 2>/dev/null; do sleep 1; done; {sciogli}; "
                  f"for p in $(cat {self.dir}/cgroup.procs 2>/dev/null); do kill -9 $p; done; "  # solo chi è nel cgroup
                  f"sleep 1; rmdir {self.dir} 2>/dev/null")
        self.guardia = subprocess.Popen(["sh", "-c", script], start_new_session=True,
                                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def metti(self, pid):
        scrivi(os.path.join(self.dir, "cgroup.procs"), str(pid))

    def _stato_congelato(self):
        if self.tipo == "v2":
            ev = dict(r.split() for r in leggi(os.path.join(self.dir, "cgroup.events")).splitlines())
            return ev.get("frozen") == "1"
        return leggi(os.path.join(self.dir, "freezer.state")).strip() == "FROZEN"

    def _scrivi_stato(self, congela):
        if self.tipo == "v2":
            scrivi(os.path.join(self.dir, "cgroup.freeze"), "1" if congela else "0")
        else:
            scrivi(os.path.join(self.dir, "freezer.state"), "FROZEN" if congela else "THAWED")

    def cambia(self, congela):
        """Ritorna i secondi tra la richiesta e lo stato raggiunto."""
        if self.timer:
            self.timer.cancel()
            self.timer = None
        if congela:  # rete di sicurezza: ogni congelamento si scioglie da solo dopo LIMITE secondi
            self.timer = threading.Timer(LIMITE, self.scongela_sempre)
            self.timer.daemon = True
            self.timer.start()
        t0 = time.perf_counter()
        self._scrivi_stato(congela)
        while not self._raggiunto(congela):  # lettura continua, senza pause: risoluzione di decine di microsecondi
            if time.perf_counter() - t0 > ATTESA_MAX:
                raise TimeoutError(f"{self.tipo}: stato non raggiunto in {ATTESA_MAX} s")
        return time.perf_counter() - t0

    def _raggiunto(self, congela):
        if congela:
            return self._stato_congelato()
        if self.tipo == "v2":
            return not self._stato_congelato()
        return leggi(os.path.join(self.dir, "freezer.state")).strip() == "THAWED"  # FREEZING non vale

    def scongela_sempre(self):
        if self.timer:
            self.timer.cancel()
        try:
            self._scrivi_stato(False)
        except OSError as e:
            print(f"ATTENZIONE: scongelamento fallito in {self.dir}: {e}", file=sys.stderr)

    def togli(self):
        for _ in range(50):
            try:
                os.rmdir(self.dir)
                break
            except OSError:
                time.sleep(0.05)
        if self.guardia:
            self.guardia.kill()
            self.guardia.wait()
        if os.path.exists(self.dir):
            print(f"ATTENZIONE: cgroup rimasto: {self.dir}", file=sys.stderr)
            return False
        return True


def conta_ferma(conta, secondi=0.3):
    a = leggi(conta) if os.path.exists(conta) else ""
    time.sleep(secondi)
    b = leggi(conta) if os.path.exists(conta) else ""
    return a == b


def cpu_tick(pid):
    """Secondo controllo, indipendente dal contatore: tempo di CPU del processo (utime+stime, /proc/<pid>/stat)."""
    campi = leggi(f"/proc/{pid}/stat").rsplit(")", 1)[1].split()
    return int(campi[11]) + int(campi[12])


def cpu_ferma(pid, secondi=0.3):
    a = cpu_tick(pid)
    time.sleep(secondi)
    return cpu_tick(pid) == a


def controlla_memoria(mb):
    """Il carico deve stare sotto l'80% del tetto della sessione, contando la memoria già usata."""
    cg = leggi("/proc/self/cgroup")
    percorso = next(r.split(":", 2)[2] for r in cg.splitlines() if r.split(":")[1] == "memory")
    base = "/sys/fs/cgroup/memory" + percorso
    tetto = int(leggi(base + "/memory.limit_in_bytes"))
    totale = int(next(r for r in leggi("/proc/meminfo").splitlines() if r.startswith("MemTotal")).split()[1]) * 1024
    tetto = min(tetto, totale)  # se il tetto è "illimitato", vale la RAM della macchina
    usata = int(leggi(base + "/memory.usage_in_bytes"))
    if usata + mb * (1 << 20) > QUOTA_MEMORIA * tetto:
        raise RuntimeError(f"carico troppo grande: {mb} MB + {usata >> 20} MB usati > 80% di {tetto >> 20} MB")


def ripresa_ms(g, conta):
    """Scongela e misura i millisecondi dalla richiesta al primo segno di vita del processo (il contatore cambia).
    Include la richiesta; il contatore si scrive una volta ogni 20.000 giri, quindi è un limite superiore."""
    a = leggi(conta)
    t0 = time.perf_counter()
    g.cambia(False)
    while leggi(conta) == a:
        if time.perf_counter() - t0 > ATTESA_MAX:
            return None
    return (time.perf_counter() - t0) * 1000


def prova(tipo, ripetizioni, mb):
    conta = os.path.join(QUI, f".conta-{tipo}-{os.getpid()}")
    g = Gruppo(tipo)
    carico = None
    try:
        carico = subprocess.Popen([sys.executable, "-I", "-c", CARICO, str(mb), conta])
        if carico.poll() is not None:
            raise RuntimeError("il carico è già uscito")
        g.metti(carico.pid)
        g.avvia_guardia(carico.pid)
        for _ in range(200):                       # aspetta che il carico abbia riempito la memoria
            if os.path.exists(conta):
                break
            time.sleep(0.05)
        if not os.path.exists(conta):
            raise RuntimeError("il carico non è partito")
        dentro = leggi(os.path.join(g.dir, "cgroup.procs")).split()
        if dentro != [str(carico.pid)]:  # solo il carico, mai questa shell o altri processi
            raise RuntimeError(f"nel cgroup ci sono processi inattesi: {dentro}")

        # funziona? in CICLI_CONTROLLO cicli il processo si ferma da congelato e riparte da scongelato,
        # controllato in due modi indipendenti (contatore su file e tempo di CPU)
        fermo = riparte = cpu_ferma_da_congelato = cpu_riparte = 0
        ripresa = []
        for _ in range(CICLI_CONTROLLO):
            g.cambia(True)
            fermo += conta_ferma(conta, FINESTRA)
            cpu_ferma_da_congelato += cpu_ferma(carico.pid, FINESTRA)
            ripresa.append(ripresa_ms(g, conta))
            riparte += not conta_ferma(conta, FINESTRA)
            cpu_riparte += not cpu_ferma(carico.pid, FINESTRA)

        congela, scongela = [], []
        for _ in range(ripetizioni):
            congela.append(g.cambia(True) * 1000)
            time.sleep(0.02)
            scongela.append(g.cambia(False) * 1000)
            time.sleep(0.02)
        n = CICLI_CONTROLLO
        return dict(tipo=tipo,
                    funziona=fermo == riparte == cpu_ferma_da_congelato == cpu_riparte == n,
                    cicli_controllo=n, contatore_fermo=fermo, contatore_riparte=riparte,
                    cpu_ferma=cpu_ferma_da_congelato, cpu_riparte=cpu_riparte,
                    ripresa_dopo_scongelamento_ms=[None if r is None else round(r, 3) for r in ripresa],
                    ripetizioni=ripetizioni, mb_carico=mb,
                    campioni_congela_ms=[round(x, 4) for x in congela],
                    campioni_scongela_ms=[round(x, 4) for x in scongela],
                    congela_ms=dict(mediana=round(statistics.median(congela), 3), p99=round(p99(congela), 3),
                                    max=round(max(congela), 3)),
                    scongela_ms=dict(mediana=round(statistics.median(scongela), 3), p99=round(p99(scongela), 3),
                                     max=round(max(scongela), 3)))
    finally:
        g.scongela_sempre()
        if carico:
            carico.kill()
            try:
                carico.wait(timeout=5)
            except subprocess.TimeoutExpired:
                print(f"ATTENZIONE: il carico {carico.pid} non si chiude", file=sys.stderr)
        rimosso = g.togli()
        for f in (conta, conta + ".tmp"):
            if os.path.exists(f):
                os.remove(f)
        if not rimosso:
            raise RuntimeError(f"cgroup non rimosso: {g.dir}")


def main():
    # SIGTERM e SIGHUP diventano un'uscita normale, così i blocchi finally scongelano e puliscono
    for sig in (signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, lambda *_: sys.exit(1))
    ripetizioni = int(sys.argv[1]) if len(sys.argv) > 1 else 50
    mb = int(sys.argv[2]) if len(sys.argv) > 2 else 512
    controlla_memoria(mb)
    macchina = dict(kernel=os.uname().release, cpu=os.cpu_count(),
                    v2_controllori=leggi(os.path.join(V2, "cgroup.controllers")).strip())
    # due giri in ordine opposto (v2 poi v1, v1 poi v2), per non confondere la deriva della macchina con la versione
    prove = [prova("v2", ripetizioni, mb), prova("v1", ripetizioni, mb),
             prova("v1", ripetizioni, mb), prova("v2", ripetizioni, mb)]
    rimasti = [d for d in os.listdir(V2) + os.listdir(V1) if d.startswith("fenvix-prova")]
    risultati = dict(macchina=macchina, comando=sys.argv, quando=time.strftime("%Y-%m-%dT%H:%M:%S%z"),
                     prove=prove, cgroup_rimasti_dopo=rimasti)
    with open(os.path.join(QUI, "risultato.json"), "w") as f:
        json.dump(risultati, f, indent=1)
    print(json.dumps(risultati, indent=1))


if __name__ == "__main__":
    main()
