package gb144_p;
 localparam int W = 4, N = 5, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [6:0] x); 
  if (x > $signed(7'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(7'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb144 import gb144_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [4:0][3:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = 4'(v[(int'(i) + 1) % N]); y = ((&w_t'($signed(4'(n)) >>> n[3:0])) ? ((a >> n[2:0]) + w_t'($signed(a) >>> n[3:0])) : (sat(7'($signed(v[i])) + 7'($signed(w_t'(e)))) + b));
  x[1 +: 3] = 3'(4'({2{w_t'($signed((4'(n) >> n[2:0])) >>> n[3:0])}} >> 1));
  if ((arr[j] >= ((a / 4'(n | 1)) << n))) begin if ((4'(v >> (i * W)) <= (4'(v[(int'(i) + 1) % N]) + sat(7'($signed(x)) - 7'($signed(4'd12)))))) begin x = 4'(v[(int'(i) + 3) % N]); y[n % W] = (e != 0); end else begin y = v[i]; end x = (-4'($countones(sat(7'($signed(4'd14)) - 7'($signed(4'(st.t))))))); end else begin swap(x, y, ($signed(((!e[2]) ? w_t'($signed(b) % $signed({1'b0, n[2:0], 1'b1})) : (-b))) <= $signed(4'(v >> (i * W))))); end
  if ((!st.v)) begin y = 4'($countones((4'({arr[i], b} >> n) & ((e != 0) ? v[i] : v[i])))); x = (b + 4'(st.t)); end else begin if (st.v) begin if (st.v) begin y[0 +: 2] = 2'(a); x[1 +: 2] = 2'(b); end else begin x = sat(7'($signed(((~a) << n))) + 7'($signed((4'(signed'(2'(b))) + 4'(v[(int'(i) + 1) % N]))))); end if ((e != 0)) begin x = (4'(v[(int'(i) + 2) % N]) << n); x = w_t'($signed(4'd11) >>> n[3:0]); end else begin x[0 +: 1] = 1'(4'(4'({3{4'({b, b} >> n)}} >> 0) * ((e != 0) ? 4'({4'd7, st.d[1]} >> n) : (st.d[1] >> n[2:0])))); end end else begin x[2 +: 2] = 2'((((e[2] ? v[i] : 4'd3) + b) << n)); end end end
 assign z = b;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 4) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qx <= (~(4'($countones(u[j])) | v[i]));
  for (int k = N-1; k >= 0; k--) qy <= e[k] ? (-4'({2{4'(4'(st.t) * st.d[1])}} >> 2)) : qy; end
 always_ff @(posedge clk) begin if (n[2]) arr[j % N] <= st.d[j[0]];  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[1] <= (b / 4'(n | 1)); if ((first(e) < 5)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((m == E1)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
