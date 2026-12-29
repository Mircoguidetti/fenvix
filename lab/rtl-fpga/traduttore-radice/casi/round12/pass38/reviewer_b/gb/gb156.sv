package gb156_p;
 localparam int W = 17, N = 5, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [24:0] x); 
  if (x > $signed(25'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(25'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [9-1:0] l); {h, l} = x; endfunction
endpackage
module gb156 import gb156_p::*; (input clk, input rst, input [16:0] a, input signed [16:0] b, input [4:0][16:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [16:0] ox, oy, oz, oq, or_, oa, ou, output [16:0] ohl, output [1:0] om, output [41:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [9-1:0] l;
 always_comb begin x = 17'({3{17'd58475}} >> 5); y = ((17'd22349 & 17'd3733) << n);
  case (n[1:0]) 0: for (int k = N-1; k >= 0; k--) y = e[k] ? st.d[0] : y; 1, 2: y[n % W] = e[4]; default: y = w_t'(e); endcase
  x[2 +: 3] = 3'((-17'({3{(v[i] - b)}} >> 11)));
  y = v[i];
  for (int k = N-1; k >= 0; k--) x = e[k] ? (w_t'($signed(a) % $signed({1'b0, n[2:0], 1'b1})) / 17'(n | 1)) : x; end
 assign z = w_t'(e);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qy <= v[i];
  for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if (e[2]) break; end
  for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((m == E1)) break; end
  unique case (1'b1) e[0]: for (int k = N-1; k >= 0; k--) qy <= e[k] ? 17'(w_t'($signed(w_t'($signed(u[j]) >>> n[3:0])) % $signed({1'b0, n[2:0], 1'b1})) * (17'($countones(x)) / 17'(n | 1))) : qy; default: for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((e != 0)) break; end endcase end
 always_ff @(posedge clk) begin if ((^a)) arr[j % N] <= st.d[j[0]]; if (e[0]) arr[3][4] <= (e != 0); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (^(-17'({b, 17'd34567} >> n))); st.d[1] <= 17'($countones(17'(v[(int'(i) + 0) % N]))); if (n[2]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((!(17'(b * arr[i]) == (17'(n) - v[i])))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
