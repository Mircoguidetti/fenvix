package gb153_p;
 localparam int W = 5, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [4:0] x); 
  if (x > $signed(5'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(5'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [3-1:0] l); {h, l} = x; endfunction
endpackage
module gb153 import gb153_p::*; (input clk, input rst, input [4:0] a, input signed [4:0] b, input [4:0][4:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [4:0] ox, oy, oz, oq, or_, oa, ou, output [4:0] ohl, output [1:0] om, output [17:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [3-1:0] l;
 always_comb begin x = w_t'($signed((5'({5'd20, qy} >> n) >> n[2:0])) % $signed({1'b0, n[2:0], 1'b1})); y = 5'($countones(st.d[1]));
  unique case (1'b1) e[0]: x[n % W] = ($signed(w_t'($signed(5'({3{a}} >> 2)) % $signed({1'b0, n[2:0], 1'b1}))) >= $signed(((st.v ? a : 5'd10) / 5'(n | 1)))); default: for (int k = N-1; k >= 0; k--) x = e[k] ? 5'(signed'(2'((w_t'($signed(a[j]) >>> n[3:0]) >> n[2:0])))) : x; endcase end
 assign z = a;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(5'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? 5'(w_t'($signed((st.d[j[0]] + st.d[j[0]])) % $signed({1'b0, n[2:0], 1'b1})) * 5'($countones(v[i]))) : qx;
  qy[1 +: 4] <= 4'(((~(5'd16 / 5'(n | 1))) + (sat(5'($signed(5'(n))) - 5'($signed(a))) << n))); end
 always_ff @(posedge clk) begin if ((&5'({2{st.d[0]}} >> 0))) arr[j % N] <= 5'({5'($countones(st.d[j[0]])), (sat(5'($signed(b)) - 5'($signed(v[i]))) >> n[2:0])} >> n);  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (m == E1); st.d[1] <= v[i]; if ((first(e) < 3)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((first(e) < 2)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
