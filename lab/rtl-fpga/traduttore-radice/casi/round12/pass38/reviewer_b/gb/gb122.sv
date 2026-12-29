package gb122_p;
 localparam int W = 9, N = 6, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [16:0] x); 
  if (x > $signed(17'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(17'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [5-1:0] l); {h, l} = x; endfunction
endpackage
module gb122 import gb122_p::*; (input clk, input rst, input [8:0] a, input signed [8:0] b, input [5:0][8:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [8:0] ox, oy, oz, oq, or_, oa, ou, output [8:0] ohl, output [1:0] om, output [25:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [5-1:0] l;
 always_comb begin x = v[i]; y = (9'(v[(int'(i) + 4) % N]) / 9'(n | 1));
  swap(x, y, (i inside {3, [3:5]}));
  y = (9'({3{v[i]}} >> 6) - (-arr[i]));
  for (int k = N-1; k >= 0; k--) x = e[k] ? sat(17'($signed(9'($countones((n[2] ? 9'd40 : 9'd322))))) - 17'($signed((9'd376 >> n[2:0])))) : x;
  for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; end
 assign z = a;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(17'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? a : qx;
  unique case (1'b1) e[0]: for (int k = N-1; k >= 0; k--) qy <= e[k] ? w_t'($signed(st.d[j[0]]) >>> n[3:0]) : qy; default: if ((e != 0)) begin qy <= 9'(signed'(4'((-(-a))))); qy[n % W] <= (m == E1); end else begin qy <= ((-w_t'($signed(9'd244) % $signed({1'b0, n[2:0], 1'b1}))) - ((-9'd248) << n)); end endcase
  qx[5 +: 3] <= 3'(((~(arr[j] & st.d[0])) << n));
  qy <= arr[i]; end
 always_ff @(posedge clk) begin if ((^(-(9'(n) >> n[2:0])))) arr[i % N] <= (n[3] ? 9'(n) : arr[i]); if (e[0]) arr[4][1] <= ($signed(y) < $signed((w_t'($signed(9'(first(e))) >>> n[3:0]) / 9'(n | 1)))); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[n[0]] <= a; if (e[5]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((i inside {2, [0:5]})) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
