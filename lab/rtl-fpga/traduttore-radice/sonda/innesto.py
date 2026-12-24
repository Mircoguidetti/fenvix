"""Prototipo: attacca radice2 al convertitore e al banco da fuori."""
import os, re, tempfile, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import radice2 as R
import case_items
import normalize
def without_empty_values(text):
    """circt-opt sometimes leaves a constant of zero bits inside a concatenation: it carries nothing, and the converter does not know it"""
    if not re.search(r"\bi0\b", text): return text
    out = []
    for l in text.split("\n"):
        if re.match(r'\s*%\S+ = "hw\.constant"\(\) <\{value = 0 : i0\}>', l): continue
        m = re.match(r'(\s*%\S+ = "comb\.concat"\()([^)]*)(\).* : \()([^)]*)(\) -> .*)$', l)
        if m:
            keep = [(a, t) for a, t in zip(m.group(2).split(", "), m.group(4).split(", ")) if t != "i0"]
            l = m.group(1) + ", ".join(a for a, _ in keep) + m.group(3) + ", ".join(t for _, t in keep) + m.group(5)
        out.append(l)
    return "\n".join(out)


def circt_error(text, path, top):
    """what circt-verilog has to say against a text"""
    with open(path, "w") as h: h.write(text)
    try: R.esegui([R.CB + "circt-verilog", "--import-only", "--timescale=1ns/1ps", f"--top={top}", path])
    except R.Errore as e: return str(e)
    return ""


def metti(P, C):
    C2, L = P.C2, sys.modules["leggi_mlir"]
    stato = {}
    vecchi_controlli = C.valori_iniziali_non_supportati
    def mlir(file_v, top, defs=()):
        tmp = tempfile.mkdtemp(prefix="radice_"); T = os.path.join(tmp, "unico.sv")
        try:
            text = R.testo_unico(file_v, defs)
            try:
                plain = normalize.without_unique(text); text = normalize.unique_if.explicit_check(plain, normalize.TOKEN)
                if text != plain: normalize.unique_if.check_functions(plain, lambda x: circt_error(x, os.path.join(tmp, "plain.sv"), top))
            except ValueError as e: raise C.ErroreConversione(str(e)) from None
            open(T, "w").write(text)
            for _ in range(3):   # a second reading only when a `case` word had to change
                try: ir = R.ir0(T, top); break
                except case_items.Rewrite as e: text = open(T).read(); open(T, "w").write(case_items.rewrite(text, e.args[0]))
            C.stato_senza_iniziale = lambda a, p: {"candidati": [], "array": [], "interfacce": []}
            trovati, est, _ = vecchi_controlli([T], top, ())
            import radice as RR
            cur = RR.INFO["curate"]
            fatte = {f"(e,{a}:{b}," for a, b in RR.INFO["pos_scritture"]}
            est = [e for e in est if not ("H6-bis" in e and any(x in e for x in fatte))]
            # costante con segno ma non negativa: con gli zeri o con il segno e' uguale
            def innocua(e):
                m = re.search(r"valore con segno \(CONST \??(\d+)\??'\??sh([0-9a-f]+)\) esteso con zeri", e); return bool(m) and int(m.group(2), 16) >> (int(m.group(1)) - 1) == 0
            est = [e for e in est if not innocua(e)]
            # Q2g sulle espressioni: non per posizione ma una per una, in tabella.py (Posti, controlla_dubbie)
            est = [e for e in est if not re.match(r"riga \d+ colonna \d+: (?:circt-verilog estende con|valore con segno \()|moore\.sext senza posizione", e)]
            if trovati or est: raise C.ErroreConversione("controlli Q2/Q5: " + "; ".join(est + trovati))
            hw, info = R.pipeline2(ir, lambda t: C._ferma_se_cicli(t))
            pulito, tolte = C.togli_coroutine_vuote(hw)
            info["file"] = T; stato["info"] = info
            gen = C._esegui([C._strumento("circt-opt"), *[x for x in C.PASSI_CIRCT_OPT if x != "--llhd-deseq"], "--mlir-print-op-generic", "--mlir-print-debuginfo"], pulito)
            gen = re.sub(r'(?m)^(\s*%\d+ = "seq\.firreg"\(.*?<\{.*?), preset = 0 : i\d+(\}> : \(.*\) -> !hw)', r'\1\2', gen)
            gen = without_empty_values(gen)
            stato["gen"] = gen
            return gen, {"chiamate_vuote_tolte": tolte}
        except R.Errore as e: raise C.ErroreConversione(str(e))
    C.mlir_da_verilog = mlir
    P.C2._forme_negedge = lambda *a: {}
    def umano(nome):
        info = stato["info"]; out = []
        for p in nome.split("/"):
            m = re.fullmatch(r"s(\d+)p(\d+)", p)   # a register that is only some bits of a signal
            if m: off, w, total = info["reg"][int(m.group(2))]["at"]; out.append(f'{info["sig"][int(m.group(1))]["nome"]}[{off}+:{w}/{total}]'); continue
            m = re.fullmatch(r"([si])(\d+)", p)
            out.append((info["sig"] if m.group(1) == "s" else info["ist"])[int(m.group(2))]["nome"] if m else p)
        return "/".join(out)
    def reg_info(loc):
        m = re.search(r'"fnx\.r":(\d+):', loc or ""); return stato["info"]["reg"].get(int(m.group(1))) if m else None
    V2 = C2.Convertitore2
    C.Convertitore._nome_verilog = staticmethod(lambda nome, loc: (nome.rsplit("/", 1)[0] + "/" if "/" in nome else "") + f's{reg_info(loc)["sig"]}')
    def sorg(self, op):
        i = reg_info(op.loc) or {}
        _s, c = self._risali(op.operandi[1]); inv = c is not None and c.nome == "seq.clock_inv"
        if inv and i.get("clock") != "neg": return False
        self._reset_pos = getattr(self, "_reset_pos", {})
        if len(op.operandi) == 4 and op.operandi[2] not in self.ssa_ingressi:
            if i.get("reset") == "pos": self._reset_pos[op.risultati[0]] = True
            elif i.get("reset") != "neg": return False
        return True
    V2._sorgente_negedge = sorg
    vs = V2._stato
    def _stato(self):
        vs(self)
        for res in getattr(self, "_reset_pos", {}):
            q, r, v = self.reg_asincroni[res]; d = self.fnx.regs[q]
            d["iniziale" if "iniziale" in d else "init"] = self.fnx.nodi[v][3][0]
    V2._stato = _stato
    vc = V2.converti
    def conv(self):
        try: f = vc(self)
        except RecursionError: raise C.ErroreConversione("ciclo di sola logica (un segnale che dipende da se stesso senza un registro in mezzo)") from None
        for d in f.regs.values():
            if re.fullmatch(r"s\d+p\d+", d["nome"].rsplit("/", 1)[-1]): d["interno"] = True   # no register of Verilator has this name: bench_all.py compares it as a part
        for d in list(f.regs.values()) + list(f.mems.values()):
            d["nome"] = umano(d["nome"])
            if d.get("vnome"): d["vnome"] = umano(d["vnome"])
        return f
    V2.converti = conv
