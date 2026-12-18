"""Guscio a più clock (T10, D10 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md): la parte che campiona.

Il guscio vero (fase 5) sta fra il banco del cliente e il motore. Qui si misura **quando** il guscio deve campionare
ingressi e reset perché il modello (FNX-IR v2) dia lo stesso risultato del chip in Verilator. Il guscio di prova è un
modulo SystemVerilog generato da qui che:
- in un suo `always @(posedge CLK)` / `always @(negedge CLK)` per ogni dominio usato scrive in un file una riga
  `F tempo dominio ingressi uscite` con i valori che vede (campionati nel suo blocco, prima delle `<=` dello stesso
  istante);
- scrive `C tempo clock livello` a ogni cambio di un clock e `R tempo porta valore` a ogni cambio di una porta di reset
  asincrono.
`tick_da_fronti()` legge il file, raggruppa le righe F dello stesso istante in un tick attivo, controlla il calendario
di --clock e le regole sui reset, e ritorna gli ingressi campionati e le uscite viste per ogni tick attivo; `rigioca()`
li dà a Interprete2 e confronta le uscite.
"""
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir2"))
import calendario as cal  # noqa: E402
import interprete2 as I2  # noqa: E402


class ErroreGuscio(Exception):
    """Il guscio si ferma: forma di banco che il modello non può rappresentare."""


def porte_reset(f):
    """Nomi delle porte di ingresso che fanno da reset asincrono (R = porta o R = xor(porta, 1))."""
    nomi = {i: n for i, n, _w in f.ingressi}
    out = set()
    for r, _v, _e in f.areset.values():
        if r in nomi:
            out.add(nomi[r])
        elif r in f.nodi and f.nodi[r][0] == "xor":
            out |= {nomi[a] for a in f.nodi[r][2] if a in nomi}
    return sorted(out)


def porte_reset_tipo(f):
    """(alti, bassi): porte usate come reset attivo alto (R = porta) e attivo basso (R = xor(porta, 1)). Una porta
    può stare in tutti e due gli insiemi (blocchi diversi)."""
    nomi = {i: n for i, n, _w in f.ingressi}
    alti, bassi = set(), set()
    for r, _v, _e in f.areset.values():
        if r in nomi:
            alti.add(nomi[r])
        elif r in f.nodi and f.nodi[r][0] == "xor":
            bassi |= {nomi[a] for a in f.nodi[r][2] if a in nomi}
    return alti, bassi


def _reset_prima_del_tick0(p, da, a, quando, alti, bassi):
    """Un reset che cambia prima del tick 0 (o che parte da un valore diverso da 0 senza un cambio visto): il modello
    suppone porta = 0 prima del tick 0 (D6). Va bene solo un reset attivo basso tolto (0 -> 1): non dà fronti che il
    chip usa. Un reset attivo alto a 1 resetterebbe nel modello al tick 0 e nel chip no (nessun fronte del reset);
    un reset attivo basso che scende darebbe nel chip un reset prima del tick 0 che il modello non vede."""
    if a == 1 and p in alti:
        raise ErroreGuscio(f"reset {p} vale 1 prima del tick 0 ({quando}): il modello suppone 0 prima del tick 0 e "
                           f"resetterebbe al tick 0, il chip no (D6); mettere il reset a 1 dopo il primo tick")
    if a == 0 and da == 1 and p in bassi:
        raise ErroreGuscio(f"reset attivo basso {p} scende prima del tick 0 ({quando}): reset del chip che il modello "
                           f"non vede (D6)")


