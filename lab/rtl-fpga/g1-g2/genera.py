"""G1 (PIANO-v4 fase 5): generatore del guscio dal FNX-IR.

Dal chip (Verilog, con il convertitore della fase 1, o un file `.fnx` v0) fa:
- il programma del motore e il file `.fnxm` (programma.py: compilatore e motore della fase 2 usati da fuori);
- `guscio_TOP.sv`: un modulo con lo stesso nome e le stesse porte (nomi e larghezze, anche oltre 64 bit) del chip; a
  ogni fronte di salita del clock passa gli ingressi al motore con la DPI-C, fa un Vcycle e mette sulle porte di uscita
  il valore dei registri dopo il fronte;
- `guscio_TOP.cpp`: le funzioni DPI-C proprie del chip, sopra la parte comune (guscio_comune.cpp) e la ricerca dei nomi
  (nomi.cpp, G2).

Cosa copre (G1) e cosa no:
- un clock (FNX-IR v0: `clock NOME`), reset sincrono come ingresso normale. Più clock e reset asincrono (FNX-IR v2 di
  N5) non qui: il guscio a più clock deve campionare come dice FNX-IR v2 §5 (U6 e G3).
- uscite che nel FNX-IR sono un registro (`out NOME %r`, %r dichiarato con `reg`): esatte dopo ogni fronte. Ogni altra
  uscita (logica fra registri e porta, uscita che dipende da un ingresso dello stesso ciclo, filo) è G3: il generatore
  si ferma e le elenca; con `--senza NOME,...` le lascia a X (scritto nel modulo e nel resoconto).
- connessione per nome (`.porta(segnale)` o `.*`): l'ordine delle porte del modulo non è quello del sorgente (il
  FNX-IR tiene gli ingressi e le uscite separati), quindi un'istanza con le porte per posizione non va. Nessun
  parametro: il guscio è per i valori dei parametri con cui il chip è stato convertito.
- ingressi del FNX-IR che il programma del motore non ha (non usati dal chip): la porta c'è, il valore non si passa.

Uso: venv/bin/python -I genera.py --top TOP (--verilog FILE... | --fnx FILE) -o CARTELLA [--senza A,B] [--F N]
Scrive in CARTELLA: TOP.fnx, TOP.fnxm, guscio_TOP.sv, guscio_TOP.cpp, guscio_TOP.txt (resoconto).
"""
import argparse
import hashlib
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import programma as PR  # noqa: E402

NOME_OK = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*\Z')
RISERVATI = re.compile(r'fnx_')            # nomi interni del modulo generato


class ErroreGuscio(Exception):
    pass


def classifica(f, senza):
    """-> (ingressi [(nome, w)], uscite [(nome, w, registro o None)]), dal solo FNX-IR (prima di compilare). Si ferma
    (ErroreGuscio) sulle uscite che non sono registri e non sono in `senza`."""
    if not f.clock:
        raise ErroreGuscio('il chip non ha un clock (solo combinatorio): le uscite dipendono dagli ingressi dello '
                           'stesso istante, è G3')
    regs = f.regs
    uscite, g3 = [], []
    for n, v in f.uscite:
        if v in regs:
            uscite.append((n, regs[v]['larghezza'], regs[v]['nome']))
        elif n in senza:
            uscite.append((n, f.larghezza(v), None))
        else:
            g3.append(n)
    if g3:
        raise ErroreGuscio(f'{len(g3)} uscite non sono registri (G3: dipendono da logica dopo i registri o da '
                           f'ingressi dello stesso ciclo): {", ".join(g3[:20])}; con --senza restano a X')
    ignoti = sorted(set(senza) - {n for n, _v in f.uscite})
    if ignoti:
        raise ErroreGuscio(f'--senza: uscite che il chip non ha: {ignoti}')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    for n in [f.clock] + [n for n, _w in ingressi] + [n for n, _w, _r in uscite]:
        if not NOME_OK.match(n) or RISERVATI.match(n):
            raise ErroreGuscio(f'porta {n}: nome che il guscio generato non sa scrivere (o che comincia con fnx_)')
    return ingressi, uscite


def controlla_programma(p, ingressi, uscite):
    """-> ingressi [(nome, w, passato)]: passato = il programma del motore ha l'ingresso (un ingresso che il chip non
    usa può non esserci). Si ferma se il registro di un'uscita non è nel programma."""
    for n, _w, r in uscite:
        if r is not None and r not in p.registri:
            raise ErroreGuscio(f'uscita {n}: il registro {r} non è nel programma del motore')
    return [(n, w, n in p.ingressi) for n, w in ingressi]


def _decl(w):
    return f'[{w - 1}:0] ' if w > 1 else ''


