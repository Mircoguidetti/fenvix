package gb113_p;
 localparam int W = 12, N = 2, A = 1;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [11:0] x); 
  if (x > $signed(12'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(12'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [6-1:0] h, output logic [6-1:0] l); {h, l} = x; endfunction
endpackage
module gb113 import gb113_p::*; (input clk, input rst, input [11:0] a, input signed [11:0] b, input [1:0][11:0] v, input [0:0] i, input [0:0] j, input [1:0] e, input [5:0] n, output [11:0] ox, oy, oz, oq, or_, oa, ou, output [11:0] ohl, output [1:0] om, output [31:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [6-1:0] h; logic [6-1:0] l;
 always_comb begin x = 12'(v >> (i * W)); y = v[i];
  for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k];
  if ((e != 0)) begin for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; if ((i inside {1, [0:1]})) begin for (int k = N-1; k >= 0; k--) x = e[k] ? 12'($countones((12'(signed'(6'(arr[j]))) - w_t'($signed(b) >>> n[3:0])))) : x; if ((m == E1)) begin x = qy[j]; x = w_t'($signed(12'(st.t)) >>> n[3:0]); end else begin x = 12'd235; end end else begin y = (-v[i]); end end else begin for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if ((i inside {0, [0:1]})) break; end end
  for (int k = N-1; k >= 0; k--) y = e[k] ? 12'd416 : y; end
 assign z = arr[j];
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 0) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qx[0 +: 11] <= 11'((-(12'($countones(v[i])) - (~b))));
  qx[n % W] <= (m == E1);
  qx <= 12'({2{(n[5] ? 12'($countones(b)) : 12'(v[i] * v[i]))}} >> 3);
  qx[n % W] <= e[1]; end
 always_ff @(posedge clk) begin if ((e != 0)) arr[j % N] <= (12'({w_t'(e), z} >> n) >> n[2:0]); if (n[2]) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[0] <= 12'($countones(st.d[1])); if ((!(e != 0))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((!n[2])) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
