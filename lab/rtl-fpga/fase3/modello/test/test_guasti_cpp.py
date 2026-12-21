"""Prova delle prove del modello C++ (MODELLO-CPP.md §3 punto 2): ogni guasto messo apposta in `motore.cpp` o in
`veloce.py` deve far fallire almeno una prova fra `test_doppio.py` (tutte le sue prove, due giri) e `test_fuzz.py`
(programmi grezzi a caso, 2 semi da 3.000); ogni guasto in `corri.cpp` o nel lettore del `.fnxm` (`motore.cpp`
compilato dentro `corri`) deve far fallire `test_corri.py` (300 programmi e le prove di `corri`).

Ogni guasto è una sostituzione di testo nel sorgente (che deve comparire una volta sola); il sorgente guasto si
compila in una cartella a parte e le prove girano sulla sua libreria. Esce con 1 se un guasto passa inosservato.
Uso: python3 test/test_guasti_cpp.py [nome del guasto]   (dalla cartella modello/).

Fase 3 (copia di `fase2/modello/test/test_guasti_cpp.py`): le prove girano in v2 (FNX_ISA=2: `test_doppio` con le
prove v2 di `test_modello`, `test_fuzz` v2) e in più `test_v2.py`; guasti nuovi per la regola v2 e per la traccia.
"""
import importlib.util
import os
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..')]
os.environ['FNX_ISA'] = '2'
import veloce  # noqa: E402
import test_v2  # noqa: E402
import test_doppio  # noqa: E402
import test_fuzz  # noqa: E402

CPP = open(veloce.SORGENTE).read()
PY = open(os.path.join(QUI, '..', 'veloce.py')).read()
CORRI = open(os.path.join(QUI, '..', 'corri.cpp')).read()

