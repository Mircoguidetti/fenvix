"""Check LAVORI-24-12.md: cited paths exist, new job folders do not, and every assignment text carries the common rules.

Usage: python3 check_paths.py   (from anywhere inside the repository; exit 1 on any error)
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
DOC = ROOT / 'docs/rtl-fpga/lavori-lanciabili/LAVORI-24-12.md'
NEW = ('lr10-program', 'verilator-lr10', 'uvm-reference-bench', 'f2-short-run')
# files of the public Parendi repository, not of this one
EXTERNAL = {'TestHarness.sv', 'SimMMIOToHostSnooper.sv', 'mt-mm_32.hex'}
RULES = ('claude/agenti', 'CLAUDE.md', 'installa.sh', 'Niente spese', 'niente cancellazioni', 'mai `--force`',
         'nessun messaggio agli altri thread', 'gstack e revisore esterno')

text = DOC.read_text(encoding='utf-8')
errors = []
bases = (ROOT, ROOT / 'lab/rtl-fpga', ROOT / 'docs/rtl-fpga', DOC.parent, ROOT / 'docs/rtl-fpga/tabella-di-marcia',
         ROOT / 'lab/rtl-fpga/tabella-di-marcia', ROOT / 'lab/rtl-fpga/fase3a', ROOT / 'lab/rtl-fpga/compilatore-v4',
         ROOT / 'lab/rtl-fpga/verilator-veloce', ROOT / 'lab/rtl-fpga/fase3a/banco')
checked = 0
for token in sorted(set(re.findall(r'`([^`\s]+)`', text))):
    if not (token.endswith('/') or re.search(r'\.(md|py|sh|csv|txt|scala|c|sv|hex)$', token)):
        continue
    if token in EXTERNAL or any(n in token for n in NEW):
        continue
    checked += 1
    if not any((b / token).exists() for b in bases) and not any(ROOT.glob(f'lab/rtl-fpga/**/{token}')):
        errors.append(f'missing path: {token}')
for n in NEW:
    for side in ('lab', 'docs'):
        if (ROOT / side / 'rtl-fpga' / n).exists():
            errors.append(f'folder already exists: {side}/rtl-fpga/{n}')
briefs = [x for x in text.split('\n') if re.match(r'> \*\*\d\.\*\*', x)]
if len(briefs) != len(NEW):
    errors.append(f'{len(briefs)} briefs instead of {len(NEW)}')
for i, (brief, folder) in enumerate(zip(briefs, NEW), 1):
    for rule in RULES + (f'lab/rtl-fpga/{folder}/', f'docs/rtl-fpga/{folder}/', f'paragrafo {i} '):
        if rule not in brief:
            errors.append(f'brief {i}: missing "{rule}"')
print(f'{checked} paths, {len(briefs)} briefs, {len(errors)} errors')
print('\n'.join(errors))
sys.exit(bool(errors))
