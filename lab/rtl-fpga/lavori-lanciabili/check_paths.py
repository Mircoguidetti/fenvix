"""Check the documents listed in DOCS: cited paths exist and every assignment text carries the common rules.

Usage: python3 check_paths.py   (from anywhere inside the repository; exit 1 on any error). It also
prints which job folders already exist: before a launch there must be none for that job.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
HOME = ROOT / 'docs/rtl-fpga/lavori-lanciabili'
# document -> folders of its jobs, in the order of the assignment texts
DOCS = {'LAVORI-24-12.md': ('lr10-program', 'verilator-lr10', 'uvm-reference-bench', 'f2-short-run'),
        'CONTROLLO-24-12-scambio.md': ('f2-exchange-prep',),
        'CONTROLLO-24-12-lr10-kit.md': ('lr10-all-cores',),
        'CONTROLLO-24-12-banco-uvm.md': ('uvm-packets',),
        'CONTROLLO-24-12-sintesi.md': ('cl-v4-exchange',),
        'CONTROLLO-24-12-memorie.md': ('memory-images',),
        'CONTROLLO-24-12-e2.md': ('cl-v4-merge', 'cl-v4-clock', 'host-v4'),
        'CONTROLLO-25-12-lr10-97-core.md': ('unseen-faults', 'verilator-lr10'),
        'CONTROLLO-25-12-memorie.md': ('memory-images', 'big-memories'),
        'CONTROLLO-25-12-k1-sintesi.md': ('fewer-bram',),
        'CONTROLLO-25-12-orologio.md': ('small-cl', 'f2-short-run'),
        'CONTROLLO-25-12-prossimi-lavori.md': ('uvm-registers', 'uvm-attach', 'uvm-bench-wrapper'),
        'CONTROLLO-25-12-sera.md': ('multi-clock-wrapper', 'uvm-ring-sum'),
        'CONTROLLO-26-12-sera-uvm.md': ('uvm-lr10', 'uvm-light-stops', 'uvm-memory-write'),
        'CONTROLLO-26-12-scambio-host.md': ('exchange-hidden-faults', 'host-lane')}
# files of the public Parendi repository, not of this one
EXTERNAL = {'TestHarness.sv', 'SimMMIOToHostSnooper.sv', 'mt-mm_32.hex',
            'lab/rtl-fpga/g4/prova_g4.sh', 'loader.py', 'runs.py', 'src/aws.c', 'fnx_v4_map.h',          # on the branches of the UVM and host jobs, not here yet
            '$HOME/fnx-vl-*/machine.txt',                                   # in the AWS CloudShell of the launch
            '.github/workflows/memory-images.yml', 'lab/rtl-fpga/memory-images/ported/', '.github/workflows/verilator-lr10.yml',     # files the jobs may create
            'docs/rtl-fpga/extra-exchange-formal/RISULTATI.md',             # on the branch claude/extra-exchange-formal
            'chip_sync.sv',                                                 # made by g4/fnx_da_firrtl.py, never saved
            'lr10-all-cores.yml', 'lab/rtl-fpga/cl-v4-exchange/rtl/', '.github/workflows/small-cl.yml',     # planned in old sheets, then made with another name or in another folder
            'run_v4.cpp', 'lr10-v4-run/PIANO.md',                           # on the branch claude/project-thread-jg0mhu
            'svdpi.h'}   # svdpi.h: header of the SystemVerilog standard, shipped with Verilator
RULES = ('claude/agenti', 'CLAUDE.md', 'installa.sh', 'Niente spese', 'niente cancellazioni', 'mai `--force`',
         'nessun messaggio agli altri thread', 'gstack e revisore esterno')

bases = (ROOT, ROOT / 'lab/rtl-fpga', ROOT / 'docs/rtl-fpga', HOME, ROOT / 'docs/rtl-fpga/tabella-di-marcia',
         ROOT / 'lab/rtl-fpga/tabella-di-marcia', ROOT / 'lab/rtl-fpga/fase3a', ROOT / 'lab/rtl-fpga/compilatore-v4',
         ROOT / 'lab/rtl-fpga/verilator-veloce', ROOT / 'lab/rtl-fpga/fase3a/banco')
missing = [f for folders in DOCS.values() for f in folders if not (ROOT / 'lab/rtl-fpga' / f).exists()]   # not on this branch yet


def check(name, folders):
    text = (HOME / name).read_text(encoding='utf-8')
    errors, checked, skipped = [], 0, []
    for token in sorted(set(re.findall(r'`([^`\s]+)`', text))):
        if not (token.endswith('/') or re.search(r'\.(md|py|sh|csv|txt|scala|c|h|sv|hex|yml)$', token)):
            continue
        if token in EXTERNAL:
            continue
        if any(f in token for f in missing):
            skipped.append(token)
            continue
        checked += 1
        if not any((b / token).exists() for b in bases) and not any(ROOT.glob(f'lab/rtl-fpga/**/{token}')):
            errors.append(f'missing path: {token}')
    for f in folders:
        for side in ('lab', 'docs'):
            if (ROOT / side / 'rtl-fpga' / f).exists():
                print(f'note: job already started, {side}/rtl-fpga/{f} exists')
    briefs = [x for x in text.split('\n') if re.match(r'> (\*\*\d\.\*\*|Prepara)', x)]
    if len(briefs) != len(folders):
        errors.append(f'{len(briefs)} briefs instead of {len(folders)}')
    for i, (brief, folder) in enumerate(zip(briefs, folders), 1):
        for rule in RULES + (f'lab/rtl-fpga/{folder}/', f'docs/rtl-fpga/{folder}/', name):
            if rule not in brief:
                errors.append(f'brief {i}: missing "{rule}"')
        if len(folders) > 1 and f'paragrafo {i} ' not in brief:
            errors.append(f'brief {i}: missing its paragraph')
    if skipped:
        print(f'{name}: not on this branch, not checked: {" ".join(skipped)}')
    print(f'{name}: {checked} paths, {len(briefs)} briefs, {len(errors)} errors')
    return errors


found = [f'{name}: {e}' for name, folders in DOCS.items() for e in check(name, folders)]
print('\n'.join(found))
sys.exit(bool(found))
