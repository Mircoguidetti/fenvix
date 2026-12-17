"""Banda verso l'host e CPU dell'host per le copie spente del knock-out (docs/rtl-fpga/idee-fable/RISULTATI-BANDA-HOST.md).

Cosa si conta: per ogni FPGA, i bit che le copie spente mandano all'host in un secondo (gli ingressi di S, calcolati da
knockout.ingressi_di, costanti escluse) e quanti thread dell'host servono per far girare S in ritardo.
  cicli simulati al secondo per FPGA = copie × f / VCPL, copie = C // k
  banda = bit per ciclo × cicli al secondo; tre modi di impacchettare: bit stretti, ogni valore in parole da 32 bit,
  ogni valore in parole da 64 bit.
  thread dell'host = cicli al secondo / (velocità di Verilator sul Rocket grande intero / frazione di lavoro di S).
Uso: /home/claude/strumenti/venv/bin/python -I banda_host.py A.fnx A.ist.json test3-knockout.json test3-due-rocket.json OUT.json
"""
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import knockout as KO  # noqa: E402

C_PRUDENTE = 266                 # core per FPGA, Rocket grande, caso prudente (PROGETTO-fase2.md T1, STIMATO)
F_MHZ = (250, 375, 500)          # clock del motore (PIANO-v3, PROGETTO-fase2: 250-500 MHz, STIMATO)
PCIE_GBS = 8 * 16e9 * 128 / 130 / 8 / 1e9   # PCIe 4.0 x8 (shell F2, RIPORTATO), un verso, senza intestazioni: 15,75
PCIM_GBS = 512 / 8 * 250e6 / 1e9            # bus PCIM 512 bit a 250 MHz (shell F2, RIPORTATO): 16,0
VERILATOR_HZ = 170e3             # Verilator, Rocket grande intero, un thread, questa macchina (fase2/NUMERI.md, MISURATO)
VCPU_PER_FPGA = 24               # f2.6xlarge: 1 FPGA, 24 vCPU (pagina AWS F2, RIPORTATO)


def parole(larghezze, w):
    return sum(-(-x // w) * w for x in larghezze)


def main():
    A, MA, J, D, OUT = sys.argv[1:6]
    f = KO.fnx.leggi_testo(open(A).read())
    m = json.load(open(MA))
    r = json.load(open(J))
    d = json.load(open(D))
    S = set(r['AB']['spente_alte'])
    fuori, bit = KO.ingressi_di(f, m, S)
    assert bit == r['AB_misura']['ingressi_host_bit_per_ciclo'], (bit, r['AB_misura']['ingressi_host_bit_per_ciclo'])
    lar = sorted(f.larghezza(v) for v in fuori)
    pacchi = {'stretti': bit, 'parole32': parole(lar, 32), 'parole64': parole(lar, 64)}
    # frazione di lavoro di S: istruzioni tolte dal knock-out a k = 16 (stesso k per tutti e due), STIMATO
    ii, isp = d['M1']['intero']['16']['istruzioni'], d['M1']['spento']['16']['istruzioni']
    frazione_s = (ii - isp) / ii
    hz_s = VERILATOR_HZ / frazione_s
    out = {'valori': len(lar), 'larghezze': {str(x): lar.count(x) for x in sorted(set(lar))}, 'bit_per_ciclo': pacchi,
           'frazione_lavoro_S': frazione_s, 'verilator_solo_S_hz': hz_s, 'pcie_GBs': PCIE_GBS, 'pcim_GBs': PCIM_GBS,
           'casi': []}
    for k, x in sorted(d['M1']['spento'].items(), key=lambda t: int(t[0])):
        if not x['sta'] or int(k) > 16:
            continue
        copie = C_PRUDENTE // int(k)
        for fm in F_MHZ:
            cicli = copie * fm * 1e6 / x['vcpl']
            caso = {'k': int(k), 'copie': copie, 'vcpl': x['vcpl'], 'f_MHz': fm, 'cicli_al_secondo_FPGA': cicli,
                    'thread_host': cicli / hz_s}
            for nome, b in pacchi.items():
                caso[f'GBs_{nome}'] = b * cicli / 8 / 1e9
                caso[f'quota_pcie_{nome}'] = b * cicli / 8 / 1e9 / PCIE_GBS
            out['casi'].append(caso)
    json.dump(out, open(OUT, 'w'), indent=1, sort_keys=True)
    print(f"valori {len(lar)}, bit per ciclo: {pacchi}; frazione di S {frazione_s:.4f}; Verilator solo S {hz_s:.0f} Hz")
    print(f"PCIe 4.0 x8 {PCIE_GBS:.2f} GB/s, PCIM {PCIM_GBS:.2f} GB/s, vCPU per FPGA {VCPU_PER_FPGA}")
    print('k copie VCPL MHz | cicli/s FPGA | GB/s stretti, 32, 64 | quota PCIe stretti, 64 | thread host')
    for c in out['casi']:
        print(f"{c['k']:2d} {c['copie']:3d} {c['vcpl']} {c['f_MHz']} | {c['cicli_al_secondo_FPGA'] / 1e6:6.3f} M | "
              f"{c['GBs_stretti']:.3f} {c['GBs_parole32']:.3f} {c['GBs_parole64']:.3f} | "
              f"{c['quota_pcie_stretti']:.3f} {c['quota_pcie_parole64']:.3f} | {c['thread_host']:.2f}")


if __name__ == '__main__':
    main()
