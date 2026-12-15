"""Confronto ciclo per ciclo tra Verilator e l'interprete FNX-IR, guidati dallo stesso banco (decisione O1).

A ogni ciclo k: il banco dà gli ingressi I_k; si confrontano le uscite O_k; dopo il fronte si confrontano tutti i
registri e le memorie (per nome, H5) e l'hash dello stato. Alla prima differenza si ferma e la stampa.
Valori X (decisione P1): due Verilator con --x-assign 0 e 1; il confronto è stretto sui bit uguali nei due.
Limite dichiarato (revisione 22 e revisori esterni giri 26-27, MISURATO): una selezione `+:` o `-:` in parte o
del tutto fuori dal vettore. Per lo standard i bit fuori sono X; Verilator 5.054 dà lo stesso valore nei due modelli,
quindi quei bit restano stretti. Se CIRCT dà un altro valore il confronto si ferma (una fermata in più); se dà lo
stesso valore di Verilator passa, con un valore uguale a Verilator ma diverso dallo standard. Quali casi passano e
quali si fermano dipende dalla larghezza dell'indice e dal lato da cui la selezione esce: tabella nel contratto §5.
Altro limite dichiarato: Verilator definisce la macro VERILATOR, circt-verilog no; un design con `ifdef VERILATOR`
si ferma con una Differenza (stessa direzione prudente).
Limite dichiarato (revisore esterno giro 24): un registro dentro un blocco `generate` con nome ha in FNX-IR un nome
con il punto (`g_0.r`) che la mappa non traduce: il confronto si ferma per copertura (H5), niente resta nascosto.
Porte (H5): banco/verilator.py controlla che le porte del modello di Verilator siano esattamente quelle di FNX-IR.

Mappa dei nomi (S6, H5, I2, K3):
- registro FNX-IR "a/b/r" -> Verilator "TOP.<top>.a.b.r"; i registri `interno` non si confrontano;
- memoria strada Verilog: "TOP.<top>.<nome Verilog>", verso dell'indice dall'intervallo letto con VPI
  (crescente: elemento FNX = destra - i; decrescente: elemento FNX = i - destra);
- memoria strada firtool: "...<istanza>.<nome>_ext.Memory", indice diretto;
- strada firtool con `nomi` (S8g, banco/nomi_firtool.py): registri e memorie con i nomi finali di firtool (parole
  riservate rinominate); un nome che non si traduce conta come mancante (H5).
"""
import hashlib
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
import ops  # noqa: E402,F401  (toglie il limite delle cifre per i valori larghi nell'hash, vedi ops.py)


class Differenza(Exception):
    pass


