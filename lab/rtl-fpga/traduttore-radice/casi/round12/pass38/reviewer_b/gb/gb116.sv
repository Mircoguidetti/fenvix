package gb116_p;
 localparam int W = 33, N = 8, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [40:0] x); 
  if (x > $signed(41'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(41'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [17-1:0] l); {h, l} = x; endfunction
endpackage
module gb116 import gb116_p::*; (input clk, input rst, input [32:0] a, input signed [32:0] b, input [7:0][32:0] v, input [2:0] i, input [2:0] j, input [7:0] e, input [5:0] n, output [32:0] ox, oy, oz, oq, or_, oa, ou, output [32:0] ohl, output [1:0] om, output [73:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [17-1:0] l;
 always_comb begin x = a; y = ((!(e != 0)) ? ((33'd909850648 >> n[2:0]) - 33'({a, x} >> n)) : (33'({3{x}} >> 6) | w_t'($signed(b) >>> n[3:0])));
  for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k];
  for (int k = N-1; k >= 0; k--) x = e[k] ? 33'({(33'(v >> (i * W)) << n), (w_t'($signed(qx) % $signed({1'b0, n[2:0], 1'b1})) - (a << n))} >> n) : x; end
 assign z = a;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(41'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qy[n % W] <= ($signed(33'((v[i] + st.d[j[0]]) * w_t'(e))) < $signed((33'(v[(int'(i) + 6) % N]) / 33'(n | 1)))); end
 always_ff @(posedge clk) begin if ((st.v && (b > (z & x)))) arr[i % N] <= (sat(41'($signed(w_t'($signed(a) >>> n[3:0]))) + 41'($signed((st.v ? 33'd1058501784 : arr[j])))) - 33'(v >> (i * W))); if (((&33'({2{b}} >> 19)) || (i inside {5, [1:7]}))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (!(33'(33'd585604837 * st.d[1]) > w_t'($signed(v[i]) >>> n[3:0]))); st.d[1] <= v[i]; if (st.v) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((&b)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
