"""Fase 3, P10: prove gratis del test del kit (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §6.3), usate da test_kit.sh.

Uso: python3 prova_test.py firme <aws-fpga> <test.sv>
     python3 prova_test.py alterazioni <Vtb> <traccia.txt> <cartella>

firme: ogni chiamata tb.NOME(.arg(...)) del test esiste in sh_dpi_tasks.svh di AWS con quegli argomenti, e ogni
segnale `FNX_SH.nome usato esiste in sh_bfm.sv (la gerarchia tb.card.fpga.sh è quella di tb.sv, card.sv e fpga.sv).
alterazioni: il banco finto, compilato con la traccia in <cartella>/traccia.txt, dà PASS con la traccia giusta e FAIL
con ognuna delle tracce cambiate (un valore per tipo di operazione, una parola di DMA riletta, la riga E tolta).
"""
import os
import re
import subprocess
import sys


def firme(aws, test):
    dpi = open(os.path.join(aws, 'hdk/common/verif/include/sh_dpi_tasks.svh')).read()
    bfm = open(os.path.join(aws, 'hdk/common/verif/models/sh_bfm/sh_bfm.sv')).read()
    # le porte di sh_bfm vengono da cl_ports.vh (cl_ports_sh_bfm.vh è generato da lì, sh_bfm.sv r. 33-37)
    porte = open(os.path.join(aws, 'hdk/common/shell_stable/design/interfaces/cl_ports.vh')).read()
    sv = open(test).read()
    errori = 0
    chiamate = {}
    for m in re.finditer(r'\btb\.(\w+)\s*\(([^;]*?)\)\s*[;)]', sv):
        chiamate.setdefault(m.group(1), set()).update(re.findall(r'(?<![\w\])])\.(\w+)\s*\(', m.group(2)))
    for nome, arg in sorted(chiamate.items()):
        d = re.search(r'\b(?:task|function)\s+(?:automatic\s+)?(?:\w+\s+)?(?:\[[^\]]*\]\s*)?' + nome + r'\s*\(([^;]*?)\)\s*;',
                      dpi, re.S)
        if not d:
            print(f'firme: tb.{nome} non è in sh_dpi_tasks.svh')
            errori += 1
            continue
        nomi = set(re.findall(r'(\w+)\s*(?:\[[^\]]*\]\s*)*(?:=[^,)]*)?\s*(?:,|$)', d.group(1)))
        manca = arg - nomi
        if manca:
            print(f'firme: tb.{nome} senza gli argomenti {sorted(manca)}')
            errori += 1
    segnali = set(re.findall(r'`FNX_SH\.(\w+)', sv))
    for s in sorted(segnali):
        if not (re.search(r'^\s*(?:logic|wire|AXI_Command|bit)\b[^;]*\b' + s + r'\b', bfm, re.M)
                or re.search(r'^\s*(?:input|output)\s+logic\s+(?:\[[^\]]*\]\s*)?' + s + r'\s*,', porte, re.M)):
            print(f'firme: {s} non è dichiarato in sh_bfm.sv né fra le porte di cl_ports.vh')
            errori += 1
    fpga = open(os.path.join(aws, 'hdk/common/verif/models/fpga/fpga.sv')).read()
    card = open(os.path.join(aws, 'hdk/common/verif/models/fpga/card.sv')).read()
    tb = open(os.path.join(aws, 'hdk/common/verif/tb/sv/tb.sv')).read()
    if not (re.search(r'\bcard\s+card\s*\(', tb) and re.search(r'\bfpga\s+fpga\s*\(', card)
            and re.search(r'\bsh_bfm\s+sh\s*\(', fpga)):
        print('firme: la gerarchia tb.card.fpga.sh non è quella del kit')
        errori += 1
    print(f'firme: {len(chiamate)} funzioni di tb e {len(segnali)} segnali della shell controllati, {errori} errori')
    return errori


def _blocco(L, k, n):
    w, j = [], k + 1
    while len(w) < n:
        t = L[j].split()
        c = int(t[1], 16)
        w += [0] * c if t[0] == 'Z' else [int(x, 16) for x in t[2:2 + c]]
        j += 1
    return w, j


def _riscrivi(L, k, w, j):
    return L[:k + 1] + ['V %x %s' % (len(w[i:i + 8]), ' '.join('%x' % v for v in w[i:i + 8]))
                        for i in range(0, len(w), 8)] + L[j:]


