"""Passo 3 del piano: quanti core normali costa la corsia per FPGA, con il conto di N4 (`n4-memoria/a2/conti_a2.sh`).

Core normale: quello del contratto v2, banco "Rete 256 in LUTRAM" (`n4-memoria/BANCO-DIVISO.md` r. 73: 4 BRAM, 540
LUT in più del core di Manticore da 545, 24.576 bit di LUTRAM): 1.085 LUT, 24.576 bit di LUTRAM, 4 BRAM36.
Cosa si conta (STIMATO, formula di N4): core normali per FPGA = minimo fra
  URAM:   floor((800 - u) / 1,5) e floor((960 - u) / 1,5)      (O8: 1 core su 4 con 2 URAM; u = URAM della corsia)
  BRAM:   floor(1.680 / 4) e floor(2.016 / 4)                    (4 BRAM36 per core; la corsia ne usa 0)
  LUT:    floor((1.303.640 × 800/960 - l) / 1.085) e floor((1.303.640 - l) / 1.085)   (l = LUT della corsia)
  LUTRAM: floor((36,7 Mb × 800/960 - r) / 24.576) e floor((36,7 Mb - r) / 24.576)   (Mb binari come conti_a2.sh;
          r = bit di LUTRAM della corsia: 512 per RAM64M8 e RAM32M16, 64 per SRL16E, cioè i bit dei LUT di SLICEM usati)
  DSP:   9.024 DSP della VU47P (RIPORTATO, pagina AMD Virtex UltraScale+ HBM): si controlla solo che non leghi.
I due numeri (800 / 960) sono quelli di N4. LUT della corsia = LUT1-6 + INV + 8 per ogni RAM64M8 e RAM32M16 (un
RAM64M8 e un RAM32M16 occupano gli 8 LUT di una SLICEM) + SRL16E (un LUT), dalle statistiche di Yosys (`risultati/sintesi-*.stat`).
Fuori dal Verilog, STIMATO:
  - 8 memorie di programma: 1 URAM288 (4K × 72) per posto = 8 URAM (PIANO passo 3);
  - incrocio arrivi: 8 porte, ognuna sceglie fra n core che mandano un campo da 25 bit (valido, indirizzo 8 nel banco,
    dato 16: all'arrivo C = 0): 8 × 25 × ceil((n - 1) / 3) LUT6 (albero di mux 4:1, un LUT6 per mux 4:1);
  - incrocio partenze: ogni core che riceve sceglie fra 8 posti e la sua porta del toro un campo da 28 bit (valido,
    rd 11, dato 16): 28 × ceil(8 / 3) LUT6 a core (revisione del giro 2: prima 26 bit per tutti e due).
  piano B (g4_*): due gruppi da 4, cioè due volte le celle della sintesi di un gruppo, stessi incroci (8 porte
    d'arrivo in tutto, 8 posti fra cui scegliere); il SEND fra i due gruppi non è contato (pochi LUT, STIMATO);
  n = core misurati al passo 1 (`porte-*.json`: core_che_mandano, partenze.core_destinazione), e 256 (il massimo di k).
Secondo conto, indipendente, in awk dentro `costo.sh`.

Uso: python costo.py   (scrive risultati/costo.txt)
"""
import glob
import json
import math
import os
import re

QUI = os.path.dirname(os.path.abspath(__file__))
RIS = os.path.join(QUI, 'risultati')
LUT_TOT, L_CORE, R_CORE, URAM_PROG = 1303640, 1085, 24576, 8
MB = 36.7 * 2**20


def celle(f):
    t = open(f).read()
    return {m.group(2): int(m.group(1)) for m in re.finditer(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', t, re.M)}


def lut(c):
    return (sum(n for k, n in c.items() if k.startswith('LUT')) + c.get('INV', 0) + c.get('SRL16E', 0) +
            8 * (c.get('RAM64M8', 0) + c.get('RAM32M16', 0)))


def bit_lutram(c):
    return 512 * (c.get('RAM64M8', 0) + c.get('RAM32M16', 0)) + 64 * c.get('SRL16E', 0)


def core(l, u, r):
    uram = (math.floor((800 - u) / 1.5), math.floor((960 - u) / 1.5))
    bram = (1680 // 4, 2016 // 4)
    lu = (math.floor((LUT_TOT * 800 / 960 - l) / L_CORE), math.floor((LUT_TOT - l) / L_CORE))
    lr = (math.floor((MB * 800 / 960 - r) / R_CORE), math.floor((MB - r) / R_CORE))
    return tuple(min(x) for x in zip(uram, bram, lu, lr)), uram, bram, lu, lr


def incroci(n):
    return 8 * 25 * math.ceil((n - 1) / 3), n * 28 * math.ceil(8 / 3)


def main():
    out = []
    oggi = core(0, 0, 0)[0]
    out.append(f'oggi, senza corsia: {oggi[0]}/{oggi[1]} core per FPGA')
    ns = {}
    for f in sorted(glob.glob(os.path.join(RIS, 'porte-*.json'))):
        d = json.load(open(f))
        for x in d['fpga']:
            ns[f"{d['corsa']} FPGA {x['fpga']}"] = (x['core_che_mandano'], x['partenze']['core_destinazione'])
    nmax_m = max(max(v) for v in ns.values())
    for nome, (nm, nd) in sorted(ns.items()):
        out.append(f'  {nome}: core che mandano {nm}, core che ricevono {nd}')
    for f in sorted(glob.glob(os.path.join(RIS, 'sintesi-*.stat'))):
        v = os.path.basename(f)[8:-5]
        c = celle(f)
        g = 2 if v.startswith('g4') else 1            # piano B: due gruppi da 4 = due volte la sintesi di un gruppo
        c = {kk: g * nn for kk, nn in c.items()}
        l0 = lut(c)
        for n_m, n_d, chi in ((nmax_m, nmax_m, f'misurato più grande ({nmax_m})'), (256, 256, 'k = 256')):
            ia, ip = incroci(n_m)[0], incroci(n_d)[1]
            l = l0 + ia + ip
            r = bit_lutram(c)
            tot, uram, bram, lu, lr = core(l, URAM_PROG, r)
            out.append(f'{v}{" ×2 (due gruppi)" if g == 2 else ""} | incroci con n = {chi}: LUT corsia {l0} + arrivi {ia} + partenze {ip} = {l}; '
                       f'FF {c.get("FDRE", 0)}; DSP {c.get("DSP48E2", 0)}; RAM64M8 {c.get("RAM64M8", 0)}; '
                       f'RAM32M16 {c.get("RAM32M16", 0)}; URAM {URAM_PROG} | tetti URAM {uram[0]}/{uram[1]} BRAM '
                       f'{bram[0]}/{bram[1]} LUT {lu[0]}/{lu[1]} LUTRAM {lr[0]}/{lr[1]} ({r} bit) | core per FPGA {tot[0]}/{tot[1]}, costo '
                       f'{oggi[0] - tot[0]}/{oggi[1] - tot[1]} core; se i LUT legassero: {l / L_CORE:.1f} core')
    out.append('DSP: la corsia ne usa al più %d dei 9.024 della VU47P (RIPORTATO); i core normali di N4 non ne contano: '
               'non legano finché un core normale ne usa al più %d' % (max(celle(f).get('DSP48E2', 0) for f in
               glob.glob(os.path.join(RIS, 'sintesi-*.stat'))), (9024 - 8) // oggi[1]))
    testo = '\n'.join(out)
    print(testo)
    open(os.path.join(RIS, 'costo.txt'), 'w').write(testo + '\n')


if __name__ == '__main__':
    main()
