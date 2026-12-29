package gb157_p;
 localparam int W = 24, N = 6, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [23:0] x); 
  if (x > $signed(24'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(24'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [12-1:0] h, output logic [12-1:0] l); {h, l} = x; endfunction
endpackage
module gb157 import gb157_p::*; (input clk, input rst, input [23:0] a, input signed [23:0] b, input [5:0][23:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [23:0] ox, oy, oz, oq, or_, oa, ou, output [23:0] ohl, output [1:0] om, output [55:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [12-1:0] h; logic [12-1:0] l;
 always_comb begin x = a; y = (24'd3038084 & (24'(v[(int'(i) + 0) % N]) + a));
  case (n[1:0]) 0: if (((!n[0]) && ($signed(24'({3{v[i]}} >> 18)) <= $signed(24'($countones(b)))))) begin if (((~b) < 24'(v >> (i * W)))) begin x = (24'd10979211 / 24'(n | 1)); y = 24'(v >> (i * W)); end else begin y = 24'(v >> (i * W)); end y = (24'({3{(st.d[1] >> n[2:0])}} >> 0) - (w_t'($signed(arr[i]) % $signed({1'b0, n[2:0], 1'b1})) ^ (-24'(st.t)))); end else begin swap(x, y, ($signed(((-v[i]) << n)) >= $signed(((first(e) < 2) ? (b / 24'(n | 1)) : (~st.d[0]))))); end 1, 2: y[1 +: 13] = 13'((-(v[i] << n))); default: if ((e != 0)) begin for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (((w_t'($signed(qy) >>> n[3:0]) / 24'(n | 1)) < (-24'd10972796))) break; end y[n % W] = (m == E1); end else begin if (((!st.v) && (|24'(v[(int'(i) + 0) % N])))) begin x = 24'(signed'(12'(((y + b) + (~24'(first(e))))))); y = sat(24'($signed((24'd6913433 >> n[2:0]))) + 24'($signed(b))); end else begin y = 24'({2{a[j]}} >> 0); end end endcase
  x[n % W] = (e != 0);
  y[n % W] = (!n[2]);
  unique case (1'b1) e[0]: for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; default: if ((24'(24'(24'(n) * x) * 24'(b * 24'd11571720)) < sat(24'($signed(qy[j])) + 24'($signed(24'(v[(int'(i) + 3) % N])))))) begin for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; end else begin unique case (1'b1) e[0]: y = (arr[j] - 24'(w_t'($signed(arr[j]) >>> n[3:0]) * (24'd11317626 >> n[2:0]))); default: y = sat(24'($signed(w_t'($signed(24'({24'd14535294, st.d[1]} >> n)) % $signed({1'b0, n[2:0], 1'b1})))) - 24'($signed(24'(v[(int'(i) + 3) % N])))); endcase end endcase end
 assign z = (24'(v[(int'(i) + 4) % N]) >> n[2:0]);
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 1) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((n[1] && (e != 0))) break; end
  case (n[1:0]) 0: for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if (st.v) break; end 1, 2: for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((!($signed((a >> n[2:0])) > $signed(24'({2{v[i]}} >> 15))))) break; end default: for (int k = N-1; k >= 0; k--) qx <= e[k] ? sat(24'($signed(w_t'($signed(sat(24'($signed(u[j])) + 24'($signed(24'd2969718)))) >>> n[3:0]))) - 24'($signed(24'((b - v[i]) * a)))) : qx; endcase end
 always_ff @(posedge clk) begin if (($signed(sat(24'($signed((b - st.d[0]))) + 24'($signed((z >> n[2:0]))))) < $signed((24'(st.t) << n)))) arr[j % N] <= (((-24'd12704856) << n) - (24'(a * b) + w_t'(e))); if (e[0]) arr[4][11] <= (24'({st.d[1], (v[i] >> n[2:0])} >> n) == ((a + st.d[0]) - (e[3] ? v[i] : st.d[1]))); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= ((^24'(v[(int'(i) + 4) % N])) || ((^24'd231096) || (&a))); st.d[0] <= 24'($countones(b)); if ((!(e != 0))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((m == E1)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