def _cambia_valore(tipo, bit):
    def f(L):
        k = [i for i, l in enumerate(L) if l.split()[:1] == [tipo]][0]
        t = L[k].split()
        t[2] = '%x' % (int(t[2], 16) ^ bit)
        return L[:k] + [' '.join(t)] + L[k + 1:]
    return f


def _cambia_blocco(tipo):
    def f(L):
        k = [i for i, l in enumerate(L) if l.split()[:1] == [tipo]][-1]
        w, j = _blocco(L, k, int(L[k].split()[2], 16))
        w[0] ^= 1   # bit basso: la memoria del core non tiene tutti i 64 bit
        return _riscrivi(L, k, w, j)
    return f


def _cambia_dw_riletto(L):
    # la prima parola scritta con un DMA, non zero, che un DMA dopo rilegge con lo stesso valore
    ultimo = {}
    for k, l in enumerate(L):
        t = l.split()
        if t[:1] in (['DW'], ['DR']):
            h, n = int(t[1], 16) // 8, int(t[2], 16)
            w, _ = _blocco(L, k, n)
            if t[0] == 'DW':
                for i, x in enumerate(w):
                    ultimo[h + i] = (k, i, x)
            else:
                for i, x in enumerate(w):
                    if h + i in ultimo and ultimo[h + i][2] == x and x:
                        kw, iw, _ = ultimo[h + i]
                        w2, j = _blocco(L, kw, int(L[kw].split()[2], 16))
                        w2[iw] ^= 1 << 5
                        return _riscrivi(L, kw, w2, j)
    raise RuntimeError('nessuna parola di DMA riletta')


def _dw_dopo_bw(L):
    # copia il primo DW (con le sue parole) subito dopo la prima scrittura BAR4
    k = [i for i, l in enumerate(L) if l.split()[:1] == ['DW']][0]
    _, j = _blocco(L, k, int(L[k].split()[2], 16))
    kb = [i for i, l in enumerate(L) if l.split()[:1] == ['BW']][0]
    _, jb = _blocco(L, kb, int(L[kb].split()[2], 16))
    return L[:jb] + L[k:j] + L[jb:]


def alterazioni(vtb, traccia, cartella):
    giusta = open(traccia).read().split('\n')
    casi = [('giusta', lambda L: L, True),
            ('R cambiato', _cambia_valore('R', 1), False),
            ('P cambiato', _cambia_valore('P', 0x10), False),
            ('BR cambiato', _cambia_valore('BR', 2), False),
            ('DR cambiato', _cambia_blocco('DR'), False),
            ('BW cambiato', _cambia_blocco('BW'), False),
            ('DW riletto cambiato', _cambia_dw_riletto, False),
            ('senza E', lambda L: [l for l in L if l != 'E'], False),
            ('DW dopo BW', _dw_dopo_bw, False, 'dopo una scrittura BAR4')]
    errori = 0
    dest = os.path.join(cartella, 'traccia.txt')
    try:
        for caso in casi:
            nome, f, deve_passare = caso[:3]
            atteso = caso[3] if len(caso) > 3 else ''
            open(dest, 'w').write('\n'.join(f(list(giusta))))
            r = subprocess.run([vtb], capture_output=True, text=True, timeout=900, cwd=cartella)
            passato = '*** TEST PASSED ***' in r.stdout
            fine = [l for l in open(os.path.join(cartella, 'avanzamento.txt')).read().split('\n') if l.startswith('FINE|')]
            primo = next((l for l in r.stdout.split('\n') if 'FNXK ERRORE' in l), '')
            esito = 'PASS' if passato else 'FAIL'
            giusto = (passato == deve_passare and len(fine) == 1 and ('errori=0|' in fine[0]) == deve_passare
                      and atteso in primo)
            print(f'alterazione {nome}: {esito} ({"giusto" if giusto else "SBAGLIATO"}) {primo.strip()[:110]}')
            errori += not giusto
    finally:
        open(dest, 'w').write('\n'.join(giusta))
    return errori


if __name__ == '__main__':
    if sys.argv[1] == 'firme':
        sys.exit(1 if firme(sys.argv[2], sys.argv[3]) else 0)
    sys.exit(1 if alterazioni(sys.argv[2], sys.argv[3], sys.argv[4]) else 0)
