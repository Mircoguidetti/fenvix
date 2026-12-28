"""Il circuito che Vivado leggerebbe sulla macchina di AWS, guardato nella rete e non nel testo: la prova di test_macchina.sh (caso `passa`) lascia la
cartella design/ della CL come la fa sulla_macchina.sh, e qui Yosys la apre. Lo scambio vero ci deve essere, l'anello no, e la macchina deve avere la
taglia e la forma dei core (coda degli invii, cassetta e stadi) e la corsia chieste a lancia.sh (il clock dei core lo guarda prova_clock.py): a Yosys non si passa nessun parametro, come fa il kit con Vivado. Due taglie, mai quella scritta nel file (TAGLIE).
Poi lo stesso con un errore messo apposta in una copia della cartella (GUASTI): la prova deve vederli tutti.

Uso: FNX_KIT_BASE=<kit> python3 prova_design.py          (circa 1 minuto)
     python3 prova_design.py --taglia "19 14 32768 ... 256 lut 5 1"          solo quella taglia, senza errori apposta: da fare prima di pagarla (1-2 minuti)
     python3 prova_design.py --design CARTELLA --taglia "4 2 32768 41 256 lut 5 1"        guarda solo quella cartella; core in x, core in y, parole, maschera, posti nella coda, dove sta la cassetta, stadi, corsia (1 o 0)
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova_rapporti  # noqa: E402

RADICE, AWS = prova_rapporti.RADICE, prova_rapporti.AWS
TAGLIE = ('4 2 32768 41 256 lut 5 1', '2 5 8192 121 512 bram 3 0')                      # la maschera non è uguale a sé stessa letta al contrario, e un core su quattro o meno ha la memoria
INUTILI = 'rf_diviso* fnx4_alu* fnx4_raccolta* fnx4_consegna* fnx4_passo*'      # moduli che qui non si guardano: con 256 core Yosys con loro finisce i suoi 4 GB
CASSETTA = {'lut': 'distributed', 'bram': 'block'}
SCAMBIO = ('exchange_shell', 'exchange_ocl_tap', 'exchange_skid', 'fnxs_exchange', 'fnxs_send', 'fnxs_receive')


def prepara(taglia):
    """la cartella design/ che resta dopo il caso `passa` di test_macchina.sh con quella taglia, e la cartella di tutta la prova. Una `taglia` di otto cose ha in fondo la forma e la corsia, e
    non ha la frequenza; una di quattro o cinque (prova_clock.py) ha in fondo la frequenza"""
    v = taglia.split()
    taglia = ' '.join([*v[:4], '187.5', *v[4:]] if len(v) == 8 else v)
    r = subprocess.run(['bash', os.path.join(QUI, 'test_macchina.sh'), 'passa'], capture_output=True, text=True, env={**os.environ, 'FNX_TIENI': '1', 'TAGLIA': taglia})
    t = re.search(r'cartella della prova: (/tmp/v4-macchina\.\w+)', r.stdout)
    if r.returncode or not t:
        if t:
            shutil.rmtree(t[1], ignore_errors=True)
        raise RuntimeError(f'test_macchina.sh passa: {r.stdout[-1500:]}{r.stderr[-500:]}')
    return os.path.join(t[1], 'af', 'hdk', 'cl', 'examples', 'fnx_cl_f2', 'design'), t[1]


def rete(design):
    """i moduli di tutto il top, dai file di quella cartella e basta: di fuori ci sono solo le porte della shell, e nessun parametro"""
    with tempfile.TemporaryDirectory() as t:
        for f in os.listdir(design):
            shutil.copy(os.path.join(design, f), t)
        for f in ('hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv', 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'):
            shutil.copy(os.path.join(AWS, f), t)
        shutil.copy(prova_rapporti.STUB_MMCM, t)                # il generatore del clock è un pezzo del chip: se fosse una IP qui mancherebbe il modulo
        file = sorted(f for f in os.listdir(t) if f.endswith(('.sv', '.v')))       # come `read_verilog -sv [glob *.{s,}v]` del kit
        r = subprocess.run([prova_rapporti.YOSYS, '-Q', '-T', '-p', f'read_slang --threads 1 --keep-hierarchy --blackboxed-module MMCME4_ADV --blackboxed-module BUFG --top fnx_cl_f2 {" ".join(file)}; delete {INUTILI}; proc; write_json a.json'],
                           cwd=t, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-1500:] + r.stderr[-1500:])
        with open(os.path.join(t, 'a.json')) as f:
            return json.load(f)['modules']


def lati(moduli):
    """(core in x, core in y), seguendo i fili: da ogni nodo si torna indietro a quello che gli manda i messaggi, e si contano i passi per fare il giro"""
    macchina = next(x for m, x in moduli.items() if m.partition('$')[0] == 'fnx4_macchina')
    nodi = {int(re.search(r'g_core\[(\d+)\]', n)[1]): c['connections'] for n, c in macchina['cells'].items() if c['type'].startswith('fnx_nodo$')}

    def giro(verso):
        chi = {c[f'o{verso}_v'][0]: n for n, c in nodi.items()}
        passi = set()
        for n in nodi:
            k, p = 1, chi[nodi[n][f'i{verso}_v'][0]]
            while p != n:
                k, p = k + 1, chi[nodi[p][f'i{verso}_v'][0]]
            passi.add(k)
        assert len(passi) == 1, passi
        return passi.pop()
    return giro('x'), giro('y')


def memorie(moduli):
    """{core: {memoria: com'è fatta}}. Solo quelle che qualcuno scrive: `mem` è dichiarata anche in un core che non la usa, e lì Vivado la butta"""
    out = {}
    for m, x in moduli.items():
        if m.startswith('fnx4_core$'):
            scritte = {c['parameters']['MEMID'].lstrip('\\') for c in x['cells'].values() if c['type'].startswith('$memwr')}
            out[int(re.search(r'g_core\[(\d+)\]', m)[1])] = {n.rpartition('.')[2]: y for n, y in x.get('memories', {}).items() if n in scritte}
    return out


def ultimi(moduli):
    """{core: quanti stadi ha}: Yosys tiene ogni registro `st_*` come una memoria, con dentro gli stadi dal 2 (dal 3, da 5 stadi in su) all'ultimo. Se i quattro non sono uguali, 0"""
    out = {}
    for m, x in moduli.items():
        if m.startswith('fnx4_core$'):
            fine = {y['start_offset'] + y['size'] for n in ('st_t', 'st_chi', 'st_rd', 'st_val') for y in [x['memories'][n]]}
            out[int(re.search(r'g_core\[(\d+)\]', m)[1])] = fine.pop() if len(fine) == 1 else 0
    return out


def corsia(moduli):
    """quante corsie ci sono, e quante URAM vuole il loro programma"""
    file = [m for m in moduli if m.partition('$')[0] == 'fnx5_lane']
    return len(file), sum(testo(y['attributes'].get('ram_style')) == 'ultra' for m in file for y in moduli[m].get('memories', {}).values())


def controlla(moduli, taglia):
    """l'elenco di quello che non va"""
    nomi = [m.partition('$')[0] for m in moduli]
    male = [f'manca {x}' for x in SCAMBIO if x not in nomi]
    male += ["c'è l'anello di prova"] * ('fnx4_anello' in nomi)
    # programma e dati di ogni core chiesti nelle URAM, sul circuito e non nel testo
    core = memorie(moduli)
    stile = lambda nome: {y[nome]['attributes'].get('ram_style') for y in core.values() if nome in y}
    male += [f'memorie dei core nelle URAM: programma {stile("im")}, dati {stile("mem")}'] * (stile('im') | stile('mem') != {'ultra'})
    male += [f'code degli invii non nelle LUT: {stile("xf")}'] * (stile('xf') != {'distributed'})
    # la taglia e la forma, dalla rete
    nx, ny, parole, maschera, coda, cassetta, stadi, lane = taglia.split()
    male += [f'stadi dei core {sorted(set(ultimi(moduli).values()))}, chiesti {stadi}'] * (set(ultimi(moduli).values()) != {int(stadi)})
    forma = {n: (y['xf']['size'] if 'xf' in y else 0, testo(y['cas']['attributes'].get('ram_style')) if 'cas' in y else 'non c\'è') for n, y in core.items()}
    male += [f'coda e cassetta {sorted(set(forma.values()))}, chieste {coda} e {CASSETTA[cassetta]}'] * (set(forma.values()) != {(int(coda), CASSETTA[cassetta])})
    male += [f'corsie e loro URAM {corsia(moduli)}, chiesta {lane}'] * (corsia(moduli) != ((1, 8) if lane == '1' else (0, 0)))
    lato, quali = lati(moduli), sorted(core)
    mem = {n: y['mem']['size'] * y['mem']['width'] // 16 for n, y in core.items() if 'mem' in y}
    vuole = {n: int(parole) for n in range(int(nx) * int(ny)) if int(maschera, 16) >> n & 1}
    male += [f'core per lato {lato}, chiesti {nx} e {ny}'] * (lato != (int(nx), int(ny)))
    male += [f'core {quali}, chiesti {int(nx) * int(ny)}'] * (quali != list(range(int(nx) * int(ny))))
    male += [f'core con la memoria {sorted(mem)}, chiesti {sorted(vuole)}'] * (set(mem) != set(vuole))
    male += [f'parole per core {sorted(set(mem.values()))}, chieste {parole}'] * (set(mem.values()) != {int(parole)})
    # la porta con cui si scrive nel computer la comanda lo scambio, non uno zero
    top = moduli['fnx_cl_f2']
    fili = set(top['ports']['cl_sh_pcim_awvalid']['bits'])
    male += ['la porta PCIM non è dello scambio'] * (not any(c['type'].startswith('exchange_shell$') and fili & set(c['connections'].get('cl_sh_pcim_awvalid', ())) for c in top['cells'].values()))
    return male


def testo(x):
    """un attributo preso da un parametro Yosys lo scrive in bit, uno scritto nel codice in lettere"""
    return int(x, 2).to_bytes(len(x) // 8, 'big').decode() if x and re.fullmatch('([01]{8})+', x) else x


def cambia(d, nome, vecchio, nuovo):
    p = os.path.join(d, nome)
    with open(p) as f:
        t = f.read()
    assert t.count(vecchio) == 1, (nome, vecchio, t.count(vecchio))
    with open(p, 'w') as f:
        f.write(t.replace(vecchio, nuovo))


def mette(d, *file):
    for f in file:
        shutil.copy(os.path.join(RADICE, 'lab/rtl-fpga', f), d)


BEFORE = 'cl-v4-exchange/frozen/before/'


def core_di_prima(d):
    """il core della sintesi del 24/12, che non ha il parametro della cassetta né la corsia"""
    mette(d, BEFORE + 'fnx4_core.sv')
    cambia(d, 'fnx4_macchina.sv', '.XF(XF), .CAS_STYLE(CAS_STYLE), .LANE(LANE != 0 ? N : 0)) u_core', '.XF(XF)) u_core')
    cambia(d, 'fnx4_macchina.sv', '        .lane_v(tol_v[n]), .lane_port(tol_port[n]),\n', '')


TOP, TAGLIA = 'fnx_cl_f2.sv', 'fnx4_sizes.vh'
CONTRARIO = "  function automatic logic [2047:0] contrario(input logic [2047:0] m);\n    contrario = '0;\n    for (int i = 0; i < NX * NY; i++) contrario[i] = m[NX * NY - 1 - i];\n  endfunction\n  fnx_cl #("
GUASTI = {                                                      # nome: (che cosa si fa alla copia della cartella, che cosa si deve leggere)
    'il top di prima, senza lo scambio': (lambda d: mette(d, 'fase3/f2/fnx_cl_f2.sv'), 'manca exchange_shell'),
    "tutto il circuito della sintesi del 24/12, con l'anello": (lambda d: (mette(d, 'fase3/f2/fnx_cl_f2.sv', 'core-v4-shell/rtl/fnx4_anello.sv', BEFORE + 'fnx4_per_cl.sv', BEFORE + 'fnx4_cl.sv'),
                                                                                core_di_prima(d)), "c'è l'anello"),
    'il core di prima, con le Block RAM': (core_di_prima, 'memorie dei core'),
    'la coda degli invii in una Block RAM': (lambda d: cambia(d, 'fnx4_core.sv', '(* ram_style = "distributed" *) logic [15:0] xf', 'logic [15:0] xf'), 'code degli invii'),
    # la taglia è giusta nel file, e il top non la usa: è l'errore che un controllo sul testo del file non vede
    'il top non guarda i core in x': (lambda d: cambia(d, TOP, 'NX = `FNX4_NX', 'NX = 8'), 'core per lato (8, 2)'),
    'il top non guarda i core in y': (lambda d: cambia(d, TOP, 'NY = `FNX4_NY', 'NY = 8'), 'core per lato (4, 8)'),
    'core in x e in y scambiati': (lambda d: (cambia(d, TOP, 'NX = `FNX4_NX', 'NX = `FNX4_N_'), cambia(d, TOP, 'NY = `FNX4_NY', 'NY = `FNX4_NX'), cambia(d, TOP, '`FNX4_N_', '`FNX4_NY')), 'core per lato (2, 4)'),
    'il top non guarda le parole': (lambda d: cambia(d, TOP, 'W = `FNX4_W', 'W = 16384'), 'parole per core [16384]'),
    'il top non guarda la maschera': (lambda d: cambia(d, TOP, '= `FNX4_MEM_MASK', "= '1"), 'core con la memoria [0, 1, 2, 3, 4, 5, 6, 7]'),
    'la maschera letta al contrario': (lambda d: (cambia(d, TOP, '.MEM_MASK(MEM_MASK)', '.MEM_MASK(contrario(MEM_MASK))'), cambia(d, TOP, '  fnx_cl #(', CONTRARIO)), 'core con la memoria [1, 7]'),
    'il top non guarda la coda': (lambda d: cambia(d, TOP, 'XF = `FNX4_XF', 'XF = 512'), "coda e cassetta [(512, 'distributed')]"),
    'il top non guarda la cassetta': (lambda d: cambia(d, TOP, 'CAS_STYLE = `FNX4_CAS_STYLE', 'CAS_STYLE = "block"'), "coda e cassetta [(256, 'block')]"),
    'il top non guarda gli stadi': (lambda d: cambia(d, TOP, 'L = `FNX4_L', 'L = 14'), 'stadi dei core [14]'),
    'la macchina non passa gli stadi ai core': (lambda d: cambia(d, 'fnx4_macchina.sv', 'fnx4_core #(.L(L), ', 'fnx4_core #('), 'stadi dei core [14]'),
    'il top non guarda la corsia': (lambda d: cambia(d, TOP, 'LANE = `FNX4_LANE', 'LANE = 0'), 'corsie e loro URAM (0, 0)'),
    'la corsia si perde fra il top e la macchina': (lambda d: cambia(d, 'fnx4_per_cl.sv', '.LANE(LANE), ', ''), 'corsie e loro URAM (0, 0)'),
    'il core non guarda la cassetta': (lambda d: cambia(d, 'fnx4_core.sv', '(* ram_style = CAS_STYLE *)', '(* ram_style = "block" *)'), "coda e cassetta [(256, 'block')]"),
    'la macchina non scrive la taglia': (lambda d: mette(d, 'core-v4-shell/rtl/' + TAGLIA), 'core per lato (8, 8)'),
    'lo scambio c\'è ma la porta PCIM resta a zero': (lambda d: cambia(d, 'fnx_cl_f2.sv', ".ocl_rready(x_ocl_rready), .*);", ".ocl_rready(x_ocl_rready), .cl_sh_pcim_awvalid(), .*);\n  assign cl_sh_pcim_awvalid = 1'b0;"), 'PCIM'),
}


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--design')
    p.add_argument('--taglia', help='core in x, core in y, parole, maschera, coda (256 o 512), cassetta (lut o bram), stadi (da 3 a 14), corsia (1 o 0); per la frequenza dei core c\'è prova_clock.py')
    a = p.parse_args()
    if a.design and not a.taglia:
        p.error('--design vuole --taglia')
    if a.taglia and (len(a.taglia.split()) != 8 or a.taglia.split()[5] not in CASSETTA or a.taglia.split()[7] not in ('0', '1')):
        p.error('--taglia: otto cose: la sesta lut o bram, poi gli stadi, poi 1 con la corsia e 0 senza')
    if a.taglia:
        cartella, tutto = (a.design, None) if a.design else prepara(a.taglia)
        try:
            male = controlla(rete(cartella), a.taglia)
        finally:
            if tutto:
                shutil.rmtree(tutto, ignore_errors=True)        # fatta da questa prova
        print('\n'.join('ERRORE: ' + x for x in male) or f'design: lo scambio vero c\'è, l\'anello no, la taglia è {a.taglia}')
        return bool(male)
    with ThreadPoolExecutor(2) as ex:
        pronte = [ex.submit(prepara, t) for t in TAGLIE]
    try:
        (design, tutto), (altra, tutta) = (p.result() for p in pronte)
    except RuntimeError:
        for p in pronte:
            if not p.exception():
                shutil.rmtree(p.result()[1], ignore_errors=True)
        raise

    def rotto(nome):
        fai, atteso = GUASTI[nome]
        with tempfile.TemporaryDirectory() as t:
            d = shutil.copytree(design, os.path.join(t, 'design'))
            fai(d)
            male = controlla(rete(d), TAGLIE[0])
        return any(atteso in x for x in male), f'{nome}: {"; ".join(male) or "non visto"}'
    try:
        with ThreadPoolExecutor(3) as ex:
            guasti = [ex.submit(rotto, n) for n in GUASTI]
            male = [x for d, t in zip((design, altra), TAGLIE) for x in controlla(rete(d), t)]
            print('\n'.join('ERRORE: ' + x for x in male) or f'la cartella che legge Vivado: lo scambio vero c\'è, l\'anello no, e la taglia e la forma sono quelle chieste: {" e ".join(TAGLIE)}')
            esiti = [g.result() for g in guasti]
    finally:
        for t in (tutto, tutta):
            shutil.rmtree(t, ignore_errors=True)                # fatte da questa prova
    print('\n'.join(f'{"visto    " if ok else "NON VISTO"} {detto}' for ok, detto in esiti))
    return bool(male) or not all(ok for ok, _d in esiti)


if __name__ == '__main__':
    sys.exit(main())
