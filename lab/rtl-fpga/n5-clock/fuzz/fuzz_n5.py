"""Prova a caso del convertitore N5 contro Verilator (chiesta da Mirco il 19/12/2026 prima del giro 8 dei revisori).

Genera N piccoli moduli Verilog con i costrutti dei giri 5-7 mescolati: `++` e `--` (anche su 1 bit), `+=`,
assegnamenti usati come espressione, `<=` e `=` sulla stessa variabile, funzioni che scrivono variabili non loro,
variabili temporanee, `always @*`, due clock (anche in discesa) e reset asincrono attivo alto e attivo basso; dopo
il giro 8 anche registri senza valore iniziale (che tengono se stessi o valgono una costante), e dalla rilettura del
giro 8 un sotto-modulo con parametro usato una o due volte (registro con lo stesso nome di uno del top), tipi packed
(struct e array), variabili di stato scritte solo con `=` e memorie (scritte con costanti o con dati); dal giro 10
le forme del giro 9: variabile scritta da una funzione void con argomento output, registro dentro una interface,
memorie con elementi costanti e con dati, che tengono se stesse, scritte tutte insieme, di un elemento, in un
sotto-modulo con parametro (costante per un valore del parametro), e blocchi `always_ff`; dal giro 11 commenti
con `;` dentro le dichiarazioni dei registri e più dichiarazioni sulla stessa riga (forme del giro 10); dal giro 12
un commento `/* */` prima della dichiarazione con dentro la dichiarazione o il nome (forme del giro 11); dal giro
13 identificatori con escape uguali al nome in un attributo (con `always_ff`) e dichiarazioni date da una macro
(forme del giro 12).
Per ogni modulo: convertitore v2 (converti2 + abbassa, che usa i controlli della v0); se accetta, confronto ciclo per
ciclo contro Verilator (copia 0, confronto stretto di tutti i registri e memorie, prova2.corsa) nei modi "v2"
(Interprete2) e "v0" (interprete della fase 1 sul .fnx abbassato). Verilator è usato così com'è.

Esiti: fermato (il convertitore si ferma con un messaggio), accettato_uguale, accettato_DIVERSO (risultato sbagliato
in silenzio: deve essere 0), errore (Verilator o altro non accetta il modulo: si conta e si mostra).
Uso (dopo source $FNX_STRUMENTI/ambiente.sh):
  python3 -I fuzz_n5.py N SEME PARALLELI USCITA_DIR [--tick 200] [--da K]
  (FNX_CONVERTI=.../converti.py per provare un altro convertitore v0; una corsa interrotta si riprende rilanciando lo
  stesso comando: i casi già in esiti.jsonl non si rifanno)
Scrive USCITA_DIR/esiti.jsonl (una riga per caso) e USCITA_DIR/diversi/caso_K.v per ogni caso DIVERSO o errore.
"""
import json
import multiprocessing
import os
import random
import re
import shutil
import sys
import tempfile
import traceback

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir2"))
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))

CALENDARI = [["clka=2", "clkb=6@1"], ["clka=4@1", "clkb=8@3"], ["clka=2", "clkb=2"], ["clka=6", "clkb=4@1"],
             ["clka=2", "clkb=10@3"], ["clka=4", "clkb=4@1"]]


def ext(nome, w, a=8):
    return nome if w >= a else f"{{{a - w}'b0, {nome}}}"