def genera_sv(f, nome_modulo="fnx_guscio"):
    """Modulo SystemVerilog del guscio di prova per il chip f (Fnx2). Porte: tutti i clock, ingressi e uscite del
    chip come ingressi; parametro FILE (nome del file di registro)."""
    ingr = [(n, w) for _i, n, w in f.ingressi]
    usc = [(n, f.larghezza(v)) for n, v in f.uscite]
    porte = [f"input wire {c}" for c in f.clocks] + \
            [f"input wire {'[' + str(w - 1) + ':0] ' if w > 1 else ''}{n}" for n, w in ingr + usc]
    # in coda a ogni riga F il contatore fnx_n, che cresce con `<=` a ogni fronte usato: due righe F dello stesso
    # istante con contatori diversi vuol dire che un fronte è arrivato dopo le `<=` (clock fatto con `<=` nel banco;
    # revisore esterno del codice, giro 2: senza contatore la forma (g) si vedeva solo se le uscite cambiavano)
    valori = " ".join(["%h"] * len(ingr)) + " | " + " ".join(["%h"] * len(usc)) + " | %0d"
    argomenti = ", ".join([n for n, _w in ingr + usc] + ["fnx_n"])
    r = [f"module {nome_modulo} #(parameter string FILE = \"guscio.log\") ({', '.join(porte)});",
         "  integer fd;",
         "  reg [31:0] fnx_n = 0;",
         # valori iniziali degli ingressi che non sono reset (righe V): i valori delle dichiarazioni sono già messi
         # prima di ogni initial (IEEE 1800 §6.8) e non scrivono righe I (revisore esterno del codice, giro 4)
         "  initial begin fd = $fopen(FILE, \"w\");" +
         "".join(f" $fwrite(fd, \"V %0t {n} %h\\n\", $time, {n});" for n, _w in ingr if n not in porte_reset(f)) +
         " end"]
    sens = " or ".join(("negedge " if d.endswith("~") else "posedge ") + d.rstrip("~") for d in sorted(f.domini_usati()))
    r.append(f"  always @({sens}) fnx_n <= fnx_n + 1;")
    for dom in sorted(f.domini_usati()):
        clk = dom.rstrip("~")
        fr = "negedge" if dom.endswith("~") else "posedge"
        r.append(f"  always @({fr} {clk}) $fwrite(fd, \"F %0t {dom} {valori}\\n\", $time, {argomenti});")
    for c in f.clocks:
        r.append(f"  always @({c}) $fwrite(fd, \"C %0t {c} %b\\n\", $time, {c});")
    for p in porte_reset(f):
        r.append(f"  always @({p}) $fwrite(fd, \"R %0t {p} %b\\n\", $time, {p});")
    for n, _w in ingr:
        if n not in porte_reset(f):
            r.append(f"  always @({n}) $fwrite(fd, \"I %0t {n} %h\\n\", $time, {n});")
    r.append("  final $fclose(fd);")
    r.append("endmodule")
    return "\n".join(r) + "\n"


def leggi_registro(testo, f):
    ingr = [n for _i, n, _w in f.ingressi]
    usc = [n for n, _v in f.uscite]
    righe = []
    for k, riga in enumerate(testo.split("\n")):
        p = riga.split()
        if not p:
            continue
        if p[0] == "F":
            seps = [j for j, x in enumerate(p) if x == "|"]
            if len(seps) != 2 or seps[1] != len(p) - 2 or not p[-1].isdigit():
                raise ErroreGuscio(f"riga {k + 1} del registro malformata: {riga}")
            vi, vu = p[3:seps[0]], p[seps[0] + 1:seps[1]]
            if len(vi) != len(ingr) or len(vu) != len(usc):
                raise ErroreGuscio(f"riga {k + 1} del registro malformata: {riga}")
            if any(re.search(r"[xzXZ]", x) for x in vi + vu):
                raise ErroreGuscio(f"riga {k + 1}: valore X o Z campionato: {riga}")
            righe.append(("F", int(p[1]), p[2], dict(zip(ingr, (int(x, 16) for x in vi))),
                          dict(zip(usc, (int(x, 16) for x in vu))), int(p[-1])))
        elif p[0] in ("C", "R"):
            righe.append((p[0], int(p[1]), p[2], int(p[3], 2) if re.fullmatch(r"[01]", p[3]) else None, None))
        elif p[0] in ("I", "V"):
            righe.append((p[0], int(p[1]), p[2], int(p[3], 16) if re.fullmatch(r"[0-9a-fA-F]+", p[3]) else None,
                          None))
    return righe


