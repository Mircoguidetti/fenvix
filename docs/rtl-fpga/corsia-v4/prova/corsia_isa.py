"""Le parole della corsia (../corsia-v4.csv) e i controlli del caricatore (../CORSIA-v4.md §9), in Python.

È il riferimento della codifica: C2 e C3 leggono la stessa tabella con questo lettore. Quello di `fase2/motore/isa.py` è fatto per parole
da 64 bit e registri da 11, quindi la rifiuta. Qui non si esegue niente: con un Vcycle alla volta e senza salti, tutti i controlli si
fanno sul programma, prima di farlo partire.
"""
import collections
import csv
import hashlib
import os

QUI = os.path.dirname(os.path.abspath(__file__))
TABELLA = os.path.join(QUI, '..', 'corsia-v4.csv')
BIT, BIT_REG, POSTI, PORTE, BANCO = 72, 12, 8, 8, 256
RC = (PORTE + POSTI) * BANCO                       # 4.096 registri: 8 banchi degli arrivi, poi 8 dei posti
REGISTRI = ('rd', 'a', 'b', 'c', 'd')
INTERVALLI = {'k': (0, 15), 'lo': (0, 15), 'w': (1, 16), 'n': (1, 0xFFFF), 'v': (0, 0xFFFF), 'f': (0, 31), 'slot': (0, 0xFFFF),
              'core': (0, 0x7FF), 'u': (0, 0)}      # u riservato per V = 2
SOMME = ('ADD', 'ADDC', 'SUB', 'SUBB')
RIPORTO = {'GETC': 'a', 'ADDC': 'c', 'SUBB': 'c'}   # campo di cui si legge C
SENZA_RD = ('SEND', 'XSEND', 'NOP', 'LST')          # non scrivono un registro di chi le esegue


class Errore(Exception):
    """una regola violata: `num` è il numero del controllo in CORSIA-v4.md §9"""

    def __init__(self, num, testo):
        super().__init__(f'K{num}: {testo}')
        self.num = num


def esige(cond, num, testo):
    if not cond:
        raise Errore(num, testo)


def leggi_tabella(percorso=TABELLA):
    """nome -> (codice, {campo: [(alto, basso), ...]}, ordine dei campi nella sintassi); si ferma se due campi si toccano"""
    tab, codici = {}, set()
    with open(percorso, newline='') as f:
        for r in csv.DictReader(f):
            dove, cod = r['codice'].split('=')
            assert dove == '71:67' and r['latenza'] == 'Lf' and r['nome'] not in tab, r
            campi, usati = {}, 0x1F << 67
            for c in r['campi'].split():
                n, pezzi = c.split(':', 1)
                campi[n] = [tuple(map(int, p.split(':'))) for p in pezzi.split('+')]
                larga = 0
                for a, b in campi[n]:
                    m = ((1 << a - b + 1) - 1) << b
                    assert BIT > a >= b >= 0 and not usati & m, f'{r["nome"]}: il campo {n} si sovrappone'
                    usati |= m
                    larga += a - b + 1
                assert larga == BIT_REG if n in REGISTRI else INTERVALLI[n][1] < 1 << larga, f'{r["nome"]}: campo {n} largo {larga}'
            ordine = [x.lstrip('#') for x in r['sintassi'].split()]
            assert sorted(ordine) == sorted(campi) and int(cod) not in codici, r
            codici.add(int(cod))
            tab[r['nome']] = (int(cod), campi, ordine)
    return tab


def _costanti(nome, v):
    for n, x in v.items():
        basso, alto = INTERVALLI.get(n, (0, RC - 1))
        esige(basso <= x <= alto, 2, f'{nome}: {n} = {x} fuori da {basso}-{alto}')
    esige('lo' not in v or v['lo'] + v['w'] <= 16, 2, f'{nome}: lo + w oltre 16')


def codifica(tab, nome, **v):
    v.setdefault('u', 0)
    cod, campi, _o = tab[nome]
    assert set(v) == set(campi), (nome, sorted(v), sorted(campi))
    _costanti(nome, v)
    parola = cod << 67
    for n, pezzi in campi.items():
        resto = sum(a - b + 1 for a, b in pezzi)
        for a, b in pezzi:                          # il primo pezzo è la parte alta
            resto -= a - b + 1
            parola |= (v[n] >> resto & (1 << a - b + 1) - 1) << b
    return parola


