package gb102_p;
 localparam int W = 33, N = 3, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [35:0] x); 
  if (x > $signed(36'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(36'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [17-1:0] l); {h, l} = x; endfunction
endpackage
module gb102 import gb102_p::*; (input clk, input rst, input [32:0] a, input signed [32:0] b, input [2:0][32:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [32:0] ox, oy, oz, oq, or_, oa, ou, output [32:0] ohl, output [1:0] om, output [73:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [17-1:0] l;
 always_comb begin x = 33'(v >> (i * W)); y = (33'(33'($countones(arr[i])) * 33'({a, 33'(n)} >> n)) << n);
  for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (st.v) break; end
  y = sat(36'($signed((w_t'($signed(33'd312141154) % $signed({1'b0, n[2:0], 1'b1})) + ((e != 0) ? 33'(first(e)) : 33'(st.t))))) + 36'($signed(33'($countones(v[i]))))); end
 assign z = w_t'($signed(qy[j]) % $signed({1'b0, n[2:0], 1'b1}));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(36'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qx[n % W] <= ($signed(st.d[1]) > $signed(33'(signed'(16'(33'(y * 33'd946145967))))));
  unique case (1'b1) e[0]: if ((m == E1)) begin for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((m == E1)) break; end for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (((e != 0) && (^33'(v >> (i * W))))) break; end end else begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? 33'(v >> (i * W)) : qx; end default: if ((st.v || n[2])) begin qy <= 33'(v[(int'(i) + 1) % N]); case (n[1:0]) 0: qy <= w_t'($signed(u[j]) >>> n[3:0]); 1, 2: qx <= sat(36'($signed((33'd306936352 >> n[2:0]))) - 36'($signed(33'(v >> (i * W))))); default: qx <= v[i]; endcase end else begin qy[4 +: 18] <= 18'(x); end endcase end
 always_ff @(posedge clk) begin if (n[0]) arr[j % N] <= (((33'(first(e)) - arr[j]) & (b >> n[2:0])) - (33'(u[j] * 33'(n)) / 33'(n | 1))); if ((!(&33'(signed'(16'(33'(n))))))) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= st.v; st.d[0] <= (-w_t'($signed((33'(first(e)) << n)) % $signed({1'b0, n[2:0], 1'b1}))); if (n[0]) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((((b >> n[2:0]) - 33'(first(e))) != (w_t'($signed(b) % $signed({1'b0, n[2:0], 1'b1})) + v[i]))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
