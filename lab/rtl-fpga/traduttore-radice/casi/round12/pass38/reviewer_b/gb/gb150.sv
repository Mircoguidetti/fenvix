package gb150_p;
 localparam int W = 17, N = 4, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [16:0] x); 
  if (x > $signed(17'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(17'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [9-1:0] l); {h, l} = x; endfunction
endpackage
module gb150 import gb150_p::*; (input clk, input rst, input [16:0] a, input signed [16:0] b, input [3:0][16:0] v, input [1:0] i, input [1:0] j, input [3:0] e, input [5:0] n, output [16:0] ox, oy, oz, oq, or_, oa, ou, output [16:0] ohl, output [1:0] om, output [41:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [9-1:0] l;
 always_comb begin x = 17'((-(st.v ? b : qx)) * 17'(v[(int'(i) + 2) % N])); y = 17'({3{b}} >> 4);
  unique case (1'b1) e[0]: for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; default: x = b; endcase end
 assign z = 17'({qx, w_t'($signed(17'($countones(17'(first(e))))) % $signed({1'b0, n[2:0], 1'b1}))} >> n);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 0) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qx[7 +: 10] <= 10'(u[j]);
  if (e[2]) begin qy <= 17'({2{v[i]}} >> 3); for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((^w_t'(e))) break; end end else begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; end end
 always_ff @(posedge clk) begin if (st.v) arr[i % N] <= (~17'({3{17'(first(e))}} >> 4));  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (17'({(st.d[j[0]] / 17'(n | 1)), (~b)} >> n) != 17'($countones(w_t'($signed(b) % $signed({1'b0, n[2:0], 1'b1}))))); st.d[1] <= a; if (st.v) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((e[3] || ($signed(17'(a * 17'(first(e)))) < $signed((~y))))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
