"""Prova 14, controllo 1 del PIANO: il demone risponde al protocollo senza morire.
Uso: python3 controlla_protocollo.py <comando del demone>     (es. python3 controlla_protocollo.py ./demone)
Crea due cgroup nuovi (memory e freezer) con un solo processo "sleep" creato qui, prova i comandi in modo H e in modo
nulla, poi scongela sempre (anche in caso d'errore) e toglie tutto. Esce con 0 solo se tutti i controlli passano."""
import json, os, shlex, socket, subprocess, sys, time
base = (0, 0)

CMD = shlex.split(" ".join(sys.argv[1:]))
NOME = f"prova_protocollo_{os.getpid()}"
MEM, FR = f"/sys/fs/cgroup/memory/{NOME}", f"/sys/fs/cgroup/freezer/{NOME}"
esiti = []


def chiedi(sock, riga, attesa=30):
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as c:
        c.settimeout(attesa)
        c.connect(sock)
        c.sendall((riga + "\n").encode())
        return json.loads(c.makefile().readline())


def controlla(nome, ok):
    esiti.append((nome, bool(ok)))
    print("OK " if ok else "NO ", nome, flush=True)


def swap_mem():
    st = dict(x.split() for x in open(f"{MEM}/memory.stat").read().split("\n") if x)
    return int(st.get("swap", 0)), int(st.get("rss", 0)) + int(st.get("cache", 0))


def figli_di(radice):
    tutti = {}
    for p in os.listdir("/proc"):
        if p.isdigit():
            try:
                tutti.setdefault(int(open(f"/proc/{p}/stat").read().rsplit(")", 1)[1].split()[1]), []).append(int(p))
            except (OSError, IndexError, ValueError):
                pass
    out, coda = [], [radice]
    while coda:
        x = coda.pop()
        out.append(x)
        coda += tutti.get(x, [])
    return out


def prova(modo, figlio):
    global base
    sock = f"/tmp/{NOME}_{modo}.sock"
    base = swap_mem()
    d = subprocess.Popen(CMD + [modo, sock])
    t = time.time()
    while not os.path.exists(sock) and time.time() - t < 30 and d.poll() is None:
        time.sleep(0.05)
    controlla(f"{modo}: socket creato", os.path.exists(sock))
    if not os.path.exists(sock):
        d.kill()
        return
    try:
        r = chiedi(sock, f"aggiungi sb0 {MEM} {FR}")
        controlla(f"{modo}: aggiungi risponde JSON senza errore", not (isinstance(r, dict) and "errore" in r))
        t = time.time()
        r = chiedi(sock, "dormi sb0")
        controlla(f"{modo}: dormi risponde subito (< 0,5 s)", time.time() - t < 0.5 and not (isinstance(r, dict) and "errore" in r))
        time.sleep(3)
        r = chiedi(sock, "congelate")
        controlla(f"{modo}: congelate è un intero", isinstance(r, int) and not isinstance(r, bool))
        if modo == "nulla":  # il modo nulla non deve fare niente (PIANO, controllo 1)
            controlla("nulla: congelate = 0", r == 0)
            controlla("nulla: sandbox non congelata dopo dormi", open(f"{FR}/freezer.state").read().strip() == "THAWED")
            controlla("nulla: swap della sandbox non cresciuto", swap_mem()[0] <= base[0])
            controlla("nulla: memoria della sandbox non svuotata", swap_mem()[1] >= base[1] * 0.9)
        r = chiedi(sock, "sveglia sb0")
        controlla(f"{modo}: sveglia senza errore", not (isinstance(r, dict) and "errore" in r))
        stato = open(f"{FR}/freezer.state").read().strip()
        controlla(f"{modo}: dopo sveglia la sandbox non è congelata", stato == "THAWED")
        controlla(f"{modo}: il processo della sandbox è vivo", figlio.poll() is None)
        r = chiedi(sock, "comando_inesistente x")
        controlla(f"{modo}: comando sbagliato -> {{\"errore\": ...}}", isinstance(r, dict) and "errore" in r)
        r = chiedi(sock, "riassunto")
        controlla(f"{modo}: riassunto con rss_max_mib", isinstance(r, dict) and "rss_max_mib" in r)
        controlla(f"{modo}: il demone è ancora vivo", d.poll() is None)
    except Exception as e:  # una risposta non JSON o una connessione chiusa è un fallimento, non un crash del controllo
        controlla(f"{modo}: eccezione {type(e).__name__}: {e}", False)
    finally:
        for p in figli_di(d.pid):  # anche i figli del demone
            try:
                os.kill(p, 9)
            except OSError:
                pass
        d.wait()
        if os.path.exists(sock):
            os.unlink(sock)


figlio = None
try:
    for d in (MEM, FR):
        os.makedirs(d)
    # la "sandbox" tiene 64 MiB di memoria anonima, così si vede se il modo nulla la manda in swap o la svuota
    figlio = subprocess.Popen(["python3", "-c", "import time; b = bytearray(64 << 20); b[::4096] = b'x' * len(b[::4096]); time.sleep(600)"])
    time.sleep(1)
    for d in (MEM, FR):
        open(f"{d}/cgroup.procs", "w").write(str(figlio.pid))
    prova("H", figlio)
    prova("nulla", figlio)
finally:
    try:
        open(f"{FR}/freezer.state", "w").write("THAWED")  # scongelamento sempre, anche dopo un errore
    except OSError:
        pass
    if figlio:
        figlio.kill()
        figlio.wait()
    time.sleep(0.3)
    for d in (MEM, FR):
        try:
            os.rmdir(d)
        except OSError:
            pass
print("PASSA" if esiti and all(ok for _, ok in esiti) else "NON PASSA")
sys.exit(0 if esiti and all(ok for _, ok in esiti) else 1)
