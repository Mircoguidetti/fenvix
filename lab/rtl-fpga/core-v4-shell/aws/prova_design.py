"""Il circuito che Vivado leggerebbe sulla macchina di AWS, guardato nella rete e non nel testo: la prova di test_macchina.sh (caso `passa`) lascia la
cartella design/ della CL come la fa sulla_macchina.sh, e qui Yosys la apre. Lo scambio vero ci deve essere, l'anello no.
Poi lo stesso con un errore messo apposta in una copia della cartella (GUASTI): la prova deve vederli tutti.

Uso: FNX_KIT_BASE=<kit> python3 prova_design.py          (circa 1 minuto)
     python3 prova_design.py --design CARTELLA           guarda solo quella cartella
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
SCAMBIO = ('exchange_shell', 'exchange_ocl_tap', 'exchange_skid', 'fnxs_exchange', 'fnxs_send', 'fnxs_receive')


def prepara():
    """la cartella design/ che resta dopo il caso `passa` di test_macchina.sh, e la cartella di tutta la prova"""
    r = subprocess.run(['bash', os.path.join(QUI, 'test_macchina.sh'), 'passa'], capture_output=True, text=True, env={**os.environ, 'FNX_TIENI': '1'})
    t = re.search(r'cartella della prova: (/tmp/v4-macchina\.\w+)', r.stdout)
    if r.returncode or not t:
        raise RuntimeError(f'test_macchina.sh passa: {r.stdout[-1500:]}{r.stderr[-500:]}')
    return os.path.join(t[1], 'af', 'hdk', 'cl', 'examples', 'fnx_cl_f2', 'design'), t[1]


def rete(design):
    """i moduli di tutto il top, dai file di quella cartella e basta: di fuori ci sono solo le porte della shell"""
    with tempfile.TemporaryDirectory() as t:
        for f in os.listdir(design):
            shutil.copy(os.path.join(design, f), t)
        for f in ('hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv', 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'):
            shutil.copy(os.path.join(AWS, f), t)
        file = sorted(f for f in os.listdir(t) if f.endswith(('.sv', '.v')))       # come `read_verilog -sv [glob *.{s,}v]` del kit
        r = subprocess.run([prova_rapporti.YOSYS, '-Q', '-T', '-p', f'read_slang --threads 1 --keep-hierarchy --top fnx_cl_f2 -GNX=2 -GNY=2 {" ".join(file)}; proc; write_json a.json'],
                           cwd=t, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stdout[-1500:] + r.stderr[-1500:])
        with open(os.path.join(t, 'a.json')) as f:
            return json.load(f)['modules']


def controlla(moduli):
    """l'elenco di quello che non va"""
    nomi = [m.partition('$')[0] for m in moduli]
    male = [f'manca {x}' for x in SCAMBIO if x not in nomi]
    male += ["c'è l'anello di prova"] * ('fnx4_anello' in nomi)
    # programma e dati di ogni core chiesti nelle URAM, sul circuito e non nel testo
    core = [x for m, x in moduli.items() if m.startswith('fnx4_core$')]
    ultra = [sorted(n.rpartition('.')[2] for n, y in x.get('memories', {}).items() if y['attributes'].get('ram_style') == 'ultra') for x in core]
    male += [f'memorie dei core nelle URAM: {ultra[:1]}'] * (not core or any(x != ['im', 'mem'] for x in ultra))
    # la porta con cui si scrive nel computer la comanda lo scambio, non uno zero
    top = moduli['fnx_cl_f2']
    fili = set(top['ports']['cl_sh_pcim_awvalid']['bits'])
    male += ['la porta PCIM non è dello scambio'] * (not any(c['type'].startswith('exchange_shell$') and fili & set(c['connections'].get('cl_sh_pcim_awvalid', ())) for c in top['cells'].values()))
    return male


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
GUASTI = {                                                      # nome: (che cosa si fa alla copia della cartella, che cosa si deve leggere)
    'il top di prima, senza lo scambio': (lambda d: mette(d, 'fase3/f2/fnx_cl_f2.sv'), 'manca exchange_shell'),
    "tutto il circuito della sintesi del 24/12, con l'anello": (lambda d: mette(d, 'fase3/f2/fnx_cl_f2.sv', 'core-v4-shell/rtl/fnx4_anello.sv', BEFORE + 'fnx4_per_cl.sv', BEFORE + 'fnx4_cl.sv',
                                                                               BEFORE + 'fnx4_core.sv'), "c'è l'anello"),
    'il core di prima, con le Block RAM': (lambda d: mette(d, BEFORE + 'fnx4_core.sv'), 'memorie dei core'),
    'lo scambio c\'è ma la porta PCIM resta a zero': (lambda d: cambia(d, 'fnx_cl_f2.sv', ".rx_pronto(1'b1), .*);", ".rx_pronto(1'b1), .cl_sh_pcim_awvalid(), .*);\n  assign cl_sh_pcim_awvalid = 1'b0;"), 'PCIM'),
}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--design')
    a = a.parse_args()
    if a.design:
        male = controlla(rete(a.design))
        print('\n'.join('ERRORE: ' + x for x in male) or 'design: lo scambio vero c\'è, l\'anello no')
        return bool(male)
    design, tutto = prepara()

    def rotto(nome):
        fai, atteso = GUASTI[nome]
        with tempfile.TemporaryDirectory() as t:
            d = shutil.copytree(design, os.path.join(t, 'design'))
            fai(d)
            male = controlla(rete(d))
        return any(atteso in x for x in male), f'{nome}: {"; ".join(male) or "non visto"}'
    try:
        with ThreadPoolExecutor(3) as ex:
            guasti = [ex.submit(rotto, n) for n in GUASTI]
            male = controlla(rete(design))
            print('\n'.join('ERRORE: ' + x for x in male) or 'la cartella che legge Vivado: lo scambio vero c\'è, l\'anello no')
            esiti = [g.result() for g in guasti]
    finally:
        shutil.rmtree(tutto, ignore_errors=True)                # fatta da questa prova
    print('\n'.join(f'{"visto    " if ok else "NON VISTO"} {detto}' for ok, detto in esiti))
    return bool(male) or not all(ok for ok, _d in esiti)


if __name__ == '__main__':
    sys.exit(main())