GUASTI = {
    # semantica delle istruzioni
    'SET a 8 bit': ('cpp', 'case SET: val = (uint16_t)e.v;', 'case SET: val = (uint16_t)(e.v & 0xFF);'),
    'riporto della somma perso': ('cpp', 'val = (uint16_t)s; carry = (uint8_t)(s >> 16);', 'val = (uint16_t)s; carry = 0;'),
    'ADDC senza riporto in ingresso': ('cpp', '(e.op == ADDC ? gc(e.c) : 0)', '(e.op == ADDC ? 0 : 0)'),
    'prestito al rovescio': ('cpp', 'carry = a < b + bi ? 1 : 0;', 'carry = a > b + bi ? 1 : 0;'),
    'SUBB senza prestito in ingresso': ('cpp', 'int bi = e.op == SUBB ? gc(e.c) : 0;', 'int bi = 0;'),
    'GETC legge V': ('cpp', 'case GETC: val = gc(e.a);', 'case GETC: val = g(e.a);'),
    'MUL come somma': ('cpp', 'val = (uint16_t)(a * b); break; }', 'val = (uint16_t)(a + b); break; }'),
    'MULH di 15': ('cpp', 'val = (uint16_t)((a * b) >> 16);', 'val = (uint16_t)((a * b) >> 15);'),
    'AND come OR': ('cpp', 'val = a & b;', 'val = a | b;'),
    'OR come XOR': ('cpp', 'val = a | b;', 'val = a ^ b;'),
    'XOR come OR': ('cpp', 'val = a ^ b;', 'val = a | b;'),
    'SHL corto': ('cpp', 'case SHL: val = (uint16_t)(g(e.a) << e.k);', 'case SHL: val = (uint16_t)(g(e.a) << (e.k & 7));'),
    'SHR corto': ('cpp', 'case SHR: val = (uint16_t)(g(e.a) >> e.k);', 'case SHR: val = (uint16_t)(g(e.a) >> (e.k & 7));'),
    'SRA senza segno': ('cpp', 'case SRA: val = (uint16_t)(s16(g(e.a)) >> e.k);', 'case SRA: val = (uint16_t)(g(e.a) >> e.k);'),
    'FSHR con le parole scambiate': ('cpp', 'val = (uint16_t)(((b << 16) | a) >> e.k);', 'val = (uint16_t)(((a << 16) | b) >> e.k);'),
    'SLICE un bit in meno': ('cpp', '& ((1u << e.w) - 1));', '& ((1u << (e.w - 1)) - 1));'),
    'SEQ al rovescio': ('cpp', 'val = a == b;', 'val = a != b;'),
    'SLTU con uguale': ('cpp', 'case SLTU: { int a = g(e.a), b = g(e.b); val = a < b;', 'case SLTU: { int a = g(e.a), b = g(e.b); val = a <= b;'),
    'SLTS senza segno': ('cpp', 'int a = s16(g(e.a)), b = s16(g(e.b));', 'int a = g(e.a), b = g(e.b);'),
    'MUX al rovescio': ('cpp', 'val = (cc & 1) ? a : b;', 'val = (cc & 1) ? b : a;'),
    'LUT con a e b scambiati': ('cpp', 'int idx = ((a >> i) & 1) | (((b >> i) & 1) << 1)', 'int idx = ((b >> i) & 1) | (((a >> i) & 1) << 1)'),
    # modo controllato: regole strette
    'latenza L - 1': ('cpp', 'int core = e.core, vis = ciclo + L;', 'int core = e.core, vis = ciclo + L - 1;'),
    'lettura in volo non controllata': ('cpp', 'it->second.first <= ciclo && ciclo < it->second.second)\n                throw Errore{chi + ": legge r"',
                                        'false)\n                throw Errore{chi + ": legge r"'),
    'doppio effetto non controllato': ('cpp', 'it != in_volo.end() && it->second.second > ciclo)', 'false)'),
    'VCPL non controllato (registri)': ('cpp', 'if (visibile > p.vcpl)', 'if (false)'),
    'VCPL non controllato (LST)': ('cpp', '                    if (vis > p.vcpl)\n                        throw Errore{chi + ": effetto visibile al ciclo " + std::to_string(vis) + ", dopo VCPL = " +\n                                     std::to_string(p.vcpl)};\n                    mem_volo',
                                   '                    mem_volo'),
    'collisione non controllata': ('cpp', 'if (ck != collegamenti.end())', 'if (false)'),
    'arrivi doppi non controllati': ('cpp', 'if (ak != arrivi.end())', 'if (false)'),
    'invio arriva un ciclo prima': ('cpp', "scrivi(p.indice.at({f, e.dest}), e.rd, val, 0, ciclo + 1, cc + 1, chi, 'n');",
                                    "scrivi(p.indice.at({f, e.dest}), e.rd, val, 0, ciclo + 1, cc, chi, 'n');"),
    'percorso prima in y': ('cpp', 'int passi[2] = {((xd - x) % p.NX + p.NX) % p.NX, ((yd - y) % p.NY + p.NY) % p.NY};',
                            'int passi[2] = {0, ((yd - y) % p.NY + p.NY) % p.NY + ((xd - x) % p.NX + p.NX) % p.NX};'),
    'casella fuori tabella non controllata': ('cpp', 'if (kc == p.casella.end())\n                        throw',
                                              'if (kc == p.casella.end() && false)\n                        throw'),
    'casella doppia non controllata': ('cpp', 'if (scritte.count(kc->second))', 'if (false)'),
    'LLD in volo non controllata (primo Vcycle)': ('cpp', 'mv != mem_volo.end() && mv->second.first <= ciclo', 'false && mv->second.first <= ciclo'),
    'finestra LST corta (primo Vcycle)': ('cpp', 'mem_volo[chiave(core, ind)] = {ciclo + 1, vis};', 'mem_volo[chiave(core, ind)] = {ciclo + 2, vis};'),
    'indirizzo fuori non controllato (LLD, primo Vcycle)': ('cpp', '                    int ind = e.base + g(e.a);\n                    if (ind >= p.W)',
                                                            '                    int ind = e.base + g(e.a);\n                    if (false)'),
    'LST senza predicato (primo Vcycle)': ('cpp', "if (pr & 1) {\n                        effetti[vis].push_back({'m', core, ind, val, 0});",
                                           "if (true) {\n                        effetti[vis].push_back({'m', core, ind, val, 0});"),
    # modo veloce
    'primo Vcycle non controllato': ('cpp', 'if (k == 0 && !solo_veloce) controllato(); else veloce();', 'veloce();'),
    'invio applicato subito (R3)': ('cpp', 'pend.push_back({e.dest_i, e.rd, VV[e.a], 0});',
                                    'V[(size_t)e.dest_i * p.R + e.rd] = VV[e.a]; C[(size_t)e.dest_i * p.R + e.rd] = 0;'),
    'indirizzo fuori non controllato (LLD, veloce)': ('cpp', '                    int ind = e.base + VV[e.a];\n                    if (ind >= p.W)',
                                                      '                    int ind = e.base + VV[e.a] % p.W;\n                    if (ind >= p.W)'),
    'indirizzo fuori non controllato (LST, veloce)': ('cpp', '                    int ind = e.base + VV[e.a];\n                    uint16_t val = VV[e.b], pr = VV[e.c];\n                    if (ind >= p.W)',
                                                      '                    int ind = (e.base + VV[e.a]) % p.W;\n                    uint16_t val = VV[e.b], pr = VV[e.c];\n                    if (ind >= p.W)'),
    'LLD in volo non controllata (veloce)': ('cpp', 'if (x.ind == ind && x.primo <= ciclo && ciclo < x.vis)', 'if (false)'),
    'finestra LST corta (veloce)': ('cpp', 'q.push_back({ind, ciclo + 1, ciclo + L});', 'q.push_back({ind, ciclo + 1, ciclo + L - 1});'),
    'LST senza predicato (veloce)': ('cpp', 'if (pr & 1) {\n                        pend_m.push_back', 'if (true) {\n                        pend_m.push_back'),
    'riporto non scritto (veloce)': ('cpp', 'C[(size_t)s.core * p.R + s.r] = s.carry; }', '}'),
    'LLD legge la memoria del core sbagliato (veloce)': ('cpp', 'pend.push_back({core, e.rd, M[(size_t)core * p.W + ind], 0});',
                                                          'pend.push_back({core, e.rd, M[(size_t)(core ? core - 1 : 0) * p.W + ind], 0});'),
    # fine del Vcycle
    'bit sopra la larghezza non controllati': ('cpp', 'if (alti < 16 && (x >> alti))\n            throw Errore{nome', 'if (false)\n            throw Errore{nome'),
    'bit sopra la larghezza della memoria non controllati': ('cpp', 'if (alti < 16 && (x >> alti))\n            throw Errore{mm.nome', 'if (false)\n            throw Errore{mm.nome'),
    'caselle non scritte non controllate': ('cpp', 'if (!mancanti.empty()) {', 'if (false) {'),
    'scambio senza C = 0': ('cpp', 'v(d.core, d.r) = (uint16_t)caselle[i]; c(d.core, d.r) = 0; }', 'v(d.core, d.r) = (uint16_t)caselle[i]; }'),
    'scambio non consegnato': ('cpp', 'v(d.core, d.r) = (uint16_t)caselle[i]; c(d.core, d.r) = 0; }', 'c(d.core, d.r) = 0; }'),
    'copie non controllate': ('cpp', 'if (v(cp[i].core, cp[i].r) != v(n.parole[i].core, n.parole[i].r))', 'if (false)'),
    'copia senza controllo della larghezza': ('cpp', '                valore(n.nome, n.w, cp);', ''),
    'copie solo nella prima parola': ('cpp', 'for (size_t i = 0; i < cp.size(); i++)\n                    if (v(cp[i]', 'for (size_t i = 0; i < 1; i++)\n                    if (v(cp[i]'),
    'scambio solo alla prima destinazione': ('cpp', 'c(d.core, d.r) = 0; }', 'c(d.core, d.r) = 0; break; }'),
    'caselle mancanti: 4 nel testo': ('cpp', 'i < mancanti.size() && i < 5;', 'i < mancanti.size() && i < 4;'),
    'VCPL non controllato (XSEND)': ('cpp', 'scritta due volte nello stesso Vcycle"};\n                    if (vis > p.vcpl)', 'scritta due volte nello stesso Vcycle"};\n                    if (false)'),
    'uscite lette dopo lo scambio': ('cpp', 'if (foto.empty()) {', 'if (true) {'),
    'prestito senza quello in ingresso': ('cpp', 'carry = a < b + bi ? 1 : 0;', 'carry = a < b ? 1 : 0;'),
    'bit sopra la larghezza: resto 15 non controllato': ('cpp', 'if (alti < 16 && (x >> alti))\n            throw Errore{nome', 'if (alti < 15 && (x >> alti))\n            throw Errore{nome'),
    'bit sopra la larghezza della memoria: resto 15 non controllato': ('cpp', 'if (alti < 16 && (x >> alti))\n            throw Errore{mm.nome', 'if (alti < 15 && (x >> alti))\n            throw Errore{mm.nome'),
    'indirizzo fuori non controllato (LST, primo Vcycle)': ('cpp', 'uint16_t val = g(e.b), pr = g(e.c);\n                    if (ind >= p.W)', 'uint16_t val = g(e.b), pr = g(e.c);\n                    if (false)'),
    'riporto letto in volo': ('cpp', '-> uint8_t { leggi(core, r, chi); return c(core, r); };', '-> uint8_t { return c(core, r); };'),
    'istruzione sconosciuta non fermata': ('cpp', '                    if (e.op == NUM_OP)\n                        throw', '                    if (false)\n                        throw'),
    'base limitata a W nel lettore': ('cpp', 'e.base <= 0x7FFF &&', 'e.base <= p.W &&'),
    'lista degli LST non svuotata fra i Vcycle': ('cpp', 'for (auto &x : lst) x.clear();', ''),
    'FSHR legge prima a': ('cpp', 'uint32_t b = g(e.b); uint32_t a = g(e.a);', 'uint32_t a = g(e.a); uint32_t b = g(e.b);'),
    'numeri del file troncati a int': ('lettore', 'if (x < INT32_MIN || x > INT32_MAX)', 'if (false)'),
    # corri.cpp (provato da test_corri)
    'corri: parole degli ingressi da 3 cifre': ('corri', 'long ini = std::max(0L, fine - 4);', 'long ini = std::max(0L, fine - 3);'),
    'corri: riporto degli ingressi non azzerato': ('corri', 'm->v(q.core, q.r) = valore[i][j]; m->c(q.core, q.r) = 0;', 'm->v(q.core, q.r) = valore[i][j];'),
    'corri: larghezza degli ingressi non controllata': ('corri', 'if (bit > in.w) {', 'if (false) {'),
    'corri: nomi doppi non controllati': ('corri', 'if (registri.count(mm.nome)) {', 'if (false) {'),
    'lettore: core fuori da F e NX·NY': ('lettore', 'limite(f >= 0 && f < p.F && c >= 0 && c < p.NX * p.NY && !p.indice.count({f, c}), "core");', ''),
    'lettore: NX·NY senza tetto': ('lettore', '(long)p.NX * p.NY <= 2048', 'true'),
    'lettore: memoria di profondità 0': ('lettore', 'm.prof >= 1', 'm.prof >= 0'),
    'lettore: parole per voce senza tetto': ('lettore', 'm.ppv <= 4096', 'true'),
    'lettore: valori iniziali oltre 16 bit': ('lettore', 'a < p.R && b >= 0 && b <= 0xFFFF', 'a < p.R'),
    'lettore: tabella oltre 16 bit': ('lettore', 'limite(y >= 0 && y <= 0xFFFF, "tabella");', ''),
    'corri: ingresso non tenuto fra i cambi': ('corri', '        if (it != cambi.end())\n            for (auto &cv : it->second) valore[cv.first] = cv.second;', '        for (auto &x : valore) std::fill(x.begin(), x.end(), 0);\n        if (it != cambi.end())\n            for (auto &cv : it->second) valore[cv.first] = cv.second;'),
    'stato delle memorie spostato': ('cpp', 'memcpy(out + i, &M[(size_t)mm.core * p.W + mm.base]', 'memcpy(out + i, &M[(size_t)mm.core * p.W + mm.base + 1]'),
    # fase 3: regola v2 nel lettore e traccia
    'v2: regola delle parti non ricontrollata nel lettore': ('cpp', 'if (p.Rn && e.op != NOP && e.op != NUM_OP) {', 'if (false) {'),
    'v2: SEND non controllato nel lettore': ('cpp', 'e.op == SEND ? e.rd >= p.R - p.Rn :', 'e.op == SEND ? true :'),
    'v2: Rn non controllato nel lettore': ('cpp', '(p.Rn & (p.Rn - 1)) == 0), "parametro Rn"', 'true), "parametro Rn"'),
    'v2: tetto Rn <= R/2 tolto nel lettore': ('cpp', 'p.Rn <= p.R / 2 &&', 'p.Rn <= p.R &&'),       # revisione P1, R3
    'v2: tetto Rn < R invece di R/2 nel lettore': ('cpp', 'p.Rn <= p.R / 2 &&', 'p.Rn < p.R &&'),           # giro 2, B1
    'v2: Rn = R/2 rifiutato nel lettore': ('cpp', 'p.Rn <= p.R / 2 &&', '2 * p.Rn < p.R &&'),               # giro 3, H1
    'v2: tetto R/2 arrotondato in su nel lettore': ('cpp', 'p.Rn <= p.R / 2 &&', 'p.Rn <= (p.R + 1) / 2 &&'),  # giro 3, N1
    'v2: messaggio con la posizione invece del core': ('cpp', 'fc_testo(p, e.core) + " ciclo "', 'std::to_string(e.core) + " ciclo "'),
    'v2: messaggio con il ciclo sbagliato': ('cpp', '" ciclo " + std::to_string(e.ciclo) +', '" ciclo " + std::to_string(e.a) +'),
    'traccia: SEND veloce al ciclo dell\'arrivo': ('cpp', '{e.arrivo + 1, e.dest_i,', '{e.arrivo, e.dest_i,'),
    'traccia: h senza y': ('cpp', '+ ((e.dest / p.NX - y) % p.NY + p.NY) % p.NY;', ';'),
    'traccia: pipeline veloce a t + L - 1': ('cpp', "traccia.push_back({ciclo + L, core, 'p', e.rd, val, carry});", "traccia.push_back({ciclo + L - 1, core, 'p', e.rd, val, carry});"),
    'traccia: LLD veloce senza valore': ('cpp', "traccia.push_back({ciclo + L, core, 'p', e.rd, M[(size_t)core * p.W + ind], 0});", "traccia.push_back({ciclo + L, core, 'p', e.rd, 0, 0});"),
    'traccia: LST veloce senza predicato': ('cpp', "                    if (pr & 1) {\n                        pend_m.push_back({core * p.W + ind, val});\n                        if (traccia_attiva)",
                                            "                    if (traccia_attiva && !(pr & 1)) traccia.push_back({ciclo + L, core, 'm', ind, val, 0});\n                    if (pr & 1) {\n                        pend_m.push_back({core * p.W + ind, val});\n                        if (traccia_attiva)"),
    'traccia: XSEND veloce senza valore': ('cpp', "traccia.push_back({ciclo + L, core, 'x', e.slot, VV[e.a], 0});", "traccia.push_back({ciclo + L, core, 'x', e.slot, 0, 0});"),
    'traccia: arrivo come pipeline (primo Vcycle)': ('cpp', "cc + 1, chi, 'n');", "cc + 1, chi, 'p');"),
    'traccia: riporto perso (primo Vcycle)': ('cpp', 'traccia.push_back({visibile, core, tipo, r, val, carry});', 'traccia.push_back({visibile, core, tipo, r, val, 0});'),
    'traccia: non svuotata a ogni Vcycle': ('cpp', '        traccia.clear();\n', ''),
    'traccia: un effetto per indice sbagliato': ('cpp', 'out[6 * i + 3] = t[i].chi;', 'out[6 * i + 3] = t[i].chi & 0xFF;'),
    # veloce.py
    'ingresso senza C = 0': ('py', "                    self.so.fnxm_scrivi_c(self.h, j, r, 0)\n", ''),
    'ingressi mancanti non controllati': ('py', '        if mancano:\n', '        if False:\n'),
    'testo dell\'errore senza surrogati': ('py', "raise ErroreModello(testo.decode('utf-8', 'surrogatepass'))", "raise ErroreModello(testo.decode('utf-8', 'replace'))"),
    'testo dell\'errore tagliato al NUL': ('py', "ctypes.string_at(self.so.fnxm_errore(self.h), self.so.fnxm_errore_lunghezza(self.h))", "ctypes.string_at(self.so.fnxm_errore(self.h))"),
    'parole di un registro al rovescio': ('py', "                v |= parole[i + j] << (16 * j)", "                v |= parole[i + n - 1 - j] << (16 * j)"),
}


