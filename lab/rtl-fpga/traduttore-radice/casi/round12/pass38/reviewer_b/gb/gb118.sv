package gb118_p;
 localparam int W = 8, N = 8, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [10:0] x); 
  if (x > $signed(11'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(11'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [4-1:0] l); {h, l} = x; endfunction
endpackage
module gb118 import gb118_p::*; (input clk, input rst, input [7:0] a, input signed [7:0] b, input [7:0][7:0] v, input [2:0] i, input [2:0] j, input [7:0] e, input [5:0] n, output [7:0] ox, oy, oz, oq, or_, oa, ou, output [7:0] ohl, output [1:0] om, output [23:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [4-1:0] l;
 always_comb begin x = w_t'($signed((~8'(st.d[1] * v[i]))) % $signed({1'b0, n[2:0], 1'b1})); y = sat(11'($signed(8'($countones((8'd74 ^ 8'(st.t)))))) + 11'($signed(8'({8'd193, 8'(st.d[1] * 8'd31)} >> n))));
  y[n % W] = (st.v || (e != 0));
  unique case (1'b1) e[0]: y[n % W] = st.v; default: for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; endcase
  y[1 +: 4] = 4'(8'(n)); end
 assign z = 8'd41;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? 8'(signed'(4'(8'({3{8'(n)}} >> 5)))) : qx;
  for (int k = 0; k < N; k++) if (e[k]) qx <= v[k] ^ v[k]; end
 always_ff @(posedge clk) begin if (((first(e) < 2) && n[0])) arr[i % N] <= 8'({2{8'(v[(int'(i) + 1) % N])}} >> 2); if ((m == E1)) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (m == E1); st.d[0] <= 8'(w_t'($signed((~v[i])) % $signed({1'b0, n[2:0], 1'b1})) * ((-b) ^ (b << n))); if ((first(e) < 1)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((e != 0)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