def decodifica(tab, parola):
    esige(0 <= parola < 1 << BIT, 2, 'parola oltre 72 bit')
    nome = next((n for n, x in tab.items() if x[0] == parola >> 67), None)
    esige(nome is not None, 2, f'codice {parola >> 67} non permesso nella corsia')
    v = {}
    for n, pezzi in tab[nome][1].items():
        v[n] = 0
        for a, b in pezzi:
            v[n] = v[n] << a - b + 1 | parola >> b & (1 << a - b + 1) - 1
    _costanti(nome, v)
    esige(codifica(tab, nome, **v) == parola, 2, f'{nome}: bit accesi fuori dai campi')
    return nome, v


def srotola(istruzioni):
    """[(nome, campi)] in ordine -> ([(ciclo, nome, campi)] senza i NOP, durata)"""
    t, out = 0, []
    for nome, v in istruzioni:
        if nome != 'NOP':
            out.append((t, nome, v))
        t += v['n'] if nome == 'NOP' else 1
    return out, t


def pausa_minima(NX, NY, L, Lf, Sc):
    """CORSIA-v4.md §6"""
    hmax = NX + NY - 2
    return max(1, hmax, L + hmax - (Lf + Sc), Lf + Sc - L)


def controlla_circuito(m, reg21):
    """K1, seconda metà: le misure del programma sono quelle del circuito, lette nel registro 21 della macchina (§8); 0 = nessuna corsia"""
    esige((reg21 & 0xFF, reg21 >> 8 & 0xFF, reg21 >> 16) == (m['Lf'], m['Sc'], m['Pc']), 1, f'il circuito ha altre misure, o non ha la corsia: registro 21 = {reg21:#x}')


def scrivi_corsie(corsie):
    """[{fpga, init, tabella, posti: 8 liste di parole}] -> (voce `corsie` del JSON, byte di NOME.fnxc.bin, impronta) (§7)"""
    voci, parole = [], []
    for c in corsie:
        posti = []
        for p in c['posti']:
            posti.append([len(parole), len(p)])
            parole += p
        voci.append(dict(c, posti=posti))
    dati = b''.join(w.to_bytes(16, 'little') for w in parole)
    return voci, dati, hashlib.sha256(dati).hexdigest()


def leggi_corsie(voci, dati, impronta, fpga):
    """Il contrario, con il controllo K13. `fpga`: quante FPGA ha il programma"""
    esige(hashlib.sha256(dati).hexdigest() == impronta, 13, 'impronta diversa')
    esige(len(dati) % 16 == 0, 13, f'file di {len(dati)} byte')
    interi = [x for c in voci for x in (c['fpga'], *c['tabella'], *(y for p in c['init'] + c['posti'] for y in p))]
    esige(all(type(x) is int for x in interi), 13, 'un valore non è un intero')
    parole = [int.from_bytes(dati[i:i + 16], 'little') for i in range(0, len(dati), 16)]
    esige(all(w < 1 << BIT for w in parole), 13, 'parola oltre 72 bit')
    esige(all(0 <= c['fpga'] < fpga for c in voci) and len({c['fpga'] for c in voci}) == len(voci), 13, 'FPGA che non esiste, o con due corsie')
    out, pos = [], 0
    for c in voci:
        reg = [r for r, _v in c['init']]
        esige(len(set(reg)) == len(reg) and all(0 <= r < RC and 0 <= v <= 0xFFFF for r, v in c['init']), 13, 'init')
        esige(len(c['tabella']) == 32 and all(0 <= x <= 0xFFFF for x in c['tabella']), 13, 'tabella')
        esige(len(c['posti']) == POSTI, 13, f'{len(c["posti"])} posti')
        posti = []
        for inizio, n in c['posti']:
            esige(inizio == pos and n >= 0, 13, f'programma a {inizio} di {n} parole, atteso a {pos}')
            posti.append(parole[pos:pos + n])
            pos += n
        out.append(dict(c, posti=posti))
    esige(pos == len(parole), 13, f'i programmi hanno {pos} parole, il file {len(parole)}')
    return out