def carica(dove, vecchio, nuovo, cartella):
    if dove in ('corri', 'lettore'):       # un eseguibile corri nella cartella a parte, provato da test_corri:
        base = CORRI if dove == 'corri' else CPP       # 'corri' = corri.cpp guasto, 'lettore' = motore.cpp guasto
        if base.count(vecchio) != 1:                    # (il lettore del .fnxm si prova con i file rovinati)
            raise SystemExit(f'guasto non applicabile ({base.count(vecchio)} volte): {vecchio!r}')
        sorgente = os.path.join(cartella, 'corri.cpp')
        with open(sorgente, 'w') as f:
            f.write(CORRI.replace(vecchio, nuovo) if dove == 'corri' else CORRI)
        with open(os.path.join(cartella, 'motore.cpp'), 'w') as f:      # corri.cpp include "motore.cpp" da qui
            f.write(CPP.replace(vecchio, nuovo) if dove == 'lettore' else CPP)
        eseguibile = os.path.join(cartella, 'corri')
        subprocess.run(['g++', '-std=c++17', '-O2', '-DSORGENTE_SHA="guasto"', sorgente, '-o', eseguibile],
                       check=True, capture_output=True)
        return eseguibile
    testo = CPP if dove == 'cpp' else PY
    if testo.count(vecchio) != 1:
        raise SystemExit(f'guasto non applicabile ({testo.count(vecchio)} volte): {vecchio!r}')
    testo = testo.replace(vecchio, nuovo)
    cpp = os.path.join(cartella, 'motore.cpp')
    with open(cpp, 'w') as f:
        f.write(CPP if dove == 'py' else testo)
    mod = veloce
    if dove == 'py':
        nome = os.path.join(cartella, 'veloce_guasto.py')
        with open(nome, 'w') as f:
            f.write(testo)
        spec = importlib.util.spec_from_file_location('veloce_guasto', nome)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        mod._SO = veloce.libreria()
        return mod
    vecchia = veloce._SO
    so = veloce.costruisci(percorso=cpp, cartella=cartella)
    return so, vecchia


