package gb158_p;
 localparam int W = 9, N = 8, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [8:0] x); 
  if (x > $signed(9'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(9'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [5-1:0] l); {h, l} = x; endfunction
endpackage
module gb158 import gb158_p::*; (input clk, input rst, input [8:0] a, input signed [8:0] b, input [7:0][8:0] v, input [2:0] i, input [2:0] j, input [7:0] e, input [5:0] n, output [8:0] ox, oy, oz, oq, or_, oa, ou, output [8:0] ohl, output [1:0] om, output [25:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [5-1:0] l;
 always_comb begin x = (9'({9'({3{qy[j]}} >> 7), 9'(signed'(4'(a)))} >> n) >> n[2:0]); y = 9'(b * b);
  x = 9'(signed'(4'(b)));
  x[1 +: 7] = 7'(9'(v >> (i * W)));
  x = w_t'($signed(9'd106) % $signed({1'b0, n[2:0], 1'b1})); end
 assign z = sat(9'($signed(9'((v[i] ^ w_t'(e)) * (v[i] + v[i])))) - 9'($signed(sat(9'($signed(w_t'($signed(9'(n)) % $signed({1'b0, n[2:0], 1'b1})))) - 9'($signed((9'(st.t) >> n[2:0])))))));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(9'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: qy <= 9'd65; 1, 2: qy[6 +: 3] <= 3'(9'd268); default: qy[n % W] <= (i inside {6, [6:7]}); endcase end
 always_ff @(posedge clk) begin if ((i inside {0, [0:7]})) arr[i % N] <= b; if (n[5]) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (!(e != 0)); st.d[n[0]] <= 9'($countones(((y << n) << n))); if ((!(m == E1))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (e[4]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
