"""Conta le aziende per strumento di verifica nell'annuncio DV (aziende.csv, una riga per azienda).
Cosa si conta: aziende (non annunci). Colonne 0/1 = l'annuncio NOMINA lo strumento (anche come requisito desiderabile);
colonna 'banco_c' = l'annuncio dice banchi di prova in C/C++ o DPI (non solo C/C++ come linguaggio);
colonna 'principale' = il metodo che l'annuncio chiede come requisito o dice in uso. In piu' gli stessi conti nei due
gruppi "nomina emulazione o prototipo FPGA" e "non la nomina" (regola del CLAUDE.md: il cliente del piano non compra
emulatori). Rifatto in mappa.awk."""
import csv, sys, collections

righe = [r for r in csv.DictReader(open(sys.argv[1] if len(sys.argv) > 1 else 'aziende.csv'), delimiter=';')
         if r.get('azienda')]
if not righe:
    sys.exit('nessuna azienda nel file')

def conti(gruppo, titolo):
    n = len(gruppo)
    print(f'{titolo}: {n} aziende')
    if n == 0:
        return
    for f, nome in [('uvm', 'UVM nominato'), ('cocotb', 'cocotb nominato'), ('cpp', 'C/C++ nominato come linguaggio'), ('banco_c', 'banchi in C/C++ o DPI detti esplicitamente'),
                    ('verilator', 'Verilator'), ('sim_commerciale', 'simulatore commerciale nominato'),
                    ('emulazione', 'emulazione o prototipo FPGA')]:
        c = sum(int(r[f]) for r in gruppo)
        print(f'  {nome}: {c} su {n} = {100 * c / n:.1f}%')
    p = collections.Counter(r['principale'] for r in gruppo)
    for riga in sorted(f'  metodo principale {k}: {p[k]} su {n} = {100 * p[k] / n:.1f}%' for k in p):
        print(riga)  # righe ordinate per byte, come LC_ALL=C sort in mappa.awk
    up = sum(v for k, v in p.items() if 'UVM' in k)
    cp = sum(v for k, v in p.items() if 'cocotb' in k)
    print(f'  UVM come metodo principale (anche con cocotb): {up} su {n} = {100 * up / n:.1f}%')
    print(f'  cocotb come metodo principale (anche con UVM): {cp} su {n} = {100 * cp / n:.1f}%')

conti(righe, 'tutte')
conti([r for r in righe if r['emulazione'] == '1'], 'nominano emulazione o prototipo FPGA')
conti([r for r in righe if r['emulazione'] == '0'], 'non la nominano')