def controlla(tab, m, corsia, core, senza=()):
    """I controlli K1-K12 di CORSIA-v4.md §9 su una FPGA (il K13 è in `leggi_corsie`); al primo errore si ferma. `senza`: controlli da non fare (per le prove).
    `corsia` None: la FPGA non ce l'ha. m: {isa, voli, NX, NY, L, Lf, Sc, vcpl, R, Rn, Rnd, Pc}. corsia: {costanti: registri, posti: 8 liste di parole da 72 bit}.
    core: {numero: {Rd, costanti, istruzioni: [(nome, campi)]}} già decodificate con isa-v4.csv."""
    ha_corsia, corsia = corsia is not None, corsia or {'costanti': (), 'posti': [[]] * POSTI}
    base, vcpl, L, Lf, Sc = m['NX'] * m['NY'], m['vcpl'], m['L'], m['Lf'], m['Sc']
    esige(m['isa'] == 5 and m['voli'] == 1 and m['Rnd'] == 0 and all(x['Rd'] == 0 for x in core.values()), 1, 'isa 5, V = 1, zone doppie')
    esige(base <= 2047 and 2 <= Lf < L and 1 <= Sc <= 255 and m['Pc'] <= 4096 and len(corsia['posti']) == POSTI and all(0 <= c < base for c in core), 1, 'misure')
    scritture = collections.defaultdict(list)       # (chi, registro) -> [(emissione, si legge da, nome di chi scrive)]
    letture = collections.defaultdict(list)         # (chi, registro) -> [(ciclo, è un riporto)]
    arrivi, caselle, campi_letti, xsend = set(), set(), {}, set()

    def salti(a, b):
        return (b % m['NX'] - a % m['NX']) % m['NX'] + (b // m['NX'] - a // m['NX']) % m['NY']

    def una(chi, t, nome, v, lat):
        for f in REGISTRI[1:]:
            if f in v:
                letture[chi, v[f]].append((t, RIPORTO.get(nome) == f))
        if nome == 'SEND':
            dest, veloce = v['core'], chi == base or v['core'] == base
            if dest == base:
                esige(ha_corsia and chi != base and v['rd'] < PORTE * BANCO, 7, f'SEND verso la corsia: core {chi}, registro {v["rd"]}')
            else:
                esige(dest in core and m['R'] - m['Rn'] <= v['rd'] < m['R'], 7, f'SEND verso il core {dest}, registro {v["rd"]}')
            arriva = t + lat + (Sc if veloce else salti(chi, dest))
            porta = (dest, v['rd'] // BANCO if dest == base else 0, arriva)
            esige(porta not in arrivi, 8, f'due arrivi: core, porta, ciclo {porta}')
            arrivi.add(porta)
            visibile = arriva + 1
            scritture[dest, v['rd']].append((t, visibile, nome))
        else:
            visibile = t + lat
            if nome not in SENZA_RD:
                scritture[chi, v['rd']].append((t, visibile, nome))
            if nome == 'XSEND':
                esige(v['slot'] not in caselle, 12, f'casella {v["slot"]} scritta due volte')
                caselle.add(v['slot'])
        esige(visibile <= vcpl, 6, f'{nome} del ciclo {t} finisce a {visibile}, VCPL {vcpl}')

    for s, parole in enumerate(corsia['posti']):
        esige(len(parole) <= m['Pc'], 3, f'posto {s}: {len(parole)} parole')
        ist, durata = srotola([decodifica(tab, w) for w in parole])
        esige(durata <= vcpl, 3, f'posto {s}: programma di {durata} cicli')
        for t, nome, v in ist:
            esige(nome in SENZA_RD or v['rd'] // BANCO == PORTE + s, 4, f'posto {s}: scrive il registro {v.get("rd")}')
            for f in REGISTRI[1:]:
                if f in v:
                    visto = campi_letti.setdefault((t, v[f] // BANCO, f), v[f])
                    esige(visto == v[f], 5, f'ciclo {t}, banco {v[f] // BANCO}, campo {f}: registri {visto} e {v[f]}')
            if nome == 'XSEND':
                esige(t not in xsend, 12, f'due XSEND al ciclo {t}')
                xsend.add(t)
            una(base, t, nome, v, Lf)
    for c, x in core.items():
        ist, durata = srotola(x['istruzioni'])
        esige(durata <= vcpl, 3, f'core {c}: programma di {durata} cicli')
        for t, nome, v in ist:
            una(c, t, nome, v, L)
    for dove, ws in scritture.items():
        ws.sort()
        esige(all(b[0] >= a[1] for a, b in zip(ws, ws[1:])), 9, f'due scritture in volo su {dove}')
        chi, r = dove
        esige(r not in (corsia['costanti'] if chi == base else core[chi]['costanti']), 11, f'si scrive la costante {dove}')
    for dove, rs in letture.items():
        for t, rip in rs:
            prima = [w for w in scritture.get(dove, ()) if w[0] < t]
            esige(not prima or prima[-1][1] <= t, 9, f'ciclo {t}: legge {dove} con una scrittura in volo')
            esige(not rip or 10 in senza or prima and prima[-1][2] in SOMME, 10, f'ciclo {t}: riporto di {dove} scritto da {prima[-1][2] if prima else None}')
