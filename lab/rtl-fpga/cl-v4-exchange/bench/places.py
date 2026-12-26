"""A queue of 256 places takes 256 values, and 257 stop with a message: in the loader and in the circuit.   places.py [--loader-limit 512]
12 cores send about 270 words each, one per cycle, and the collection takes one word per cycle: how many are sent decides how many are in the queue.
--loader-limit, the fault: a loader that still believes in 512 places. It accepts the program with 257, and the test must fail."""
import argparse
import sys

import core_alone as A

prove4, rtl4, C4 = A.prove4, A.rtl4, A.prove4.carica4
CONF, SHORT, LONG, PLENTY = prove4.CONF[3], A.SHORT, A.LONG, 1024


def crowd(n, more):
    """every core sends `n` words, core 0 `more` others, a value for each place that changes at every Vcycle; every core has a lot of its own, so each step of the collection takes one word"""
    many = [n + more, *[n] * 11]
    x = {(0, c): [*((q, 'XSEND', dict(slot=1000 * c + q, a=100 + q)) for q in range(m)), *((m + q, 'ADD', dict(rd=100 + q, a=100 + q, b=600 + q)) for q in range(m))] for c, m in enumerate(many)}
    lots = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1000 * c + q, uscita=[f'o{c}', q]) for q in range(m)]) for c, m in enumerate(many)]
    doc, istr = prove4.a_mano(CONF, x, lots, vcpl=4000, uscite={f'o{c}': dict(w=16 * m, parole=[[0, c, 100 + q] for q in range(m)]) for c, m in enumerate(many)})
    for k in doc['core']:
        k['init'] = [[600 + q, 1000 * k['core'] + 7 * q + 1] for q in range(many[k['core']])]
    return doc, istr


def loader(program, places):
    return C4.Caricatore(*program, dict(prove4.limiti(CONF), XF=places))


def machine(program, places, forced=False):
    """a circuit with `places`; `forced`: loaded even if the program needs more"""
    car = loader(program, PLENTY)
    car.lim['XF'] = places
    if forced:
        car.picco = {0: 0}
    return rtl4.Macchina(car, 1, DP=CONF['DP'])


def run(m):
    """(most values that were in a queue of the circuit, what went wrong or None)"""
    wrong = None
    try:
        m.corsa(3)
        m.svuota()
        m.confronta_n1()
    except rtl4.DifferenzaRTL as e:
        wrong = str(e)
    return m.riempimento_max(), wrong


def refused(what, text, f):
    try:
        f()
    except C4.NonAdatto as e:
        assert text in str(e), f'{what}: {e}'
        return
    raise AssertionError(f'{what}: not refused')


def test(limit):
    A.use('model')
    needs = {}                                                       # places that the loader wants: the program
    for n in range(270, 300):
        for more in range(4):
            p = crowd(n, more)
            needs.setdefault(loader(p, PLENTY).picco[0], p)
    fits, over = needs[SHORT], needs[SHORT + 1]
    for p, places in ((fits, SHORT), (over, SHORT + 1)):
        assert A.most_in_queue(*p, 8, 1) == places, f'{places} values for the loader, {A.most_in_queue(*p, 8, 1)} counted apart'
    m = machine(fits, SHORT)
    loader(fits, limit).controlla_misure(lambda a: m.leggi_host(0, a))
    inside, wrong = run(m)
    assert not wrong, f'the program that the loader accepts with {SHORT} places: {wrong}'
    print(f'{SHORT} places needed: accepted, {inside} seen in the queue, every value right')
    refused(f'{SHORT + 1} places needed, a loader with {SHORT}', 'in una coda degli XSEND', lambda: loader(over, limit))
    m = machine(fits, SHORT)
    refused(f'{SHORT + 1} places needed, a loader with {LONG} and a circuit with {SHORT}', f'XF = {SHORT}', lambda: loader(over, LONG).controlla_misure(lambda a: m.leggi_host(0, a)))
    print(f'{SHORT + 1} places needed: refused by a loader with {SHORT}, and by one with {LONG} when it reads the size of the circuit')
    # the circuit, whatever the loader thinks: the same programs with as many places as they want, to know what they put in the queue
    held = {}
    for places in sorted(needs):
        if SHORT <= places <= SHORT + 12 and not {SHORT, SHORT + 1} <= {*held}:
            inside, wrong = run(machine(needs[places], PLENTY))
            assert not wrong and places - C4.MARGINE_CODA - 1 <= inside <= places, f'{places} for the loader, {inside} in the circuit, {wrong}'
            held.setdefault(inside, needs[places])
    inside, wrong = run(machine(held[SHORT], SHORT, True))
    assert inside == SHORT and not wrong, f'{SHORT} values in the queue: {inside} seen, {wrong}'
    _inside, wrong = run(machine(held[SHORT + 1], SHORT, True))
    assert wrong and 'errore acceso' in wrong, f'{SHORT + 1} values in a queue of {SHORT}: the circuit says {wrong}'
    print(f'the circuit: {SHORT} values really in the queue and every value right; {SHORT + 1}: "{wrong.splitlines()[0]}"')


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--loader-limit', type=int, default=SHORT)
    a = a.parse_args()
    try:
        test(a.loader_limit)
    except AssertionError as e:
        sys.exit(f'WRONG: {e}')
