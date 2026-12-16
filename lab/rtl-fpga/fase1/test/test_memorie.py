"""Test S9 (memorie e porte): ogni forma di memoria del progetto (I1, J1, K2, K3, M1, N1, N2) contro Verilator.

Casi sulla strada firtool (FIRRTL -> firtool -> circt-opt -> converti.py; Verilator legge il Verilog di firtool):
  F_LAT0   lettura a latenza 0 con abilitazione (N1), scrittura a latenza 1;
  F_LAT1M  lettura a latenza 1, dato vettore con maschera per corsia (I1, M1);
  F_RW2    porta lettura-scrittura e porta di lettura a latenza 2, con maschere (J1, I1, M1);
  F_RESET  registro con reset sincrono e registro senza reset (valore iniziale X: confronto libero, P1).
  F_TABELLA tabelle costanti (hw.aggregate_constant) da 3, 1 e 64 bit con valori "negativi" (S8e);
  F_LETTURA_MORTA(0) porta di lettura (latenza 1 e 0) che dopo l'appiattimento non serve a niente (S8f);
  F_PAROLE nomi che firtool cambia (istanza reg, registri time e small, con small_1 già libero) (S8g);
  F_DOPPIO_VAR, F_DOPPIA_ISTANZA nomi ambigui nel Verilog di firtool: il confronto deve fermarsi (H5, S8g);
  F_LARGO registro da 20.000 bit (limite delle cifre di Python);
  F_DUE_ISTANZE modulo istanziato due volte con hw.hierpath e simboli interni (S8l);
  F_TRE_SCRITTORI memoria con più porte che scrivono (S8i-bis; con una read_write_port la conversione si
  ferma, vedi test_errori);
  F_ASYNC  registro con reset asincrono da porta, letto sia in uscita sia da un altro registro (S8c-bis).
  (Su questa versione di firtool il FIRRTL non ha "preset": la dichiarazione FIRRTL non conosce PresetAnnotation,
  MISURATO; il preset K2 si prova sulla strada Verilog, caso V_INIT.)
Casi sulla strada Verilog (circt-verilog -> pulizia -> circt-opt -> converti.py; Verilator legge lo stesso file):
  V_ASYNC  always @(posedge clk or posedge reset), letto in uscita e da un altro registro (S8c-bis);
  V_DIR    memorie con intervallo crescente [0:15], decrescente [15:0] e spostato [3:18] (K3);
  V_BYTE   scrittura di una parte di parola m[a][7:4] (M1 lato Verilog) e lettura combinatoria;
  V_INIT   valori iniziali `reg r = v` e `initial s = v` (preset, K2);
  V_CATENA array di fili in catena con generate, x[i] = x[i-1] + 1 (Q1b);
  V_HIER   memorie con lo stesso nome nel modulo principale e in due istanze (nome Verilator con il percorso);
  V_PEZZI  registro scritto a pezzi da due blocchi (CIRCT lo divide senza nome: non confrontato, avviso),
           memoria di profondità 1, registri di 1 bit con valore iniziale (preset true/false);
  V_ARR    array di fili costruito e letto con indice variabile, anche con mux sull'array (N2);
  V_ARR_N  array di 2, 3, 5, 8 e 512 elementi letti con indice variabile giusto, più largo e più stretto del
           necessario (lettura ad albero C0, fase2/COMPILATORE.md); il 512 anche dentro un registro; l'indice più
           stretto CIRCT lo allarga prima (circt-opt vuole ceil(log2 N) bit), quindi all'albero arriva giusto;
  V_ACCENTI lettere accentate prima della dichiarazione di una memoria (colonne di CIRCT in byte, rapporto 16);
  V_LOCALI variabili locali di funzioni e blocchi always scritte tutte prima di essere lette (forma permessa Q2e),
           funzione automatic con valore iniziale, funzione Verilog-2001 con begin ... end (Q2e-bis).
Ogni caso: interprete (modi "generato" e "tabella") contro i due Verilator (P1), ingressi casuali, N cicli.
Uso: python3 -I test/test_memorie.py [--cicli N]
"""
import json
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
sys.path.insert(0, os.path.join(QUI, "..", "banco"))
import converti  # noqa: E402
import fnx as fnx_mod  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, confronta  # noqa: E402
import nomi_firtool  # noqa: E402

TESTA = "FIRRTL version 4.0.0\n"