def preso(mod):
    if isinstance(mod, str):               # un corri guasto
        import test_corri
        try:
            test_corri.tutte(mod, 300, 1)
        except KeyboardInterrupt:
            raise
        except BaseException:
            return True
        return False
    def v2():
        test_v2.T.MOD = mod
        try:
            for n, f in vars(test_v2).items():
                if n.startswith('prova_'):
                    f()
        finally:
            test_v2.T.MOD = test_v2.modello_rif
    for prova in (lambda: test_doppio.main(mod), v2, lambda: test_fuzz.prova(3000, 11, mod),
                  lambda: test_fuzz.prova(3000, 12, mod)):
        try:
            prova()
        except KeyboardInterrupt:
            raise
        except BaseException:              # anche SystemExit di test_fuzz e un crash della libreria in Python
            return True
    return False


def uno(nome):
    """un guasto, nel processo di adesso: esce con 0 se è preso, 3 se non è preso."""
    dove, vecchio, nuovo = GUASTI[nome]
    with tempfile.TemporaryDirectory() as d:
        r = carica(dove, vecchio, nuovo, d)
        if dove == 'cpp':
            veloce._SO = r[0]
            mod = veloce
        else:
            mod = r
        esito = preso(mod)
    raise SystemExit(0 if esito else 3)


