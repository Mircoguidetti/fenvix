package gb124_p;
 localparam int W = 32, N = 4, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [31:0] x); 
  if (x > $signed(32'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(32'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [16-1:0] l); {h, l} = x; endfunction
endpackage
module gb124 import gb124_p::*; (input clk, input rst, input [31:0] a, input signed [31:0] b, input [3:0][31:0] v, input [1:0] i, input [1:0] j, input [3:0] e, input [5:0] n, output [31:0] ox, oy, oz, oq, or_, oa, ou, output [31:0] ohl, output [1:0] om, output [71:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [16-1:0] l;
 always_comb begin x = b; y = (32'(first(e)) | (a >> n[2:0]));
  x = st.d[1];
  x[6 +: 13] = 13'(32'({3{32'(v >> (i * W))}} >> 18));
  y = w_t'($signed(sat(32'($signed(32'($countones(32'(st.t))))) - 32'($signed(32'({32'd1029094922, st.d[1]} >> n))))) % $signed({1'b0, n[2:0], 1'b1}));
  x = 32'(v[(int'(i) + 3) % N]); end
 assign z = w_t'($signed(32'(v[(int'(i) + 0) % N])) >>> n[3:0]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 3) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qx <= v[i];
  for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (e[1]) break; end
  for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((first(e) < 4)) break; end
  qy[n % W] <= (|v[i]); end
 always_ff @(posedge clk) begin if ((|32'(signed'(16'(32'(signed'(16'(32'(st.t))))))))) arr[j % N] <= (((b / 32'(n | 1)) << n) + (a + (-v[i]))); if (e[0]) arr[2][30] <= (n[3] || ($signed(v[i]) < $signed((x - a)))); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= e[0]; st.d[0] <= 32'(v[(int'(i) + 0) % N]); if ((&v[i])) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((e != 0)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
