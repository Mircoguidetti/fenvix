package gb159_p;
 localparam int W = 8, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [15:0] x); 
  if (x > $signed(16'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(16'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [4-1:0] l); {h, l} = x; endfunction
endpackage
module gb159 import gb159_p::*; (input clk, input rst, input [7:0] a, input signed [7:0] b, input [4:0][7:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [7:0] ox, oy, oz, oq, or_, oa, ou, output [7:0] ohl, output [1:0] om, output [23:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [4-1:0] l;
 always_comb begin x = (sat(16'($signed(qx[j])) + 16'($signed(a))) + 8'({3{(a << n)}} >> 4)); y = (8'(signed'(4'(8'(v[i] * w_t'(e))))) >> n[2:0]);
  case (n[1:0]) 0: for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; 1, 2: x = (((i inside {1, [1:4]}) ? sat(16'($signed(b)) + 16'($signed(8'd142))) : (8'd9 - a)) & 8'(first(e))); default: for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if ((^v[i])) break; end endcase
  for (int k = N-1; k >= 0; k--) x = e[k] ? (8'({2{(8'(first(e)) / 8'(n | 1))}} >> 4) | a) : x; end
 assign z = qy;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(16'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qy[4 +: 3] <= 3'(8'(((~b) - 8'(v >> (i * W))) * v[i]));
  qy[n % W] <= (|(-y));
  unique case (1'b1) e[0]: qx <= (-w_t'($signed((w_t'(e) - y)) % $signed({1'b0, n[2:0], 1'b1}))); default: unique case (1'b1) e[0]: for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((e != 0)) break; end default: for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((^(8'({3{y}} >> 0) & b))) break; end endcase endcase end
 always_ff @(posedge clk) begin if ((m == E1)) arr[j % N] <= (b << n); if (st.v) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= n[3]; st.d[0] <= (~b); if ((e != 0)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((e != 0)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