def testo_sv(top, clock, ingressi, uscite, fnxm, sha):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w) for n, w, r in uscite if r is not None]
    porte = [f'  input wire {clock}'] + [f'  input wire {_decl(w)}{n}' for n, w, _x in ingressi] + \
            [f'  output {"reg" if r is not None else "wire"} {_decl(w)}{n}' for n, w, r in uscite]
    a_in = [f'input logic {_decl(w)}{n}' for n, w in passati]
    a_out = [f'output bit {_decl(w)}{n}' for n, w in reg_out]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): guscio del chip {top}. Il chip gira nel modello del motore',
         f'// (file {os.path.basename(fnxm)}, sha256 {sha}); a ogni fronte di salita di {clock} il guscio passa gli',
         '// ingressi al motore, fa un Vcycle e mette sulle uscite il valore dei registri dopo il fronte.',
         '// Porte: stessi nomi e larghezze del chip; connessione solo per nome (ordine diverso dal sorgente).']
    senza = [n for n, _w, rr in uscite if rr is None]
    if senza:
        r.append(f'// Uscite lasciate a X (non sono registri, G3; scelte con --senza): {", ".join(senza)}')
    non_passati = [n for n, _w, x in ingressi if not x]
    if non_passati:
        r.append(f'// Ingressi che il programma del motore non usa (valore non passato): {", ".join(non_passati)}')
    r += [f'module {top} (', ',\n'.join(porte), ');',
          f'  import "DPI-C" function chandle fnxg_{top}_apri(input string fnxm);',
          f'  import "DPI-C" function string fnxg_{top}_errore(input chandle g);',
          f'  import "DPI-C" function void fnxg_{top}_x_ferma(input chandle g);',
          f'  import "DPI-C" function int fnxg_{top}_iniziali(input chandle g' +
          ''.join(f', {x}' for x in a_out) + ');',
          f'  import "DPI-C" function int fnxg_{top}_ciclo(input chandle g' +
          ''.join(f', {x}' for x in a_in + a_out) + ');',
          f'  import "DPI-C" function void fnxg_{top}_chiudi(input chandle g);',
          '  chandle fnx_g;',
          '  string fnx_file;']
    r += [f'  bit {_decl(w)}fnx_t_{n};' for n, w in reg_out]
    r += [f"  assign {n} = 'x;" for n in senza]
    copia_bloccante = ' '.join(f'{n} = fnx_t_{n};' for n, _w in reg_out)
    copia = ' '.join(f'{n} <= fnx_t_{n};' for n, _w in reg_out)
    t_out = ''.join(f', fnx_t_{n}' for n, _w in reg_out)
    r += ['  initial begin',
          f'    if (!$value$plusargs("FNXM_{top}=%s", fnx_file)) fnx_file = "{fnxm}";',
          f'    fnx_g = fnxg_{top}_apri(fnx_file);',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(null));',
          f'    if ($test$plusargs("FNXG_X_FERMA")) fnxg_{top}_x_ferma(fnx_g);',
          f'    if (fnxg_{top}_iniziali(fnx_g{t_out}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          f'    {copia_bloccante}',
          '  end',
          '  // al fronte: gli ingressi letti qui sono quelli del ciclo che finisce (il banco li cambia dopo il fronte)',
          f'  always @(posedge {clock}) begin',
          f'    if (fnxg_{top}_ciclo(fnx_g' + ''.join(f', {n}' for n, _w in passati) + t_out + ') != 0)',
          f'      $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          f'    {copia}',
          '  end',
          f'  final fnxg_{top}_chiudi(fnx_g);',
          'endmodule']
    return '\n'.join(r) + '\n'


