package gb147_p;
 localparam int W = 8, N = 6, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [10:0] x); 
  if (x > $signed(11'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(11'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [4-1:0] l); {h, l} = x; endfunction
endpackage
module gb147 import gb147_p::*; (input clk, input rst, input [7:0] a, input signed [7:0] b, input [5:0][7:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [7:0] ox, oy, oz, oq, or_, oa, ou, output [7:0] ohl, output [1:0] om, output [23:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [4-1:0] l;
 always_comb begin x = 8'($countones(w_t'($signed(w_t'(e)) >>> n[3:0]))); y = w_t'($signed((~v[i])) >>> n[3:0]);
  swap(x, y, (e != 0));
  unique case (1'b1) e[0]: x = 8'(8'(v[(int'(i) + 1) % N]) * st.d[1]); default: y = (8'({3{(st.v ? 8'd44 : b)}} >> 6) - w_t'($signed(a[j]) % $signed({1'b0, n[2:0], 1'b1}))); endcase
  y = 8'($countones(8'(v[i] * 8'({arr[i], v[i]} >> n)))); end
 assign z = (8'(v[(int'(i) + 1) % N]) + arr[j]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(11'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k];
  qy <= b;
  qy[n % W] <= st.v;
  if ((z == u[j])) begin for (int k = N-1; k >= 0; k--) qy <= e[k] ? 8'(v[(int'(i) + 1) % N]) : qy; for (int k = N-1; k >= 0; k--) qy <= e[k] ? 8'({3{w_t'($signed(8'(8'(st.t) * arr[j])) % $signed({1'b0, n[2:0], 1'b1}))}} >> 1) : qy; end else begin qx <= w_t'(e); end end
 always_ff @(posedge clk) begin if ((&((st.d[1] + arr[j]) << n))) arr[j % N] <= b; if (e[0]) arr[3][7] <= (e != 0); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (^sat(11'($signed(8'(signed'(4'(u[j]))))) - 11'($signed(w_t'($signed(u[j]) >>> n[3:0]))))); st.d[n[0]] <= ((sat(11'($signed(st.d[0])) + 11'($signed(v[i]))) / 8'(n | 1)) << n); if ((!st.v)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (e[5]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
