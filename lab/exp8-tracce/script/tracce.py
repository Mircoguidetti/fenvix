"""Prova 5, metodo 1 (per giri) e metodo 2 (spazzata degli eventi), sulle tracce TraceLab.
Cosa conta: vedi PIANO.md. Uso: python3 -I tracce.py /percorso/syfi_coding_trace.jsonl.gz
Stampa: quote di tempo acceso (umano / modello / strumenti / altro) per spegnimento dopo T minuti, coi due metodi;
preavviso dopo messaggio dell'utente e dopo risultato di strumento; durata stimata degli argomenti delle chiamate."""
import gzip, json, sys
from datetime import datetime

OUT = ("reasoning", "text", "tool_call")


def ts(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")).timestamp()


sess = {}
with gzip.open(sys.argv[1], "rt") as f:
    for l in f:
        d = json.loads(l)
        ev = [(ts(e["timestamp"]), e["event_type"]) for e in d["timing_events"] if e.get("timestamp")]
        tl = []
        for t in d["tools"]:
            if t.get("emitted_at") and t.get("result_at"):
                tl.append((ts(t["emitted_at"]), ts(t["result_at"]), t.get("input_chars") or 0, t.get("tool_name") or ""))
        sess.setdefault(d["session_id"], []).append((d["round_index"], d["first_input_event_type"], ev, tl,
                                                     d["provider"]))

T_LIST = [5 * 60, 15 * 60, 30 * 60, float("inf")]


def unione(iv):
    tot, fine = 0.0, -1e30
    for a, b in sorted(iv):
        if b <= fine:
            continue
        tot += b - max(a, fine)
        fine = b
    return tot


# ---------- metodo 1: per giri ----------
# (prima versione corretta il 13/12: contava solo il primo messaggio dell'utente di ogni giro e prendeva come ingresso il
# primo evento; molti giri hanno più messaggi o risultati arrivati in tempi diversi, e il tempo umano finiva nel modello)
import bisect
m1 = {T: dict(umano=0.0, modello=0.0, strumenti=0.0, altro=0.0) for T in T_LIST}
pause = []
pre_utente, pre_strumento, pre_zero, arg_chars = [], [], 0, []
pre_claude, zero_claude, pre_ut_prov = [], 0, {}
for sid, giri in sess.items():
    att = sorted([t for _, _, ev, _, _ in giri for t, k in ev] + [x for _, _, _, tl, _ in giri for a, b, *_ in tl for x in (a, b)])
    if len(att) < 2:
        continue
    umane = []
    # lo stesso messaggio compare in più giri (una risposta divisa in più messaggi): si conta una volta
    for t in sorted({t for _, _, ev, _, _ in giri for t, k in ev if k == "user_message"}):
        i = bisect.bisect_left(att, t)
        if i > 0:
            umane.append(t - att[i - 1])
    mod_iv = []
    for _, primo, ev, tl, _ in giri:
        ev = sorted(ev)
        outs = [t for t, k in ev if k in OUT]
        if not outs:
            continue
        ingressi = [t for t, k in ev if k in ("user_message", "tool_result") and t <= max(outs)]
        if ingressi:
            t_in = max(ingressi)
            mod_iv.append((t_in, max(outs)))
        calls = [t for t, k in ev if k == "tool_call"]
        if calls and ingressi:
            c0 = min(calls)
            ultimo = max((t, k) for t, k in ev if k in ("user_message", "tool_result") and t <= c0) if any(
                k in ("user_message", "tool_result") and t <= c0 for t, k in ev) else None
            prov = giri[0][4]
            if ultimo and ultimo[1] == "user_message":
                pre_utente.append(c0 - ultimo[0])
                pre_ut_prov.setdefault(prov, []).append(c0 - ultimo[0])
            elif ultimo:
                prima = [t for t, k in ev if k in ("reasoning", "text") and ultimo[0] <= t <= c0]
                if prima:
                    pre_strumento.append(c0 - max(prima))
                    if prov == "claude":
                        pre_claude.append(c0 - max(prima))
                else:
                    pre_zero += 1
                    if prov == "claude":
                        zero_claude += 1
        for a, b, c, *_ in tl:
            arg_chars.append(c)
    stru = unione([(a, b) for _, _, _, tl, _ in giri for a, b, *_ in tl])
    mod = unione(mod_iv)
    pause += umane
    durata = att[-1] - att[0]
    for T in T_LIST:
        u = sum(min(x, T) for x in umane)
        acceso = durata - sum(x - min(x, T) for x in umane)
        m1[T]["umano"] += u
        m1[T]["modello"] += mod
        m1[T]["strumenti"] += stru
        m1[T]["altro"] += acceso - u - mod - stru  # può essere negativo se modello e strumenti si sovrappongono

# ---------- metodo 2: spazzata ----------
# varianti (revisione esterna): A = come registrato; B = domande all'utente (AskUserQuestion, ExitPlanMode) contate come
# attesa dell'umano; C = B più ogni strumento oltre 5 min (probabile attesa di un permesso) contato come umano
CHIEDE = ("AskUserQuestion", "ExitPlanMode")
M2 = {v: {T: dict(umano=0.0, modello=0.0, strumenti=0.0, altro=0.0) for T in T_LIST} for v in "ABC"}
for v in "ABC":
    for sid, giri in sess.items():
        pt = []
        for _, primo, ev, tl, _ in giri:
            for t, k in ev:
                pt.append((t, "umano" if k == "user_message" else "modello" if k in OUT else "strumenti"))
            for a, b, c, nome in tl:
                um = (v in "BC" and nome in CHIEDE) or (v == "C" and b - a > 300)
                pt.append((b, "umano" if um else "strumenti"))
        pt.sort()
        for (a, _), (b, kb) in zip(pt, pt[1:]):
            g = b - a
            for T in T_LIST:
                M2[v][T][kb] += min(g, T) if kb == "umano" else g
m2 = M2["A"]


def q(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(p * len(v)))] if v else float("nan")


