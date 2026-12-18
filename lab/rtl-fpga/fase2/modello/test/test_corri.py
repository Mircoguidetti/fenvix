"""Prove di `corri` (MODELLO-CPP.md §3 punto 5, R4 e R5; revisione T4 giro 1).

1. Lo sha256 che `corri` scrive a ogni ciclo è uguale a `veloce.hash_stato` sullo stato di modello_rif, per i
   programmi grezzi a caso di `test_fuzz.py` che finiscono senza errore (ingressi a caso a ogni ciclo, nomi con
   lettere accentate; in questi programmi gli ingressi stanno su registri che nessuno legge); se modello_rif si
   ferma con un errore, anche `corri` si ferma allo stesso Vcycle con lo stesso testo. In più (`ingressi_letti`) un
   ingresso di due parole che arriva nello stato, con il riporto rimesso a 0 a ogni ciclo.
2. Ingressi sbagliati: un valore che non sta nella larghezza, cifre non esadecimali, una riga illeggibile, un
   ingresso sconosciuto: `corri` esce con 1 e lo dice.
3. Un file `.fnxm` rovinato (ciclo di un'emissione dopo VCPL, posto fuori, larghezza che non sta nelle parole,
   numero negativo nella testa): `corri`
   esce con 1 senza leggere o scrivere fuori dai vettori.
Uso: python3 test/test_corri.py [N] [seme]   (dalla cartella modello/).
"""
import os
import random
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..'), os.path.join(QUI, '..', '..', 'motore')]
import esporta  # noqa: E402
import modello_rif as RIF  # noqa: E402
import prova_rocket_cpp  # noqa: E402
import test_fuzz  # noqa: E402
import veloce  # noqa: E402


def lancia(corri, d, testo, ingressi, n):
    with open(os.path.join(d, 'p.fnxm'), 'w') as f:
        f.write(testo)
    with open(os.path.join(d, 'p.ing'), 'w') as f:
        f.write(ingressi)
    r = subprocess.run([corri, os.path.join(d, 'p.fnxm'), os.path.join(d, 'p.ing'), str(n)], capture_output=True)
    r.stdout = r.stdout.decode('utf-8', 'surrogatepass')       # i nomi arrivano come byte, anche NUL e surrogati
    return r


def hash_uguali(corri, d, n, seme):
    rnd = random.Random(seme)
    conti = {'senza errore': 0, 'con errore': 0, 'rifiutati': 0}
    for i in range(n):
        doc, istr, _nreg = test_fuzz.programma(rnd)
        if 'u0' in doc['uscite']:                                  # un nome non ASCII, ordine per byte = per lettera
            doc['uscite']['é0'] = doc['uscite'].pop('u0')
        try:
            p = RIF.Programma(doc, istr, test_fuzz.TAB)
        except RIF.ErroreModello:
            conti['rifiutati'] += 1
            continue
        cicli = 4
        ingressi = [{x: rnd.randrange(1 << dd['w']) for x, dd in p.ingressi.items()} for _ in range(cicli)]
        m = RIF.Macchina(p)
        attesi, errore = [], None
        for valori in ingressi:
            try:
                m.scrivi_ingressi(valori)
                s = m.vcycle()
            except RIF.ErroreModello as e:
                errore = str(e)
                break
            attesi.append(veloce.hash_stato(p, s['uscite'], {**s['registri'], **s['memorie']}))
        righe = ''.join(f'{c} {x.encode().hex()} {v:x}\n' for c, valori in enumerate(ingressi) for x, v in valori.items())
        r = lancia(corri, d, esporta.testo(p), righe, cicli)
        fuori = r.stdout.splitlines()
        hash_c = [ln.split()[1] for ln in fuori if not ln.startswith('errore')]
        assert hash_c == attesi, f'programma {i} (seme {seme}): hash diversi\n rif {attesi}\n corri {hash_c}'
        if errore is None:
            assert r.returncode == 0, f'programma {i}: corri esce con {r.returncode}: {r.stdout[-500:]}'
            conti['senza errore'] += 1
        else:
            k = len(attesi)
            atteso = f'errore Vcycle {k}: {errore.split(": ", 1)[1]}'       # modello_rif: "Vcycle k: testo"
            assert r.returncode == 1 and fuori[-1] == atteso, f'programma {i}: {fuori[-1:]} invece di {atteso!r}'
            conti['con errore'] += 1
    return conti


