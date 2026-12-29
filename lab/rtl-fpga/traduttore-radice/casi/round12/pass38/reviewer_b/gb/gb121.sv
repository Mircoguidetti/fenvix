package gb121_p;
 localparam int W = 9, N = 2, A = 1;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [16:0] x); 
  if (x > $signed(17'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(17'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [5-1:0] l); {h, l} = x; endfunction
endpackage
module gb121 import gb121_p::*; (input clk, input rst, input [8:0] a, input signed [8:0] b, input [1:0][8:0] v, input [0:0] i, input [0:0] j, input [1:0] e, input [5:0] n, output [8:0] ox, oy, oz, oq, or_, oa, ou, output [8:0] ohl, output [1:0] om, output [25:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [5-1:0] l;
 always_comb begin x = 9'(signed'(4'(9'(n)))); y = (b >> n[2:0]);
  x[n % W] = e[1];
  for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k];
  y = (-st.d[0]);
  case (n[1:0]) 0: y = st.d[j[0]]; 1, 2: x = (w_t'($signed((~v[i])) >>> n[3:0]) ^ 9'($countones(9'($countones(a))))); default: for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (e[1]) break; end endcase end
 assign z = b;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 0) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qy[3 +: 4] <= 4'(9'({9'($countones(9'(signed'(4'(a))))), (-a)} >> n)); end
 always_ff @(posedge clk) begin if (n[1]) arr[i % N] <= 9'({u[j], 9'(st.t)} >> n); if ((st.v || (first(e) < 2))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= ($signed((9'($countones(v[i])) - 9'(signed'(4'(st.d[j[0]]))))) >= $signed((e[1] ? (9'(first(e)) >> n[2:0]) : 9'({b, 9'(first(e))} >> n)))); st.d[0] <= 9'(signed'(4'(((st.d[1] << n) << n)))); if (st.v) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((m == E1)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
