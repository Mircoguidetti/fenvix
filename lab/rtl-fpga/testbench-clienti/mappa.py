"""Conta le aziende per strumento di verifica nell'annuncio DV (aziende.csv, una riga per azienda).
Cosa si conta: aziende (non annunci). Colonne 0/1 = l'annuncio NOMINA lo strumento (anche come requisito desiderabile);
colonna 'principale' = il metodo che l'annuncio chiede come requisito o dice in uso. Rifatto in mappa.awk."""
import csv, sys, collections

righe = list(csv.DictReader(open(sys.argv[1] if len(sys.argv) > 1 else 'aziende.csv'), delimiter=';'))
n = len(righe)
print(f'aziende: {n}')
for f, nome in [('uvm', 'UVM nominato'), ('cocotb', 'cocotb nominato'), ('cpp', 'C/C++ per i test'),
                ('verilator', 'Verilator'), ('sim_commerciale', 'simulatore commerciale nominato'),
                ('emulazione', 'emulazione o prototipo FPGA')]:
    c = sum(int(r[f]) for r in righe)
    print(f'{nome}: {c} su {n} = {100 * c / n:.1f}%')
p = collections.Counter(r['principale'] for r in righe)
for riga in sorted(f'metodo principale {k}: {p[k]} su {n} = {100 * p[k] / n:.1f}%' for k in p):
    print(riga)  # righe ordinate per byte, come LC_ALL=C sort in mappa.awk
uvm_princ = sum(v for k, v in p.items() if 'UVM' in k)
coc_princ = sum(v for k, v in p.items() if 'cocotb' in k)
print(f'UVM come metodo principale (anche con cocotb): {uvm_princ} su {n} = {100 * uvm_princ / n:.1f}%')
print(f'cocotb come metodo principale (anche con UVM): {coc_princ} su {n} = {100 * coc_princ / n:.1f}%')
