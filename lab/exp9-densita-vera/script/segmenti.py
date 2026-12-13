"""Prova 6: dalle tracce TraceLab (solo Claude) costruisce per ogni sessione la sequenza vista dalla sandbox:
  ("lavoro", durata_s, tipo)            tipo = edit | bash | read  (dallo strumento in esecuzione)
  ("attesa", durata_s, preavviso_s, chi) chi = umano | modello
Regole (PIANO.md):
- gli intervalli tra eventi ordinati si classificano come in exp8 (metodo 2): finisce con un messaggio dell'utente ->
  umano; con un'uscita del modello -> modello; con un risultato di strumento -> strumento;
- attesa = umano e modello consecutivi uniti; la pausa umana è tagliata a 5 min (spegnimento);
- preavviso: se l'attesa contiene un messaggio dell'utente, il tempo dal messaggio alla fine dell'attesa (prima chiamata);
  altrimenti la durata stimata degli argomenti della chiamata che chiude l'attesa (caratteri / 4 / 47 token/s),
  tagliato alla durata dell'attesa;
- anche gli intervalli di strumento sono tagliati a 5 min (oltre è quasi sempre l'attesa di un permesso);
- si tengono sessioni con almeno 30 giri; se ne scelgono 64 a caso con seme 9.
Uso: python3 -I segmenti.py tracce.jsonl.gz uscita.json"""
import gzip, json, random, sys
from datetime import datetime

OUT = ("reasoning", "text", "tool_call")
TIPO = {"Edit": "edit", "Write": "edit", "MultiEdit": "edit", "NotebookEdit": "edit", "Bash": "bash"}


def ts(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")).timestamp()


sess = {}
with gzip.open(sys.argv[1], "rt") as f:
    for l in f:
        d = json.loads(l)
        if d["provider"] != "claude":
            continue
        sess.setdefault(d["session_id"], []).append(d)

buone = sorted(k for k, v in sess.items() if len(v) >= 30)
scelte = random.Random(9).sample(buone, 64)
uscita = []
for sid in scelte:
    pt = []
    for d in sess[sid]:
        for e in d["timing_events"]:
            if e.get("timestamp"):
                k = e["event_type"]
                pt.append((ts(e["timestamp"]), "umano" if k == "user_message" else "modello" if k in OUT else "strumento", ""))
        for t in d["tools"]:
            if t.get("emitted_at") and t.get("result_at"):
                pt.append((ts(t["result_at"]), "strumento", TIPO.get(t.get("tool_name"), "read")))
                # la chiamata porta i caratteri degli argomenti: serve per il preavviso dell'attesa che chiude
                pt.append((ts(t["emitted_at"]), "chiamata", str(t.get("input_chars") or 0)))
    # un risultato compare sia negli eventi (senza tipo) sia negli strumenti (con tipo): si tiene una volta, col tipo
    uni = {}
    for t, k, x in pt:
        if k == "strumento" and (t, k) in uni:
            if uni[(t, k)] in ("", "read") and x:
                uni[(t, k)] = x
        else:
            uni.setdefault((t, k), x)
    pt = sorted((t, k, x) for (t, k), x in uni.items())
    seg = []
    att = None  # attesa in costruzione: [durata, tempo dall'ultimo messaggio dell'utente o None]
    for (a, _, _), (b, kb, extra) in zip(pt, pt[1:]):
        g = b - a
        if g <= 0:
            continue
        if kb in ("umano", "strumento"):
            g = min(g, 300.0)  # spegnimento dopo 5 min; uno strumento oltre 5 min è quasi sempre un permesso in attesa
        if kb in ("umano", "modello"):
            if att is None:
                att = [0.0, None]
            att[0] += g
            if att[1] is not None:
                att[1] += g
            if kb == "umano":
                att[1] = 0.0  # da qui parte il preavviso del messaggio
        elif kb == "chiamata":
            if att is not None:
                att[0] += g
                if att[1] is not None:
                    att[1] += g
                pre = att[1] if att[1] is not None else min(att[0], int(extra) / 4 / 47)
                seg.append(("attesa", round(att[0], 3), round(min(pre, att[0]), 3), "umano" if att[1] is not None else "modello"))
                att = None
            else:
                pass  # chiamata subito dopo un'altra: tempo trascurabile, resta nel lavoro
        else:  # strumento
            if att is not None:  # risultato senza chiamata vista: l'attesa si chiude senza preavviso
                seg.append(("attesa", round(att[0], 3), 0.0, "umano" if att[1] is not None else "modello"))
                att = None
            if seg and seg[-1][0] == "lavoro":
                seg[-1] = ("lavoro", round(seg[-1][1] + g, 3), seg[-1][2] if seg[-1][2] != "read" else (extra or "read"))
            else:
                seg.append(("lavoro", round(g, 3), extra or "read"))
    uscita.append({"sessione": sid, "segmenti": seg})

json.dump(uscita, open(sys.argv[2], "w"))
tot = {"lavoro": 0.0, "umano": 0.0, "modello": 0.0}
for s in uscita:
    for x in s["segmenti"]:
        tot["lavoro" if x[0] == "lavoro" else x[3]] += x[1]
T = sum(tot.values())
print(f"{len(uscita)} sessioni, {sum(len(s['segmenti']) for s in uscita)} segmenti, ore {T / 3600:.1f}: "
      + ", ".join(f"{k} {100 * v / T:.1f}%" for k, v in tot.items()))
pre = sorted(x[2] for s in uscita for x in s["segmenti"] if x[0] == "attesa")
print(f"preavviso mediana {pre[len(pre) // 2]:.2f} s; attese {len(pre)}")