def genera(r):
    """Testo del modulo q e lista dei clock usati."""
    regs = []                      # (nome, larghezza, valore iniziale)
    for i in range(r.randint(2, 6)):
        w = r.choice([1, 1, 2, 4])
        regs.append((f"r{i}", w, r.getrandbits(w)))
    larg = {n: w for n, w, _v in regs}
    # ingredienti del caso: ogni costrutto "pericoloso" c'è solo in una parte dei casi, così una parte dei moduli
    # passa il convertitore e il confronto con Verilator prova le forme accettate
    ing = {x for x in ("incr", "composto", "espr", "dly_bloc", "bloc_reg", "func", "comb_espr", "reset_locali",
                       "senza_iniziale", "sotto", "packed", "stato_bloc", "memoria", "funz_uscita", "interfaccia",
                       "always_ff", "righe_strette")
           if r.random() < 0.3}
    if r.random() < 0.4:
        # casi "nuovi": solo i registri senza valore iniziale nelle forme della rilettura del giro 8, senza i costrutti
        # che il convertitore ferma già, così una parte di questi casi arriva al confronto con Verilator
        ing &= {"senza_iniziale", "sotto", "packed", "stato_bloc", "memoria", "funz_uscita", "interfaccia",
                "always_ff", "righe_strette"}
    fonti = ["a", "x", "x[0]", "x[3:2]"] + [n for n, _w, _v in regs]
    righe = []
    # registri senza valore iniziale (giro 8: circt-verilog toglie un registro con reset asincrono che tiene se
    # stesso, e mette la costante di reset anche prima del primo reset)
    if "righe_strette" in ing:
        # i commenti e le righe strette contano solo dove il convertitore scrive lo 0
        ing.add("senza_iniziale")
    senza_iniziale = {n for n, _w, _v in regs if "senza_iniziale" in ing and r.random() < 0.5}
    dich = [f"reg [{w - 1}:0] {n}" if n in senza_iniziale else f"reg [{w - 1}:0] {n} = {w}'d{v}" for n, w, v in regs]
    macro = []                     # `define messi prima dei moduli (giro 13)
    if "righe_strette" in ing:
        # giro 11 (revisori del giro 10): commenti con `;` dentro le dichiarazioni, due registri nella stessa
        # dichiarazione su due righe con un commento in mezzo, più dichiarazioni sulla stessa riga (il convertitore
        # scrive 0 nei registri senza valore iniziale sulla riga della dichiarazione)
        senza = [(n, w) for n, w, _v in regs if n in senza_iniziale]
        coppia = next(((a, b) for a in senza for b in senza if a[0] < b[0] and a[1] == b[1]), None)
        if coppia and r.random() < 0.5:
            (na, w), (nb, _w) = coppia
            dich = [d for d in dich if not re.fullmatch(rf"reg \[\d+:0\] ({na}|{nb})", d)]
            dich.append(f"reg [{w - 1}:0] {na}, // {na}; poi {nb}\n            {nb}")
        dich = [d + (f" /* {d.split()[2]}; registro */" if "\n" not in d
                     and r.random() < (0.7 if d.split()[2] in senza_iniziale else 0.3) else "") + ";"
                for d in dich]
        # giro 12 (revisori del giro 11): un commento `/* */` prima della dichiarazione, sulla stessa riga o su due
        # righe, con dentro la stessa dichiarazione o il nome (Verilator conta il commento come una colonna)
        prima = []
        for d in dich:
            k = r.random()
            if "\n" in d or k >= 0.45:
                prima.append(d)
            elif k < 0.3:
                # i commenti a blocco non si annidano: dentro va la dichiarazione senza il suo commento
                prima.append(f"/*{re.sub(r' /[*][^*]*[*]/', '', d)}*/ {d}")
            else:
                prima.append(f"/* versione vecchia:\n            {d.split()[2]}; */ {d}")
        dich = prima
        # giro 13 (revisori del giro 12): il nome dichiarato non scritto alla lettera sulla riga: identificatore con
        # escape (`\r1 ` è lo stesso nome di `r1`) con il nome semplice in un attributo, o dichiarazione data da una
        # macro; il convertitore non deve scrivere lo 0 su un'altra occorrenza del nome
        nuove = []
        for d in dich:
            m = re.fullmatch(r"reg \[(\d+):0\] (r\d+)((?: /[*][^*]*[*]/)?;)", d)
            k = r.random()
            if m and m.group(2) in senza_iniziale and k < 0.25:
                nuove.append(f"(* {m.group(2)} *) reg [{m.group(1)}:0] \\{m.group(2)} {m.group(3)}")
                ing.add("always_ff")       # con `always_ff` lo 0 va nella dichiarazione (modo del rilievo del giro 12)
            elif m and m.group(2) in senza_iniziale and k < 0.45:
                macro.append(f"`define DICH_{m.group(2)} reg [{m.group(1)}:0] {m.group(2)};\n")
                nuove.append(f"`DICH_{m.group(2)}")
            else:
                nuove.append(d)
        dich = nuove
        r.shuffle(dich)
        if r.random() < 0.6:
            riga = []
            for d in dich:
                if "\n" in d:
                    righe.append("  " + d)
                else:
                    riga.append(d)
            if riga:
                righe.append("  " + "  ".join(riga))
        else:
            righe += ["  " + d + (" // nota; fine" if r.random() < 0.4 else "") for d in dich]
    else:
        righe += ["  " + d + ";" for d in dich]
    # funzioni: una pura, una che scrive una variabile del modulo (kg)
    righe.append("  function automatic [3:0] fp(input [3:0] v); fp = v ^ 4'd5; endfunction")
    funzioni_impure = "func" in ing
    if funzioni_impure:
        righe.append("  reg [1:0] kg = 2'd0;")
        righe.append("  function automatic bit fk(input bit b); kg = kg + 2'd1; fk = b; endfunction")
        fonti.append("kg")
    # blocco combinatorio
    comb = []
    if r.random() < 0.5:
        righe.append("  reg [3:0] c0, c1;")
        e1, e2 = r.choice(fonti), r.choice(fonti)
        if "comb_espr" in ing and r.random() < 0.5:
            corpo = f"c0 = {e1}; c1 = c0 + (c0 += 4'd1);"
        elif "incr" in ing and r.random() < 0.5:
            corpo = f"c0 = {e1}; c0++; c1 = c0 ^ {e2};"
        else:
            corpo = f"c0 = {e1} ^ {e2}; c1 = fp(c0) + {r.choice(fonti)};"
        righe.append(f"  always @* begin {corpo} end")
        comb = ["c0", "c1"]
    fonti_seq = fonti + comb

    def espr(extra=()):
        pool = fonti_seq + list(extra)
        e = r.choice(pool)
        k = r.random()
        if k < 0.3:
            return f"({e} ^ {r.choice(pool)})"
        if k < 0.45:
            return f"({e} + {r.choice(pool)})"
        if k < 0.55:
            return f"fp({e})"
        if k < 0.6 and funzioni_impure:
            return f"{{3'b0, fk({e} != 0)}}"
        return e

    # blocchi con fronte: ogni registro in un solo blocco
    resto = [n for n, _w, _v in regs]
    r.shuffle(resto)
    usati = set()
    nb = 0
    while resto:
        quanti = r.randint(1, min(3, len(resto)))
        mie, resto = resto[:quanti], resto[quanti:]
        clk = r.choice(["clka", "clkb"])
        fronte = "negedge" if r.random() < 0.2 else "posedge"
        usati.add(clk)
        reset = r.choice([None, None, "rst", "rst_n"])
        temp = f"t{nb}"
        righe.append(f"  reg [3:0] {temp};")
        # variabili locali del blocco (nominate solo qui): su di loro i costrutti dei giri 5-7, che il controllo Q5
        # non ferma già per "variabile nominata fuori dal blocco"
        locali = []
        for j in range(r.randint(1, 2)):
            wl = r.choice([1, 1, 2, 4])
            nl = f"l{nb}_{j}"
            righe.append(f"  reg [{wl - 1}:0] {nl} = {wl}'d{r.getrandbits(wl)};")
            locali.append((nl, wl))
        corpo = []
        extra = [nl for nl, _wl in locali]
        if r.random() < 0.4:
            corpo.append(f"{temp} = {espr(extra)};")
            extra.append(temp)
        for nl, wl in locali:
            k = r.random()
            e = espr(extra)
            scelte = ["piu_uno", "uguale", "dly"] + [x for x in ("incr", "composto", "espr", "dly_bloc", "func")
                                                     if x in ing]
            c = r.choice(scelte)
            if c == "incr":
                s = f"{nl}{r.choice(['++', '--'])};" if r.random() < 0.7 else f"{r.choice(['++', '--'])}{nl};"
            elif c == "composto":
                s = f"{nl} {r.choice(['+=', '-=', '^='])} {e};"
            elif c == "piu_uno":
                s = f"{nl} = {nl} + {wl}'d1;"
            elif c == "dly_bloc":
                s = f"{nl} <= {e}; {nl} = {nl} + {wl}'d1;"
            elif c == "espr":
                s = f"{nl} <= {e} ^ ({temp} += 4'd1);"
            elif c == "uguale":
                s = f"{nl} = {e};"
            elif c == "func":
                s = f"{nl} <= fk({e} != 0);"
            else:
                s = f"{nl} <= {e};"
            if r.random() < 0.2:
                s = f"if ({r.choice(fonti_seq)} != 0) begin {s} end"
            corpo.append(s)
        for n in mie:
            w = larg[n]
            k = r.random()
            e = espr(extra)
            if "righe_strette" in ing and n in senza_iniziale and r.random() < 0.5:
                # forma che circt-verilog sostituisce con la costante se il registro non ha lo 0 (giro 10)
                s = f"if (x[0]) {n} <= {w}'d{r.randint(1, 2 ** w - 1)};"
            elif "bloc_reg" in ing and k < 0.3:
                s = r.choice([f"{n} = {e};", f"{n}{r.choice(['++', '--'])};", f"{n} <= {e}; {n} = {n} + {w}'d1;"])
            elif k < 0.8:
                s = f"{n} <= {e};"
            elif "senza_iniziale" in ing and k < 0.9:
                s = f"{n} <= {n};"
            else:
                s = f"{n} <= {n} + {w}'d1;"
            if r.random() < 0.2:
                s = f"if ({r.choice(fonti_seq)} != 0) begin {s} end"
            corpo.append(s)
        r.shuffle(corpo)
        parola = "always_ff" if "always_ff" in ing and "func" not in ing and r.random() < 0.5 else "always"
        if reset is None:
            righe.append(f"  {parola} @({fronte} {clk}) begin {' '.join(corpo)} end")
        else:
            inizio = " ".join(f"{n} <= {larg[n]}'d{r.getrandbits(larg[n])};" for n in mie)
            if "reset_locali" in ing:
                inizio += " " + " ".join(f"{nl} {r.choice(['<=', '='])} {wl}'d{r.getrandbits(wl)};"
                                         for nl, wl in locali)
            cond = "rst" if reset == "rst" else "!rst_n"
            ev = "posedge rst" if reset == "rst" else "negedge rst_n"
            righe.append(f"  {parola} @({fronte} {clk} or {ev}) if ({cond}) begin {inizio} end "
                         f"else begin {' '.join(corpo)} end")
        nb += 1
    # rilettura del giro 8: registri senza valore iniziale in forme che il primo controllo non vedeva
    uscite_extra, sotto_testo, prima_del_modulo = [], "", []
    prima_del_modulo += macro

    def blocco(corpo, reset_val=None, ff=True):
        clk = r.choice(["clka", "clkb"])
        usati.add(clk)
        parola = "always_ff" if ff and "always_ff" in ing and r.random() < 0.5 else "always"
        if reset_val is None or r.random() < 0.4:
            return f"  {parola} @(posedge {clk}) begin {corpo} end"
        if r.random() < 0.5:
            return (f"  {parola} @(posedge {clk} or posedge rst) if (rst) begin {reset_val} end else begin {corpo} "
                    f"end")
        return f"  {parola} @(posedge {clk} or negedge rst_n) if (!rst_n) begin {reset_val} end else begin {corpo} end"

    def forma(v, w):
        """Scrittura di v (larghezza w): tiene se stesso, una costante sotto condizione, o un dato."""
        c = r.getrandbits(w) if r.random() < 0.7 else 0
        return r.choice([f"{v} <= {v};", f"if (x[0]) {v} <= {w}'d{c};", f"{v} <= x[{w - 1}:0];"]), c

    if "sotto" in ing:
        # sotto-modulo con un parametro, usato una o due volte: il suo registro ha lo stesso nome di un registro del
        # top (r0), o r0_1, o il nome del modulo top (q)
        nome = r.choice(["r0", "r0_1", "q"])
        iniziale = "" if r.random() < 0.7 else " = 4'd3"
        sc, _c = forma(nome, 4)
        sc = sc.replace("4'd", "K ^ 4'd") if "if (x[0])" in sc and r.random() < 0.5 else sc
        sotto_testo = (f"module s #(parameter [3:0] K = 4'd0)(input clk, input rst, input [3:0] x, output [3:0] y);\n"
                       f"  reg [3:0] {nome}{iniziale};\n"
                       + (f"  always @(posedge clk or posedge rst) if (rst) {nome} <= K; else begin {sc} end\n"
                          if r.random() < 0.6 else f"  always @(posedge clk) begin {sc} end\n")
                       + f"  assign y = {nome};\nendmodule\n")
        if r.random() < 0.4:
            # memoria nel sotto-modulo: costante per K = 0, dati per K != 0 (giro 9)
            sotto_testo = sotto_testo.replace(
                f"  assign y = {nome};\n",
                f"  reg [3:0] sm [0:1];\n  always @(posedge clk) if (x[0]) begin sm[0] <= K ? x : 4'd5; "
                f"sm[1] <= K ? x : 4'd6; end\n  assign y = {nome} ^ sm[x[1]];\n")
        for i in range(r.randint(1, 2)):
            clk = r.choice(["clka", "clkb"])
            usati.add(clk)
            righe.append(f"  wire [3:0] sy{i};")
            righe.append(f"  s #(.K(4'd{r.choice([0, r.getrandbits(4)])})) u{i}(.clk({clk}), .rst(rst), .x(x), "
                         f".y(sy{i}));")
            uscite_extra.append((f"sy{i}", 4))
    if "packed" in ing:
        if r.random() < 0.5:
            righe.append("  typedef struct packed { logic [1:0] a; logic [1:0] b; } s_t;")
            righe.append("  s_t pk;")
        else:
            righe.append("  logic [1:0][1:0] pk;")
        sc, _c = forma("pk", 4)
        righe.append(blocco(sc, f"pk <= 4'd{r.getrandbits(4)};"))
        uscite_extra.append(("pk", 4))
    if "stato_bloc" in ing:
        # variabile del modulo scritta solo con `=` in un blocco con fronte e letta al fronte dopo (tiene lo stato)
        righe.append("  reg [3:0] sv;")
        righe.append("  reg [3:0] rs = 4'd0;")
        c = r.getrandbits(4) if r.random() < 0.7 else 0
        sv = r.choice([f"if (x[0]) sv = 4'd{c};", "sv = sv + x;", f"if (a) sv = 4'd{c}; else sv = sv;"])
        righe.append(blocco(f"{sv} rs <= sv ^ x;"))
        uscite_extra.append(("rs", 4))
    if "memoria" in ing:
        k = r.randrange(6)
        c0, c1 = r.getrandbits(4), r.getrandbits(4)
        righe.append("  reg [3:0] mm [0:0];" if k == 5 else "  reg [3:0] mm [0:3];")
        corpo = [f"if (a) begin mm[0] <= 4'd{c0}; mm[1] <= 4'd{c1}; end",            # solo costanti
                 "if (a) mm[x[1:0]] <= x;",                                          # dati (memoria vera)
                 f"if (a) begin mm[0] <= 4'd{c0}; mm[1] <= x; end",                  # costante e dati
                 f"if (a) begin mm[0] <= 4'd{c0}; mm[1] <= 4'd{c1}; end else begin mm[0] <= mm[0]; "
                 f"mm[1] <= mm[1]; end",                                             # tiene se stessa a mano
                 f"if (a) mm <= '{{4'd{c0}, 4'd{c1}, 4'd{c0}, 4'd{c1}}};",           # tutta insieme
                 "if (a) mm[0] <= x;"][k]                                            # un elemento, dati
        righe.append(blocco(corpo, ff=k != 4))
        righe.append("  wire [3:0] mo = mm[0];" if k == 5 else "  wire [3:0] mo = mm[x[3:2]];")
        uscite_extra.append(("mo", 4))
    if "funz_uscita" in ing:
        # variabile del modulo scritta da una funzione void con argomento output (giro 9)
        c = r.getrandbits(4) if r.random() < 0.7 else 0
        righe.append("  function automatic void setv(output logic [3:0] o, input logic [3:0] v); o = v; endfunction")
        righe.append("  reg [3:0] fv;")
        righe.append("  reg [3:0] rf = 4'd0;")
        righe.append(blocco(r.choice([f"rf <= fv ^ x; if (x[0]) setv(fv, 4'd{c});",
                                      "rf <= fv; setv(fv, x);"]), ff=False))
        uscite_extra.append(("rf", 4))
    if "interfaccia" in ing:
        # registro dentro una interface (giro 9), scritto dal modulo
        prima_del_modulo.append("interface bus_if;\n  logic [3:0] r;\nendinterface\n")
        righe.append("  bus_if bi();")
        righe.append(blocco(r.choice([f"if (x[0]) bi.r <= 4'd{r.getrandbits(4)};", "bi.r <= x;"]), ff=False))
        uscite_extra.append(("bi.r", 4))
    tutti = [(n, larg[n]) for n, _w, _v in regs]
    r.shuffle(tutti)
    meta = len(tutti) // 2 or 1
    o0 = " ^ ".join(ext(n, w) for n, w in tutti[:meta])
    o1 = " ^ ".join([ext(n, w) for n, w in tutti[meta:]] + [ext(n, w) for n, w in uscite_extra]) or "8'd0"
    righe.append(f"  assign o0 = {o0};")
    righe.append(f"  assign o1 = {o1};")
    testo = ("".join(prima_del_modulo) + sotto_testo + "module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, "
             "output [7:0] o0, output [7:0] o1);\n" + "\n".join(righe) + "\nendmodule\n")
    return testo, sorted(usati)


