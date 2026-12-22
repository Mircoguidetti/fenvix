#!/bin/bash
# Giro 13 dei revisori del codice N5 (gstack/51 e gstack/52): la posizione della dichiarazione viene dall'albero di
# Verilator, ma le copie con gli 0 le legge circt-verilog con il suo preprocessore. `ifdef VERILATOR` con la
# dichiarazione nei due rami (u_a2, u_a3: lo 0 finiva nel ramo che circt-verilog salta), `line che porta la
# posizione su un'altra riga (u_a4, u_r1: in u_r1 sulla dichiarazione di s.t in un altro modulo), macro su due righe
# (u_r2: lo 0 finiva su g.t di un blocco generate; confronto delle sole uscite, senza --public-flat-rw, perché il
# banco non trova g.t in Verilator, H5). Il convertitore di 87351feb li accetta sbagliati (0x4 contro 0x0); dal giro
# 14 il convertitore controlla nel testo di circt-verilog che ogni 0 sia arrivato al suo registro (zeri_arrivati):
# devono fermarsi o passare con 0 differenze. Nei file con `line il percorso del file stesso è scritto @SELF@: il
# programma copia il file in una cartella temporanea come q.v e mette lì il percorso vero.
# Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro14.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
for f in u_a2_ifdef.v u_a3_ifdef_public.v u_a4_line.v u_r1_line.v u_r2_macro_due_righe.v; do
  case $f in u_r2*) solo=1; echo "== $f (solo le uscite, senza --public-flat-rw)";; *) solo=0; echo "== $f";; esac
  python3 -I - "$C/../../fnxir2" "$C/$f" $solo <<'PY' 2>&1 | cut -c1-200
import importlib.util, os, sys, tempfile
alt = os.environ.get("FNX_CONVERTI")
if alt:
    spec = importlib.util.spec_from_file_location("converti", alt)
    m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
solo = sys.argv[3] == "1"
with tempfile.TemporaryDirectory(prefix="n5_g14_") as cart:
    f = os.path.join(cart, "q.v")
    with open(sys.argv[2]) as h:
        testo = h.read()
    with open(f, "w") as h:
        h.write(testo.replace("@SELF@", f))
    lavoro = os.path.join(cart, "lavoro")
    os.makedirs(lavoro)
    try:
        p = P.prepara([f], "q", ["clk=2"], lavoro)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:180])
        sys.exit(0)
    if solo:
        P.prepara_senza_pfrw(p, [f], lavoro)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                if solo:
                    P.corsa_senza_pfrw(p, modo, seme, 200, [])
                else:
                    P.corsa(p, modo, seme, 200, [])
                print(f"  seme {seme} modo {modo}: 0 differenze" + (" sulle uscite" if solo else ""))
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:150]}")
PY
done