FIRRTL = {
    "F_LAT0": (TESTA + """circuit F_LAT0 :
  public module F_LAT0 :
    input clock : Clock
    input ren : UInt<1>
    input raddr : UInt<4>
    input wen : UInt<1>
    input waddr : UInt<4>
    input wdata : UInt<8>
    output rdata : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 16
      read-latency => 0
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.r.clk, clock
    connect m.r.en, ren
    connect m.r.addr, raddr
    connect rdata, m.r.data
    connect m.w.clk, clock
    connect m.w.en, wen
    connect m.w.addr, waddr
    connect m.w.data, wdata
    connect m.w.mask, UInt<1>(1)
""", None),
    "F_LAT1M": (TESTA + """circuit F_LAT1M :
  public module F_LAT1M :
    input clock : Clock
    input valid : UInt<1>
    input write : UInt<1>
    input addr : UInt<4>
    input wdata : UInt<8>[2]
    input wmask : UInt<1>[2]
    output rdata : UInt<8>[2]
    mem m :
      data-type => UInt<8>[2]
      depth => 16
      read-latency => 1
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.r.clk, clock
    connect m.r.en, and(valid, not(write))
    connect m.r.addr, addr
    connect rdata, m.r.data
    connect m.w.clk, clock
    connect m.w.en, and(valid, write)
    connect m.w.addr, addr
    connect m.w.data, wdata
    connect m.w.mask, wmask
""", None),
    "F_RW2": (TESTA + """circuit F_RW2 :
  public module F_RW2 :
    input clock : Clock
    input en : UInt<1>
    input wmode : UInt<1>
    input addr : UInt<3>
    input wdata : UInt<8>[2]
    input wmask : UInt<1>[2]
    output rdata : UInt<8>[2]
    input ren : UInt<1>
    input raddr : UInt<3>
    output rd2 : UInt<8>[2]
    mem m :
      data-type => UInt<8>[2]
      depth => 8
      read-latency => 2
      write-latency => 1
      readwriter => rw
      reader => r
      read-under-write => undefined
    connect m.rw.clk, clock
    connect m.rw.en, en
    connect m.rw.addr, addr
    connect m.rw.wmode, wmode
    connect m.rw.wdata, wdata
    connect m.rw.wmask, wmask
    connect rdata, m.rw.rdata
    connect m.r.clk, clock
    connect m.r.en, ren
    connect m.r.addr, raddr
    connect rd2, m.r.data
""", None),
    "F_RESET": (TESTA + """circuit F_RESET :
  public module F_RESET :
    input clock : Clock
    input reset : UInt<1>
    input a : UInt<8>
    output o : UInt<8>
    output p : UInt<8>
    regreset r : UInt<8>, clock, reset, UInt<8>(7)
    connect r, add(r, a)
    connect o, r
    reg q : UInt<8>, clock
    connect q, xor(q, a)
    connect p, q
""", None),
    "F_TABELLA": (TESTA + """circuit F_TABELLA :
  public module F_TABELLA :
    input clock : Clock
    input a : UInt<2>
    output o : UInt<3>
    output b : UInt<1>
    output g : UInt<64>
    wire t : UInt<3>[4]
    connect t[0], UInt<3>(1)
    connect t[1], UInt<3>(2)
    connect t[2], UInt<3>(4)
    connect t[3], UInt<3>(7)
    connect o, t[a]
    wire u : UInt<1>[4]
    connect u[0], UInt<1>(1)
    connect u[1], UInt<1>(1)
    connect u[2], UInt<1>(0)
    connect u[3], UInt<1>(1)
    connect b, u[a]
    wire v : UInt<64>[4]
    connect v[0], UInt<64>(0)
    connect v[1], UInt<64>(0hffffffffffffffff)
    connect v[2], UInt<64>(5)
    connect v[3], UInt<64>(0h8000000000000000)
    reg ra : UInt<2>, clock
    connect ra, a
    connect g, v[ra]
""", None),
    # S8f: Q istanziato due volte; q2 non usa il dato letto, che dopo l'appiattimento resta senza usi
    "F_LETTURA_MORTA": (TESTA + """circuit F_LETTURA_MORTA :
  module Q :
    input clock : Clock
    input a : UInt<2>
    input d : UInt<8>
    output q : UInt<8>
    output s : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 1
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.w.addr, a
    connect m.w.en, UInt<1>(1)
    connect m.w.clk, clock
    connect m.w.data, d
    connect m.w.mask, UInt<1>(1)
    connect m.r.addr, a
    connect m.r.en, UInt<1>(1)
    connect m.r.clk, clock
    connect q, m.r.data
    regreset rr : UInt<8>, clock, UInt<1>(0), UInt<8>(0)
    connect rr, d
    connect s, rr
  public module F_LETTURA_MORTA :
    input clock : Clock
    input reset : UInt<1>
    input a : UInt<2>
    input d : UInt<8>
    output o : UInt<8>
    output p : UInt<8>
    inst q1 of Q
    inst q2 of Q
    connect q1.clock, clock
    connect q2.clock, clock
    connect q1.a, a
    connect q2.a, a
    connect q1.d, d
    connect q2.d, d
    connect o, q1.q
    connect p, q2.s
""", None),
    "F_LETTURA_MORTA0": (TESTA + """circuit F_LETTURA_MORTA0 :
  module Q :
    input clock : Clock
    input a : UInt<2>
    input d : UInt<8>
    output q : UInt<8>
    output s : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 0
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.w.addr, a
    connect m.w.en, UInt<1>(1)
    connect m.w.clk, clock
    connect m.w.data, d
    connect m.w.mask, UInt<1>(1)
    connect m.r.addr, a
    connect m.r.en, UInt<1>(1)
    connect m.r.clk, clock
    connect q, m.r.data
    regreset rr : UInt<8>, clock, UInt<1>(0), UInt<8>(0)
    connect rr, d
    connect s, rr
  public module F_LETTURA_MORTA0 :
    input clock : Clock
    input reset : UInt<1>
    input a : UInt<2>
    input d : UInt<8>
    output o : UInt<8>
    output p : UInt<8>
    inst q1 of Q
    inst q2 of Q
    connect q1.clock, clock
    connect q2.clock, clock
    connect q1.a, a
    connect q2.a, a
    connect q1.d, d
    connect q2.d, d
    connect o, q1.q
    connect p, q2.s
""", None),
    # S8g: nomi che firtool cambia (parole riservate), anche con un nome già libero (small_1) e una memoria in un'istanza
    "F_PAROLE": (TESTA + """circuit F_PAROLE :
  module S :
    input clock : Clock
    input a : UInt<2>
    input d : UInt<8>
    output q : UInt<8>
    output t : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 1
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.w.addr, a
    connect m.w.en, UInt<1>(1)
    connect m.w.clk, clock
    connect m.w.data, d
    connect m.w.mask, UInt<1>(1)
    connect m.r.addr, a
    connect m.r.en, UInt<1>(1)
    connect m.r.clk, clock
    connect q, m.r.data
    reg time : UInt<8>, clock
    connect time, add(d, UInt<8>(3))
    connect t, time
  public module F_PAROLE :
    input clock : Clock
    input a : UInt<2>
    input d : UInt<8>
    output o : UInt<8>
    output p : UInt<8>
    output s : UInt<8>
    output u : UInt<8>
    inst reg of S
    connect reg.clock, clock
    connect reg.a, a
    connect reg.d, d
    connect o, reg.q
    connect p, reg.t
    reg small : UInt<8>, clock
    connect small, add(d, UInt<8>(1))
    reg small_1 : UInt<8>, clock
    connect small_1, xor(d, UInt<8>(90))
    connect s, small
    connect u, small_1
""", None),
    # S8g (revisore): registro con lo stesso nome di due variabili temporanee di firtool
    "F_DOPPIO_VAR": (TESTA + """circuit F_DOPPIO_VAR :
  public module F_DOPPIO_VAR :
    input clock : Clock
    input idx : UInt<2>
    input d : UInt<8>
    output o : UInt<8>
    output o2 : UInt<8>
    wire v : UInt<8>[4]
    connect v[0], d
    connect v[1], not(d)
    connect v[2], UInt<8>(3)
    connect v[3], UInt<8>(5)
    reg casez_tmp : UInt<8>, clock
    connect casez_tmp, v[idx]
    connect o, casez_tmp
    wire w : UInt<8>[4]
    connect w[0], casez_tmp
    connect w[1], d
    connect w[2], UInt<8>(7)
    connect w[3], UInt<8>(9)
    connect o2, w[idx]
""", None),
    # S8g (revisore): istanza dell'utente chiamata come l'istanza della memoria (m_ext)
    "F_DOPPIA_ISTANZA": (TESTA + """circuit F_DOPPIA_ISTANZA :
  module Sub :
    input clock : Clock
    input d : UInt<8>
    output q : UInt<8>
    reg r : UInt<8>, clock
    connect r, d
    connect q, r
  public module F_DOPPIA_ISTANZA :
    input clock : Clock
    input a : UInt<2>
    input d : UInt<8>
    input we : UInt<1>
    output o : UInt<8>
    output o2 : UInt<8>
    inst m_ext of Sub
    connect m_ext.clock, clock
    connect m_ext.d, d
    connect o2, m_ext.q
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 1
      write-latency => 1
      reader => r
      writer => w
      read-under-write => undefined
    connect m.r.addr, a
    connect m.r.en, UInt<1>(1)
    connect m.r.clk, clock
    connect o, m.r.data
    connect m.w.addr, a
    connect m.w.en, we
    connect m.w.clk, clock
    connect m.w.data, d
    connect m.w.mask, UInt<1>(1)
""", None),
    # valori più larghi di 14.280 bit (4.300 cifre decimali, limite di Python 3.11+): registro da 20.000 bit con somma,
    # concatenazione e costante larga (trovato con Rocket a 64 core, S8k)
    "F_LARGO": (TESTA + """circuit F_LARGO :
  public module F_LARGO :
    input clock : Clock
    input reset : UInt<1>
    input a : UInt<8>
    output o : UInt<8>
    output p : UInt<1>
    regreset r : UInt<20000>, clock, reset, UInt<20000>(0)
    connect r, tail(add(cat(bits(r, 19991, 0), a), UInt<20000>(""" + str((1 << 19999) + 12345) + """)), 1)
    connect o, bits(r, 19999, 19992)
    connect p, xorr(r)
""", None),
    # S8l: modulo istanziato due volte con un dontTouch su un filo di una sola istanza (firtool scrive hw.hierpath e
    # simboli interni; senza la pulizia S8l l'appiattimento lascia 2 moduli)
    "F_DUE_ISTANZE": (TESTA + """circuit F_DUE_ISTANZE :
  module Sub :
    input clock : Clock
    input x : UInt<8>
    output y : UInt<8>
    wire w : UInt<8>
    connect w, xor(x, UInt<8>(90))
    reg r : UInt<8>, clock
    connect r, add(w, r)
    connect y, r
  public module F_DUE_ISTANZE :
    input clock : Clock
    input a : UInt<8>
    input b : UInt<8>
    output ya : UInt<8>
    output yb : UInt<8>
    inst sa of Sub
    inst sb of Sub
    connect sa.clock, clock
    connect sb.clock, clock
    connect sa.x, a
    connect sb.x, b
    connect ya, sa.y
    connect yb, sb.y
""", [{"class": "firrtl.transforms.DontTouchAnnotation",
                        "target": "~F_DUE_ISTANZE|F_DUE_ISTANZE/sa:Sub>w"}]),
    # S8i-bis: tre write_port con maschera a 4 corsie, modulo istanziato due volte con le porte permutate, indirizzi
    # su 8 parole: scritture sugli stessi bit e su corsie diverse nello stesso ciclo (vince la prima porta del testo)
    "F_TRE_SCRITTORI": (TESTA + """circuit F_TRE_SCRITTORI :
  module Sub :
    input clock : Clock
    input a0 : UInt<3>
    input e0 : UInt<1>
    input d0 : UInt<16>
    input k0 : UInt<4>
    input a1 : UInt<3>
    input e1 : UInt<1>
    input d1 : UInt<16>
    input k1 : UInt<4>
    input a2 : UInt<3>
    input e2 : UInt<1>
    input d2 : UInt<16>
    input k2 : UInt<4>
    input ra : UInt<3>
    output q : UInt<16>
    mem mm :
      data-type => UInt<4>[4]
      depth => 8
      read-latency => 0
      write-latency => 1
      reader => r
      writer => w0
      writer => w1
      writer => w2
      read-under-write => undefined
    connect mm.r.addr, ra
    connect mm.r.en, UInt<1>(1)
    connect mm.r.clk, clock
    connect q, cat(mm.r.data[3], cat(mm.r.data[2], cat(mm.r.data[1], mm.r.data[0])))
    connect mm.w2.addr, a2
    connect mm.w2.en, e2
    connect mm.w2.clk, clock
    connect mm.w2.data[0], bits(d2, 3, 0)
    connect mm.w2.data[1], bits(d2, 7, 4)
    connect mm.w2.data[2], bits(d2, 11, 8)
    connect mm.w2.data[3], bits(d2, 15, 12)
    connect mm.w2.mask[0], bits(k2, 0, 0)
    connect mm.w2.mask[1], bits(k2, 1, 1)
    connect mm.w2.mask[2], bits(k2, 2, 2)
    connect mm.w2.mask[3], bits(k2, 3, 3)
    connect mm.w0.addr, a0
    connect mm.w0.en, e0
    connect mm.w0.clk, clock
    connect mm.w0.data[0], bits(d0, 3, 0)
    connect mm.w0.data[1], bits(d0, 7, 4)
    connect mm.w0.data[2], bits(d0, 11, 8)
    connect mm.w0.data[3], bits(d0, 15, 12)
    connect mm.w0.mask[0], bits(k0, 0, 0)
    connect mm.w0.mask[1], bits(k0, 1, 1)
    connect mm.w0.mask[2], bits(k0, 2, 2)
    connect mm.w0.mask[3], bits(k0, 3, 3)
    connect mm.w1.addr, a1
    connect mm.w1.en, e1
    connect mm.w1.clk, clock
    connect mm.w1.data[0], bits(d1, 3, 0)
    connect mm.w1.data[1], bits(d1, 7, 4)
    connect mm.w1.data[2], bits(d1, 11, 8)
    connect mm.w1.data[3], bits(d1, 15, 12)
    connect mm.w1.mask[0], bits(k1, 0, 0)
    connect mm.w1.mask[1], bits(k1, 1, 1)
    connect mm.w1.mask[2], bits(k1, 2, 2)
    connect mm.w1.mask[3], bits(k1, 3, 3)
  public module F_TRE_SCRITTORI :
    input clock : Clock
    input a0 : UInt<3>
    input e0 : UInt<1>
    input d0 : UInt<16>
    input k0 : UInt<4>
    input a1 : UInt<3>
    input e1 : UInt<1>
    input d1 : UInt<16>
    input k1 : UInt<4>
    input a2 : UInt<3>
    input e2 : UInt<1>
    input d2 : UInt<16>
    input k2 : UInt<4>
    input ra : UInt<3>
    output q : UInt<16>
    output qb : UInt<16>
    inst s of Sub
    inst t of Sub
    connect s.clock, clock
    connect t.clock, clock
    connect s.a0, a0
    connect s.e0, e0
    connect s.d0, d0
    connect s.k0, k0
    connect s.a1, a1
    connect s.e1, e1
    connect s.d1, d1
    connect s.k1, k1
    connect s.a2, a2
    connect s.e2, e2
    connect s.d2, d2
    connect s.k2, k2
    connect s.ra, ra
    connect q, s.q
    connect t.a0, a2
    connect t.e0, e2
    connect t.d0, d2
    connect t.k0, k2
    connect t.a1, a0
    connect t.e1, e0
    connect t.d1, d0
    connect t.k1, k0
    connect t.a2, a1
    connect t.e2, e1
    connect t.d2, d1
    connect t.k2, k1
    connect t.ra, ra
    connect qb, t.q
""", None),
    "F_ASYNC": (TESTA + """circuit F_ASYNC :
  public module F_ASYNC :
    input clock : Clock
    input reset : AsyncReset
    input a : UInt<8>
    output o : UInt<8>
    output s : UInt<8>
    regreset r : UInt<8>, clock, reset, UInt<8>(5)
    connect r, add(r, a)
    connect o, r
    reg t : UInt<8>, clock
    connect t, xor(r, a)
    connect s, t
""", None),
}

