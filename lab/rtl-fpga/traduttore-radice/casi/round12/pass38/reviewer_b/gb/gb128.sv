package gb128_p;
 localparam int W = 17, N = 3, A = 2;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [24:0] x); 
  if (x > $signed(25'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(25'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [9-1:0] l); {h, l} = x; endfunction
endpackage
module gb128 import gb128_p::*; (input clk, input rst, input [16:0] a, input signed [16:0] b, input [2:0][16:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [16:0] ox, oy, oz, oq, or_, oa, ou, output [16:0] ohl, output [1:0] om, output [41:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [9-1:0] l;
 always_comb begin x = 17'd126667; y = 17'(v >> (i * W));
  x = a;
  y = 17'(first(e));
  for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; end
 assign z = sat(25'($signed((~(w_t'(e) >> n[2:0])))) - 25'($signed(a[j])));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = N-1; k >= 0; k--) qy <= e[k] ? (w_t'($signed(17'({3{v[i]}} >> 13)) >>> n[3:0]) - (b | 17'(v[(int'(i) + 0) % N]))) : qy; end
 always_ff @(posedge clk) begin if ((!e[1])) arr[j % N] <= sat(25'($signed(((st.d[j[0]] ^ y) - (y + 17'(st.t))))) - 25'($signed(17'({2{17'({v[i], a} >> n)}} >> 9))));  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (i inside {0, [1:2]}); st.d[0] <= a; if ((m == E1)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((!(m == E1))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
