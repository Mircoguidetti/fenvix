"""Writes the tables of docs/rtl-fpga/extra-translator-hunt/RISULTATI.md, between its two marks, from the .tsv files of this folder:  python3 -I report.py"""
import importlib
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
DOC = os.path.join(HERE, "..", "..", "..", "docs", "rtl-fpga", "extra-translator-hunt", "RISULTATI.md")
COLUMNS = [("provati", None), ("uguali", ["equal"]), ("**diversi senza avviso**", ["unwarned", "different"]), ("due risposte, con avviso", ["two answers"]), ("fermati", ["stopped"]),
           ("rifiutati da Verilator", ["no reference"]), ("uguali solo in parte", ["partial"]), ("prova non riuscita", ["not wrapped", "slow", "broken"])]
TOPICS = {"signs_widths": "segni e larghezze", "partial_assign": "assegnamenti parziali", "struct_union": "struct e union", "arrays": "array a più dimensioni", "functions_tasks": "funzioni e task",
          "generate_params": "generate e parametri", "case_xz": "case con ? e z", "async_resets": "reset asincroni", "clocks": "più clock", "latches": "latch", "memories": "memorie",
          "initial_values": "valori iniziali", "interfaces_packages": "interfacce e package", "side_effects": "funzioni con effetti, ordine", "rare_forms": "forme rare (enum, primitive, porte)",
          "late_rewrites": "riscritture tarde di Verilator", "int_types": "elementi di memoria: spostamenti e confronti", "int_wide": "elementi di memoria in vettori larghi",
          "int_overflow": "elementi di memoria: prodotti e somme", "long_loops": "cicli di più di 64 giri", "sensitivity": "liste di sensibilità e blocchi combinatori",
          "late_constants": "costanti che si scoprono tardi", "self_dependent": "vettori che dipendono da se stessi",
          "tables_and_order": "tabelle, case e ordine delle scritture", "corner_values": "valori estremi: divisioni, conteggi, spostamenti enormi",
          "known_operands": "conti fra costanti in variabili locali", "nets_and_names": "reti a più guide, istanze, nomi", "delayed_writes": "ordine delle scritture con <=", "latch_order": "latch e blocchi che si leggono a vicenda", "wire_inside": "fili letti dopo aver cambiato il registro con =",
          "wire_before": "fili letti prima di cambiare il registro con =", "races": "letture e scritture nello stesso istante", "start_order": "valori all'inizio",
          "twins": "blocchi quasi uguali", "other_syntax": "altre forme: ritardi, assert, bind, pattern, eventi", "bounds": "indici fuori dai limiti, liste di eventi incomplete", "parts": "un vettore scritto a pezzi da più blocchi"}


def rows(name):
    with open(os.path.join(HERE, name)) as h: head, *lines = [l.rstrip("\n").split("\t") for l in h]
    return [dict(zip(head, l)) for l in lines]


def table(first, lines):
    out = ["| " + " | ".join([first, *(c for c, _ in COLUMNS)]) + " |", "|---" * (len(COLUMNS) + 1) + "|"]
    for name, count in lines: out.append("| " + " | ".join([name, *(str(sum(count.values()) if kinds is None else sum(count.get(k, 0) for k in kinds)) for _, kinds in COLUMNS)]) + " |")
    return "\n".join(out)


def tally(items):
    count = {}
    for k, n in items: count[k] = count.get(k, 0) + n
    return count


def topics(name):
    done = rows(name); order = list(TOPICS) + sorted({r["topic"] for r in done} - set(TOPICS))
    lines = [(TOPICS.get(t, t), tally((r["outcome"], 1) for r in done if r["topic"] == t)) for t in order]
    lack = len({(r["topic"], r["top"]) for r in rows("results.tsv")} - {(r["topic"], r["top"]) for r in done})
    return table("argomento", [l for l in lines if l[1]] + [("**totale**", tally((r["outcome"], 1) for r in done))]) + (f"\n\nTabella a metà: mancano {lack} circuiti." if lack else "")


