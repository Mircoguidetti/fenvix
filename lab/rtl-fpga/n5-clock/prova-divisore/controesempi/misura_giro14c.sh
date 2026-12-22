#!/bin/bash
# Giro 14 dei revisori del codice N5 (gstack/53 e gstack/54), rifatti per il piano C (regola di Mirco del 22/12).
# c14_x*: revisore esterno (gstack/54): con tipi a 2 stati (`bit`, `int`) circt-verilog mette già 0 nella dichiarazione,
# quindi il controllo del giro 14 (zeri_arrivati) vedeva "arrivato" uno 0 finito altrove; con `line (x1, x4, x5) o una
# macro su due righe (x3, sulle sole uscite) lo 0 scritto diventava `(r = 0)` dentro un blocco e cambiava il circuito.
# Il convertitore di d5f512aa li accetta sbagliati. c14_d6*: gstack (gstack/53): due `line danno a due variabili la
# stessa posizione e D6 (reset attivo basso solo nella forma `negedge porta`) legge la forma dell'altra (d6c, e d6a con
# il `line dentro `ifndef VERILATOR`, che Verilator applica anche nel ramo saltato); d6b è lo stesso design senza `line (D6 deve fermarlo). Dal piano C il
# convertitore non scrive più 0 e D6 usa solo i blocchi della variabile con il nome del registro: ogni file deve
# fermarsi o passare con 0 differenze. Nei file il percorso del file stesso è scritto @SELF@: il programma copia il
# file in una cartella temporanea come q.v o q.sv e mette lì il percorso vero.
# Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 3 e 5, 200 tick attivi; per c14_d6* il
# reset attivo basso rst_n).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro14c.sh
# (FNX_CONVERTI cambia solo converti.py: D6 sta in fnxir2/; per il convertitore di un altro commit si usa tutto
# l'albero, per esempio git archive d5f512aa lab/rtl-fpga | tar -x -C DIR, e questo programma copiato lì con i c14_*.)
set -u
C=$(cd "$(dirname "$0")" && pwd)
for f in c14_x1_line_bit.sv c14_x3_macro_bit.sv c14_x4_line_int_modulo.sv c14_x5_line_int_contatore.sv \
         c14_d6a_line_ifndef.v c14_d6b_senza_line.v c14_d6c_line.v; do
  case $f in c14_x3*) solo=1; echo "== $f (solo le uscite, senza --public-flat-rw)";; *) solo=0; echo "== $f";; esac
  case $f in c14_d6*) rst=rst_n;; *) rst=;; esac
  python3 -I - "$C/../../fnxir2" "$C/$f" $solo "$rst" <<'PY' 2>&1 | cut -c1-200
import importlib.util, os, sys, tempfile
alt = os.environ.get("FNX_CONVERTI")
if alt:
    spec = importlib.util.spec_from_file_location("converti", alt)
    m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
solo = sys.argv[3] == "1"
reset = [x for x in sys.argv[4].split(",") if x]
with tempfile.TemporaryDirectory(prefix="n5_g14c_") as cart:
    f = os.path.join(cart, "q" + os.path.splitext(sys.argv[2])[1])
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
                    P.corsa_senza_pfrw(p, modo, seme, 200, reset)
                else:
                    P.corsa(p, modo, seme, 200, reset)
                print(f"  seme {seme} modo {modo}: 0 differenze" + (" sulle uscite" if solo else ""))
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:150]}")
PY
done
