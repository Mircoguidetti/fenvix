package gb100_p;
 localparam int W = 24, N = 3, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [26:0] x); 
  if (x > $signed(27'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(27'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [12-1:0] h, output logic [12-1:0] l); {h, l} = x; endfunction
endpackage
module gb100 import gb100_p::*; (input clk, input rst, input [23:0] a, input signed [23:0] b, input [2:0][23:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [23:0] ox, oy, oz, oq, or_, oa, ou, output [23:0] ohl, output [1:0] om, output [55:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [12-1:0] h; logic [12-1:0] l;
 always_comb begin x = w_t'($signed((24'(v[(int'(i) + 1) % N]) << n)) % $signed({1'b0, n[2:0], 1'b1})); y = x;
  unique case (1'b1) e[0]: if ((24'({2{24'(n)}} >> 6) <= (~24'(signed'(12'(y)))))) begin case (n[1:0]) 0: y = 24'(st.t); 1, 2: x = 24'($countones((24'd5453943 << n))); default: x = a; endcase unique case (1'b1) e[0]: y[19 +: 5] = 5'(24'(v >> (i * W))); default: x = w_t'($signed(24'($countones(24'({3{w_t'(e)}} >> 16)))) % $signed({1'b0, n[2:0], 1'b1})); endcase end else begin unique case (1'b1) e[0]: y = (24'({2{st.d[0]}} >> 20) << n); default: y[13 +: 8] = 8'(24'({3{24'({(b - a), (24'd10964189 / 24'(n | 1))} >> n)}} >> 5)); endcase end default: y = w_t'($signed(w_t'($signed(arr[j]) % $signed({1'b0, n[2:0], 1'b1}))) % $signed({1'b0, n[2:0], 1'b1})); endcase end
 assign z = (24'(sat(27'($signed(24'd7263226)) - 27'($signed(v[i]))) * w_t'($signed(a) >>> n[3:0])) + w_t'($signed(st.d[j[0]]) % $signed({1'b0, n[2:0], 1'b1})));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 0) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: case (n[1:0]) 0: for (int k = N-1; k >= 0; k--) qy <= e[k] ? 24'(v >> (i * W)) : qy; 1, 2: qy <= 24'(st.t); default: qy[n % W] <= e[0]; endcase 1, 2: qx[1 +: 4] <= 4'(24'd7104334); default: unique case (1'b1) e[0]: qy <= v[i]; default: qy[n % W] <= e[2]; endcase endcase end
 always_ff @(posedge clk) begin if (((!(!n[5])) || (i inside {0, [2:2]}))) arr[j % N] <= (24'd7002171 >> n[2:0]); if (e[0]) arr[1][2] <= (|((u[j] - a) << n)); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= e[1]; st.d[1] <= a; if (((-24'(a * a)) == 24'((x + 24'(st.t)) * (v[i] + 24'(st.t))))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (st.v) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
