#!/usr/bin/env python3
"""Frequenza della corsia dalla corsa di Vivado su AWS del 21/12 (risultati/riassunto-aws-20261221.txt).

Cosa conta: per ogni corsa il WNS dopo il piazzamento e lo sbroglio (MISURATO, Vivado 2025.2, xcvu47p-2), e la
frequenza massima STIMATA come 1000 / (periodo - WNS) MHz. Secondo modo indipendente per la forma a 8 posti Lf 2: la
stessa stima dalla corsa a 3,2 ns (sbroglio diverso, stesso Verilog). Poi il tempo per Vcycle = VCPL / frequenza,
con il VCPL dei calendari (Lf 2 e Lf 4) letto dai .json di ../../risultati, per vedere quale forma è più veloce.
Obiettivo: 250 MHz (4,0 ns), la frequenza del piano (PIANO-v3).
"""
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RIS = os.path.join(QUI, '..', '..', 'risultati')


def leggi(nome):
    corse = {}
    for r in open(nome):
        p = r.strip().split('|')
        if len(p) >= 4 and p[1] == 'corsa_inizio':
            corse[p[2]] = {'periodo': float(p[3])}
        if len(p) >= 4 and p[1] == 'totali_tempi':
            d = dict(x.split('=') for x in p[3:])
            corse[p[2]].update({k: float(v) for k, v in d.items()})
        if len(p) >= 4 and p[1] == 'corsa_uscita':
            corse[p[2]]['uscita'] = p[3]
    return corse


def main():
    nome = sys.argv[1] if len(sys.argv) > 1 else os.path.join(QUI, 'risultati', 'riassunto-aws-20261221.txt')
    corse = leggi(nome)
    print('corsa periodo_ns WNS_ns WHS_ns regge_al_periodo fmax_MHz(STIMATO)')
    fmax = {}
    for c, v in corse.items():
        f = 1000.0 / (v['periodo'] - v['WNS'])
        fmax[c] = f
        print(c, v['periodo'], v['WNS'], v['WHS'], 'sì' if v['WNS'] >= 0 and v['WHS'] >= 0 else 'no', round(f, 1))
    a, b = fmax['g8_n4_l2_p4.0'], fmax['g8_n4_l2_p3.2']
    print('secondo modo, 8 posti Lf 2: %.1f MHz (da 4,0 ns) contro %.1f MHz (da 3,2 ns), differenza %.1f%%'
          % (a, b, 100 * abs(a - b) / a))
    f2 = min(250.0, a)          # Lf 2: la corsia limita sotto 250
    f4 = min(250.0, fmax['g8_n4_l4_p4.0'])  # Lf 4: il chip resta a 250, il tetto del piano
    print('frequenza usata: Lf 2 %.1f MHz, Lf 4 %.1f MHz; Lf 4 conviene se il suo VCPL è meno di %.3f volte quello di Lf 2'
          % (f2, f4, f4 / f2))
    print('chip VCPL_Lf2 VCPL_Lf4 rapporto us_Lf2 us_Lf4 piu_veloce (calendario senza vincoli, .json di ../../risultati)')
    for c in ['sr1_k64', 'br1_k128', 'br6_k256']:
        v = []
        for lf in ['Lf2_s2', 'Lf4_s4']:
            m = json.load(open(os.path.join(RIS, '%s_%s.json' % (c, lf))))['fpga'][0]['varianti']['gruppo:isa']
            v.append(m['affinato']['vcpl'] if 'affinato' in m else m['migliorato']['vcpl'])
        t2, t4 = v[0] / f2, v[1] / f4
        print(c, v[0], v[1], round(v[1] / v[0], 3), round(t2, 3), round(t4, 3), 'Lf 4' if t4 < t2 else 'Lf 2')
    print('chip VCPL_Lf2 VCPL_Lf4 rapporto us_Lf2 us_Lf4 guadagno_Lf4 (calendario CON i vincoli dei banchi, ../risultati)')
    REG = os.path.join(QUI, '..', 'risultati')
    for c in ['sr1_k64', 'br1_k128', 'br6_k256']:
        v2 = json.load(open(os.path.join(REG, 'vincolo-%s_Lf2_s2-gruppo-n4.json' % c)))['fpga'][0]['vcpl_vincolato']
        f4n = os.path.join(REG, 'vincolo-%s_Lf4_s4-gruppo-n4.json' % c)
        if os.path.exists(f4n):
            v4 = json.load(open(f4n))['fpga'][0]['vcpl_vincolato']
        else:  # Rocket piccolo: il calendario vincolato Lf 4 rigiocato da capo (prova_da_capo.py)
            r = open(os.path.join(REG, 'da-capo-%s_Lf4_s4.txt' % c)).readline()
            v4 = int(r.split('VCPL ')[1].split(',')[0])
        t2, t4 = v2 / f2, v4 / f4
        print(c, v2, v4, round(v4 / v2, 3), round(t2, 3), round(t4, 3), '%+.1f%%' % (100 * (t2 / t4 - 1)))
        b = fmax['g8_n4_l2_p3.2']   # seconda stima della frequenza di Lf 2 (corsa a 3,2 ns)
        g = json.load(open(os.path.join(REG, 'vincolo-%s_Lf2_s2-gruppi2-n4.json' % c)))['fpga'][0]['vcpl_vincolato']
        tg = g / 250.0              # due gruppi da 4 con Lf 2: un gruppo da 4 regge a 4,0 ns
        print('   Lf 4 contro Lf 2 a %.1f MHz: %+.1f%%; due gruppi da 4 (Lf 2, 250 MHz): VCPL %d, %.3f us, Lf 4 %+.1f%%'
              % (b, 100 * ((v2 / b) / t4 - 1), g, tg, 100 * (tg / t4 - 1)))


if __name__ == '__main__':
    main()
