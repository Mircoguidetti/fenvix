// Nodo della rete a toro 2D (ISA §4; PROGETTO-fase3.md §4), senza code né arbitri.
// Collegamenti a senso unico verso x+1 e y+1 (modulo NX, NY); prima x, poi y. Un messaggio che al ciclo c sta nel
// nodo e deve ancora muoversi occupa al ciclo c il collegamento che esce dal nodo; il registro del collegamento lo
// porta al nodo dopo al ciclo c+1. Un messaggio arrivato al suo core al ciclo c lo scrive alla fine di c.
// Il compilatore garantisce un messaggio per collegamento e un arrivo per core per ciclo (ISA §4): qui uno scontro
// accende un errore (`e_x`, `e_y`, `e_arr`) che il banco di prova controlla, e il messaggio in più si perde.
module fnx_nodo #(
  parameter int NX = 1, parameter int X = 0, parameter int Y = 0
) (
  input  logic        clk,
  input  logic        attivo,                 // il motore corre (fermo: i collegamenti si svuotano)
  // messaggio nuovo del core (dst = numero del core, y * NX + x)
  input  logic        l_v, input logic [10:0] l_dst, input logic [7:0] l_rd, input logic [15:0] l_val,
  // dal nodo x-1 e dal nodo y-1 (registri dei loro collegamenti)
  input  logic        ix_v, input logic [10:0] ix_dst, input logic [7:0] ix_rd, input logic [15:0] ix_val,
  input  logic        iy_v, input logic [10:0] iy_dst, input logic [7:0] iy_rd, input logic [15:0] iy_val,
  // collegamenti in uscita (registri)
  output logic        ox_v, output logic [10:0] ox_dst, output logic [7:0] ox_rd, output logic [15:0] ox_val,
  output logic        oy_v, output logic [10:0] oy_dst, output logic [7:0] oy_rd, output logic [15:0] oy_val,
  // arrivo nel core di questo nodo
  output logic        a_v, output logic [7:0] a_rd, output logic [15:0] a_val,
  output logic        e_x, e_y, e_arr
);
  // d mod NX == X senza dividere (NX può non essere una potenza di 2, 18 per 324 core): d = 64 h + l, e il resto di l dev'essere quello che
  // manca a 64 h per arrivare a X. Due tabelle piccole, di 6 e di 5 bit
  function automatic logic [63:0][7:0] resti_l();
    for (int k = 0; k < 64; k++) resti_l[k] = 8'(k % NX);
  endfunction
  function automatic logic [31:0][7:0] resti_h();
    for (int k = 0; k < 32; k++) resti_h[k] = 8'((X + NX - (64 * k) % NX) % NX);
  endfunction
  localparam logic [63:0][7:0] RESTO_L = resti_l();
  localparam logic [31:0][7:0] RESTO_H = resti_h();
  function automatic logic serve_x(input logic [10:0] d);
    serve_x = RESTO_L[d[5:0]] != RESTO_H[d[10:6]];
  endfunction
  // solo la riga: quello che arriva da y-1 ha già finito x, e la sua colonna non si guarda
  function automatic logic serve_y(input logic [10:0] d);
    serve_y = int'(d) < Y * NX || int'(d) >= (Y + 1) * NX;
  endfunction
  // il numero di questo core: con la colonna giusta, "serve y" vuol dire che non è lui
  function automatic logic qui(input logic [10:0] d);
    qui = 32'(d) == Y * NX + X;
  endfunction
  // chi va dove
  wire lx = l_v && serve_x(l_dst);
  wire ly = l_v && !serve_x(l_dst) && !qui(l_dst);
  wire la = l_v && qui(l_dst);
  wire xx = ix_v && serve_x(ix_dst);
  wire xy = ix_v && !serve_x(ix_dst) && !qui(ix_dst);
  wire xa = ix_v && qui(ix_dst);
  wire yy = iy_v && serve_y(iy_dst);
  wire ya = iy_v && !serve_y(iy_dst);

  always_ff @(posedge clk) begin
    ox_v <= attivo && (lx || xx);
    if (lx) begin ox_dst <= l_dst; ox_rd <= l_rd; ox_val <= l_val; end
    else    begin ox_dst <= ix_dst; ox_rd <= ix_rd; ox_val <= ix_val; end
    oy_v <= attivo && (ly || xy || yy);
    if (ly)      begin oy_dst <= l_dst;  oy_rd <= l_rd;  oy_val <= l_val;  end
    else if (xy) begin oy_dst <= ix_dst; oy_rd <= ix_rd; oy_val <= ix_val; end
    else         begin oy_dst <= iy_dst; oy_rd <= iy_rd; oy_val <= iy_val; end
  end
  assign a_v = attivo && (la || xa || ya);
  assign a_rd = la ? l_rd : (xa ? ix_rd : iy_rd);
  assign a_val = la ? l_val : (xa ? ix_val : iy_val);
  assign e_x = attivo && lx && xx;
  assign e_y = attivo && (32'(ly) + 32'(xy) + 32'(yy) > 1);
  assign e_arr = attivo && (32'(la) + 32'(xa) + 32'(ya) > 1);
endmodule
