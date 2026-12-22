"""G1 (PIANO-v4 fase 5): generatore del guscio dal FNX-IR.

Dal chip (Verilog, con il convertitore della fase 1, o un file `.fnx` v0) fa:
- il programma del motore e il file `.fnxm` (programma.py: compilatore e motore della fase 2 usati da fuori);
- `guscio_TOP.sv`: un modulo con lo stesso nome e le stesse porte (nomi, larghezze anche oltre 64 bit, segno) del chip;
  a ogni fronte di salita del clock passa gli ingressi al motore con la DPI-C, fa un Vcycle e mette sulle porte di
  uscita il valore dei registri dopo il fronte;
- `guscio_TOP.cpp`: le funzioni DPI-C proprie del chip, sopra la parte comune (guscio_comune.cpp) e la ricerca dei nomi
  (nomi.cpp, G2).

Cosa copre (G1) e cosa no:
- un clock (FNX-IR v0: `clock NOME`), reset sincrono come ingresso normale. Più clock e reset asincrono (FNX-IR v2 di
  N5) non qui: il guscio a più clock deve campionare come dice FNX-IR v2 §5 (U6 e G3).
- uscite che nel FNX-IR sono un registro (`out NOME %r`, %r dichiarato con `reg`): esatte dopo ogni fronte; uscite che
  sono una costante (`out NOME %c`, %c = `const`): la costante, sempre. Ogni altra uscita (logica fra registri e
  porta, uscita che dipende da un ingresso dello stesso ciclo, filo) è G3: il generatore si ferma e le elenca; con
  `--senza NOME,...` le lascia a X (scritto nel modulo e nel resoconto).
- segno e intervallo delle porte (`[0:7]`, `[8:1]`): il FNX-IR non li porta, quindi si leggono dal sorgente con Verilator (`--json-only`, strumento
  usato così com'è, come `n5-clock/fnxir2/forme_negedge.py`): una porta `signed` nel chip è `signed` nel guscio. Con
  `--fnx` serve anche `--verilog` (per segno e intervalli), oppure `--nessun-segno` per dire che nessuna porta ha segno
  e che tutte hanno l'intervallo [w-1:0].
- ordine delle porte: con `--verilog` quello del sorgente (l'albero di Verilator le dà in quell'ordine), quindi
  un'istanza con le porte per posizione va (revisore esterno del giro 4); con il solo `--fnx` e `--nessun-segno`
  l'ordine è clock, ingressi, uscite, e si collega solo per nome. Nessun parametro: il guscio è per i valori dei
  parametri con cui il chip è stato convertito (un `#(...)` nell'istanza non si costruisce).
- ingressi del FNX-IR che il programma del motore non ha (non usati dal chip): la porta c'è, il valore non si passa.

Uso: venv/bin/python -I genera.py --top TOP (--verilog FILE... [--fnx FILE] | --fnx FILE --nessun-segno) -o CARTELLA
     [--senza A,B] [--F N]
Scrive in CARTELLA: TOP.fnx, TOP.fnxm, guscio_TOP.sv, guscio_TOP.cpp, guscio_TOP.txt (resoconto).
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import programma as PR  # noqa: E402

NOME_OK = re.compile(r'[A-Za-z_][A-Za-z0-9_$]*\Z')
RISERVATI = re.compile(r'fnx_')            # nomi interni del modulo generato


class ErroreGuscio(Exception):
    pass


def testo_c(s):
    """stringa C (e SystemVerilog) sicura: ogni byte fuori da [A-Za-z0-9_./$:-] in ottale (revisione gstack del giro 1:
    un nome con `\\` o `"` cambiava il nome o il codice generato)."""
    out = []
    for b in s.encode('utf-8', 'surrogatepass'):
        c = chr(b)
        out.append(c if re.match(r'[A-Za-z0-9_./$:-]', c) else f'\\{b:03o}')
    return '"' + ''.join(out) + '"'


def porte_da_verilog(file_v, top):
    """{porta: (signed, intervallo)} letto dall'albero di Verilator (`--json-only`) del modulo `top`; intervallo =
    (sinistra, destra) come scritto nel sorgente (`[0:7]`, `[8:1]`...), o None per 1 bit o per un tipo senza intervallo
    semplice (struct, typedef di struct: il guscio scrive [w-1:0]). Porte ANSI (`varType PORT`) e alla vecchia maniera
    (`output [7:0] q; reg [7:0] q;`: `varType VAR`), tutte con `isPrimaryIO` (revisori del giro 2)."""
    verilator = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst', 'bin', 'verilator')
    with tempfile.TemporaryDirectory() as d:
        r = subprocess.run([verilator, '--json-only', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top,
                            '-Mdir', d, *file_v], capture_output=True, text=True)
        if r.returncode:
            raise ErroreGuscio(f'Verilator --json-only (segno delle porte) si è fermato: {r.stderr[-500:]}')
        albero = json.load(open(os.path.join(d, f'V{top}.tree.json')))
    tipi, moduli = {}, []

    def visita(n):
        if isinstance(n, dict):
            if 'addr' in n and n.get('type', '').endswith('DTYPE'):
                tipi[n['addr']] = n
            if n.get('type') == 'MODULE':
                moduli.append(n)
            for v in n.values():
                visita(v)
        elif isinstance(n, list):
            for v in n:
                visita(v)
    visita(albero)
    cima = [m for m in moduli if m.get('name') == top]
    if len(cima) != 1:
        raise ErroreGuscio(f'segno delle porte: {len(cima)} moduli {top} nell\'albero di Verilator')
    porte = {}
    for n in cima[0].get('stmtsp', []):          # le porte sono dichiarazioni dirette del modulo
        if isinstance(n, dict) and n.get('type') == 'VAR' and n.get('isPrimaryIO'):
            # un tipo con nome (typedef, anche in un package o uno dentro l'altro; enum; parametro di tipo) non ha
            # l'intervallo: si segue fino al tipo che lo ha (revisori del giro 3). REFDTYPE e PARAMTYPEDTYPE hanno in
            # dtypep il tipo già risolto, ENUMDTYPE ha in refDTypep il tipo di base.
            tipo, segno, visti = tipi.get(n.get('dtypep'), {}), False, set()
            while tipo and not tipo.get('range') and tipo.get('addr') not in visti:
                visti.add(tipo.get('addr'))
                segno = segno or bool(tipo.get('signed'))
                t = tipo.get('type')
                if t in ('REFDTYPE', 'PARAMTYPEDTYPE'):
                    dopo = tipo.get('dtypep') if tipo.get('dtypep') != tipo.get('addr') else tipo.get('refDTypep')
                elif t == 'ENUMDTYPE':
                    dopo = tipo.get('refDTypep')
                else:
                    break
                tipo = tipi.get(dopo, {})
            segno = segno or bool(tipo.get('signed'))
            m = re.fullmatch(r'(-?\d+):(-?\d+)', str(tipo.get('range') or ''))
            porte[n['name']] = (segno, (int(m.group(1)), int(m.group(2))) if m else None)
    return porte


def classifica(f, senza):
    """-> (ingressi [(nome, w)], uscite [(nome, w, tipo, valore)]) dal solo FNX-IR (prima di compilare); tipo = 'reg'
    (valore = nome del registro), 'const' (valore = la costante) o 'x' (in `senza`). Si ferma (ErroreGuscio) sulle
    uscite che non sono registri né costanti e non sono in `senza`."""
    if not f.clock:
        raise ErroreGuscio('il chip non ha un clock (solo combinatorio): le uscite dipendono dagli ingressi dello '
                           'stesso istante, è G3')
    uscite, g3 = [], []
    for n, v in f.uscite:
        w = f.larghezza(v)
        if v in f.regs:
            uscite.append((n, w, 'reg', f.regs[v]['nome']))
        elif v in f.nodi and f.nodi[v][0] == 'const':
            uscite.append((n, w, 'const', f.nodi[v][3][0] % (1 << w)))
        elif n in senza:
            uscite.append((n, w, 'x', None))
        else:
            g3.append(n)
    if g3:
        raise ErroreGuscio(f'{len(g3)} uscite non sono registri né costanti (G3: dipendono da logica dopo i registri o '
                           f'da ingressi dello stesso ciclo): {", ".join(g3[:20])}; con --senza restano a X')
    ignoti = sorted(set(senza) - {n for n, _v in f.uscite})
    if ignoti:
        raise ErroreGuscio(f'--senza: uscite che il chip non ha: {ignoti}')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    for n in [f.clock] + [n for n, _w in ingressi] + [u[0] for u in uscite]:
        if not NOME_OK.match(n) or RISERVATI.match(n):
            raise ErroreGuscio(f'porta {n}: nome che il guscio generato non sa scrivere (o che comincia con fnx_)')
    return ingressi, uscite


def controlla_programma(p, ingressi, uscite):
    """-> ingressi [(nome, w, passato)]: passato = il programma del motore ha l'ingresso (un ingresso che il chip non
    usa può non esserci). Si ferma se il registro di un'uscita non è nel programma."""
    for n, _w, t, r in uscite:
        if t == 'reg' and r not in p.registri:
            raise ErroreGuscio(f'uscita {n}: il registro {r} non è nel programma del motore')
    return [(n, w, n in p.ingressi) for n, w in ingressi]