def ingressi_sbagliati(corri, d):
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 8, 'W': 8, 'P': 8, 'L': 2, 'vcpl': 4,
           'core': [{'fpga': 0, 'core': 0, 'init': [[2, 5]], 'tabella': [0] * 32}],
           'ingressi': {'x': {'w': 5, 'parole': [[[0, 0, 1]]]}},
           'uscite': {'y': {'w': 5, 'parole': [[0, 0, 1]]}},
           'memorie': {'m': {'fpga': 0, 'core': 0, 'w': 16, 'profondita': 4, 'parole_per_voce': 1, 'base': 0}}}
    testo = esporta.testo(RIF.Programma(doc, {(0, 0): []}, test_fuzz.TAB))
    x = 'x'.encode().hex()
    giusti = lancia(corri, d, testo, f'0 {x} 1f\n1 {x} 001f\n', 2)
    assert giusti.returncode == 0 and len(giusti.stdout.splitlines()) == 2, giusti.stdout
    for righe, parola in ((f'0 {x} 20\n', 'non sta in 5 bit'), (f'0 {x} 0x1\n', 'non esadecimale'),
                          (f'0 {x} 1g\n', 'non esadecimale'), (f'0 {x}\n', 'illeggibile'),
                          (f'zero {x} 1\n', 'illeggibile'), (f'0 {"z".encode().hex()} 1\n', 'sconosciuto')):
        r = lancia(corri, d, testo, righe, 1)
        assert r.returncode == 1 and parola in r.stdout, (righe, r.returncode, r.stdout)
    for n in ('abc', '-5', '', '3x'):                  # numero di Vcycle non valido: exit 2, niente Vcycle
        r = lancia(corri, d, testo, f'0 {x} 1f\n', n)
        assert r.returncode == 2 and 'numero di Vcycle non valido' in r.stdout, (n, r.returncode, r.stdout)
    return testo, x


def fnxm_rovinati(corri, d, testo, x):
    righe = testo.splitlines()
    e = righe.index(next(ln for ln in righe if ln.startswith('E ')))
    p = righe.index(next(ln for ln in righe if ln.startswith('P ')))
    casi = []
    rovinato = list(righe)                                      # un'emissione al ciclo 99 con VCPL 4
    rovinato[e] = 'E 1'
    rovinato.insert(e + 1, '99 0 0 ' + ' '.join(['0'] * 13) + ' -')
    casi.append(rovinato)
    rovinato = list(righe)                                      # un posto in un core che non c'è
    i = rovinato.index(next(ln for ln in rovinato if ln.startswith('OUT ')))
    rovinato[i + 1] = rovinato[i + 1].rsplit(' ', 2)[0] + ' 5 1'
    casi.append(rovinato)
    rovinato = list(righe)                                      # un'uscita di 40 bit su una parola
    campi = rovinato[i + 1].split(' ')
    campi[1] = '40'
    rovinato[i + 1] = ' '.join(campi)
    casi.append(rovinato)
    rovinato = list(righe)                                      # W = 2^32 + 8: non si tronca a 8
    rovinato[p] = 'P 1 1 1 8 4294967304 8 2 4'
    casi.append(rovinato)
    rovinato = list(righe)                                      # R negativo nella testa
    rovinato[p] = 'P 1 1 1 -3 8 8 2 4'
    casi.append(rovinato)
    rovinato = list(righe)                                      # NX·NY = 4.096 core per FPGA
    rovinato[p] = 'P 1 64 64 8 8 8 2 4'
    casi.append(rovinato)
    c = righe.index(next(ln for ln in righe if ln.startswith('CORE '))) + 1
    m = righe.index(next(ln for ln in righe if ln.startswith('MEM '))) + 1
    for cambia in (lambda ln: '5 ' + ln.split(' ', 1)[1],                        # core nella FPGA 5 con F = 1
                   lambda ln: ln.rsplit(' ', 1)[0] + ' 65541',                    # valore iniziale oltre 16 bit
                   lambda ln: ' '.join(ln.split(' ')[:2] + ['70000'] + ln.split(' ')[3:])):   # voce di tabella
        rovinato = list(righe)
        rovinato[c] = cambia(righe[c])
        casi.append(rovinato)
    nome = righe[m].split(' ')[0]
    rovinato = list(righe)                                      # memoria di profondità 0
    rovinato[m] = f'{nome} 0 16 0 1 0'
    casi.append(rovinato)
    rovinato = list(righe)                                      # memoria di 4.097 parole per voce (W = 32.768)
    rovinato[p] = 'P 1 1 1 8 32768 8 2 4'
    rovinato[m] = f'{nome} 0 65537 1 4097 0'
    casi.append(rovinato)
    rovinato = list(righe)                                      # P oltre un int: P non è usato, si carica
    rovinato[p] = 'P 1 1 1 8 8 4294967304 2 4'
    r = lancia(corri, d, '\n'.join(rovinato) + '\n', f'0 {x} 1\n', 1)
    assert r.returncode == 0, r.stdout
    for rovinato in casi:
        r = lancia(corri, d, '\n'.join(rovinato) + '\n', f'0 {x} 1\n', 1)
        assert r.returncode == 1 and 'fuori dai limiti' in r.stdout, (r.returncode, r.stdout, r.stderr[-300:])
    return len(casi)


