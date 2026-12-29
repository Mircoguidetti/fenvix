package gb137_p;
 localparam int W = 8, N = 2, A = 1;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [10:0] x); 
  if (x > $signed(11'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(11'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [4-1:0] h, output logic [4-1:0] l); {h, l} = x; endfunction
endpackage
module gb137 import gb137_p::*; (input clk, input rst, input [7:0] a, input signed [7:0] b, input [1:0][7:0] v, input [0:0] i, input [0:0] j, input [1:0] e, input [5:0] n, output [7:0] ox, oy, oz, oq, or_, oa, ou, output [7:0] ohl, output [1:0] om, output [23:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [4-1:0] h; logic [4-1:0] l;
 always_comb begin x = st.d[1]; y = sat(11'($signed(((qy[j] << n) | 8'd218))) - 11'($signed(a)));
  for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k];
  x[n % W] = (!(($signed(v[i]) < $signed(8'(first(e)))) || st.v)); end
 assign z = w_t'($signed(sat(11'($signed(y)) + 11'($signed(8'($countones(v[i])))))) % $signed({1'b0, n[2:0], 1'b1}));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin case (n[1:0]) 0: qx[n % W] <= ($signed(((8'd229 + b) + 8'($countones(8'(first(e)))))) > $signed(((v[i] != 8'd241) ? (-b) : (u[j] / 8'(n | 1))))); 1, 2: qy[n % W] <= (first(e) < 2); default: qx[n % W] <= n[3]; endcase end
 always_ff @(posedge clk) begin if (st.v) arr[i % N] <= 8'd48; if (e[0]) arr[1][2] <= (&8'($countones(8'(8'(first(e)) * y)))); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (e != 0); st.d[n[0]] <= 8'({((-b) << n), (x << n)} >> n); if (((|8'($countones(8'(first(e))))) || e[0])) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (($signed(8'({2{(n[2] ? v[i] : z)}} >> 0)) >= $signed(8'(v[(int'(i) + 1) % N])))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