def _converti_alternativo():
    """FNX_CONVERTI=percorso di un altro converti.py (per esempio una copia di prima di una correzione): si carica al
    posto di quello del repo, per vedere che la prova a caso trova il buco. Solo converti.py è cambiato in N5 fra i
    file della fase 1."""
    alt = os.environ.get("FNX_CONVERTI")
    if alt and "converti" not in sys.modules:
        import importlib.util
        spec = importlib.util.spec_from_file_location("converti", alt)
        mod = importlib.util.module_from_spec(spec)
        sys.modules["converti"] = mod
        spec.loader.exec_module(mod)


def un_caso(arg):
    k, seme, n_tick = arg
    _converti_alternativo()
    import converti as C
    import fnx2
    import calendario as cal
    import prova2 as P
    import banco2 as B2
    r = random.Random(seme * 1000003 + k)
    testo, usati = genera(r)
    cal_scelto = r.choice(CALENDARI)
    clock = [c for c in cal_scelto if c.split("=")[0] in usati]
    d = tempfile.mkdtemp(prefix="n5fuzz_")
    out = {"caso": k, "clock": clock}
    try:
        v = os.path.join(d, "q.v")
        with open(v, "w") as f:
            # giro 14: `@SELF@` (fuzz_nomi.py, direttiva `line) è il percorso del file stesso
            f.write(testo.replace("@SELF@", v))
        try:
            p = P.prepara([v], "q", clock, d)
        except (C.ErroreConversione, fnx2.ErroreFnx2, cal.ErroreCalendario) as e:
            out.update(esito="fermato", msg=str(e)[:300])
            return out, testo
        esiti = []
        for modo in ("v2", "v0"):
            try:
                P.corsa(p, modo, 1, n_tick, ["rst", "rst_n"])
                esiti.append(None)
            except B2.Differenza as e:
                esiti.append(f"{modo}: {e}")
        diff = [x for x in esiti if x]
        if diff:
            out.update(esito="accettato_DIVERSO", msg=" | ".join(diff)[:500])
        else:
            out.update(esito="accettato_uguale")
        return out, testo
    except Exception as e:  # noqa: BLE001 - ogni altro errore si conta e si mostra
        out.update(esito="errore", msg=f"{type(e).__name__}: {str(e)[-300:]}", tb=traceback.format_exc()[-800:])
        return out, testo
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main(argv):
    n, seme, par, dove = int(argv[0]), int(argv[1]), int(argv[2]), argv[3]
    n_tick = int(argv[argv.index("--tick") + 1]) if "--tick" in argv else 200
    da = int(argv[argv.index("--da") + 1]) if "--da" in argv else 0
    os.makedirs(os.path.join(dove, "diversi"), exist_ok=True)
    # si riprende da dove si era fermata una corsa interrotta: i casi già in esiti.jsonl non si rifanno
    fatti = set()
    if os.path.exists(os.path.join(dove, "esiti.jsonl")):
        fatti = {json.loads(x)["caso"] for x in open(os.path.join(dove, "esiti.jsonl")) if x.strip()}
    conta = {}
    with open(os.path.join(dove, "esiti.jsonl"), "a") as fj, \
            multiprocessing.Pool(par, maxtasksperchild=1) as pool:
        for out, testo in pool.imap_unordered(un_caso, [(k, seme, n_tick) for k in range(da, da + n)
                                                        if k not in fatti]):
            conta[out["esito"]] = conta.get(out["esito"], 0) + 1
            fj.write(json.dumps(out, ensure_ascii=False) + "\n")
            fj.flush()
            if out["esito"] in ("accettato_DIVERSO", "errore"):
                with open(os.path.join(dove, "diversi", f"caso_{out['caso']}.v"), "w") as f:
                    f.write(f"// {out['esito']} clock {out['clock']}: {out.get('msg', '')}\n" + testo)
    conta = {}
    for x in open(os.path.join(dove, "esiti.jsonl")):
        d = json.loads(x)
        if da <= d["caso"] < da + n:
            conta[d["esito"]] = conta.get(d["esito"], 0) + 1
    print(f"{sum(conta.values())} casi su {n} (seme {seme}, da {da}, {n_tick} tick attivi per modo): " +
          ", ".join(f"{k} {v}" for k, v in sorted(conta.items())))
    return 1 if conta.get("accettato_DIVERSO") else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