VERILOG = {
    # revisore esterno giro 24: forme accettate dei nuovi controlli: indice ristretto nel testo e pezzo da 8 bit con
    # indice moltiplicato (H6-bis); funzioni statiche con il ritorno scritto su ogni strada, anche con `return`
    # (Q2e-ter)
    "V_INDICI_E_FUNZIONI": """module V_INDICI_E_FUNZIONI(input clk, input [3:0] c, input [7:0] b, output reg [7:0] q,
  output reg [63:0] r, output reg [7:0] s, output reg [7:0] u);
  function [7:0] f(input [7:0] x); begin if (x[0]) f = x; else f = ~x; end endfunction
  function [7:0] g(input [7:0] x); if (x[1]) return x ^ 8'h55; return x + 8'd1; endfunction
  initial q = 0; initial r = 0;
  always @(posedge clk) begin
    q[c[2:0]] <= b[0]; r[{c[2:0], 3'b0} +: 8] <= b; s <= f(b); u <= g(b);
  end
endmodule
""",
    # Q2g sulle porte: ingresso più largo collegato a un valore con segno (circt-verilog estende con il segno, come
    # Verilator: il controllo delle posizioni lo lascia passare e il confronto deve dare uguale)
    "V_SEGNO_PORTA": """module SP(input [7:0] x, output [7:0] y); assign y = x; endmodule
module V_SEGNO_PORTA(input clk, input [3:0] a, output reg [7:0] o);
  wire signed [3:0] sa = a;
  wire [7:0] w;
  SP u(.x(sa), .y(w));
  always @(posedge clk) o <= w;
endmodule
""",
    # Q2g: estensioni con il segno che circt-verilog fa come Verilator (contesto con segno, assegnamento, >>>)
    "V_SEGNO": """module V_SEGNO(input clk, input [3:0] a, input [3:0] b, input [2:0] n, input c,
  output reg o1, output reg [3:0] o2, output reg [7:0] o3, output reg [7:0] o4, output reg [7:0] o5, output reg o6);
  wire signed [3:0] sa = a;
  wire signed [7:0] sb = {b, a};
  always @(posedge clk) begin
    o1 <= sa < b; o2 <= sa >>> n; o3 <= sa >>> n; o4 <= sa; o5 <= c ? sa : sb; o6 <= $signed(a) > $signed(b);
  end
endmodule
""",
    "V_ASYNC": """module V_ASYNC(input clk, input reset, input [7:0] a, output reg [7:0] r, output reg [7:0] s);
  always @(posedge clk or posedge reset)
    if (reset) r <= 8'd5;
    else r <= r + a;
  always @(posedge clk) s <= r ^ a;
endmodule
""",
    "V_DIR": """module V_DIR(input clk, input we, input [3:0] wa, ra, input [7:0] wd,
  output [7:0] o_asc, o_desc, o_off, output reg [7:0] q_asc);
  reg [7:0] m_asc [0:15];
  reg [7:0] m_desc [15:0];
  reg [7:0] m_off [3:18];
  always @(posedge clk) begin
    if (we) begin
      m_asc[wa] <= wd;
      m_desc[wa] <= wd ^ 8'h5a;
      m_off[wa + 5'd3] <= wd + 8'd1;
    end
    q_asc <= m_asc[ra];
  end
  assign o_asc = m_asc[ra];
  assign o_desc = m_desc[ra];
  assign o_off = m_off[ra + 5'd3];
endmodule
""",
    "V_BYTE": """module V_BYTE(input clk, input we, input sel, input [2:0] wa, ra, input [7:0] wd, output [7:0] o);
  reg [7:0] m [0:7];
  always @(posedge clk) begin
    if (we) begin
      if (sel) m[wa][7:4] <= wd[3:0];
      else m[wa][3:0] <= wd[7:4];
    end
  end
  assign o = m[ra];
endmodule
""",
    "V_INIT": """module V_INIT(input clk, input [7:0] a, output [7:0] o, output [7:0] o2);
  reg [7:0] r = 8'h5a;
  reg [7:0] s;
  initial s = 8'h33;
  always @(posedge clk) begin r <= r + a; s <= s ^ a; end
  assign o = r;
  assign o2 = s;
endmodule
""",
    "V_CATENA": """module V_CATENA(input clk, input [7:0] a, input [1:0] i, output [7:0] o, output [7:0] o3, output [7:0] q);
  wire [7:0] x [0:3];
  assign x[0] = a;
  genvar g;
  generate for (g = 1; g < 4; g = g + 1) begin : c
    assign x[g] = x[g-1] + 8'd1;
  end endgenerate
  assign o = x[i];
  assign o3 = x[3];
  reg [7:0] r = 8'd0;
  always @(posedge clk) r <= x[i] ^ r;
  assign q = r;
endmodule
""",
    "V_HIER": """module sotto(input clk, input we, input [1:0] wa, ra, input [3:0] wd, output [3:0] o);
  reg [3:0] m [0:3];
  always @(posedge clk) if (we) m[wa] <= wd;
  assign o = m[ra];
endmodule
module V_HIER(input clk, input we, input [1:0] wa, ra, input [3:0] wd, output [3:0] o, o0, o1);
  reg [3:0] m [0:3];
  always @(posedge clk) if (we) m[wa] <= ~wd;
  assign o = m[ra];
  sotto u0(.clk(clk), .we(we), .wa(wa), .ra(ra), .wd(wd), .o(o0));
  sotto u1(.clk(clk), .we(~we), .wa(ra), .ra(wa), .wd(wd + 4'd1), .o(o1));
endmodule
""",
    "V_PEZZI": """module V_PEZZI(input clk, input [3:0] a, b, input s, output [7:0] o, output [7:0] o1, output f, g);
  reg [7:0] r = 8'd0;
  always @(posedge clk) r[3:0] <= a;
  always @(posedge clk) r[7:4] <= b;
  reg [7:0] m1 [0:0];
  always @(posedge clk) if (s) m1[0] <= {a, b};
  reg bf = 1'b1;
  reg bg = 1'b0;
  always @(posedge clk) begin bf <= bf ^ s; bg <= bg | (a == b); end
  assign o = r;
  assign o1 = m1[0];
  assign f = bf;
  assign g = bg;
endmodule
""",
    "V_ARR": """module V_ARR(input clk, input [7:0] a, b, input [1:0] i, j, input c, output [7:0] o, output [7:0] q);
  wire [7:0] x [0:3];
  wire [7:0] y [0:3];
  assign x[0] = a; assign x[1] = b; assign x[2] = a + b; assign x[3] = a ^ b;
  assign y[0] = b; assign y[1] = a; assign y[2] = a - b; assign y[3] = ~a;
  assign o = c ? x[i] : y[j];
  wire [7:0] z [0:3];
  assign z = c ? x : y;
  reg [7:0] r = 8'd0;
  always @(posedge clk) r <= z[i] + r;
  assign q = r;
endmodule
""",
    "V_ARR_N": """module V_ARR_N(input clk, input [7:0] a, input i1, input [1:0] i3, input [2:0] i5, input [3:0] i5w, input [1:0] i8n,
               input [8:0] i512, input [9:0] i512w, input [6:0] i512n,
               output [7:0] o2, o3, o5, o5w, o8n, o512, o512w, o512n, output [7:0] q);
  wire [7:0] x2 [0:1];
  wire [7:0] x3 [0:2];
  wire [7:0] x5 [0:4];
  wire [7:0] x8 [0:7];
  wire [7:0] x512 [0:511];
  genvar g;
  generate
    for (g = 0; g < 2; g = g + 1) begin : a2 assign x2[g] = a + g; end
    for (g = 0; g < 3; g = g + 1) begin : a3 assign x3[g] = a ^ (g * 7); end
    for (g = 0; g < 5; g = g + 1) begin : a5 assign x5[g] = a - g; end
    for (g = 0; g < 8; g = g + 1) begin : a8 assign x8[g] = {a[3:0], a[7:4]} + g; end
    for (g = 0; g < 512; g = g + 1) begin : a512 assign x512[g] = a ^ (g * 37); end
  endgenerate
  // indici sempre dentro l'array: fuori misura il Verilog dà X (H6-ter), il valore fuori misura si prova a parte
  wire [1:0] j3 = (i3 == 2'd3) ? 2'd1 : i3;
  wire [2:0] j5 = (i5 > 3'd4) ? i5 - 3'd4 : i5;
  wire [3:0] j5w = {1'b0, (i5w[2:0] > 3'd4) ? i5w[2:0] - 3'd3 : i5w[2:0]};
  assign o2 = x2[i1];
  assign o3 = x3[j3];
  assign o5 = x5[j5];
  assign o5w = x5[j5w];
  assign o8n = x8[i8n];
  assign o512 = x512[i512];
  assign o512w = x512[{i512w[9] & 1'b0, i512w[8:0]}];
  assign o512n = x512[i512n];
  reg [7:0] r = 8'd0;
  always @(posedge clk) r <= x512[i512 ^ {1'b0, r}] + x5[j5] + r;
  assign q = r;
endmodule
""",
    "V_LOCALI": """module V_LOCALI(input clk, input [7:0] a, output reg [7:0] o, output reg [7:0] p, output reg [7:0] q);
  function [7:0] f1(input [7:0] x);
    reg [7:0] t;
    t = x + 8'd1;
    f1 = t ^ 8'h3c;
  endfunction
  function automatic [7:0] f2(input [7:0] x);
    logic [7:0] t = x;
    t = t + 8'd2;
    return t;
  endfunction
  always @(posedge clk) begin : blk
    logic [7:0] u;
    u = a ^ 8'h5;
    o <= f1(u);
    p <= f2(u) + o;
  end
  function [7:0] f3(input [7:0] x);
    reg [7:0] t;
    begin
      t = x - 8'd7;
      f3 = t + x;
    end
  endfunction
  always @(posedge clk) begin
    automatic logic [7:0] w = a + p;
    q <= w ^ f3(a);
  end
endmodule
""",
    "V_ACCENTI": """module V_ACCENTI(input clk, input [1:0] wa, ra, input [7:0] d, input we, output [7:0] o, output [7:0] p);
  /* èèèèèèèèèèèè */ reg [7:0] m [0:3]; // mm
  /* è */ reg [7:0] mm [0:3];
  always @(posedge clk) if (we) begin m[wa] <= d; mm[wa] <= ~d; end
  assign o = m[ra];
  assign p = mm[ra];
endmodule
""",
}


