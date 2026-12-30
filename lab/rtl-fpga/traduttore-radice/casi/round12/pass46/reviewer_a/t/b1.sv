package np; typedef struct packed {logic [2:0] x, y; logic last; logic [63:0] d;} fl_t; typedef enum logic [2:0] {L, N, S, E, W} po_e; endpackage
module rt import np::*; #(parameter X = 0, Y = 0, D = 4)(input clk, rst_n, input [4:0] iv, input fl_t [4:0] id, output logic [4:0] ir, output logic [4:0] ov, output fl_t [4:0] od, input [4:0] orr);
 fl_t m [5][D]; logic [4:0][$clog2(D)-1:0] rp, wp; logic [4:0][$clog2(D):0] ct; logic [4:0][2:0] ds, lk, rr; logic [4:0] lv, pop; logic [4:0][4:0] rq, gr;
 function automatic logic [2:0] route(fl_t f); if (f.x > X) return E; if (f.x < X) return W; if (f.y > Y) return S; if (f.y < Y) return N; return L; endfunction
 always_comb begin rq = '0; gr = '0; pop = '0; ov = '0; od = '0; for (int i = 0; i < 5; i++) begin ir[i] = ct[i] < D; ds[i] = route(m[i][rp[i]]); if (ct[i] != 0) rq[ds[i]][i] = 1; end
  for (int o = 0; o < 5; o++) begin if (lv[o]) gr[o][lk[o]] = rq[o][lk[o]]; else for (int k = 0; k < 5; k++) begin automatic int j = (rr[o] + k) % 5; if (rq[o][j]) begin gr[o][j] = 1; break; end end
   for (int i = 0; i < 5; i++) if (gr[o][i]) begin ov[o] = 1; od[o] = m[i][rp[i]]; pop[i] = pop[i] | orr[o]; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rp <= '0; wp <= '0; ct <= '0; lk <= '0; lv <= '0; rr <= '0; end else begin
  for (int i = 0; i < 5; i++) begin if (iv[i] & ir[i]) wp[i] <= wp[i] + 1; if (pop[i]) rp[i] <= rp[i] + 1; ct[i] <= ct[i] + (iv[i] & ir[i]) - pop[i]; end
  for (int o = 0; o < 5; o++) for (int i = 0; i < 5; i++) if (gr[o][i] & orr[o]) begin lv[o] <= !od[o].last; lk[o] <= i; rr[o] <= (i + 1) % 5; end end
 always_ff @(posedge clk) for (int i = 0; i < 5; i++) if (iv[i] & ir[i]) m[i][wp[i]] <= id[i];
endmodule
module b1 import np::*; #(parameter A = 4)(input clk, rst_n, input [A*A-1:0] iv, input fl_t [A*A-1:0] id, output [A*A-1:0] ir, ov, output fl_t [A*A-1:0] od, input [A*A-1:0] orr);
 wire [4:0] v [A*A], r [A*A], tv [A*A], tr [A*A]; fl_t [4:0] d [A*A], td [A*A];
 for (genvar y = 0; y < A; y++) for (genvar x = 0; x < A; x++) begin : g localparam I = y * A + x; rt #(x, y) u(clk, rst_n, tv[I], td[I], tr[I], v[I], d[I], r[I]);
  assign tv[I][0] = iv[I], td[I][0] = id[I], ir[I] = tr[I][0], ov[I] = v[I][0], od[I] = d[I][0], r[I][0] = orr[I];
  if (y > 0) assign tv[I][1] = v[I-A][2], td[I][1] = d[I-A][2], r[I-A][2] = tr[I][1]; else assign tv[I][1] = 0, td[I][1] = '0, r[I][1] = 0;
  if (y < A-1) assign tv[I][2] = v[I+A][1], td[I][2] = d[I+A][1], r[I+A][1] = tr[I][2]; else assign tv[I][2] = 0, td[I][2] = '0, r[I][2] = 0;
  if (x < A-1) assign tv[I][3] = v[I+1][4], td[I][3] = d[I+1][4], r[I+1][4] = tr[I][3]; else assign tv[I][3] = 0, td[I][3] = '0, r[I][3] = 0;
  if (x > 0) assign tv[I][4] = v[I-1][3], td[I][4] = d[I-1][3], r[I-1][3] = tr[I][4]; else assign tv[I][4] = 0, td[I][4] = '0, r[I][4] = 0; end
endmodule
