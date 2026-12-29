package gb148_p;
 localparam int W = 4, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [11:0] x); 
  if (x > $signed(12'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(12'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb148 import gb148_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [4:0][3:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = (~4'((a - b) * (e[2] ? qy[j] : 4'(n)))); y = a;
  y = a;
  unique case (1'b1) e[0]: for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if ((((4'(first(e)) >> n[2:0]) + 4'(signed'(2'(4'(first(e)))))) != 4'd12)) break; end default: for (int k = 0; k < N; k++) begin if (v[k] == y) continue; y[k % W] = e[k]; if ((i inside {2, [0:4]})) break; end endcase
  for (int k = N-1; k >= 0; k--) y = e[k] ? (b + 4'(signed'(2'((4'(n) / 4'(n | 1)))))) : y; end
 assign z = (w_t'($signed((-b)) >>> n[3:0]) - ((qy - y) << n));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(12'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin unique case (1'b1) e[0]: for (int k = 0; k < N; k++) if (e[k]) qx <= v[k] ^ v[k]; default: for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((e != 0)) break; end endcase end
 always_ff @(posedge clk) begin if ((((!n[2]) || (i inside {1, [0:4]})) || e[2])) arr[j % N] <= ((i inside {0, [3:4]}) ? w_t'($signed(4'($countones(a))) % $signed({1'b0, n[2:0], 1'b1})) : (4'(b * v[i]) / 4'(n | 1))); if ((!(first(e) < 2))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= e[4]; st.d[0] <= (((4'd8 / 4'(n | 1)) & arr[i]) / 4'(n | 1)); if (n[1]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((((^4'd2) || st.v) && ((st.v && e[4]) && (i inside {2, [2:4]})))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
