"""Prova 14: registra ogni apertura di file sotto le cartelle date (PIANO.md, "Isolamento", controllo tecnico).
Uso: python3 osserva.py USCITA.log CARTELLA [CARTELLA ...]   (si ferma con SIGTERM o Ctrl-C)
inotify via ctypes: nessun pacchetto installato, nessuna modifica alla macchina. Le sottocartelle node_modules non si
osservano; .git sì. Un errore di watch o un overflow si scrive come OSSERVAZIONE INCOMPLETA. Ogni riga: ora UTC, evento (OPEN o ACCESS), percorso. Le cartelle create dopo l'avvio si aggiungono."""
import ctypes, os, signal, struct, sys, time

IN_ACCESS, IN_OPEN, IN_CREATE, IN_ISDIR, IN_Q_OVERFLOW = 0x1, 0x20, 0x100, 0x40000000, 0x4000
libc = ctypes.CDLL("libc.so.6", use_errno=True)
fd = libc.inotify_init1(0)
if fd < 0:
    sys.exit(f"inotify_init1: errno {ctypes.get_errno()}")
out = open(sys.argv[1], "a", buffering=1)
cartelle = {}


def osserva(d):
    for radice, sotto, _ in os.walk(d):
        sotto[:] = [s for s in sotto if s != "node_modules"]  # .git si osserva: dentro c'è tutto il repo
        w = libc.inotify_add_watch(fd, radice.encode(), IN_OPEN | IN_ACCESS | IN_CREATE)
        if w >= 0:
            cartelle[w] = radice
        else:  # un buco nell'osservazione non deve passare in silenzio: ci si ferma
            out.write(f"ERRORE watch {radice} errno {ctypes.get_errno()}: OSSERVAZIONE INCOMPLETA\n")
            sys.exit(2)


signal.signal(signal.SIGTERM, lambda *a: sys.exit(0))
for d in sys.argv[2:]:
    osserva(d)
out.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} AVVIO {len(cartelle)} cartelle\n")
visti, secondo = set(), 0
while True:
    buf = os.read(fd, 65536)
    i = 0
    while i < len(buf):
        w, mask, _, n = struct.unpack_from("iIII", buf, i)
        nome = buf[i + 16:i + 16 + n].rstrip(b"\0").decode(errors="replace")
        i += 16 + n
        p = os.path.join(cartelle.get(w, "?"), nome)
        if mask & IN_Q_OVERFLOW:
            out.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} OVERFLOW: eventi persi, OSSERVAZIONE INCOMPLETA\n")
            continue
        if mask & IN_CREATE and mask & IN_ISDIR:
            osserva(p)
            continue
        if mask & (IN_OPEN | IN_ACCESS):
            ev = "OPEN" if mask & IN_OPEN else "ACCESS"
            if int(time.time()) != secondo:
                visti, secondo = set(), int(time.time())
            chiave = (ev, p)  # una riga per file e secondo, per non riempire il registro
            if chiave not in visti:
                visti.add(chiave)
                out.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} {ev} {p}\n")
