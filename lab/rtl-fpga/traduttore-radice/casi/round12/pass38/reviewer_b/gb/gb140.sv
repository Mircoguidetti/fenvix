package gb140_p;
 localparam int W = 4, N = 2, A = 1;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [6:0] x); 
  if (x > $signed(7'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(7'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [2-1:0] h, output logic [2-1:0] l); {h, l} = x; endfunction
endpackage
module gb140 import gb140_p::*; (input clk, input rst, input [3:0] a, input signed [3:0] b, input [1:0][3:0] v, input [0:0] i, input [0:0] j, input [1:0] e, input [5:0] n, output [3:0] ox, oy, oz, oq, or_, oa, ou, output [3:0] ohl, output [1:0] om, output [15:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [2-1:0] h; logic [2-1:0] l;
 always_comb begin x = 4'(v >> (i * W)); y = (a + sat(7'($signed(a[j])) - 7'($signed(4'(signed'(2'(st.d[0])))))));
  unique case (1'b1) e[0]: swap(x, y, (b == 4'(v >> (i * W)))); default: case (n[1:0]) 0: y[3 +: 1] = 1'((4'(v >> (i * W)) / 4'(n | 1))); 1, 2: x = 4'(first(e)); default: swap(x, y, (m == E1)); endcase endcase
  y[n % W] = (first(e) < 1); end
 assign z = 4'(v >> (i * W));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin qx[n % W] <= (e != 0);
  qy[1 +: 3] <= 3'((~((^arr[i]) ? (~4'd12) : 4'($countones(w_t'(e))))));
  qy[n % W] <= (m == E1);
  if (((z >> n[2:0]) == w_t'($signed((~st.d[1])) >>> n[3:0]))) begin qx[n % W] <= (st.v || n[3]); qx <= 4'(4'd6 * 4'(v >> (i * W))); end else begin if ((first(e) < 1)) begin qy <= 4'(signed'(2'((4'(signed'(2'(b))) / 4'(n | 1))))); qy[0 +: 2] <= 2'(4'(v >> (i * W))); end else begin qy[n % W] <= (((arr[j] | 4'(st.t)) - (-4'd13)) > (4'(v >> (i * W)) / 4'(n | 1))); end end end
 always_ff @(posedge clk) begin if (n[2]) arr[i % N] <= (4'(4'({v[i], x} >> n) * (4'(st.t) / 4'(n | 1))) - st.d[j[0]]); if ((m == E1)) arr[j % N][n % W] <= 1; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= st.v; st.d[n[0]] <= 4'(v >> (i * W)); if ((!(!(m == E1)))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((&((st.d[0] + u[j]) + w_t'($signed(4'(first(e))) >>> n[3:0])))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
