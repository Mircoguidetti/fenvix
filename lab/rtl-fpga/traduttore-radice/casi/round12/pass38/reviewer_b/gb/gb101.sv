package gb101_p;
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
module gb101 import gb101_p::*; (input clk, input rst, input [8:0] a, input signed [8:0] b, input [5:0][8:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [8:0] ox, oy, oz, oq, or_, oa, ou, output [8:0] ohl, output [1:0] om, output [25:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [5-1:0] l;
 always_comb begin x = w_t'($signed(b) >>> n[3:0]); y = (9'((st.v ? v[i] : x) * (b - b)) + v[i]);
  for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k];
  y[n % W] = ((e != 0) && ((!n[1]) && (m == E1))); end
 assign z = (((st.d[j[0]] - b) / 9'(n | 1)) | v[i]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(17'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qx[0 +: 6] <= 6'((~w_t'($signed((~a)) % $signed({1'b0, n[2:0], 1'b1}))));
  if (e[3]) begin qy <= v[i]; qx[n % W] <= ((m == E1) || (m == E1)); end else begin for (int k = N-1; k >= 0; k--) qy <= e[k] ? 9'(first(e)) : qy; end
  for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if (n[5]) break; end
  for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (st.v) break; end end
 always_ff @(posedge clk) begin if (st.v) arr[i % N] <= 9'({(~9'(v >> (i * W))), w_t'($signed(w_t'($signed(st.d[1]) >>> n[3:0])) % $signed({1'b0, n[2:0], 1'b1}))} >> n); if (e[0]) arr[5][7] <= (m == E1); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[n[0]] <= 9'(v >> (i * W)); if ((!n[0])) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (n[2]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
