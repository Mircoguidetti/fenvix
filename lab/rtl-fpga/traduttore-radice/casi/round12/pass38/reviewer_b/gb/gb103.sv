package gb103_p;
 localparam int W = 24, N = 8, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [31:0] x); 
  if (x > $signed(32'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(32'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [12-1:0] h, output logic [12-1:0] l); {h, l} = x; endfunction
endpackage
module gb103 import gb103_p::*; (input clk, input rst, input [23:0] a, input signed [23:0] b, input [7:0][23:0] v, input [2:0] i, input [2:0] j, input [7:0] e, input [5:0] n, output [23:0] ox, oy, oz, oq, or_, oa, ou, output [23:0] ohl, output [1:0] om, output [55:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [12-1:0] h; logic [12-1:0] l;
 always_comb begin x = w_t'($signed(v[i]) % $signed({1'b0, n[2:0], 1'b1})); y = (w_t'($signed((qy[j] & x)) >>> n[3:0]) << n);
  x = arr[j]; end
 assign z = sat(32'($signed(24'(24'(first(e)) * 24'(v[(int'(i) + 6) % N])))) + 32'($signed((-(24'd8351089 / 24'(n | 1))))));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 3) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin if ((e != 0)) begin qy[n % W] <= (i inside {3, [4:7]}); qy <= 24'd4401128; end else begin case (n[1:0]) 0: qy <= (~arr[j]); 1, 2: qx[n % W] <= (((m == E1) ? arr[i] : 24'({2{24'(first(e))}} >> 9)) < 24'(v >> (i * W))); default: for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; endcase end
  case (n[1:0]) 0: if (n[3]) begin qx[n % W] <= ($signed(24'(signed'(12'(24'(st.d[1] * 24'd8041357))))) > $signed(24'($countones((b + y))))); for (int k = N-1; k >= 0; k--) qx <= e[k] ? 24'(signed'(12'(((a << n) / 24'(n | 1))))) : qx; end else begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; end 1, 2: if ((i inside {2, [0:7]})) begin if ((m == E1)) begin qx <= w_t'($signed(24'((b << n) * w_t'(e))) >>> n[3:0]); qx <= w_t'($signed(24'($countones(24'(signed'(12'(u[j])))))) % $signed({1'b0, n[2:0], 1'b1})); end else begin qy[10 +: 5] <= 5'(24'(signed'(12'(24'(signed'(12'(24'(v[(int'(i) + 1) % N])))))))); end qy <= 24'(signed'(12'(24'(v[(int'(i) + 2) % N])))); end else begin case (n[1:0]) 0: qy <= 24'($countones(24'(v[(int'(i) + 5) % N]))); 1, 2: qy[1 +: 9] <= 9'(((-24'($countones(st.d[0]))) << n)); default: qx[14 +: 5] <= 5'(24'({3{(24'({24'd310806, a} >> n) / 24'(n | 1))}} >> 15)); endcase end default: qy <= 24'd8114603; endcase
  for (int k = N-1; k >= 0; k--) qy <= e[k] ? w_t'($signed(((st.d[1] << n) / 24'(n | 1))) % $signed({1'b0, n[2:0], 1'b1})) : qy;
  if ((m == E1)) begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? 24'($countones(b)) : qx; qx <= sat(32'($signed((~(-st.d[1])))) - 32'($signed(w_t'($signed((v[i] + x)) % $signed({1'b0, n[2:0], 1'b1}))))); end else begin qy[n % W] <= ((|24'(b * arr[j])) || (first(e) < 4)); end end
 always_ff @(posedge clk) begin if (($signed(st.d[0]) <= $signed((24'($countones(w_t'(e))) / 24'(n | 1))))) arr[i % N] <= ((!(e[4] || e[2])) ? (-24'(st.t)) : 24'($countones((v[i] + v[i])))); if (n[3]) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= ($signed(w_t'($signed((v[i] / 24'(n | 1))) % $signed({1'b0, n[2:0], 1'b1}))) < $signed(24'(v >> (i * W)))); st.d[1] <= st.d[0]; if ((m == E1)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((24'(first(e)) <= (24'(v[(int'(i) + 5) % N]) / 24'(n | 1)))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