def testo_cpp(top, ingressi, uscite, sha):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w, rr) for n, w, rr in uscite if rr is not None]

    def tabella(tipo, nome, xs):
        return f'static const {tipo} {nome}[] = {{{", ".join(xs) if xs else "0"}}};'
    a_in = [('svLogic' if w == 1 else 'const svLogicVecVal *') + f' i{j}' for j, (_n, w) in enumerate(passati)]
    a_out = [('svBit *' if w == 1 else 'svBitVecVal *') + f' o{j}' for j, (_n, w, _r) in enumerate(reg_out)]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): funzioni DPI-C del guscio del chip {top}',
         '#include "guscio_comune.h"',
         '#include "nomi.h"',
         '#include <cstdint>',
         '',
         f'static const char *const SHA = "{sha}";',
         tabella('char *const', 'NOMI_IN', [f'"{n}"' for n, _w in passati]),
         tabella('int', 'W_IN', [str(w) for _n, w in passati]),
         tabella('char *const', 'NOMI_OUT', [f'"{rr}"' for _n, _w, rr in reg_out]),
         tabella('int', 'W_OUT', [str(w) for _n, w, _r in reg_out]),
         tabella('int', 'TIPO_OUT', ['FNXN_REG' for _ in reg_out]),
         f'static const int N_IN = {len(passati)}, N_OUT = {len(reg_out)};',
         '',
         'extern "C" {',
         f'void *fnxg_{top}_apri(const char *file) {{',
         f'    return fnxg_apri(file, "{top}", SHA, N_IN, NOMI_IN, W_IN, N_OUT, NOMI_OUT, W_OUT, TIPO_OUT);',
         '}',
         f'const char *fnxg_{top}_errore(void *g) {{ return fnxg_errore(g); }}',
         f'void fnxg_{top}_x_ferma(void *g) {{ fnxg_x_ferma(g, 1); }}',
         f'void fnxg_{top}_chiudi(void *g) {{ fnxg_chiudi(g); }}']
    # uscite: le larghe vanno dritte; quelle di 1 bit passano da un pezzo da 32 bit
    pre_out = [f'    svBitVecVal t{j} = 0;' for j, (_n, w, _r) in enumerate(reg_out) if w == 1]
    vett_out = ', '.join(f'&t{j}' if w == 1 else f'o{j}' for j, (_n, w, _r) in enumerate(reg_out))
    post_out = [f'    *o{j} = (svBit)(t{j} & 1);' for j, (_n, w, _r) in enumerate(reg_out) if w == 1]
    r += [f'int fnxg_{top}_iniziali(void *g' + ''.join(f', {x}' for x in a_out) + ') {']
    r += pre_out + [f'    svBitVecVal *o[] = {{{vett_out or "nullptr"}}};', '    int e = fnxg_iniziali(g, o);']
    r += post_out + ['    return e;', '}']
    r += [f'int fnxg_{top}_ciclo(void *g' + ''.join(f', {x}' for x in a_in + a_out) + ') {']
    # svLogic: 0 = sv_0, 1 = sv_1, 2 = sv_z, 3 = sv_x (IEEE 1800 §H.7.2) -> aval = bit 0, bval = bit 1, come §H.7.7
    r += [f'    svLogicVecVal t_i{j} = {{(uint32_t)(i{j} & 1), (uint32_t)((i{j} >> 1) & 1)}};'
          for j, (_n, w) in enumerate(passati) if w == 1]
    vett_in = ', '.join(f'&t_i{j}' if w == 1 else f'i{j}' for j, (_n, w) in enumerate(passati))
    r += [f'    const svLogicVecVal *i[] = {{{vett_in or "nullptr"}}};']
    r += pre_out + [f'    svBitVecVal *o[] = {{{vett_out or "nullptr"}}};', '    int e = fnxg_ciclo(g, i, o);']
    r += post_out + ['    return e;', '}', '}  // extern "C"']
    return '\n'.join(r) + '\n'


def genera(top, f, cartella, senza=(), F=1):
    ingressi, uscite = classifica(f, set(senza))
    p, fnxm, info = PR.prepara(f, cartella, top, F=F)
    ingressi = controlla_programma(p, ingressi, uscite)
    testo = open(fnxm, 'rb').read()
    sha = hashlib.sha256(testo).hexdigest()
    fnxm = os.path.abspath(fnxm)
    with open(os.path.join(cartella, f'guscio_{top}.sv'), 'w') as fh:
        fh.write(testo_sv(top, f.clock, ingressi, uscite, fnxm, sha))
    with open(os.path.join(cartella, f'guscio_{top}.cpp'), 'w') as fh:
        fh.write(testo_cpp(top, ingressi, uscite, sha))
    res = [f'chip {top}: clock {f.clock}, F = {F}, k = {info.get("k")}, VCPL {info.get("vcpl")}, core {len(p.core)}',
           f'ingressi {len(ingressi)} (non usati dal motore: {[n for n, _w, x in ingressi if not x]})',
           f'uscite a registro {sum(1 for u in uscite if u[2] is not None)}; a X (--senza): '
           f'{[n for n, _w, rr in uscite if rr is None]}',
           f'larghezze: {sorted({w for _n, w, _x in ingressi} | {w for _n, w, _r in uscite})}',
           f'file .fnxm {fnxm}, sha256 {sha}']
    with open(os.path.join(cartella, f'guscio_{top}.txt'), 'w') as fh:
        fh.write('\n'.join(res) + '\n')
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--top', required=True)
    ap.add_argument('--verilog', nargs='+')
    ap.add_argument('--fnx')
    ap.add_argument('-o', required=True)
    ap.add_argument('--senza', default='')
    ap.add_argument('--F', type=int, default=1)
    a = ap.parse_args()
    if bool(a.verilog) == bool(a.fnx):
        ap.error('serve --verilog oppure --fnx')
    f = PR.fnx_da_verilog(a.verilog, a.top) if a.verilog else PR.fnx_da_testo(open(a.fnx).read())
    if f.nome != a.top:
        raise SystemExit(f'il FNX-IR è del modulo {f.nome}, non di {a.top}')
    try:
        res = genera(a.top, f, a.o, [x for x in a.senza.split(',') if x], a.F)
    except ErroreGuscio as e:
        raise SystemExit(f'genera.py: {e}')
    print('\n'.join(res))


if __name__ == '__main__':
    main()