def sweep(name):
    done = rows(name); kinds = [k for k in done[0] if k not in ("carrier", "width")]; widths = sorted({int(r["width"]) for r in done})
    roads = {r["carrier"] for r in done}; lack = lambda w: roads - {r["carrier"] for r in done if int(r["width"]) == w}   # noqa: E731
    lines = [(f"{w} bit" + (f", senza `{'`, `'.join(sorted(lack(w)))}`" if lack(w) else ""), tally((k, int(r[k])) for r in done if int(r["width"]) == w for k in kinds)) for w in widths]
    text = table("larghezza", lines + [("**totale**", tally((k, int(r[k])) for r in done for k in kinds))])
    import sweep as search
    left = [w for w in search.WIDTHS if w not in widths]; roads_left = sorted(set(search.CARRY) - roads)
    return text + (f"\n\nNon provate: larghezze {', '.join(map(str, left))}." if left else "") + (f" Strade non provate: `{'`, `'.join(roads_left)}`." if roads_left else "")


def packs(name):
    done = rows(name); kinds = [k for k in done[0] if k not in ("group", "judge", "part", "circuits not tried")]
    lines = [(f"{g}, giudice {'normale' if j == 'normal' else '`' + j + '`'}" + (", solo in parte" if some else ""), tally((k, int(r[k])) for r in mine for k in kinds))
             for g, j in dict.fromkeys((r["group"], r["judge"]) for r in done) for mine in [[r for r in done if (r["group"], r["judge"]) == (g, j)]]
             for some in [any(int(r["circuits not tried"]) for r in mine) or sum(1 / int(r["part"].split("/")[1]) for r in mine) < 0.999]]
    module = importlib.import_module(name[:-4]); left = [str(g) for g in module.GROUPS if str(g) not in {r["group"] for r in done}]
    return table("gruppo", lines + [("**totale**", tally((k, int(r[k])) for r in done for k in kinds))]) + (f"\n\nGruppi non provati: `{'`, `'.join(left)}`." if left else "")


# why Icarus says something else, in icarus-reasons.tsv for each circuit (written by hand): (what it is, whose mistake)
REASONS = {"index": ("Scrittura fuori da una memoria o da un vettore", "Comune a noi e a Verilator"), "part": ("Pezzo di vettore a cavallo del bordo", "Comune, il traduttore scrive una nota"),
           "function": ("`always @*` con una funzione o un task che legge altro", "Comune"), "list": ("Lista di eventi con solo una parte di un segnale", "Comune"), "pulse": ("Impulso di durata zero", "Comune"),
           "parameter": ("Parametro senza tipo", "Comune"), "divide": ("Il numero più piccolo diviso per -1", "Comune"), "z": ("Valore `z` letto come 0", "Comune"),
           "int": ("La radice degli errori 5-8: si vede quando il circuito è compilato insieme al banco", "Solo Verilator: il nostro valore è giusto"),
           "start": ("Inizio della simulazione: valori che partono da `x`, fronti fatti da un `initial` o dal primo valore", "Nessuno"), "order": ("Lo standard non fissa l'ordine o non dice niente", "Nessuno"),
           "icarus": ("Icarus sbaglia o resta a un valore vecchio", "Icarus")}


def icarus():
    done = rows("results-icarus.tsv"); why = {r["circuit"]: r["reason"] for r in rows("icarus-reasons.tsv")}; mine = [r for r in done if r["in results.tsv"] == "equal"]; n = tally((r["outcome"], 1) for r in mine)
    away = {r["circuit"] for r in mine if r["outcome"] == "DIFF"}
    if away != set(why): raise SystemExit(f"icarus-reasons.tsv does not match results-icarus.tsv: {sorted(away ^ set(why))}")
    lines = [f"| {what} | {whose} | {len(names)} | {', '.join(f'`{x}`' for x in names)} |" for k, (what, whose) in REASONS.items() for names in [sorted(c.partition("/")[2] for c in away if why[c] == k)]]
    text = f"I circuiti sono {len(done)}, quelli che per il giudice sono uguali {len(mine)}. Di questi: uguali anche in Icarus {n['same']}, diversi {n['DIFF']}, non provati {n['norun']} (Icarus, Verilator o il banco non li accetta, o Verilator si ferma da solo per un `unique case` senza voce), non decisi perché Icarus conosce meno di metà dei bit {n['unknown']}. I diversi, guardati uno per uno:"
    return text + "\n\n| Perché | Di chi è lo sbaglio | Quanti | Circuiti |\n|---|---|---|---|\n" + "\n".join(lines)