def tick_da_fronti(righe, f, t_base, t_zero=0):
    """Righe del registro -> [(k, tempo, domini, ingressi, uscite)] per ogni tick attivo. Si ferma (ErroreGuscio) se:
    - un clock non segue il calendario di --clock (tempo del fronte = t_zero + (tick base) * t_base);
    - un clock vale 1 prima del tick 0 (il primo cambio di livello di ogni clock deve essere una salita, al tempo del
      calendario);
    - due righe F dello stesso istante vedono ingressi o uscite diversi (corsa: un valore è cambiato con `=` nello
      stesso istante dei fronti);
    - un reset asincrono cambia più di una volta fra due campionamenti (impulso che il modello non vede), o cambia
      nello stesso istante dei fronti prima del campionamento di quell'istante con un valore diverso da quello
      campionato;
    - un reset vale 1 prima del tick 0 (attivo alto) o scende prima del tick 0 (attivo basso), anche quando il banco
      lo mette con il valore iniziale della dichiarazione (nessun cambio registrato: si vede dal primo campionamento);
    - un reset campionato con un valore diverso dall'ultimo cambio registrato (cambio che il guscio non ha visto).
    """
    usati = f.domini_usati()
    # 1. calendario: ogni cambio di livello di ogni clock al tempo giusto
    livello = {c: 0 for c in f.clocks}
    for riga in righe:
        if riga[0] != "C":
            continue
        _tipo, t, nome, v, _x = riga
        if v is None:
            raise ErroreGuscio(f"clock {nome} a X o Z al tempo {t}")
        if v == livello[nome]:
            # un cambio verso il livello che il guscio credeva già: il clock valeva 1 senza un cambio visto (valore
            # iniziale del banco), e la sua prima discesa sarebbe un fronte che il modello non ha
            raise ErroreGuscio(f"clock {nome} va a {v} al tempo {t} ma valeva già {v} per il guscio: un clock deve "
                               f"valere 0 prima del tick 0 (D11)")
        if (t - t_zero) % t_base or t < t_zero:
            raise ErroreGuscio(f"clock {nome} cambia al tempo {t}, fuori dai tick base ({t_zero} + multipli di "
                               f"{t_base})")
        tick = (t - t_zero) // t_base
        p, fa = f.clocks[nome]
        if cal.livello(p, fa, tick) != v or cal.livello(p, fa, tick - 1) == v:
            raise ErroreGuscio(f"clock {nome} va a {v} al tick base {tick}: fuori dal calendario --clock "
                               f"{nome}={p}@{fa}")
        livello[nome] = v
    # 2. gruppi di righe F per istante
    gruppi, attuale = [], None
    for riga in righe:
        if riga[0] == "F":
            if attuale is None or attuale[0] != riga[1]:
                attuale = [riga[1], [], riga[3], riga[4], riga[5]]
                gruppi.append(attuale)
            if riga[5] != attuale[4]:
                raise ErroreGuscio(f"tempo {riga[1]}: il fronte di {riga[2]} arriva dopo le `<=` dello stesso istante "
                                   f"(clock fatto con `<=` nel banco o in un altro modulo): i blocchi del chip su "
                                   f"quel fronte vedono valori già aggiornati, il modello no")
            if riga[3] != attuale[2] or riga[4] != attuale[3]:
                raise ErroreGuscio(f"tempo {riga[1]}: due fronti dello stesso istante vedono valori diversi (un "
                                   f"ingresso o un clock è cambiato con `=` o in un altro passo dello stesso istante)")
            attuale[1].append(riga[2])
    h, attivi = cal.tick_attivi(f.clocks, usati)
    risultato = []
    for k, (t, doms, ingr, usc, _n) in enumerate(gruppi):
        atteso = cal.tick_reale(attivi, h, k)
        if t != t_zero + atteso * t_base or set(doms) != set(attivi[k % len(attivi)][1]):
            raise ErroreGuscio(f"tick attivo {k}: fronti {sorted(doms)} al tempo {t}, il calendario vuole "
                               f"{sorted(attivi[k % len(attivi)][1])} al tempo {t_zero + atteso * t_base}")
        risultato.append((k, t, sorted(doms), ingr, usc))
    # 3. reset: fra due campionamenti al più un cambio, e il valore campionato è l'ultimo
    resets = porte_reset(f)
    tempi = [g[0] for g in gruppi]
    prima_f = {}   # indice della prima riga F di ogni istante nel registro (ordine nello stesso istante)
    for j, riga in enumerate(righe):
        if riga[0] == "F" and riga[1] not in prima_f:
            prima_f[riga[1]] = j
    # 4. un ingresso o un reset cambiato nello stesso istante dei fronti **prima** del campionamento (il valore
    #    campionato è già quello nuovo): cambiato con `=` sul fronte, corsa con i blocchi del chip (forma (h)).
    #    Si guarda il valore, non l'ordine delle righe (l'ordine dei processi nello stesso istante non è fissato).
    per_istante = {g[0]: g[2] for g in gruppi}
    cambi_istante = {}
    for riga in righe:
        if riga[0] in ("I", "R"):
            if riga[3] is None:
                raise ErroreGuscio(f"{riga[2]} a X o Z al tempo {riga[1]}")
            if riga[1] in per_istante:
                cambi_istante.setdefault(riga[1], set()).add(riga[2])
    alti, bassi = porte_reset_tipo(f)
    # 5. reset prima del tick 0: una riga R è sempre un cambio (il valore iniziale della dichiarazione non scrive
    #    righe), quindi una riga a 0 di un reset attivo basso è una discesa anche se il guscio non sa da quanto valeva
    #    1 (revisori del codice, giro 2: `rst_n = 1` nella dichiarazione e poi 0 prima del tick 0)
    for riga in righe:
        if riga[0] == "R" and riga[1] < t_zero:
            _reset_prima_del_tick0(riga[2], 1 - riga[3], riga[3], f"tempo {riga[1]}", alti, bassi)
    # valore iniziale di ogni reset (prima di ogni riga R): una riga R è sempre un cambio, quindi è il contrario
    # della prima riga; senza righe è il valore del primo campionamento. Il modello suppone 0 prima del tick 0: un
    # valore iniziale 1 (dalla dichiarazione del banco, senza evento) conta come un cambio prima del primo
    # campionamento (revisore esterno del codice, giro 3: `rst_n = 1` nella dichiarazione, poi 0 dopo il tempo del
    # tick 0 ma prima del primo tick attivo, con tutte le fasi >= 1)
    iniziale = {}
    for p in resets:
        prime = [x for x in righe if x[0] == "R" and x[2] == p]
        iniziale[p] = 1 - prime[0][3] if prime else (per_istante[tempi[0]].get(p, 0) if tempi else 0)
        # un reset attivo alto che vale 1 dall'inizio è un errore solo se vale ancora 1 al primo campionamento senza
        # un cambio visto (il modello resetterebbe, il chip no); se torna a 0 prima, il modello è giusto (revisione
        # gstack del codice, giro 4)
        if iniziale[p] and p in alti and tempi and not any(x[1] < tempi[0] for x in prime):
            _reset_prima_del_tick0(p, 0, 1, "valore iniziale del banco, nessun cambio visto", alti, bassi)
    valore = {n: iniziale.get(n, 0) for _i, n, _w in f.ingressi}   # valore di ogni porta prima dell'istante
    for x in righe:
        if x[0] == "V":
            if x[3] is None:
                raise ErroreGuscio(f"{x[2]} a X o Z all'avvio")
            valore[x[2]] = x[3]
    lista = sorted((x for x in righe if x[0] in ("I", "R")), key=lambda x: x[1])
    j_ev = 0
    for t in sorted(per_istante):
        while j_ev < len(lista) and lista[j_ev][1] < t:
            valore[lista[j_ev][2]] = lista[j_ev][3]
            j_ev += 1
        # 6. un reset campionato diverso dall'ultimo cambio registrato, senza un cambio in questo istante
        for n in resets:
            if n in cambi_istante.get(t, ()) or per_istante[t].get(n) == valore[n]:
                continue
            raise ErroreGuscio(f"tempo {t}: reset {n} campionato a {per_istante[t].get(n)} ma l'ultimo cambio visto "
                               f"dal guscio lo mette a {valore[n]}")
        for n in sorted(cambi_istante.get(t, ())):
            if per_istante[t].get(n) != valore[n] and t > 0:
                raise ErroreGuscio(f"tempo {t}: {n} cambia nello stesso istante dei fronti e il guscio campiona già il "
                                   f"valore nuovo (cambiato con `=` sul fronte, corsa con i blocchi del chip; oppure "
                                   f"cambiato con `<=` prima di un fronte di un clock fatto anche lui con `<=`)")
    for p in resets:
        cambi = [(j, riga[1], riga[3]) for j, riga in enumerate(righe) if riga[0] == "R" and riga[2] == p]
        k = 0
        # valore iniziale 1 di un reset attivo basso: un cambio (da 0) prima del primo campionamento, perché il
        # modello suppone la porta a 0 prima del tick 0 (Rp = 1); per un reset solo attivo alto no (una sua discesa
        # non è un fronte che il chip usa)
        visti = 1 if iniziale[p] and p in bassi else 0
        precedente = iniziale[p]
        for j, t, v in cambi:
            if v is None:
                raise ErroreGuscio(f"reset {p} a X o Z al tempo {t}")
            if v == precedente:
                continue
            # a quale campionamento appartiene: il primo gruppo dopo il cambio (a pari tempo, se la riga R viene
            # prima delle righe F di quell'istante, appartiene a quel gruppo)
            while k < len(tempi) and (tempi[k] < t or (tempi[k] == t and prima_f[tempi[k]] < j)):
                k += 1
                visti = 0
            visti += 1
            if visti > 1:
                raise ErroreGuscio(f"reset {p} cambia più di una volta prima del tick attivo {k} (tempo {t}): "
                                   f"un impulso fra due tick attivi non esiste nel modello (D6; prima del primo tick "
                                   f"attivo un valore iniziale 1 conta come un cambio da 0)")
            precedente = v
    return risultato


def rigioca(f, ticks, t_base, t_zero=0):
    """Interprete2 con gli ingressi campionati; ritorna (tick confrontati, prima differenza o None)."""
    it = I2.Interprete2(f)
    for k, t, doms, ingr, usc in ticks:
        if t_zero + it.tick_reale() * t_base != t:
            raise ErroreGuscio(f"tick attivo {k}: Interprete2 è al tick base {it.tick_reale()}, il guscio al tempo {t}")
        it.imposta(ingr)
        o = it.valuta()
        for n, v in usc.items():
            if o[n] != v:
                return k, f"tick attivo {k} (tempo {t}, fronti {doms}): uscita {n}: modello {o[n]:#x}, chip {v:#x}"
        it.fronte()
    return len(ticks), None


def scrivi(percorso, testo):
    os.makedirs(os.path.dirname(percorso), exist_ok=True)
    with open(percorso, "w") as g:
        g.write(testo)
