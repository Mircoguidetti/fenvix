// torus NoC 4x4 with 2D arrays of interface-like structs, dimension order routing, dateline VC, wormhole locks
package tor_pkg;
  localparam int X = 4, Y = 4;
  typedef enum logic [2:0] {L, E, W, N, S} dir_e;
  typedef struct packed { logic head, tail; logic [1:0] dx, dy; logic [31:0] pl; } flit_t;
  typedef struct packed { logic v; logic vc; flit_t f; } link_t;
endpackage
module tor_rt import tor_pkg::*; #(parameter logic [1:0] CX = 0, CY = 0) (input logic clk, rst_n, input link_t in [5], output logic [1:0] cr_o [5], output link_t out [5], input logic [1:0] cr_i [5]);
  flit_t q [5][2][4]; logic [1:0] rp [5][2], wp [5][2]; logic [2:0] cnt [5][2]; logic [2:0] cred [5][2]; logic lock [5][2]; logic [3:0] own [5][2]; logic [2:0] rr [5];
  dir_e want [5][2]; logic wvc [5][2]; logic [9:0] req [5]; logic [9:0] gnt [5]; logic [4:0][1:0] pop;
  function automatic dir_e route(input flit_t f);
    logic [1:0] ex, ey; ex = f.dx - CX; ey = f.dy - CY;
    if (ex != 0) return ex <= 2 ? E : W;
    if (ey != 0) return ey <= 2 ? N : S;
    return L;
  endfunction
  function automatic logic [9:0] pick(input logic [9:0] r, input logic [2:0] p);
    logic [19:0] d; d = {r, r} >> {p, 1'b0}; d[9:0] = d[9:0] & (~d[9:0] + 1'b1);
    d = {10'b0, d[9:0]} << {p, 1'b0}; return d[9:0] | d[19:10];
  endfunction
  always_comb begin
    for (int i = 0; i < 5; i++) for (int v = 0; v < 2; v++) begin
      want[i][v] = route(q[i][v][rp[i][v]]);
      wvc[i][v] = (want[i][v] == E && CX == 3) || (want[i][v] == W && CX == 0) || (want[i][v] == N && CY == 3) || (want[i][v] == S && CY == 0) ? 1'b1 : (want[i][v] == L ? 1'b0 : v[0]);
    end
    pop = '0;
    for (int o = 0; o < 5; o++) begin
      req[o] = '0;
      for (int i = 0; i < 5; i++) for (int v = 0; v < 2; v++)
        if (cnt[i][v] != 0 && want[i][v] == dir_e'(o) && cred[o][wvc[i][v]] != 0)
          if (lock[o][wvc[i][v]] ? own[o][wvc[i][v]] == 4'(2 * i + v) : q[i][v][rp[i][v]].head) req[o][2 * i + v] = 1'b1;
      gnt[o] = pick(req[o], rr[o]);
      out[o] = '0;
      for (int k = 0; k < 10; k++) if (gnt[o][k]) begin out[o].v = 1; out[o].vc = wvc[k / 2][k % 2]; out[o].f |= q[k / 2][k % 2][rp[k / 2][k % 2]]; pop[k / 2][k % 2] = 1'b1; end
    end
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      foreach (rp[i, v]) begin rp[i][v] <= 0; wp[i][v] <= 0; cnt[i][v] <= 0; cred[i][v] <= 4; lock[i][v] <= 0; own[i][v] <= 0; end
      foreach (rr[i]) begin rr[i] <= 0; cr_o[i] <= 0; end
    end else for (int i = 0; i < 5; i++) begin
      cr_o[i] <= pop[i];
      if (|gnt[i]) rr[i] <= rr[i] == 4 ? 3'd0 : rr[i] + 3'd1;
      for (int v = 0; v < 2; v++) begin
        if (in[i].v && in[i].vc == v[0]) begin q[i][v][wp[i][v]] <= in[i].f; wp[i][v] <= wp[i][v] + 1'b1; end
        if (pop[i][v]) rp[i][v] <= rp[i][v] + 1'b1;
        cnt[i][v] <= cnt[i][v] + 3'(in[i].v && in[i].vc == v[0]) - 3'(pop[i][v]);
        cred[i][v] <= cred[i][v] + 3'(cr_i[i][v]) - 3'(out[i].v && out[i].vc == v[0]);
        if (out[i].v && out[i].vc == v[0]) begin lock[i][v] <= !out[i].f.tail; for (int k = 0; k < 10; k++) if (gnt[i][k]) own[i][v] <= 4'(k); end
      end
    end
endmodule
module a03 import tor_pkg::*; (input logic clk, rst_n, input link_t li [X][Y], output logic [1:0] lc [X][Y], output link_t lo [X][Y], input logic [1:0] lr [X][Y]);
  link_t ln [X][Y][5]; logic [1:0] cn [X][Y][5];
  for (genvar x = 0; x < X; x++) begin : gx for (genvar y = 0; y < Y; y++) begin : gy
    link_t i [5]; logic [1:0] c [5];
    assign i[L] = li[x][y], i[E] = ln[(x + 1) % X][y][W], i[W] = ln[(x + X - 1) % X][y][E], i[N] = ln[x][(y + 1) % Y][S], i[S] = ln[x][(y + Y - 1) % Y][N];
    assign c[L] = lr[x][y], c[E] = cn[(x + 1) % X][y][W], c[W] = cn[(x + X - 1) % X][y][E], c[N] = cn[x][(y + 1) % Y][S], c[S] = cn[x][(y + Y - 1) % Y][N];
    tor_rt #(.CX(x), .CY(y)) r (.clk, .rst_n, .in(i), .cr_o(cn[x][y]), .out(ln[x][y]), .cr_i(c));
    assign lo[x][y] = ln[x][y][L], lc[x][y] = cn[x][y][L];
  end end
endmodule
