package gb126_p;
 localparam int W = 4, N = 6, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [11:0] x); 
  if (x > $signed(12'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(12'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb126 import gb126_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [5:0][3:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = (4'(signed'(2'(4'(first(e))))) + ((e != 0) ? 4'(n) : 4'(signed'(2'(qy))))); y = 4'd11;
  case (n[1:0]) 0: y[n % W] = (!(!(i inside {0, [5:5]}))); 1, 2: y = 4'(n); default: unique case (1'b1) e[0]: case (n[1:0]) 0: y = b; 1, 2: y = qy[j]; default: x = 4'(signed'(2'(st.d[1]))); endcase default: case (n[1:0]) 0: x = 4'(first(e)); 1, 2: y = ((4'(v[(int'(i) + 4) % N]) >> n[2:0]) >> n[2:0]); default: x = (~(-w_t'($signed(a) % $signed({1'b0, n[2:0], 1'b1})))); endcase endcase endcase end
 assign z = 4'(v[(int'(i) + 1) % N]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qy[n % W] <= (((-a) == v[i]) || n[0]); end
 always_ff @(posedge clk) begin if ((first(e) < 3)) arr[j % N] <= w_t'($signed(u[j]) % $signed({1'b0, n[2:0], 1'b1})); if (e[0]) arr[1][3] <= (((^u[j]) && ($signed(4'(first(e))) < $signed(z))) || (first(e) < 5)); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[n[0]] <= sat(12'($signed((4'({v[i], w_t'(e)} >> n) << n))) - 12'($signed((-w_t'($signed(a) % $signed({1'b0, n[2:0], 1'b1})))))); if ((a == 4'(st.t))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (st.v) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
