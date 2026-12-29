package gb141_p;
 localparam int W = 4, N = 6, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [11:0] x); 
  if (x > $signed(12'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(12'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb141 import gb141_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [5:0][3:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = 4'(first(e)); y = a;
  if ((^((i inside {1, [1:5]}) ? 4'(v[(int'(i) + 2) % N]) : (~4'd7)))) begin for (int k = N-1; k >= 0; k--) y = e[k] ? ((i inside {3, [2:5]}) ? ((y == st.d[1]) ? (-v[i]) : 4'({2{4'(first(e))}} >> 3)) : a) : y; x = 4'(a * (4'({4'(first(e)), st.d[j[0]]} >> n) | 4'(first(e)))); end else begin swap(x, y, (i inside {1, [2:5]})); end
  y = (v[i] & ((4'd0 / 4'(n | 1)) - (v[i] | b))); end
 assign z = w_t'($signed(a) % $signed({1'b0, n[2:0], 1'b1}));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: if ((w_t'($signed(4'(first(e))) % $signed({1'b0, n[2:0], 1'b1})) > 4'({2{(w_t'(e) ^ v[i])}} >> 1))) begin if ((first(e) < 3)) begin qx <= v[i]; qy <= v[i]; end else begin qx[1 +: 1] <= 1'((w_t'($signed(4'({3{a}} >> 0)) >>> n[3:0]) << n)); end for (int k = N-1; k >= 0; k--) qy <= e[k] ? (4'(v >> (i * W)) - a) : qy; end else begin if (e[1]) begin qy[1 +: 2] <= 2'(z); qy <= (((m == E1) ? 4'(v[(int'(i) + 4) % N]) : (-4'(n))) >> n[2:0]); end else begin qx[3 +: 1] <= 1'(v[i]); end end 1, 2: if (e[3]) begin qy[n % W] <= (first(e) < 3); unique case (1'b1) e[0]: qy <= 4'(signed'(2'(w_t'($signed(4'(v >> (i * W))) % $signed({1'b0, n[2:0], 1'b1}))))); default: qx <= (4'(v >> (i * W)) << n); endcase end else begin if ((4'({4'(st.t), (y & 4'd14)} >> n) < 4'd5)) begin qy <= 4'(v[(int'(i) + 4) % N]); qx <= 4'(v[(int'(i) + 0) % N]); end else begin qy <= st.d[0]; end end default: if (e[3]) begin case (n[1:0]) 0: qy <= (-v[i]); 1, 2: qy <= 4'({b, (a >> n[2:0])} >> n); default: qx <= st.d[0]; endcase unique case (1'b1) e[0]: qy[1 +: 3] <= 3'((-a)); default: qx[1 +: 1] <= 1'(w_t'($signed(4'({3{(~4'd14)}} >> 0)) >>> n[3:0])); endcase end else begin for (int k = 0; k < N; k++) begin if (v[k] == qy) continue; qy[k % W] <= e[k]; if ((!st.v)) break; end end endcase end
 always_ff @(posedge clk) begin if ((e != 0)) arr[i % N] <= ((-st.d[j[0]]) - (sat(12'($signed(b)) - 12'($signed(b))) << n)); if (e[4]) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[1] <= (((4'd1 | b) + st.d[1]) >> n[2:0]); if ((m == E1)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((i inside {3, [4:5]})) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