class BancoGenerico:
    """Ingressi casuali su tutte le porte; 'reset' (sincrono) alto nei primi 3 cicli, poi raro; 'preset' sempre 0."""

    def __init__(self, ingressi, seme):
        self.ingr = ingressi
        self.r = random.Random(seme)
        self.finito = False

    def ingressi(self, k):
        d = {}
        for n, w in self.ingr:
            if n == "reset":
                d[n] = 1 if k < 3 or self.r.random() < 0.02 else 0
            elif n == "preset":
                d[n] = 0
            else:
                d[n] = self.r.getrandbits(w)
        return d

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


def firtool_sv(f_fir, anno, f_sv):
    converti._esegui(converti.comando_firtool(f_fir, anno, False, "-o", f_sv))


# Nomi che restano X in Verilator per tutta la prova, per scelta del caso (registri senza reset né valore iniziale).
MAI_STRETTI_PERMESSI = {"F_RESET": {"q", "uscita p"}}
# S8g: casi in cui un nome FNX-IR è ambiguo nel Verilog di firtool: il confronto deve fermarsi (H5) su quel nome
FERMATI_DA_H5 = {"F_DOPPIO_VAR": "casez_tmp", "F_DOPPIA_ISTANZA": "m_ext/r"}
# S8f: porte di lettura scartate attese, e memorie che devono restare (la memoria con la porta scartata si confronta)
SCARTATE_ATTESE = {"F_LETTURA_MORTA": {"seq.firmem.read_port": 1}, "F_LETTURA_MORTA0": {"seq.firmem.read_port": 1}}
SIMBOLI_ATTESI = {"F_DUE_ISTANZE": (2, 1)}  # S8l: (simboli interni tolti, hw.hierpath tolti)
MEMORIE_ATTESE = {"F_LETTURA_MORTA": 2, "F_LETTURA_MORTA0": 2}
# Avvisi attesi per caso (tutti gli altri casi: nessun avviso).
# V_DIR: m_off ha l'indice ra + 3 a 5 bit su 16 elementi (sempre dentro, ma CIRCT lo restringe: avviso H6 prudente).
# avvisi attesi per caso: un pezzo di testo per ogni avviso, nello stesso numero (rapporto 16: non solo il conto)
AVVISI_ATTESI = {"V_PEZZI": ["registro senza nome"] * 3,
                 "V_DIR": ["m_off: lettura con un indice", "m_off: scrittura con un indice"],
                 # H6-ter: x5 e x3 non sono potenze di 2; x512 letto con l'indice a 10 bit ristretto da CIRCT
                 "V_ARR_N": ["array di 5 elementi letto con un indice a 3 bit", "array di 3 elementi letto con un indice a 2 bit",
                             "array di 512 elementi letto con un indice a 9 bit"]}


