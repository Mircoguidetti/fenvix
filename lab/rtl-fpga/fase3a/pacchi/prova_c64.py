"""Prove 2 e 5 dell'opzione pacchi sul 64 core (PIANO-PACCHI.md): una compilazione per chiamata, per la memoria.

  - prova 2: impacchetta(f) con i valori di difetto dà il FNX-IR di A2 (sha256 a451a2f9bd10dbab...);
  - prova 5: compila_fpga_pacchi(f, 8, k=K, pacchi=True) deve ridare la compilazione MISURATA di A2 (a) a0
    (risultati/a2-misura/A2-k<K>-a-a0.txt): VCPL della macchina e per FPGA, km1, parole scambiate, matrice 8 x 8
    delle parole, istruzioni per FPGA, registri nuovi; e il FNX-IR impacchettato per FPGA deve essere quello di A2.
Uso: /home/claude/strumenti/venv/bin/python -I prova_c64.py FNX K --a2 A2-k<K>-a-a0.txt --uscita FILE
Esce con 0 se tutto è uguale, con 1 se no.
"""
import argparse
import hashlib
import resource
import sys
import time
import os

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import compila_pacchi as CP  # noqa: E402

SHA_A2 = 'a451a2f9bd10dbab'


def leggi_a2(nome):
    v = {}
    for l in open(nome):
        k, _s, resto = l.rstrip('\n').partition(' ')
        v[k] = resto
    return v


def main():
    p = argparse.ArgumentParser()
    p.add_argument('fnx')
    p.add_argument('k', type=int)
    p.add_argument('--a2', required=True)
    p.add_argument('--uscita', required=True)
    x = p.parse_args()
    t0 = time.time()
    f = CP.fnx.leggi_testo(open(x.fnx).read())
    righe, ok = [], True

    def scrivi(chiave, valore, atteso=None):
        nonlocal ok
        if atteso is not None and str(valore) != str(atteso):
            ok = False
            righe.append(f'{chiave} {valore}   DIVERSO, A2 misurata: {atteso}')
        else:
            righe.append(f'{chiave} {valore}' + ('   uguale' if atteso is not None else ''))
    sha0 = hashlib.sha256(CP.IP.impacchetta(f)[0].testo().encode()).hexdigest()
    scrivi('sha_impacchetta_difetto', sha0[:16], SHA_A2)
    doc, prog, info = CP.compila_fpga_pacchi(f, 8, k=x.k, pacchi=True)
    pc = info['pacchi']
    h = CP.IP.impacchetta(f, dove={c: pc['fpga_nome'][c] for c in pc['mappa']}, escludi=frozenset(pc['lasciati']),
                          ignora=frozenset(pc['bus_ignorati']))[0]
    scrivi('sha_impacchetta_per_fpga', hashlib.sha256(h.testo().encode()).hexdigest()[:16], SHA_A2)
    a2 = leggi_a2(x.a2)
    scrivi('k', info['k'], a2['k'])
    scrivi('vcpl', info['vcpl'], a2['vcpl'])
    scrivi('vcpl_fpga', ' '.join(map(str, info['vcpl_fpga'])), a2['vcpl_fpga'])
    scrivi('km1', float(info['km1']), a2['km1'])
    scrivi('parole_scambiate', info['parole_scambiate'], a2['parole_scambiate'])
    scrivi('registri_nuovi', len({v[0] for v in pc['mappa'].values()}), a2['registri_nuovi'])
    scrivi('istruzioni_fpga', ' '.join(str(sum(n for (q, _c), n in info['istruzioni'].items() if q == r))
                                       for r in range(8)), a2['istruzioni_fpga'])
    for o in range(8):
        scrivi(f'coppie_da_{o}', ' '.join(str(info['coppie'].get((o, q), 0)) for q in range(8)), a2[f'coppie_da_{o}'])
    scrivi('contatori_impacchettati', len(pc['mappa']))
    scrivi('lasciati', len(pc['lasciati']))
    scrivi('nell_indirizzo', len(pc['nell_indirizzo']))
    scrivi('non_accettati', len(pc['non_accettati']))
    scrivi('bus_ignorati', len(pc['bus_ignorati']))
    scrivi('fpga_pacchi', ' '.join(f'{q}:{sum(1 for v in pc["fpga_pacco"].values() if v == q)}' for q in range(8)))
    scrivi('secondi', round(time.time() - t0))
    scrivi('picco_mib', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)
    righe.append('PROVA C64: ' + ('UGUALE ad A2 (a) a0' if ok else 'DIVERSA'))
    open(x.uscita, 'w').write('\n'.join(righe) + '\n')
    print('\n'.join(righe))
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