def _decl(w, segno=False, intervallo=None):
    # anche [0:0] scritto nel sorgente resta [0:0]: senza intervallo `dut.q[0]` non si costruisce (revisore gstack
    # del giro 3); per una porta di 1 bit senza intervallo Verilator non dà `range`
    if intervallo and abs(intervallo[0] - intervallo[1]) + 1 == w:
        rng = f'[{intervallo[0]}:{intervallo[1]}] '
    else:
        rng = f'[{w - 1}:0] ' if w > 1 else ''
    return ('signed ' if segno else '') + rng


def testo_sv(top, clock, ingressi, uscite, fnxm, sha, porte, inizi):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w) for n, w, t, _v in uscite if t == 'reg']
    # anche le uscite costanti sono `reg` con il valore nella dichiarazione, controllate a ogni fronte come quelle a
    # registro: nel chip possono essere un registro che il banco scrive da fuori (revisori del giro 4)
    tipo_porta = {'reg': 'reg', 'const': 'reg', 'x': 'wire'}
    def dp(n, w):
        s, rng = porte.get(n, (False, None))
        return _decl(w, s, rng)
    # le uscite a registro hanno il valore iniziale del registro già nella dichiarazione, così valgono giuste anche al
    # tempo 0 prima dell'`initial` del guscio (revisore esterno del giro 2)
    decl_porte = [(clock, f'  input wire {clock}')] + \
        [(n, f'  input wire {dp(n, w)}{n}') for n, w, _x in ingressi] + \
        [(n, f'  output {tipo_porta[t]} {dp(n, w)}{n}' + (f" = {w}'h{inizi[n]:x}" if t == 'reg' else '') +
          (f" = {w}'h{v:x}" if t == 'const' else '')) for n, w, t, v in uscite]
    if porte:   # l'ordine del sorgente, per le istanze con le porte per posizione (revisore esterno del giro 4)
        ordine = list(porte)
        decl_porte.sort(key=lambda d: ordine.index(d[0]))
    decl_porte = [d for _n, d in decl_porte]
    a_in = [f'input logic {_decl(w)}{n}' for n, w in passati]
    a_out = [f'output bit {_decl(w)}{n}' for n, w in reg_out]
    r = [f'// generato da lab/rtl-fpga/g1-g2/genera.py (G1): guscio del chip {top}. Il chip gira nel modello del motore',
         f'// (sha256 del file .fnxm {sha}); a ogni fronte di salita di {clock} il guscio passa gli',
         '// ingressi al motore, fa un Vcycle e mette sulle uscite il valore dei registri dopo il fronte.',
         ('// Porte: stessi nomi, larghezze, intervalli, segno e ordine del chip (connessione per nome o per posizione).'
          if porte else '// Porte: stessi nomi e larghezze del chip, senza segno, intervalli [w-1:0], ordine clock, '
          'ingressi, uscite:\n// collegare solo per nome.')]
    senza = [n for n, _w, t, _v in uscite if t == 'x']
    if senza:
        r.append(f'// Uscite lasciate a X (non sono registri né costanti, G3; scelte con --senza): {", ".join(senza)}')
    costanti = [n for n, _w, t, _v in uscite if t == 'const']
    if costanti:
        r.append(f'// Uscite costanti nel FNX-IR: {", ".join(costanti)}')
    non_passati = [n for n, _w, x in ingressi if not x]
    if non_passati:
        r.append(f'// Ingressi che il programma del motore non usa (valore non passato): {", ".join(non_passati)}')
    # gli argomenti delle funzioni DPI si chiamano come le porte: il chandle si chiama fnx_g (i nomi fnx_ sono
    # vietati alle porte), così una porta `g` non si scontra (revisore esterno del giro 1)
    r += [f'module {top} (', ',\n'.join(decl_porte), ');',
          f'  import "DPI-C" function chandle fnxg_{top}_apri(input string fnx_file);',
          f'  import "DPI-C" function string fnxg_{top}_errore(input chandle fnx_g);',
          f'  import "DPI-C" function void fnxg_{top}_x_ferma(input chandle fnx_g);',
          f'  import "DPI-C" function int fnxg_{top}_iniziali(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_out) + ');',
          f'  import "DPI-C" function int fnxg_{top}_ciclo(input chandle fnx_g' +
          ''.join(f', {x}' for x in a_in + a_out) + ');',
          f'  import "DPI-C" function void fnxg_{top}_chiudi(input chandle fnx_g);',
          '  chandle fnx_g;',
          '  string fnx_file;']
    r += [f'  bit {_decl(w)}fnx_t_{n};' for n, w in reg_out]
    r += [f"  assign {n} = 'x;" for n in senza]
    copia_bloccante = ' '.join(f'{n} = fnx_t_{n};' for n, _w in reg_out)
    copia = ' '.join(f'{n} <= fnx_t_{n};' for n, _w in reg_out)
    t_out = ''.join(f', fnx_t_{n}' for n, _w in reg_out)
    r += ['  initial begin',
          f'    if (!$value$plusargs("FNXM_{top}=%s", fnx_file)) fnx_file = {testo_c(fnxm)};',
          f'    fnx_g = fnxg_{top}_apri(fnx_file);',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(null));',
          f'    if ($test$plusargs("FNXG_X_FERMA")) fnxg_{top}_x_ferma(fnx_g);',
          f'    if (fnxg_{top}_iniziali(fnx_g{t_out}) != 0) $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          f'    {copia_bloccante}',
          '  end',
          '  // al fronte: gli ingressi letti qui sono quelli del ciclo che finisce (il banco li cambia dopo il fronte)',
          f'  always @(posedge {clock}) begin',
          f'    if (fnx_g == null) $fatal(1, "guscio {top}: fronte di {clock} prima che il guscio sia aperto");',
          # un'uscita a registro scritta da fuori (`dut.q = ...`, force) cambierebbe solo la porta e non il registro
          # nel motore: il guscio si ferma invece di dare valori sbagliati (revisore esterno del giro 3)
          *[f'    if ({n} !== fnx_t_{n}) $fatal(1, "guscio {top}: l\'uscita {n} e\' stata scritta da fuori (scrittura '
            f'gerarchica o force): il suo registro sta nel motore, il guscio non lo sa fare");' for n, _w in reg_out],
          *[f"    if ({n} !== {w}'h{v:x}) $fatal(1, \"guscio {top}: l'uscita costante {n} e' stata scritta da fuori "
            f"(scrittura gerarchica o force): nel guscio vale sempre {w}'h{v:x}\");"
            for n, w, t, v in uscite if t == 'const'],
          f'    if (fnxg_{top}_ciclo(fnx_g' + ''.join(f', {n}' for n, _w in passati) + t_out + ') != 0)',
          f'      $fatal(1, "guscio {top}: %s", fnxg_{top}_errore(fnx_g));',
          f'    {copia}',
          '  end',
          f'  final fnxg_{top}_chiudi(fnx_g);',
          'endmodule']
    return '\n'.join(r) + '\n'


