"""Nomi mai confrontati in modo stretto (sempre X in Verilator) in una prova Rocket + Gemmini: li conta per unità di
Gemmini, ne controlla il motivo sul .fir con fase1/rocket/verifica_mai_stretti.py (usato da fuori, non modificato) e
scrive l'elenco dei permessi per `prova_gemmini.py --mai-stretti-permessi`, con il motivo per gruppo in testa.
Motivi accettati: registro senza reset (`reg`) o memoria, che il programma non scrive mai con un valore definito;
più le eccezioni scritte una per una in ECCEZIONI (registro con reset il cui valore di reset è un ingresso X).
Uso: python3 -I classifica_mai_stretti.py FILE.fir MAI_STRETTI.txt USCITA.txt [PRIMA.txt]
(PRIMA = elenco di una prova di confronto, per il conteggio prima/dopo). Uscita 1 se un nome ha un motivo non
accettato."""
import collections
import os
import re
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
VERIFICA = os.path.join(QUI, "..", "fase1", "rocket", "verifica_mai_stretti.py")
GEM = "ldut/tile_prci_domain/element_reset_domain_rockettile/gemmini/"
# regreset il cui valore di reset non è una costante ma un ingresso che resta X (motivo letto sul .fir)
ECCEZIONI = {
    GEM + "im2col/copy_addr_data":
        "Im2Col.scala:89, RegInit(io.req.bits.addr): il valore di reset è l'ingresso, X perché im2col non si usa",
}


def unita(nome):
    if not nome.startswith(GEM):
        return "(fuori da Gemmini)"
    resto = nome[len(GEM):]
    return re.split(r"[/.]", resto)[0] if "/" in resto else "(cima di Gemmini)"


def analizza(righe):
    """Righe stampate da verifica_mai_stretti.py ("N tipo" e, per i tipi da guardare, l'elenco dei primi 8 nomi
    come "['nome (Modulo)', ...]") -> ({tipo: conteggio}, [(nome, tipo) da guardare]). Si ferma su una riga non capita e
    quando verifica ha stampato solo una parte dei nomi da guardare."""
    conti, altri = {}, []
    for riga in righe:
        m = re.match(r"(\d+) (reg senza reset|memoria|regreset|percorso non trovato|non trovato|ambiguo.*?) ?(\[.*)?$",
                     riga)
        if not m:
            raise SystemExit(f"riga di verifica_mai_stretti non capita: {riga}")
        tipo = "ambiguo" if m.group(2).startswith("ambiguo") else m.group(2)
        conti[tipo] = conti.get(tipo, 0) + int(m.group(1))
        if tipo not in ("reg senza reset", "memoria"):
            trovati = re.findall(r"'([^' ]+) \(", m.group(3) or "")
            if len(trovati) != int(m.group(1)):
                raise SystemExit(f"verifica_mai_stretti ha stampato {len(trovati)} nomi su {m.group(1)} ({tipo}): "
                                 "guardarli a mano")
            altri += [(n, tipo) for n in trovati]
    return conti, altri


def leggi(percorso):
    with open(percorso) as f:
        return [x.split("#", 1)[0].strip() for x in f if x.split("#", 1)[0].strip()]


def main():
    fir, elenco, out = sys.argv[1:4]
    prima = leggi(sys.argv[4]) if len(sys.argv) > 4 else None
    nomi = leggi(elenco)
    r = subprocess.run([sys.executable, "-I", VERIFICA, fir, elenco], capture_output=True, text=True)
    # verifica esce 1 anche quando trova nomi da guardare; un suo crash si vede da stderr (traceback)
    if r.returncode not in (0, 1) or r.stderr.strip():
        sys.exit(f"verifica_mai_stretti fallita (codice {r.returncode}):\n{r.stderr[-3000:]}")
    conti, altri = analizza(r.stdout.strip().splitlines())
    if sum(conti.values()) != len(nomi):
        sys.exit(f"verifica ha classificato {sum(conti.values())} nomi su {len(nomi)}")
    # un'eccezione vale solo se verifica la trova davvero come regreset (non se il nome è sparito o spostato)
    da_guardare = [(n, t) for n, t in altri if not (n in ECCEZIONI and t == "regreset")]
    if da_guardare:
        # niente file dei permessi: un nome con un motivo non accettato non deve diventare permesso
        sys.exit(f"DA GUARDARE (file {out} non scritto): {da_guardare}")
    per_unita = collections.Counter(unita(n) for n in nomi)
    testa = [
        f"# Nomi che possono restare sempre X in Verilator nella prova Rocket + Gemmini ({os.path.basename(fir)}).",
        f"# {len(nomi)} nomi; motivo controllato sul .fir con fase1/rocket/verifica_mai_stretti.py: "
        f"{conti.get('reg senza reset', 0)} registri senza reset e {conti.get('memoria', 0)} memorie che il programma"
        " non scrive mai con un valore definito,",
        f"# più {len(altri)} eccezioni scritte una per una:",
    ] + [f"#   {n}: {ECCEZIONI[n]}" for n, _t in altri] + [
        "# Per unità: " + ", ".join(f"{u} {c}" for u, c in sorted(per_unita.items(), key=lambda x: -x[1])),
    ]
    if prima is not None:
        g_prima = sum(1 for n in prima if n.startswith(GEM))
        testa.append(f"# Prima (prova di confronto): {len(prima)} nomi, {g_prima} di Gemmini; ora {len(nomi)}, "
                     f"{sum(1 for n in nomi if n.startswith(GEM))} di Gemmini.")
    with open(out, "w") as f:
        f.write("\n".join(testa) + "\n" + "".join(n + "\n" for n in sorted(nomi)))
    print("\n".join(testa))


if __name__ == "__main__":
    main()
