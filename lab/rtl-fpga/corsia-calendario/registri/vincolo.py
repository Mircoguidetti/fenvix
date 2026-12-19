"""Passo 4 del piano: rifà una corsa di `rifai.sh` (stesse opzioni, solo la variante della corsia a gruppo) con il
calendario vincolato dai banchi (`calendario_vincolato.py`) al posto del calendario a lista, con `migliora` e `affina`
come nella corsa vera, e confronta il VCPL con quello senza vincoli del `.json`.

Forme:
- `gruppo`: un core della corsia con 8 posti, 16 banchi da 256 (8 degli arrivi, 8 dei posti), 8 porte d'arrivo;
- `gruppi2` (piano B): due core della corsia da 4 posti ciascuno (assegnati come la forma `separati` di
  `calendario_corsia.py`, con 2 core), ognuno con 8 banchi da 256 (4 degli arrivi, 4 dei posti) e 4 porte d'arrivo;
  un valore fra i due gruppi è un SEND con il salto fra core veloci. L'insieme dei nodi veloci è quello del modello
  del giro 4 con 8 posti, come per le altre forme.

Uso: python vincolo.py NOME [--forma gruppo|gruppi2] [--ncop 4|2] [--fpga i,j]  -> risultati/vincolo-NOME-FORMA-nNCOP.json
"""
import argparse
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, QUI)
import calendario_corsia as CC  # noqa: E402
import calendario_vincolato as CV  # noqa: E402
from porte import corse  # noqa: E402


class RegoleGruppi(CC.Regole):
    """due gruppi da 4: ogni core della corsia ha 4 posti e 4 arrivi per ciclo"""

    def posti(self, c, modo):
        return 4 if self.veloce(c) else 1

    def arrivi(self, c, modo):
        return 4 if self.veloce(c) else 1


def main():
    p = argparse.ArgumentParser()
    p.add_argument('nome')
    p.add_argument('--forma', default='gruppo', choices=('gruppo', 'gruppi2'))
    p.add_argument('--ncop', type=int, default=4, choices=(4, 2))
    p.add_argument('--fpga', default='')
    a = p.parse_args()
    chip, F, k, Lf, s, nf, opz = corse()[a.nome]
    js = json.load(open(os.path.join(QUI, '..', 'risultati', a.nome + '.json')))
    opz = list(opz)
    i = opz.index('--varianti')
    con_affina = '--affina' in opz
    CV.OPZ.ncop = a.ncop
    if a.forma == 'gruppo':
        opz[i + 1] = 'gruppo:isa'
        var = 'gruppo:isa'
    else:
        opz[i + 1] = 'separati:isa'
        var = 'separati:isa'
        nf = '2'
        CV.OPZ.posti = CV.OPZ.porte = 4
        CC.Regole = RegoleGruppi
        orig_iv = CC.insieme_veloce
        CC.insieme_veloce = lambda nodi, L, Lf_, _nf, salto: orig_iv(nodi, L, Lf_, 8, salto)
    senza = []                                           # VCPL senza vincoli (gruppo, dal .json)
    for f in js['fpga']:
        m = f['varianti']['gruppo:isa']
        senza.append(m['affinato']['vcpl'] if con_affina else m['migliorato']['vcpl'])
    scelte = {int(x) for x in a.fpga.split(',') if x} or set(range(len(senza)))
    out, stato = [], {'fpga': 0}
    orig_misura, orig_affina, orig_migliora = CC.misura_fpga, CC.affina, CC.migliora

    def misura(W, div, L, esporta, P0, aa):
        t0 = time.time()
        try:
            m = orig_misura(W, div, L, esporta, P0, aa)
            if stato['fpga'] in scelte:
                r = out[-1]
                v = m['varianti'][var]
                r['oggi_migliorato'] = m.get('oggi_migliorato', {}).get('vcpl')
                r['vcpl_oggi'] = m['vcpl_oggi']
                r['vcpl_lista'] = v['vcpl_corsia']
                r['vcpl_b1'] = v.get('migliorato', {}).get('vcpl')
                r['vcpl_b2'] = v.get('affinato', {}).get('vcpl')
                r['limite'] = v['limite']
                r['verifica_b1'] = v.get('migliorato', {}).get('verifica')
                r['verifica_b2'] = v.get('affinato', {}).get('verifica')
                r['secondi'] = round(time.time() - t0, 1)
                print(json.dumps(r), flush=True)
            return m
        finally:
            stato['fpga'] += 1

    def registra(P, R, v):
        i = stato['fpga']
        if i not in scelte:
            return
        err, regs, mancanti = CV.verifica_banchi(P, R)
        oggi = None
        out.append({'fpga': i, 'vcpl_vincolato': v, 'vcpl_senza_vincoli_json': senza[i],
                    'verifica_banchi': err, 'registri_per_banco': regs,
                    'registri_max_banco': max(regs.values()), 'registri_somma': sum(regs.values()),
                    'copie_mancanti': mancanti, 'oggi': oggi})

    def affina(*x, **kw):
        r = orig_affina(*x, **kw)
        registra(r[3], r[4], r[0])
        return r

    def migliora(P, R, modo, giri):
        r = orig_migliora(P, R, modo, giri)
        if not con_affina and any(R.veloce(z.core) for z in P.nodi):
            registra(P, R, r[0])
        return r
    CC.misura_fpga, CC.affina, CC.migliora = misura, affina, migliora
    CC.calendario_lista = CV.calendario_vincolato
    argv = [chip, F, k, f'/tmp/vincolo-{a.nome}.json', '--Lf', Lf, '--salto', s, '--nf', nf, '--registri'] + opz
    CC.main(argv)
    for r in out:
        assert not r['verifica_banchi'], r['verifica_banchi']
        assert not r['verifica_b1'] and not r['verifica_b2'], r
    os.makedirs(os.path.join(QUI, 'risultati'), exist_ok=True)
    json.dump({'corsa': a.nome, 'forma': a.forma, 'ncop': a.ncop, 'argv': argv, 'fpga': out},
              open(os.path.join(QUI, 'risultati', f'vincolo-{a.nome}-{a.forma}-n{a.ncop}.json'), 'w'), indent=1)


if __name__ == '__main__':
    main()
