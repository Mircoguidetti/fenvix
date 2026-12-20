"""Controllo di prova_strette.py --larghe: per ogni forma larga (risultato o operando oltre 64 bit) di mul/div/mod,
shrs e confronti con segno, un errore messo apposta nel codice generato (solo in memoria: l'operazione larga è scritta
come un'altra, o shrs senza spostamento, `GeneratorePezzi.op` del giro 4 usato da genera_strette) deve essere scoperto dal confronto con
l'interprete. Per ogni mutante: in quanti semi su N la prova trova differenze.
Uso: python3 -I mutanti_larghe.py [SEMI]    (predefinito 3 semi da 700, 3 tile, pezzi da 7 nodi)"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera_strette as GS  # noqa: E402
import prova_strette as P  # noqa: E402

OP = GS.G4.GeneratorePezzi.op
# (operazione larga, operazione scritta al suo posto, solo le forme fino a 127 bit o solo da 128 bit in su)
MUTANTI = [('mul', 'add', 'fino127'), ('divu', 'modu', 'fino127'), ('divs', 'mods', 'fino127'),
           ('modu', 'divu', 'fino127'), ('mods', 'divs', 'fino127'), ('slt', 'sgt', 'fino127'),
           ('sle', 'sge', 'fino127'), ('sgt', 'slt', 'fino127'), ('sge', 'sle', 'fino127'),
           ('shrs', 'senza spostamento', 'fino127'), ('shrs', 'senza spostamento', 'da128')]
# 'senza spostamento': lo spostamento non è fatto (al posto del nodo `and a a`, cioè il valore spostato così com'è); shru con
# quantità larga non è nel giro 4, quindi non si può usare come sostituto


def mutante(da, a, quali, conta):
    def op(self, i, nome, w, args, interi):
        m = max([w] + [self.f.larghezze[x] for x in args]) if nome == da else 0
        if m > 64 and (m < 128) == (quali == 'fino127'):
            conta[0] += 1
            nome, args = (a, args) if a != 'senza spostamento' else ('and', [args[0], args[0]])
        return OP(self, i, nome, w, args, interi)
    return op


def main():
    semi = int(sys.argv[1]) if len(sys.argv) > 1 else 3
    P.attiva_larghe()
    tutti = True
    for da, a, quali in MUTANTI:
        conta, scoperti = [0], 0
        GS.G4.GeneratorePezzi.op = mutante(da, a, quali, conta)
        try:
            for s in range(700, 700 + semi):
                diversi, n, _info = P.prova(s, 3, 7, cartella=f'/tmp/mutanti_larghe/{da}_{quali}_s{s}')
                scoperti += bool(diversi)
        finally:
            GS.G4.GeneratorePezzi.op = OP
        tutti &= scoperti == semi
        print(f'{da} largo ({quali}) scritto come "{a}": {conta[0]} nodi cambiati, scoperto in {scoperti} semi su {semi}',
              flush=True)
    print('ESITO', 'TUTTI SCOPERTI' if tutti else 'NON TUTTI SCOPERTI')
    return 0 if tutti else 1


if __name__ == '__main__':
    sys.exit(main())
