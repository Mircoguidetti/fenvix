package gb107_p;
 localparam int W = 33, N = 3, A = 2;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [40:0] x); 
  if (x > $signed(41'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(41'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [17-1:0] l); {h, l} = x; endfunction
endpackage
module gb107 import gb107_p::*; (input clk, input rst, input [32:0] a, input signed [32:0] b, input [2:0][32:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [32:0] ox, oy, oz, oq, or_, oa, ou, output [32:0] ohl, output [1:0] om, output [73:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [17-1:0] l;
 always_comb begin x = ((33'd911722239 == 33'({2{v[i]}} >> 18)) ? 33'($countones(b)) : w_t'($signed((v[i] / 33'(n | 1))) % $signed({1'b0, n[2:0], 1'b1}))); y = st.d[1];
  if (st.v) begin x = ((e != 0) ? 33'd983607789 : (v[i] - (v[i] + st.d[j[0]]))); x[6 +: 20] = 20'(33'((-33'(st.d[1] * qx)) * 33'(v[(int'(i) + 2) % N]))); end else begin if ((e != 0)) begin x[1 +: 29] = 29'((-33'(signed'(16'((b / 33'(n | 1))))))); unique case (1'b1) e[0]: y[2 +: 29] = 29'(a); default: x[1 +: 32] = 32'(33'(v[(int'(i) + 0) % N])); endcase end else begin unique case (1'b1) e[0]: x = ((33'(v[(int'(i) + 2) % N]) << n) + 33'(v >> (i * W))); default: y = ((33'(signed'(16'(qy[j]))) << n) << n); endcase end end
  for (int k = N-1; k >= 0; k--) x = e[k] ? (((b >> n[2:0]) >> n[2:0]) << n) : x; end
 assign z = w_t'($signed((-33'({3{33'd921267086}} >> 5))) >>> n[3:0]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: if (n[3]) begin qx <= w_t'($signed(sat(41'($signed(33'({33'd725298461, b} >> n))) - 41'($signed(33'(v[i] * a))))) % $signed({1'b0, n[2:0], 1'b1})); qx <= w_t'($signed(33'({33'd886465817, 33'(signed'(16'(b)))} >> n)) >>> n[3:0]); end else begin qx <= v[i]; end 1, 2: if ((m == E1)) begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; qx[n % W] <= (m == E1); end else begin qx <= (~((w_t'(e) & a) - w_t'($signed(b) >>> n[3:0]))); end default: qx <= w_t'($signed(33'(n)) % $signed({1'b0, n[2:0], 1'b1})); endcase end
 always_ff @(posedge clk) begin if ((i inside {1, [2:2]})) arr[i % N] <= 33'(signed'(16'((~33'd127039134)))); if ((!(|(-v[i])))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= n[1]; st.d[0] <= z; if (((e != 0) && ((e[0] && e[2]) || (e != 0)))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((m == E1)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