def testo_cpp(top, ingressi, uscite, sha):
    passati = [(n, w) for n, w, x in ingressi if x]
    reg_out = [(n, w, v) for n, w, t, v in uscite if t == 'reg']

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
         tabella('char *const', 'NOMI_IN', [testo_c(n) for n, _w in passati]),
         tabella('int', 'W_IN', [str(w) for _n, w in passati]),
         tabella('char *const', 'NOMI_OUT', [testo_c(rr) for _n, _w, rr in reg_out]),
         tabella('int', 'W_OUT', [str(w) for _n, w, _r in reg_out]),
         tabella('int', 'TIPO_OUT', ['FNXN_REG' for _ in reg_out]),
         f'static const int N_IN = {len(passati)}, N_OUT = {len(reg_out)};',
         '',
         'extern "C" {',
         f'void *fnxg_{top}_apri(const char *file) {{',
         f'    return fnxg_apri(file, {testo_c(top)}, SHA, N_IN, NOMI_IN, W_IN, N_OUT, NOMI_OUT, W_OUT, TIPO_OUT);',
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


def genera(top, f, cartella, senza=(), F=1, porte_v=None):
    """porte_v: {porta: (signed, intervallo)} (porte_da_verilog) o {} se nessuna porta ha segno (intervalli [w-1:0])."""
    if not NOME_OK.match(top) or RISERVATI.match(top):
        raise ErroreGuscio(f'nome del chip {top}: il guscio generato non lo sa scrivere')
    ingressi, uscite = classifica(f, set(senza))
    porte = {f.clock} | {n for n, _w in ingressi} | {u[0] for u in uscite}
    if porte_v and set(porte_v) != porte:
        raise ErroreGuscio(f'porte del sorgente diverse da quelle del FNX-IR: {sorted(set(porte_v) ^ porte)[:10]}')
    porte_v = porte_v or {}
    larghezze = {f.clock: 1, **{n: w for n, w in ingressi}, **{u[0]: u[1] for u in uscite}}
    for n, (_s, rng) in porte_v.items():
        if rng and abs(rng[0] - rng[1]) + 1 != larghezze[n]:
            raise ErroreGuscio(f'porta {n}: intervallo [{rng[0]}:{rng[1]}] nel sorgente, larga {larghezze[n]} nel FNX-IR')
    if porte_v.get(f.clock, (False, None))[0]:
        raise ErroreGuscio(f'il clock {f.clock} è signed')
    per_nome = {d['nome']: d for d in f.regs.values()}
    inizi = {n: per_nome[r]['init'] for n, _w, t, r in uscite if t == 'reg'}
    p, fnxm, info = PR.prepara(f, cartella, top, F=F)
    ingressi = controlla_programma(p, ingressi, uscite)
    testo = open(fnxm, 'rb').read()
    sha = hashlib.sha256(testo).hexdigest()
    fnxm = os.path.abspath(fnxm)
    with open(os.path.join(cartella, f'guscio_{top}.sv'), 'w') as fh:
        fh.write(testo_sv(top, f.clock, ingressi, uscite, fnxm, sha, porte_v, inizi))
    with open(os.path.join(cartella, f'guscio_{top}.cpp'), 'w') as fh:
        fh.write(testo_cpp(top, ingressi, uscite, sha))
    res = [f'chip {top}: clock {f.clock}, F = {F}, k = {info.get("k")}, VCPL {info.get("vcpl")}, core {len(p.core)}, '
           f'scambi {len(p.scambi)}',
           f'ingressi {len(ingressi)} (non usati dal motore: {[n for n, _w, x in ingressi if not x]})',
           f'uscite a registro {sum(1 for u in uscite if u[2] == "reg")}; costanti: '
           f'{[u[0] for u in uscite if u[2] == "const"]}; a X (--senza): {[u[0] for u in uscite if u[2] == "x"]}',
           f'porte signed: {sorted(n for n, (s, _r) in porte_v.items() if s)}; intervalli diversi da [w-1:0]: '
           f'{sorted(n for n, (_s, r) in porte_v.items() if r and r != (larghezze[n] - 1, 0))}',
           f'larghezze: {sorted({w for _n, w, _x in ingressi} | {u[1] for u in uscite})}',
           f'file .fnxm {fnxm}, sha256 {sha}']
    with open(os.path.join(cartella, f'guscio_{top}.txt'), 'w') as fh:
        fh.write('\n'.join(res) + '\n')
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--top', required=True)
    ap.add_argument('--verilog', nargs='+')
    ap.add_argument('--fnx')
    ap.add_argument('--nessun-segno', action='store_true')
    ap.add_argument('-o', required=True)
    ap.add_argument('--senza', default='')
    ap.add_argument('--F', type=int, default=1)
    a = ap.parse_args()
    if not a.verilog and not a.fnx:
        ap.error('serve --verilog, --fnx o tutti e due')
    if not a.verilog and not a.nessun_segno:
        ap.error('con il solo --fnx il segno delle porte non si conosce: dare anche --verilog, o --nessun-segno')
    try:
        try:
            f = PR.fnx_da_testo(open(a.fnx).read()) if a.fnx else PR.fnx_da_verilog(a.verilog, a.top)
        except ErroreGuscio:
            raise
        except Exception as e:      # errori del convertitore o del FNX-IR: un messaggio, non un traceback
            raise ErroreGuscio(f'convertitore o FNX-IR: {type(e).__name__}: {e}')
        if f.nome != a.top:
            raise ErroreGuscio(f'il FNX-IR è del modulo {f.nome}, non di {a.top}')
        porte_v = porte_da_verilog(a.verilog, a.top) if a.verilog else {}
        res = genera(a.top, f, a.o, [x for x in a.senza.split(',') if x], a.F, porte_v)
    except ErroreGuscio as e:
        raise SystemExit(f'genera.py: {e}')
    print('\n'.join(res))


if __name__ == '__main__':
    main()
