"""Quota dei bit-ciclo confrontati in modo stretto (P1) nelle prove della fase 1, letta dai file dei risultati.

Conta: bit-ciclo stretti / (stretti + dipendenti da X), dalla riga "bit-ciclo confrontati in modo stretto" che
banco/confronto.py scrive una volta per prova.
Primo modo: espressione regolare e divisione in virgola mobile. Secondo modo, scritto a parte: la stessa riga letta
spezzando il testo su ':' e ',' e quota con frazioni esatte. I due modi partono dallo stesso file dei risultati: non
esiste un'altra fonte di quei due conteggi, quindi il secondo modo controlla la lettura e il calcolo, non la prova.
Uso: python3 copertura_stretta.py [file di uscita]   (uscita 1 se un file manca, ha 0 o più righe, o i modi differiscono)
"""
import pathlib
import re
import subprocess
import sys
from fractions import Fraction

R = pathlib.Path(__file__).parent / 'risultati'
PROVE = ['picorv32-fine-firmware', 'rocket-piccolo-programma', 'rocket-grande-programma', 'rocket-64core-300cicli']
INIZIO = 'bit-ciclo confrontati in modo stretto:'


def primo_modo(riga):
    m = re.fullmatch(r'bit-ciclo confrontati in modo stretto: (\d+), dipendenti da X \(liberi, P1\): (\d+)', riga)
    if not m:
        raise SystemExit(f'riga non riconosciuta: {riga!r}')
    s, x = int(m.group(1)), int(m.group(2))
    return s, x, 100.0 * s / (s + x)


def secondo_modo(riga):
    parti = riga.split(':')
    s = int(parti[1].split(',')[0].strip())
    x = int(parti[2].strip())
    return s, x, Fraction(100 * s, s + x)


def main():
    commit = subprocess.run(['git', '-C', str(R), 'rev-parse', '--short', 'HEAD'],
                            capture_output=True, text=True).stdout.strip() or 'sconosciuto'
    righe_uscita = [f'# copertura_stretta.py, commit {commit}']
    for nome in PROVE:
        f = R / f'{nome}.txt'
        if not f.exists():
            raise SystemExit(f'manca {f}')
        righe = [r for r in f.read_text().splitlines() if r.startswith(INIZIO)]
        if len(righe) != 1:
            raise SystemExit(f'{f}: attesa 1 riga "{INIZIO}", trovate {len(righe)}')
        s1, x1, q1 = primo_modo(righe[0])
        s2, x2, q2 = secondo_modo(righe[0])
        if (s1, x1) != (s2, x2) or abs(q1 - float(q2)) > 1e-9:
            raise SystemExit(f'{nome}: i due modi differiscono ({s1},{x1},{q1}) contro ({s2},{x2},{float(q2)})')
        righe_uscita.append(f'{nome}: stretti {s1}, liberi {x1}, quota stretta {q1:.2f}%')
    testo = '\n'.join(righe_uscita) + '\n'
    print(testo, end='')
    if len(sys.argv) > 1:
        pathlib.Path(sys.argv[1]).write_text(testo)


if __name__ == '__main__':
    main()