PACKS = {"orders.tsv": "coppie di processi che si leggono a vicenda (`orders.py`). Sono escluse apposta le coppie con la forma degli errori 1 e 4, quando il filo è letto direttamente e non attraverso un altro blocco", "two_writers.tsv": "due processi con clock che scrivono parti diverse di una variabile (`two_writers.py`)", "drivers.tsv": "un vettore scritto a pezzi da tre processi (`drivers.py`). Sono esclusi apposta i modi con la forma dell'errore 3: restano 640 terne su 1.000", "shapes.tsv": "tutte le forme piccole di if e salti (`shapes.py`)",
         "bit_trees.tsv": "espressioni con tre bit singoli, il gruppo è la larghezza (`bit_trees.py`)", "case_sets.tsv": "insiemi di voci di case (`case_sets.py`). Nei gruppi con tre voci c'è un terzo delle terne"}


def main():
    parts = ["### Con il giudice normale (`results.tsv`)", topics("results.tsv"), "### Con il C++ compilato come da un cliente, `-Os` (`results-Os.tsv`)", topics("results-Os.tsv")]
    if os.path.exists(os.path.join(HERE, "results-hold.tsv")): parts += ["### Con quasi tutti gli ingressi fermi a ogni passo, `-hold` (`results-hold.tsv`)", topics("results-hold.tsv")]
    if os.path.exists(os.path.join(HERE, "results-threads.tsv")): parts += ["### Con Verilator a due thread, `-threads` (`results-threads.tsv`)", topics("results-threads.tsv")]
    if os.path.exists(os.path.join(HERE, "results-newer.tsv")): parts += ["### Con l'ultimo Verilator al posto della 5.054, solo le uscite, `-newer` (`results-newer.tsv`)", topics("results-newer.tsv")]
    if os.path.exists(os.path.join(HERE, "results-icarus.tsv")): parts += ["### Noi e Verilator uguali, confronto con Icarus 12 (`results-icarus.tsv`, `icarus-reasons.tsv`)", icarus()]
    for kind, note in (("", ""), ("-Os", ", con `-Os`"), ("-reg", " che tiene le uscite in registri")):
        if os.path.exists(os.path.join(HERE, f"results-wrapped{kind}.tsv")): parts += [f"### Gli stessi circuiti dentro un altro modulo{note} (`results-wrapped{kind}.tsv`)", "Nell'ultima colonna ci sono anche i circuiti con una porta che non è un vettore semplice: non si possono chiudere in un altro modulo.", topics(f"results-wrapped{kind}.tsv")]
    for name, what in (("sweep.tsv", "coppie \"come si fa un valore, come si usa\""), ("sweep-constants.tsv", "costanti che arrivano da un campo, una porta o un vettore"), ("sweep-Os.tsv", "le stesse coppie con il C++ compilato come da un cliente, `-Os`")):
        if os.path.exists(os.path.join(HERE, name)): parts += [f"### Prova sistematica, {what} (`{name}`)", sweep(name)]
    for name, what in PACKS.items():
        if os.path.exists(os.path.join(HERE, name)): parts += [f"### Prova sistematica, {what.partition('. ')[0]} (`{name}`)", *([what.partition(". ")[2] + "."] if ". " in what else []), packs(name)]
    with open(DOC) as h: text = h.read()
    new, n = re.subn(r"(<!-- tables -->\n).*?(\n<!-- end -->)", lambda m: m[1] + "\n\n".join(parts) + m[2], text, flags=re.S)
    if n != 1: raise SystemExit("RISULTATI.md must have one <!-- tables --> and one <!-- end -->")
    with open(DOC, "w") as h: h.write(new)


if __name__ == "__main__": main()