def main():
    """ogni guasto in un processo a parte: un guasto che fa cadere la libreria (segnale) non ferma gli altri e conta
    come preso, perché nessuna prova passa."""
    if sys.argv[1:2] == ['--uno']:
        uno(sys.argv[2])
    scelti = [g for g in GUASTI if len(sys.argv) < 2 or g == sys.argv[1]]
    if not scelti:
        raise SystemExit(f'guasto sconosciuto: {sys.argv[1]}')
    persi, cadute = [], []
    for nome in scelti:
        r = subprocess.run([sys.executable, os.path.abspath(__file__), '--uno', nome], capture_output=True, text=True)
        if r.returncode == 0:
            stato = 'preso    '
        elif r.returncode == 3:
            stato = 'NON PRESO'
            persi.append(nome)
        elif r.returncode < 0:
            stato = f'preso (la libreria cade, segnale {-r.returncode})'
            cadute.append(nome)
        else:
            raise SystemExit(f'{nome}: il guasto non si prova (uscita {r.returncode}):\n{r.stdout[-1500:]}{r.stderr[-1500:]}')
        print(f'{stato} {nome}', flush=True)
    if persi:
        print(f'test_guasti_cpp: {len(persi)} guasti non presi: {persi}')
        raise SystemExit(1)
    print(f'test_guasti_cpp: {len(scelti)} guasti, tutti presi ({len(cadute)} facendo cadere la libreria)')

if __name__ == '__main__':
    main()
