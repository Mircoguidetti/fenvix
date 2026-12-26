"""Copia per la fase 3 di `fase2/modello/esporta.py`: versione 2 del formato, con `Rn` (0 per un programma v1).

Da un `modello_rif.Programma` già controllato al formato nostro `.fnxm` (docs/rtl-fpga/fase2/MODELLO-CPP.md §2).

Testo a righe di numeri, letto da motore.cpp. I nomi e i testi delle istruzioni (per i messaggi di errore) sono in
esadecimale, così uno spazio in un nome non rompe il file. Le istruzioni sono scritte per nome nella testa (`OPS`):
un nome che il C++ non conosce si carica e ferma il Vcycle solo se viene eseguito ("senza semantica", come
modello_rif). Le emissioni sono ordinate per ciclo e, nello stesso ciclo, nell'ordine dei
core del programma: lo stesso ordine di `modello_rif.Macchina.emissioni`.
"""
VERSIONE = 2
CAMPI = ('rd', 'a', 'b', 'c', 'd', 'k', 'lo', 'w', 'v', 'f', 'base', 'core', 'slot')


def _hex(s):
    return s.encode('utf-8', 'surrogatepass').hex() or '-'          # '-' = testo vuoto


def testo(p, images=False):
    """il file `.fnxm` del programma p (un modello_rif.Programma), come stringa. images=True: chi lo legge sa caricare il contenuto iniziale
    delle memorie (versione VERSIONE + 100); se no un programma con immagini è un errore."""
    memorie, immagini = p.memories_with_images() if images else (p.memorie, None)
    con_immagini = bool(immagini and immagini.images)
    righe = [f'FNXM {VERSIONE + 100 * con_immagini}', 'P ' + ' '.join(str(x) for x in (p.F, p.NX, p.NY, p.R, p.W, p.P, p.L, p.vcpl, p.Rn))]
    nomi = sorted(p.tab)                          # tutte le istruzioni di isa.csv
    codice = {n: i for i, n in enumerate(nomi)}
    righe.append(f'OPS {len(nomi)} ' + ' '.join(nomi))
    ordine = list(p.core)                      # indice del core = posizione nel documento
    indice = {fc: i for i, fc in enumerate(ordine)}
    righe.append(f'CORE {len(ordine)}')
    emissioni = []
    for i, fc in enumerate(ordine):
        k = p.core[fc]
        righe.append(f'{fc[0]} {fc[1]} ' + ' '.join(str(t) for t in k['tabella']) + f' {len(k["init"])} ' +
                     ' '.join(f'{r} {v}' for r, v in k['init']))
        for ciclo, nome, val, chi in k['prog']:
            if nome != 'NOP':
                emissioni.append((ciclo, i, nome, val, chi))
    emissioni.sort(key=lambda e: (e[0], e[1]))     # stabile: nello stesso core resta l'ordine del programma
    righe.append(f'E {len(emissioni)}')
    for ciclo, i, nome, val, chi in emissioni:
        righe.append(f'{ciclo} {i} {codice[nome]} ' + ' '.join(str(val.get(c, 0)) for c in CAMPI) + ' ' + _hex(chi))

    def posti(xs):
        return ' '.join(f'{indice[(f, c)]} {r}' for f, c, r in xs)
    righe.append(f'IN {len(p.ingressi)}')
    for n, d in p.ingressi.items():
        righe.append(f'{_hex(n)} {d["w"]} {len(d["parole"])} ' +
                     ' '.join(f'{len(pz)} {posti(pz)}' for pz in d['parole']))
    righe.append(f'REG {len(p.registri)}')
    for n, d in p.registri.items():
        righe.append(f'{_hex(n)} {d["w"]} {len(d["padrone"])} {len(d["copie"])} {posti(d["padrone"])} ' +
                     ' '.join(posti(c) for c in d['copie']))
    righe.append(f'OUT {len(p.uscite)}')
    for n, d in p.uscite.items():
        righe.append(f'{_hex(n)} {d["w"]} {len(d["parole"])} 0 {posti(d["parole"])}')
    righe.append(f'MEM {len(memorie)}')
    for n, d in memorie.items():
        if 'pezzi' in d:                           # divisa: -1 al posto del core, poi il banco e i pezzi (core, base)
            righe.append(f'{_hex(n)} -1 {d["w"]} {d["profondita"]} {d["parole_per_voce"]} {d["banco"]} {len(d["pezzi"])} ' +
                         ' '.join(f'{indice[x["fc"]]} {x["base"]}' for x in d['pezzi']))
        else:
            righe.append(f'{_hex(n)} {indice[d["fc"]]} {d["w"]} {d["profondita"]} {d["parole_per_voce"]} {d["base"]}')
    righe.append(f'SCAMBI {len(p.scambi)}')
    for (f, cas), dest in p.scambi.items():
        righe.append(f'{f} {cas} {len(dest)} {posti(dest)}')
    if con_immagini:                               # le voci diverse da 0, poi chi si può riempire e quante letture anticipate ci sono
        posizione = {n: i for i, n in enumerate(memorie)}
        righe.append(f'IMAGES {len(immagini.images)}')
        for n, x in immagini.images.items():
            ppv = memorie[n]['parole_per_voce']
            righe.append(f'{posizione[n]} {len(x.words)}')
            righe += [f'{i} ' + ' '.join(str(v >> 16 * j & 0xFFFF) for j in range(ppv)) for i, v in x.words.items()]
        righe.append(f'LOADABLE {len(immagini.loadable)} ' + ' '.join(str(posizione[n]) for n in immagini.loadable))
        righe.append(f'DERIVED {len(immagini.derived)}')
    righe.append('FINE')
    return '\n'.join(righe) + '\n'
