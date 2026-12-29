package gb145_p;
 localparam int W = 32, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [31:0] x); 
  if (x > $signed(32'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(32'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [16-1:0] l); {h, l} = x; endfunction
endpackage
module gb145 import gb145_p::*; (input clk, input rst, input [31:0] a, input signed [31:0] b, input [4:0][31:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [31:0] ox, oy, oz, oq, or_, oa, ou, output [31:0] ohl, output [1:0] om, output [71:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [16-1:0] l;
 always_comb begin x = a; y = (32'(v[(int'(i) + 3) % N]) / 32'(n | 1));
  if (e[4]) begin if (e[4]) begin if (((w_t'(e) << n) < sat(32'($signed((e[1] ? a : 32'd439644636))) + 32'($signed(w_t'($signed(32'(first(e))) >>> n[3:0])))))) begin y[6 +: 22] = 22'((~((a / 32'(n | 1)) << n))); y = 32'(((v[i] + b) >> n[2:0]) * 32'({3{32'({32'd94539198, qx} >> n)}} >> 25)); end else begin x = (sat(32'($signed((arr[i] >> n[2:0]))) - 32'($signed(sat(32'($signed(qx)) + 32'($signed(32'(n))))))) + ((e != 0) ? 32'(signed'(16'(v[i]))) : 32'(signed'(16'(v[i]))))); end for (int k = N-1; k >= 0; k--) x = e[k] ? ((b + 32'($countones(st.d[1]))) >> n[2:0]) : x; end else begin x = (~qx); end x = sat(32'($signed(arr[i])) + 32'($signed(32'({3{(b + x)}} >> 26)))); end else begin y = 32'(n); end end
 assign z = 32'(a * 32'(v >> (i * W)));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (st.v) break; end
  for (int k = N-1; k >= 0; k--) qy <= e[k] ? 32'(signed'(16'(v[i]))) : qy;
  if ((!($signed(32'($countones(b))) >= $signed((a << n))))) begin if ((m == E1)) begin for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((e != 0)) break; end qx[n % W] <= (a <= 32'(v >> (i * W))); end else begin qy[24 +: 4] <= 4'((((e != 0) ? 32'(v[(int'(i) + 1) % N]) : ((e != 0) ? v[i] : w_t'(e))) << n)); end for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (st.v) break; end end else begin qx <= (32'(signed'(16'((st.d[j[0]] >> n[2:0])))) + 32'({2{32'(v[(int'(i) + 4) % N])}} >> 2)); end
  for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((&u[j])) break; end end
 always_ff @(posedge clk) begin if (($signed(b) >= $signed(w_t'($signed(32'({a, a} >> n)) % $signed({1'b0, n[2:0], 1'b1}))))) arr[j % N] <= sat(32'($signed(b)) + 32'($signed((32'd160263347 - (b - arr[i]))))); if (e[0]) arr[1][30] <= e[0]; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (|32'(st.t)); st.d[0] <= 32'(v[(int'(i) + 4) % N]); if ((m == E1)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (n[1]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
