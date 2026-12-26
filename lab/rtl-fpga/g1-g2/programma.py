"""G1-G2: dal chip al programma del motore e al file `.fnxm`, con il compilatore e il motore della fase 2 usati da fuori
(stessa strada di g0-u0/guscio/prepara_pico.py e di fase2/modello/prova_pico_cpp.py; nessun file loro cambiato).

prepara(fnx, cartella, nome, F=1) -> (p, percorso_fnxm, info): p = modello_rif.Programma.
fnx_da_verilog(file_v, top) -> Fnx v0 (convertitore della fase 1); fnx_e_rapporto: anche il rapporto del convertitore.
fnx_da_testo(testo) -> Fnx v0 (lettore stretto della fase 1). FNX-IR v2 (N5) non qui: G1 è per i chip con un clock
(genera.py).
"""
import os
import re
import signal
import subprocess
import sys
import tempfile
import threading

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', d) for d in ('modello', 'compilatore', 'motore')] + \
               [os.path.join(RTL, 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import converti  # noqa: E402
import esporta  # noqa: E402
import fnx as FNX  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402


# `(* full_case *)` e `(* parallel_case *)` sono indicazioni per la sintesi: i simulatori non le usano (Verilator le
# ignora: con un caso che non vale nessuna voce il registro tiene il valore di prima), circt-verilog sì (prende l'ultima
# voce). Il guscio deve fare come il chip nel simulatore: il convertitore riceve una copia del file senza quei due nomi
# (revisore esterno del giro 15, MEDIO: dietro un indirizzo fisso a 32 bit il confronto a ingressi a caso non arriva
# mai, e il guscio dava 22 dove il chip dà 00). Il resto del file resta uguale carattere per carattere (stesse righe e
# colonne); le copie stanno accanto ai file veri (nome che comincia con `.fnx_senza_case_`, cancellate alla fine).
# un attributo comincia con `(*` NON seguito da `)` o da spazi e `)`: `@(*)` e `@(* )` sono la lista di sensibilità
# (revisore esterno del giro 16, ALTO: `@(* )` preso per un attributo arrivava fino al primo `*)` del file)
PEZZI = re.compile(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*|\(\*(?!\s*\))(.*?)\*\)', re.S)
SOLO_SINTESI = {'full_case', 'parallel_case'}


def _bianco(t):
    return ''.join(c if c == '\n' else ' ' for c in t)


def _senza_attributi_case(t, keep=()):
    """-> (testo senza full_case e parallel_case negli attributi, quanti tolti). Si cambiano in spazi solo i caratteri
    di quei nomi (con il loro `= valore` e una virgola vicina), o tutto l'attributo se non resta altro: stessa lunghezza
    e gli a capo allo stesso posto (controllato), niente cambia fuori dagli attributi. keep: the attributes to leave as
    they are, numbered in the order of the text."""
    tolti, number = 0, -1

    def via(m):
        nonlocal tolti, number
        if m.group(1) is None:
            return m.group(0)
        dentro, inizio = m.group(1), m.start(1) - m.start(0)
        pezzi, pos = [], 0
        for v in dentro.split(','):
            pezzi.append((pos, pos + len(v), v))
            pos += len(v) + 1
        via_ = [k for k, (_a, _b, v) in enumerate(pezzi) if re.split(r'=', v)[0].strip() in SOLO_SINTESI]
        if not via_:
            return m.group(0)
        number += 1
        if number in keep:
            return m.group(0)
        tolti += len(via_)
        if len(via_) == len(pezzi):
            return _bianco(m.group(0))
        c = list(dentro)
        tenute = [k for k in range(len(pezzi)) if k not in via_]
        for k, (a, b, _v) in enumerate(pezzi):
            if k in via_:
                c[a:b] = list(_bianco(''.join(c[a:b])))
            # la virgola dopo una voce resta solo fra due voci tenute (revisore gstack del giro 17, MEDIO:
            # `(* keep, parallel_case, full_case = 1 *)` diventava `(* keep, *)`)
            if k + 1 < len(pezzi) and (k in via_ or k == tenute[-1]):
                c[b] = ' '
        g = m.group(0)
        return g[:inizio] + ''.join(c) + g[inizio + len(dentro):]
    nuovo = PEZZI.sub(via, t)
    if len(nuovo) != len(t) or [k for k, x in enumerate(nuovo) if x == '\n'] != [k for k, x in enumerate(t) if x == '\n']:
        raise converti.ErroreConversione('G1: togliere full_case/parallel_case ha cambiato le righe del file')
    return nuovo, tolti


