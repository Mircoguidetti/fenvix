package gb105_p;
 localparam int W = 16, N = 6, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [23:0] x); 
  if (x > $signed(24'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(24'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [8-1:0] l); {h, l} = x; endfunction
endpackage
module gb105 import gb105_p::*; (input clk, input rst, input [15:0] a, input signed [15:0] b, input [5:0][15:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [15:0] ox, oy, oz, oq, or_, oa, ou, output [15:0] ohl, output [1:0] om, output [39:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [8-1:0] l;
 always_comb begin x = a; y = 16'(w_t'(e) * 16'(n));
  y = 16'($countones((w_t'($signed(arr[j]) >>> n[3:0]) << n)));
  y = sat(24'($signed((b - (qy[j] & v[i])))) + 24'($signed(16'(v[(int'(i) + 3) % N]))));
  for (int k = N-1; k >= 0; k--) y = e[k] ? 16'($countones(sat(24'($signed((16'd37829 << n))) + 24'($signed(16'({st.d[0], v[i]} >> n)))))) : y; end
 assign z = 16'({16'd14473, 16'(v >> (i * W))} >> n);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 2) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qx[6 +: 10] <= 10'(w_t'(e));
  qy[n % W] <= (!(^16'(st.t))); end
 always_ff @(posedge clk) begin if (st.v) arr[i % N] <= (~16'({16'(v[i] * 16'(n)), 16'(signed'(8'(v[i])))} >> n)); if (e[0]) arr[3][9] <= st.v; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (!n[3]); st.d[n[0]] <= (v[i] & 16'({2{16'(b * b)}} >> 3)); if (($signed(16'(n)) <= $signed((st.d[j[0]] - (u[j] / 16'(n | 1)))))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((i inside {3, [0:5]})) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
