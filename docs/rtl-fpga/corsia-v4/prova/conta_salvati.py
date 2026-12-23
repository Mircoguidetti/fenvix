"""Conta quanto usano la corsia i due calendari di lr10 salvati (i numeri in testa a ../CORSIA-v4.md). Non ricalcola nessun calendario.
Uso: python3 -B conta_salvati.py [file.pkl ...]     I file stanno fuori dal repo, nei file del progetto: corsia-lr10/salvati/.
Sono quelli della ricerca vecchia (`../../corsia-lr10/RISULTATI.md`): VCPL 2.027 e 2.541, non 1.578 e 2.194.
"""
import collections
import pickle
import sys

SALVATI = [f'/mnt/project-files/corsia-lr10/salvati/p{f}-k315-N4-s1.pkl' for f in (5, 6)]


class SoloDati(pickle.Unpickler):
    def find_class(self, modulo, nome):
        raise pickle.UnpicklingError(f'{modulo}.{nome}')


def conta(percorso):
    with open(percorso, 'rb') as f:
        d = SoloDati(f).load()
    base, nodi = d['NX'] * d['NY'], d['nodi']
    # nodo: (tipo, da, a, _, valore, ciclo di emissione)
    qui = lambda *tipi: [z for z in nodi if z[0] in tipi and z[1] == base]
    arrivi = lambda tipo: {z[4] for z in nodi if z[0] == tipo and z[2] == base}
    stato, calcolati = {z[4] for z in qui('scrivi')} | arrivi('copia'), qui('op')
    valori = {v for c, v in d['banco'] if c == base}
    cicli = collections.defaultdict(list)
    for i, z in enumerate(nodi):
        if z[1] == base:
            cicli[d['posto'][i]].append(z[5])
    parole = 0
    for t in cicli.values():                              # una parola per istruzione, più un NOP per ogni buco
        t.sort()
        parole = max(parole, len(t) + sum(b > a + 1 for a, b in zip([-1] + t, t)))
    return {'VCPL': d['vcpl'], 'istruzioni': len(calcolati), 'costanti e valori da fuori': len(valori) - len(calcolati) - len(stato) - len(arrivi('invio') - stato),
            'parole di stato': len(qui('scrivi')), 'parole del posto più lungo': parole, 'XSEND': len(qui('xinvio')),
            'SEND da corsia a corsia': sum(z[2] == base for z in qui('invio', 'copia'))}


if __name__ == '__main__':
    for p in sys.argv[1:] or SALVATI:
        print(p.split('/')[-1], conta(p))