def _ancora_attributi(file_v, definizioni):
    """Attributi full_case o parallel_case che restano dopo il preprocessore (da un include o da una macro)."""
    verilator = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst', 'bin', 'verilator')
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    r = subprocess.run([verilator, '-E', '-P', '-Wno-fatal', *[f'-I{c}' for c in cartelle],
                        *[f'-D{d}' for d in definizioni], *file_v], capture_output=True, text=True)
    if r.returncode:
        return []      # il preprocessore si ferma: si ferma anche il convertitore, con il suo messaggio
    return [m.group(0) for m in PEZZI.finditer(r.stdout) if m.group(1) is not None and
            _senza_attributi_case(m.group(0))[1]]


def fewest_kept(file_v, top):
    """For a chip in one file where the converter needs full_case somewhere: -> (Fnx, report, [(line, column) of the `case`
    after each attribute that stays, or None if there is not a `case` there]). It takes the attributes away in halves, then one at a time: one stays only if without it the converter stops.
    A bench that writes the registers (U3) brings the chip to states where a `full_case` is not true: the engine takes the
    last branch and the simulator none (MISURATO on PicoRV32: `instr_jal` written with 0, another alu_out_q)."""
    text = open(file_v, errors='surrogateescape').read()
    total = [m for m in PEZZI.finditer(text) if m.group(1) is not None and _senza_attributi_case(m.group(0))[1]]
    keep, got = set(range(len(total))), None
    with tempfile.TemporaryDirectory(prefix='fnx_fewest_') as d:
        name = os.path.join(d, os.path.basename(file_v))
        todo = [list(range(len(total)))]
        while todo:
            group = todo.pop()
            with open(name, 'w', errors='surrogateescape') as fh:
                fh.write(_senza_attributi_case(text, keep - set(group))[0])
            try:
                mlir, _info = converti.mlir_da_verilog([name], top)
                got = converti.converti_testo(mlir.replace(name, file_v), 'verilog')
                keep -= set(group)
            except converti.ErroreConversione:
                if len(group) > 1:
                    todo += [group[:len(group) // 2], group[len(group) // 2:]]
    f, report = got or fnx_e_rapporto([file_v], top)
    places = []
    for k in sorted(keep):
        m = re.compile(r'\s*(?:(?:unique0?|priority)\s+)?(?=case[xz]?\b)').match(text, total[k].end())
        places.append(m and (text.count('\n', 0, m.end()) + 1, m.end() - text.rfind('\n', 0, m.end())))
    return f, report, places


def fnx_e_rapporto(file_v, top, definizioni=()):
    """-> (Fnx v0, rapporto del convertitore {'scartate': {op: n}, 'avvisi': [testo]}). I file con `full_case` o
    `parallel_case` in un attributo vanno al convertitore come copie senza quei nomi (vedi SOLO_SINTESI); il rapporto
    ha in più 'senza_attributi_case': quanti tolti. Se senza quei nomi il convertitore si ferma (PicoRV32: un `case`
    di `mem_wordsize` a 2 bit con 3 voci in un `always @*`, che per il simulatore è un latch, che il FNX-IR non ha), si
    converte il file vero e il rapporto ha 'attributi_case_tenuti': (quanti, perché senza si ferma)."""
    file_v = list(file_v)
    # con SIGTERM le copie accanto ai file veri si cancellano lo stesso (revisore gstack del giro 17, BASSO); con
    # SIGKILL restano (nome `.fnx_senza_case_PID_...`)
    vecchio = signal.getsignal(signal.SIGTERM)
    if threading.current_thread() is threading.main_thread():
        signal.signal(signal.SIGTERM, lambda *_a: sys.exit(143))
    try:
        return _fnx_e_rapporto(file_v, top, definizioni)
    finally:
        if threading.current_thread() is threading.main_thread():
            signal.signal(signal.SIGTERM, vecchio)


def _fnx_e_rapporto(file_v, top, definizioni):
    with tempfile.TemporaryDirectory(prefix='fnx_senza_case_') as d:
        usati, tolti, copie = [], 0, {}
        try:
            for i, x in enumerate(file_v):
                t = open(x, errors='surrogateescape').read()
                nuovo, n = _senza_attributi_case(t)
                if not n:
                    usati.append(x)
                    continue
                tolti += n
                # la copia accanto al file vero, così gli `include` relativi (anche `../`) trovano gli stessi file
                # (revisore gstack del giro 16, BASSO); se la cartella non si può scrivere, in una cartella a parte con un
                # collegamento a ogni altro file della cartella vera
                vera = os.path.dirname(os.path.abspath(x))
                copia = os.path.join(vera, f'.fnx_senza_case_{os.getpid()}_{i}_{os.path.basename(x)}')
                # nella lista prima di scriverla: un SIGTERM durante la scrittura la cancella lo stesso (revisore gstack
                # del giro 18, BASSO: con un chip da 150 MB la copia restava)
                copie[copia] = os.path.abspath(x)
                try:
                    with open(copia, 'x', errors='surrogateescape') as fh:
                        fh.write(nuovo)
                except OSError:
                    del copie[copia]
                    cart = os.path.join(d, f'c{i}')
                    os.makedirs(cart)
                    for e in os.listdir(vera):
                        if e != os.path.basename(x):
                            os.symlink(os.path.join(vera, e), os.path.join(cart, e))
                    copia = os.path.join(cart, os.path.basename(x))
                    with open(copia, 'w', errors='surrogateescape') as fh:
                        fh.write(nuovo)
                usati.append(copia)
                copie[copia] = os.path.abspath(x)
            # sempre, anche senza copie: un attributo può arrivare solo da un include o da una macro (revisore gstack
            # del giro 16, MEDIO)
            resto = _ancora_attributi(usati, definizioni)
            if resto:
                raise converti.ErroreConversione(
                    f'`full_case` o `parallel_case` in un attributo che viene da un include o da una macro '
                    f'({resto[0][:80]}): il simulatore li ignora, il convertitore no, e qui G1 non li sa togliere')
            tenuti = None
            try:
                testo, _info = converti.mlir_da_verilog(usati, top, definizioni)
                for c, v in copie.items():
                    testo = testo.replace(c, v)
                f, rapporto = converti.converti_testo(testo, 'verilog')
            except converti.ErroreConversione as e:
                if not copie:
                    raise
                m = str(e)
                for c, v in copie.items():     # i messaggi con il nome del file vero, non della copia (anche il solo
                    m = m.replace(c, v).replace(os.path.basename(c), os.path.basename(v))   # nome: giro 17)
                tenuti = (tolti, ' '.join(m.split())[:300])     # su una riga: va in un commento del guscio
                testo, _info = converti.mlir_da_verilog(file_v, top, definizioni)
                f, rapporto = converti.converti_testo(testo, 'verilog')
                tolti = 0
        finally:
            # SIGTERM tenuto fermo mentre si cancella, e consegnato dopo (revisore gstack del giro 18, BASSO)
            principale = threading.current_thread() is threading.main_thread()
            if principale:
                maschera = signal.pthread_sigmask(signal.SIG_BLOCK, {signal.SIGTERM})
            try:
                for c in copie:
                    if not c.startswith(d):
                        try:
                            os.remove(c)
                        except OSError:
                            pass
            finally:
                if principale:     # la maschera di prima, non sbloccato sempre (revisore gstack del giro 19, BASSO)
                    signal.pthread_sigmask(signal.SIG_SETMASK, maschera)
    rapporto['senza_attributi_case'] = tolti
    if tenuti:
        rapporto['attributi_case_tenuti'] = tenuti
    return f, rapporto


def fnx_da_verilog(file_v, top, definizioni=()):
    return fnx_e_rapporto(file_v, top, definizioni)[0]


def fnx_da_testo(testo):
    return FNX.leggi_testo(testo, images=True)     # prepara li porta nel programma


def prepara(f, cartella, nome, F=1, k=None):
    """FNX-IR v0 -> programma del motore (F = 1: compila_fpga.prepara + compila.compila come prepara_pico.py; F > 1:
    compila_fpga.compila_fpga) -> `cartella/nome.fnxm`."""
    os.makedirs(cartella, exist_ok=True)
    tab = ISA.leggi_tabella()
    if F == 1:
        g, images = f.take_images()
        doc, prog, info = compila.compila(compila_fpga.prepara(g, split=True), k=k, L=14, tab=tab)
        doc['memorie'] = compila_fpga.split_memories.join(doc['memorie'], compila_fpga.split_memories.big(g))
        doc = compila_fpga.program_images.attach(doc, images, [])
        compila_fpga.program_images.check(doc, g, images, {})
    else:
        doc, prog, info = compila_fpga.compila_fpga(f, F, k=k, L=14, tab=tab)
    base = os.path.join(cartella, f'chip-{nome}')
    modello_rif.scrivi_file(base, doc, prog, tab, images=True)
    p = modello_rif.Programma.da_file(base, tab, images=True)
    percorso = os.path.join(cartella, f'{nome}.fnxm')
    with open(percorso, 'w') as fh:
        fh.write(esporta.testo(p, images=True))
    with open(os.path.join(cartella, f'{nome}.fnx'), 'w') as fh:
        fh.write(f.testo())
    return p, percorso, info
