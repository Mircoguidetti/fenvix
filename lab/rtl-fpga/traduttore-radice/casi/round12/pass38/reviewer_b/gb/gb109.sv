package gb109_p;
 localparam int W = 9, N = 4, A = 2;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [11:0] x); 
  if (x > $signed(12'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(12'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [5-1:0] l); {h, l} = x; endfunction
endpackage
module gb109 import gb109_p::*; (input clk, input rst, input [8:0] a, input signed [8:0] b, input [3:0][8:0] v, input [1:0] i, input [1:0] j, input [3:0] e, input [5:0] n, output [8:0] ox, oy, oz, oq, or_, oa, ou, output [8:0] ohl, output [1:0] om, output [25:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [5-1:0] l;
 always_comb begin x = 9'(v >> (i * W)); y = ((9'({9'd80, st.d[1]} >> n) >= sat(12'($signed(v[i])) - 12'($signed(a[j])))) ? w_t'(e) : 9'(v[(int'(i) + 2) % N]));
  swap(x, y, (&9'd184)); end
 assign z = (w_t'($signed(9'd433) >>> n[3:0]) / 9'(n | 1));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: qy <= w_t'($signed(z) % $signed({1'b0, n[2:0], 1'b1})); 1, 2: for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((m == E1)) break; end default: qy <= w_t'($signed((~9'({u[j], x} >> n))) >>> n[3:0]); endcase
  qx[n % W] <= (st.v || (9'({2{v[i]}} >> 6) > 9'($countones(v[i]))));
  for (int k = 0; k < N; k++) if (e[k]) qx <= v[k] ^ v[k];
  unique case (1'b1) e[0]: for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((9'({u[j], 9'({9'(st.t), v[i]} >> n)} >> n) < v[i])) break; end default: for (int k = N-1; k >= 0; k--) qx <= e[k] ? b : qx; endcase end
 always_ff @(posedge clk) begin if ((9'({3{9'({b, z} >> n)}} >> 2) <= 9'($countones(9'd270)))) arr[j % N] <= w_t'($signed(sat(12'($signed(w_t'($signed(y) >>> n[3:0]))) + 12'($signed(9'(v[(int'(i) + 2) % N]))))) >>> n[3:0]);  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= n[3]; st.d[1] <= w_t'($signed(x) % $signed({1'b0, n[2:0], 1'b1})); if (n[5]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (e[3]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