def nomi_strani(corri, d):
    """un'uscita con NUL, surrogato o lettere accentate e un bit sopra la larghezza: corri dà il testo intero di
    modello_rif (revisione T4 giro 2)"""
    for nome in ('a\x00b', 'x\ud800', 'é ä'):
        doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 8, 'W': 8, 'P': 8, 'L': 2, 'vcpl': 4,
               'core': [{'fpga': 0, 'core': 0, 'init': [[1, 3]], 'tabella': [0] * 32}],
               'uscite': {nome: {'w': 1, 'parole': [[0, 0, 1]]}}}
        p = RIF.Programma(doc, {(0, 0): []}, test_fuzz.TAB)
        try:
            RIF.Macchina(p).vcycle()
            raise AssertionError('modello_rif doveva fermarsi')
        except RIF.ErroreModello as e:
            atteso = 'errore ' + str(e)
        r = lancia(corri, d, esporta.testo(p), '', 1)
        assert r.returncode == 1 and r.stdout.splitlines()[-1] == atteso, (r.stdout, atteso)


def nomi_doppi(corri, d):
    """un registro e una memoria con lo stesso nome: corri si ferma come veloce.forma_stato (revisione T4 giro 3)"""
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 8, 'W': 8, 'P': 8, 'L': 2, 'vcpl': 4,
           'core': [{'fpga': 0, 'core': 0, 'init': [], 'tabella': [0] * 32}],
           'registri': {'x': {'w': 16, 'padrone': [[0, 0, 1]]}},
           'memorie': {'x': {'fpga': 0, 'core': 0, 'w': 16, 'profondita': 8, 'parole_per_voce': 1, 'base': 0}}}
    p = RIF.Programma(doc, {(0, 0): []}, test_fuzz.TAB)
    try:
        veloce.forma_stato(p, {}, {})
        raise AssertionError('forma_stato doveva fermarsi')
    except ValueError:
        pass
    r = lancia(corri, d, esporta.testo(p), '', 1)
    assert r.returncode == 1 and 'sia da un registro sia da una memoria: x' in r.stdout, r.stdout


def ingressi_letti(corri, d, seme):
    """ingressi che arrivano nello stato (revisione T4 giro 4): un ingresso di 20 bit su due parole, sommato a se
    stesso parola per parola, e il riporto del suo registro letto con GETC dopo che il programma lo ha messo a 1 nel
    Vcycle prima (l'host lo deve rimettere a 0); 12 cicli con valori a caso tenuti 1-3 cicli e scritti a corri solo
    quando cambiano, hash uguali a modello_rif a ogni ciclo"""
    rnd = random.Random(seme)
    prog = [('GETC', dict(rd=5, a=1)), ('ADD', dict(rd=3, a=1, b=1)), ('ADD', dict(rd=4, a=2, b=2)),
            ('NOP', dict(n=2)), ('ADD', dict(rd=1, a=1, b=6))]
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 8, 'W': 8, 'P': 8, 'L': 2, 'vcpl': 10,
           'core': [{'fpga': 0, 'core': 0, 'init': [[6, 0xFFFF]], 'tabella': [0] * 32}],
           'ingressi': {'x': {'w': 20, 'parole': [[[0, 0, 1]], [[0, 0, 2]]]}},
           'uscite': {'s0': {'w': 16, 'parole': [[0, 0, 3]]}, 's1': {'w': 16, 'parole': [[0, 0, 4]]},
                      'c': {'w': 1, 'parole': [[0, 0, 5]]}}}
    p = RIF.Programma(doc, {(0, 0): [test_fuzz.ISA.codifica(test_fuzz.TAB, n, **v) for n, v in prog]}, test_fuzz.TAB)
    valori = []                                 # ogni valore tenuto 1-3 cicli: corri lo riceve solo quando cambia
    while len(valori) < 12:
        valori += [rnd.randrange(1, 1 << 20)] * rnd.randint(1, 3)
    valori = valori[:12]
    m, attesi = RIF.Macchina(p), []
    for v in valori:
        m.scrivi_ingressi({'x': v})
        s = m.vcycle()
        attesi.append(veloce.hash_stato(p, s['uscite'], {**s['registri'], **s['memorie']}))
    righe = ''.join(f'{c} {"x".encode().hex()} {v:x}\n' for c, v in enumerate(valori) if c == 0 or v != valori[c - 1])
    assert righe.count('\n') < len(valori)
    r = lancia(corri, d, esporta.testo(p), righe, len(valori))
    assert r.returncode == 0 and [ln.split()[1] for ln in r.stdout.splitlines()] == attesi, r.stdout


def tutte(corri, n, seme):
    with tempfile.TemporaryDirectory() as d:
        conti = hash_uguali(corri, d, n, seme)
        ingressi_letti(corri, d, seme)
        testo, x = ingressi_sbagliati(corri, d)
        rovinati = fnxm_rovinati(corri, d, testo, x)
        nomi_strani(corri, d)
        nomi_doppi(corri, d)
    return conti, rovinati


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    seme = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    conti, rovinati = tutte(prova_rocket_cpp.costruisci_corri(), n, seme)
    print(f'test_corri (seme {seme}): hash di corri uguali a veloce.hash_stato su modello_rif {conti}; ingressi a 2 parole letti; 6 ingressi '
          f'sbagliati, 4 numeri di Vcycle non validi e {rovinati} file .fnxm rovinati fermati con un errore; 3 nomi strani con il testo intero; nomi doppi fermati')


if __name__ == '__main__':
    main()