print(f"Sessioni {len(sess)}, giri {sum(len(g) for g in sess.values())}, pause umane {len(pause)}")
print(f"Pause umane (s): mediana {q(pause, .5):.0f}, p90 {q(pause, .9):.0f}, media {sum(pause) / len(pause):.0f}")
for nome, m in (("metodo 1 (per giri)", m1), ("metodo 2 (spazzata)", m2)):
    print(f"\n{nome}: quote del tempo acceso")
    for T in T_LIST:
        tot = sum(m[T].values())
        et = "mai" if T == float("inf") else f"{T // 60:.0f} min"
        print(f"  spegnimento {et:>6}: " + ", ".join(f"{k} {100 * v / tot:5.1f}%" for k, v in m[T].items())
              + f"  (ore accese {tot / 3600:,.0f})")
for v, nome in (("B", "variante B: domande all'utente contate come umano"), ("C", "variante C: B + strumenti oltre 5 min come umano")):
    print(f"\nmetodo 2, {nome}")
    for T in T_LIST:
        tot = sum(M2[v][T].values())
        et = "mai" if T == float("inf") else f"{T // 60:.0f} min"
        print(f"  spegnimento {et:>6}: " + ", ".join(f"{k} {100 * x / tot:5.1f}%" for k, x in M2[v][T].items() if k != "altro")
              + f"  (ore accese {tot / 3600:,.0f})")
print("\nPreavviso dopo messaggio dell'utente per fornitore (s, mediana): " + ", ".join(f"{k} {q(x, .5):.1f} (n {len(x)})" for k, x in pre_ut_prov.items()))
print(f"Preavviso dopo risultato di strumento, SOLO Claude (Codex scrive tutti i blocchi insieme, non misurabile): mediana {q(pre_claude, .5):.2f} s, "
      f"quota >= 1,5 s {100 * sum(x >= 1.5 for x in pre_claude) / max(1, len(pre_claude)):.1f}% su {len(pre_claude)} chiamate con un blocco prima "
      f"({zero_claude} senza blocco prima, che hanno comunque lo streaming degli argomenti)")
print("\nPreavviso dopo messaggio dell'utente fino alla prima chiamata a strumento (s): "
      f"p10 {q(pre_utente, .1):.1f}, mediana {q(pre_utente, .5):.1f}, p90 {q(pre_utente, .9):.1f}, n {len(pre_utente)}")
print("Preavviso dopo risultato di strumento, dall'ultimo blocco di testo/ragionamento alla chiamata (s): "
      f"p10 {q(pre_strumento, .1):.2f}, mediana {q(pre_strumento, .5):.2f}, p90 {q(pre_strumento, .9):.2f}, n {len(pre_strumento)}; "
      f"giri senza blocco prima della chiamata: {pre_zero}")
print(f"  quota con preavviso >= 1,5 s: {100 * sum(x >= 1.5 for x in pre_strumento) / max(1, len(pre_strumento) + pre_zero):.1f}% "
      "(i giri senza blocco prima contano come preavviso zero)")
arg_t = [c / 4 / 47 for c in arg_chars]  # stima: 4 caratteri per token, 47 token/s (mediana Claude, TraceLab)
print(f"Argomenti delle chiamate (caratteri): mediana {q(arg_chars, .5):.0f}, p90 {q(arg_chars, .9):.0f}; "
      f"durata stimata a 47 tok/s: mediana {q(arg_t, .5):.2f} s, p90 {q(arg_t, .9):.2f} s; "
      f"quota >= 1,5 s: {100 * sum(x >= 1.5 for x in arg_t) / len(arg_t):.1f}%")
