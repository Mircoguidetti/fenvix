package gb143_p;
 localparam int W = 4, N = 3, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [3:0] x); 
  if (x > $signed(4'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(4'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb143 import gb143_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [2:0][3:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = 4'd7; y = 4'd4;
  y = 4'($countones(((e[2] || n[2]) ? w_t'($signed(b) >>> n[3:0]) : (v[i] >> n[2:0]))));
  for (int k = N-1; k >= 0; k--) y = e[k] ? w_t'($signed(qx[j]) % $signed({1'b0, n[2:0], 1'b1})) : y;
  x[0 +: 3] = 3'(sat(4'($signed(((e != 0) ? 4'({qy, v[i]} >> n) : (4'(first(e)) - v[i])))) + 4'($signed(4'(v >> (i * W))))));
  x = 4'd14; end
 assign z = w_t'($signed(w_t'(e)) >>> n[3:0]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(4'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k]; end
 always_ff @(posedge clk) begin if (e[2]) arr[j % N] <= 4'(v >> (i * W));  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (m == E1); st.d[1] <= (e[2] ? 4'(v[(int'(i) + 0) % N]) : (-(b - x))); if (n[2]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (st.v) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