def prova(nome, strada, file_v, testo_mlir, cartella, cicli, esito, nomi=None):
    fnx, rapporto = converti.converti_testo(testo_mlir, strada)
    # andata e ritorno del testo (contratto FNX-IR): il modo "tabella" gira sul modello riletto dal testo
    testo = fnx.testo()
    riletto = fnx_mod.leggi_testo(testo)
    if riletto.testo() != testo:
        raise RuntimeError(f"{nome}: il testo FNX-IR riletto è diverso")
    ops_usate = sorted({n[0] for n in fnx.nodi.values()})
    ingr = [(n, w) for _i, n, w in fnx.ingressi]
    usc = [(n, fnx.larghezza(v)) for n, v in fnx.uscite]
    so0 = V.compila([file_v], nome, os.path.join(cartella, "v0"), ingr, usc, fnx.clock, x_assign="0")
    so1 = V.compila([file_v], nome, os.path.join(cartella, "v1"), ingr, usc, fnx.clock, x_assign="1",
                    x_initial="unique")
    for modo in ("generato", "tabella"):
        vl0 = V.ModelloVerilator(so0, nome, ingr, usc, fnx.clock)
        vl1 = V.ModelloVerilator(so1, nome, ingr, usc, fnx.clock, rand_reset=1)
        modello = fnx if modo == "generato" else riletto
        if nome in FERMATI_DA_H5:  # S8g: nome ambiguo nel Verilog di firtool: la prova deve fermarsi (H5)
            try:
                confronta(interprete.Interprete(modello, modo), vl0, vl1, fnx, nome, BancoGenerico(ingr, 7), cicli,
                          strada="firrtl", nomi=nomi)
            except Differenza as e:
                if "H5" not in str(e) or FERMATI_DA_H5[nome] not in str(e):
                    raise
                vl0.chiudi()
                vl1.chiudi()
                esito.append(f"{nome:9s} {modo:8s}: fermato da H5 come atteso ({str(e)[:120]})")
                print(esito[-1], flush=True)
                continue
            raise RuntimeError(f"{nome}: il confronto doveva fermarsi per un nome ambiguo (S8g)")
        r = confronta(interprete.Interprete(modello, modo), vl0, vl1, fnx, nome, BancoGenerico(ingr, 7), cicli,
                      strada="firrtl" if strada == "firrtl" else "verilog", nomi=nomi)
        if nome in SCARTATE_ATTESE and any(rapporto["scartate"].get(k) != v for k, v in SCARTATE_ATTESE[nome].items()):
            raise RuntimeError(f"{nome}: scartate {rapporto['scartate']}, attese {SCARTATE_ATTESE[nome]}")
        if nome in MEMORIE_ATTESE and len(fnx.mems) != MEMORIE_ATTESE[nome]:
            raise RuntimeError(f"{nome}: {len(fnx.mems)} memorie, attese {MEMORIE_ATTESE[nome]}")
        attesi = AVVISI_ATTESI.get(nome, [])
        if len(rapporto["avvisi"]) != len(attesi) or any(sum(a in x for x in rapporto["avvisi"]) !=
                                                         attesi.count(a) for a in attesi):
            raise RuntimeError(f"{nome}: avvisi {rapporto['avvisi']}")
        if r["bit_ciclo_stretti"] == 0 or set(r["mai_stretti"]) != MAI_STRETTI_PERMESSI.get(nome, set()):
            raise RuntimeError(f"{nome}: nomi mai confrontati in modo stretto {r['mai_stretti']} (attesi "
                               f"{sorted(MAI_STRETTI_PERMESSI.get(nome, set()))}): la prova non controllerebbe niente")
        vl0.chiudi()
        vl1.chiudi()
        esito.append(f"{nome:9s} {modo:8s}: {r['cicli']} cicli uguali, {len(fnx.regs)} registri, "
                     f"{len(fnx.mems)} memorie confrontate al 100%, bit-ciclo stretti {r['bit_ciclo_stretti']}, "
                     f"X {r['bit_ciclo_x']}, avvisi {rapporto['avvisi']}, "
                     f"operazioni: {' '.join(ops_usate)}")
        print(esito[-1], flush=True)


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--cicli", type=int, default=3000)
    p.add_argument("--lavoro", default="/tmp/test_memorie")
    p.add_argument("--solo", default="")
    a = p.parse_args()
    if a.solo and a.solo not in FIRRTL and a.solo not in VERILOG:
        p.error(f"caso {a.solo} sconosciuto")
    os.makedirs(a.lavoro, exist_ok=True)
    esito = []
    for nome, (testo, anno) in FIRRTL.items():
        if a.solo and nome != a.solo:
            continue
        c = os.path.join(a.lavoro, nome)
        os.makedirs(c, exist_ok=True)
        f_fir = os.path.join(c, nome + ".fir")
        open(f_fir, "w").write(testo)
        f_anno = None
        if anno:
            f_anno = os.path.join(c, nome + ".anno.json")
            json.dump(anno, open(f_anno, "w"))
        f_sv = os.path.join(c, nome + ".sv")
        firtool_sv(f_fir, f_anno, f_sv)
        mlir, info = converti.mlir_da_firrtl(f_fir, f_anno)
        if nome in SIMBOLI_ATTESI and (info.get("simboli_interni_tolti"), info.get("percorsi_tolti")) != SIMBOLI_ATTESI[nome]:
            raise RuntimeError(f"{nome}: pulizia S8l {info}, attesa {SIMBOLI_ATTESI[nome]}")
        prova(nome, "firrtl", f_sv, mlir, c, a.cicli, esito, nomi=nomi_firtool.leggi(f_fir, f_anno))  # S8g
    for nome, testo in VERILOG.items():
        if a.solo and nome != a.solo:
            continue
        c = os.path.join(a.lavoro, nome)
        os.makedirs(c, exist_ok=True)
        f_v = os.path.join(c, nome + ".v")
        open(f_v, "w").write(testo)
        mlir, _ = converti.mlir_da_verilog([f_v], nome)
        prova(nome, "verilog", f_v, mlir, c, a.cicli, esito)
    open(os.path.join(a.lavoro, "risultato.txt"), "w").write("\n".join(esito) + "\n")


if __name__ == "__main__":
    main()