class Mappa:
    def __init__(self, fnx, top, regs_v, mems_v, strada, nomi=None, cifre=None):
        self.regs = {}   # nome FNX -> nome Verilator
        self.mems = {}   # nome FNX -> (nome Verilator, funzione indice Verilog -> indice FNX)
        mancanti = []
        for d in fnx.regs.values():
            if d["interno"]:
                continue
            nv = f"TOP.{top}." + d["nome"].replace("/", ".") if nomi is None else nomi.registro(top, d["nome"])
            if nv is not None and nv in regs_v:
                self.regs[d["nome"]] = nv
            else:
                mancanti.append(d["nome"])
        for d in fnx.mems.values():
            if nomi is not None:  # S8g: nomi finali di firtool
                nv = nomi.memoria(top, d["nome"])
                cand = [nv] if nv is not None and nv in mems_v else []
            elif strada == "firrtl":
                fine = "." + d["nome"].replace("/", ".") + "_ext.Memory"
                cand = [k for k in mems_v if k.endswith(fine) or k == f"TOP.{top}." + d["nome"].replace("/", ".")]
            else:
                cand = [k for k in mems_v if k == f"TOP.{top}." + d["vnome"].replace("/", ".")]
            if len(cand) != 1:
                mancanti.append(f"{d['nome']} (memoria, candidati {cand})")
                continue
            nv = cand[0]
            sx, dx, _p = mems_v[nv]
            if strada == "firrtl":
                self.mems[d["nome"]] = (nv, lambda i: i)
            elif sx <= dx:
                self.mems[d["nome"]] = (nv, lambda i, dx=dx: dx - i)
            else:
                self.mems[d["nome"]] = (nv, lambda i, dx=dx: i - dx)
        # stessa forma in FNX-IR e in Verilator: profondità delle memorie (intervallo VPI e parole date) e
        # larghezza (cifre esadecimali di VPI = ceil(larghezza / 4)); una forma diversa conta come mancante (H5)
        for d in fnx.mems.values():
            if d["nome"] not in self.mems:
                continue
            sx, dx, parole = mems_v[self.mems[d["nome"]][0]]
            if abs(sx - dx) + 1 != d["profondita"] or len(parole) != d["profondita"]:
                mancanti.append(f"{d['nome']} (memoria: profondità FNX-IR {d['profondita']}, Verilator intervallo "
                                f"[{sx}:{dx}] con {len(parole)} parole)")
            elif cifre is not None and cifre.get(self.mems[d["nome"]][0]) != {-(-d["larghezza"] // 4)}:
                mancanti.append(f"{d['nome']} (memoria: larghezza FNX-IR {d['larghezza']}, cifre in Verilator "
                                f"{sorted(cifre.get(self.mems[d['nome']][0], ()))})")
        if cifre is not None:
            for d in fnx.regs.values():
                nv = self.regs.get(d["nome"])
                if nv is not None and cifre.get(nv) != {-(-d["larghezza"] // 4)}:
                    mancanti.append(f"{d['nome']} (registro: larghezza FNX-IR {d['larghezza']}, cifre in Verilator "
                                    f"{sorted(cifre.get(nv, ()))})")
        usati = [v[0] for v in self.mems.values()]
        for nv in {x for x in usati if usati.count(x) > 1}:
            mancanti.append(f"due memorie FNX-IR sulla stessa memoria Verilator {nv}")
        self.mancanti = mancanti
        nomi_v = set(self.regs.values()) | {v[0] for v in self.mems.values()}
        self.solo_verilator = sorted(k for k in list(regs_v) + list(mems_v) if k not in nomi_v)

    def da_verilator(self, regs_v, mems_v, fnx_mems_prof):
        s = {n: regs_v[nv] for n, nv in self.regs.items()}
        for n, (nv, f) in self.mems.items():
            parole = mems_v[nv][2]
            lista = [None] * fnx_mems_prof[n]
            for iv, val in parole.items():
                j = f(iv)
                if not 0 <= j < len(lista) or lista[j] is not None:
                    raise Differenza(f"memoria {n}: indice Verilator {iv} fuori da FNX-IR o ripetuto (H5)")
                lista[j] = val
            if None in lista:
                raise Differenza(f"memoria {n}: parole mancanti in Verilator (H5)")
            s[n] = lista
        return s


def hash_stato(stato, maschere):
    """Hash dei soli bit stretti (decisione P1): valore AND maschera, per nome, memorie parola per parola."""
    h = hashlib.sha256()
    for k in sorted(stato):
        v, m = stato[k], maschere[k]
        if isinstance(v, list):
            h.update(f"{k}={','.join(str(x & y) for x, y in zip(v, m))};".encode())
        else:
            h.update(f"{k}={v & m};".encode())
    return h.hexdigest()[:16]


def _maschera(a, b, w):
    return ~(a ^ b) & ((1 << w) - 1)


def confronta(interp, vl0, vl1, fnx, top, banco, cicli, strada="verilog", registro=None, nomi=None):
    """Interprete contro due Verilator (x-assign 0 e 1, decisione P1). Solleva Differenza alla prima differenza su un
    bit che nei due Verilator non dipende da X. Ritorna un dizionario di risultati."""
    regs_v, mems_v = vl0.stato_grezzo()
    mappa = Mappa(fnx, top, regs_v, mems_v, strada, nomi, getattr(vl0, "cifre", None))
    if mappa.mancanti:
        raise Differenza(f"copertura dei nomi sotto il 100% (H5): mancano in Verilator {mappa.mancanti}")
    prof = {d["nome"]: d["profondita"] for d in fnx.mems.values()}
    largh = {d["nome"]: d["larghezza"] for d in fnx.regs.values() if not d["interno"]}
    largh.update({d["nome"]: d["larghezza"] for d in fnx.mems.values()})
    larg_usc = {n: fnx.larghezza(v) for n, v in fnx.uscite}
    bit_x = 0          # bit-ciclo che dipendono da X (liberi)
    bit_stretti = 0    # bit-ciclo confrontati in modo stretto
    hash_finale = None
    stretti_nome = {**{n: 0 for n in largh}, **{"uscita " + n: 0 for n in larg_usc}}  # bit-ciclo stretti per nome (stato e uscite)
    k = 0
    for k in range(cicli):
        ingressi = banco.ingressi(k)
        for sim in (interp, vl0, vl1):
            sim.imposta(ingressi)
        oi, o0, o1 = interp.valuta(), vl0.valuta(), vl1.valuta()
        for n in oi:
            m = _maschera(o0[n], o1[n], larg_usc[n])
            stretti_nome["uscita " + n] += bin(m).count("1")
            if (oi[n] ^ o0[n]) & m:
                raise Differenza(f"ciclo {k}: uscita {n} diversa su bit stretti: interprete {oi[n]:#x}, "
                                 f"verilator {o0[n]:#x} (x-assign 1: {o1[n]:#x})")
        for n, mb in banco.usate(k, o0).items():
            if (o0[n] ^ o1[n]) & mb:
                raise Differenza(f"ciclo {k}: l'uscita {n} usata dal banco dipende da X: il banco non può scegliere")
        banco.osserva(k, o0)
        for sim in (interp, vl0, vl1):
            sim.fronte()
        si = interp.stato()
        r0, m0 = vl0.stato_grezzo()
        r1, m1 = vl1.stato_grezzo()
        s0 = mappa.da_verilator(r0, m0, prof)
        s1 = mappa.da_verilator(r1, m1, prof)
        maschere = {}
        for n, vi in si.items():
            w = largh[n]
            if isinstance(vi, list):
                ms = [_maschera(a, b, w) for a, b in zip(s0[n], s1[n])]
                maschere[n] = ms
                for j, (x, y, mm) in enumerate(zip(vi, s0[n], ms)):
                    if (y | s1[n][j]) >> w:
                        raise Differenza(f"ciclo {k}: memoria {n}[{j}] in Verilator ha bit oltre la larghezza "
                                         f"FNX-IR {w} (H5)")
                    if (x ^ y) & mm:
                        raise Differenza(f"ciclo {k}: memoria {n}[{j}] diversa su bit stretti: interprete {x:#x}, "
                                         f"verilator {y:#x} (x-assign 1: {s1[n][j]:#x})")
                    nb = bin(mm).count("1")
                    bit_stretti += nb
                    bit_x += w - nb
                    stretti_nome[n] += nb
            else:
                if (s0[n] | s1[n]) >> w:
                    raise Differenza(f"ciclo {k}: registro {n} in Verilator ha bit oltre la larghezza FNX-IR {w} (H5)")
                mm = _maschera(s0[n], s1[n], w)
                maschere[n] = mm
                if (vi ^ s0[n]) & mm:
                    raise Differenza(f"ciclo {k}: registro {n} diverso su bit stretti: interprete {vi:#x}, "
                                     f"verilator {s0[n]:#x} (x-assign 1: {s1[n]:#x})")
                nb = bin(mm).count("1")
                bit_stretti += nb
                bit_x += w - nb
                stretti_nome[n] += nb
        hash_finale = hash_stato(si, maschere)
        if registro is not None:
            registro.write(f"{k} {hash_finale}\n")
        if banco.finito:
            break
    return {"cicli": k + 1, "hash_finale": hash_finale, "registri_confrontati": len(mappa.regs),
            "memorie_confrontate": len(mappa.mems), "solo_verilator": mappa.solo_verilator,
            "bit_ciclo_stretti": bit_stretti, "bit_ciclo_x": bit_x,
            # nomi mai confrontati in modo stretto (sempre X in Verilator): il chiamante deve dichiararli
            "mai_stretti": sorted(n for n, c in stretti_nome.items() if c == 0)}
