package gb117_p;
 localparam int W = 8, N = 3, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [7:0] x); 
  if (x > $signed(8'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(8'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [4-1:0] l); {h, l} = x; endfunction
endpackage
module gb117 import gb117_p::*; (input clk, input rst, input [7:0] a, input signed [7:0] b, input [2:0][7:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [7:0] ox, oy, oz, oq, or_, oa, ou, output [7:0] ohl, output [1:0] om, output [23:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [4-1:0] l;
 always_comb begin x = (8'(first(e)) << n); y = 8'({((~arr[j]) & 8'd191), (v[i] >> n[2:0])} >> n);
  case (n[1:0]) 0: y = 8'(signed'(4'(8'(n)))); 1, 2: for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; default: case (n[1:0]) 0: y = arr[i]; 1, 2: x = b; default: y[3 +: 3] = 3'(8'(signed'(4'(((v[i] | 8'd169) - (8'(n) + v[i])))))); endcase endcase
  if ((|(a | w_t'($signed(st.d[1]) >>> n[3:0])))) begin unique case (1'b1) e[0]: swap(x, y, e[1]); default: for (int k = 0; k < N; k++) begin if (v[k] == y) continue; y[k % W] = e[k]; if ((m == E1)) break; end endcase for (int k = N-1; k >= 0; k--) y = e[k] ? sat(8'($signed(8'(v >> (i * W)))) - 8'($signed(a))) : y; end else begin y = qx[j]; end
  y = 8'(signed'(4'(((a ^ b) - (8'd230 - b)))));
  swap(x, y, st.v); end
 assign z = 8'($countones(w_t'($signed(w_t'($signed(8'd188) % $signed({1'b0, n[2:0], 1'b1}))) % $signed({1'b0, n[2:0], 1'b1}))));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(8'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qy[1 +: 5] <= 5'(8'(v[(int'(i) + 0) % N]));
  if ((first(e) < 3)) begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? st.d[0] : qx; unique case (1'b1) e[0]: for (int k = N-1; k >= 0; k--) qy <= e[k] ? 8'($countones((a - (~8'd179)))) : qy; default: for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; endcase end else begin for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (st.v) break; end end
  qy[0 +: 6] <= 6'((8'({8'd22, u[j]} >> n) >> n[2:0])); end
 always_ff @(posedge clk) begin if (n[3]) arr[j % N] <= (((^8'(st.t)) && (!n[1])) ? (8'(v[(int'(i) + 0) % N]) + 8'(v >> (i * W))) : (~8'({a, v[i]} >> n))); if ((^8'(v[(int'(i) + 1) % N]))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (&8'(v[(int'(i) + 2) % N])); st.d[n[0]] <= (st.v ? w_t'($signed(8'($countones(a))) >>> n[3:0]) : a); if (($signed(((&st.d[0]) ? b : ((e != 0) ? 8'd176 : v[i]))) < $signed((-8'($countones(8'd13)))))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((i inside {1, [0:2]})) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
