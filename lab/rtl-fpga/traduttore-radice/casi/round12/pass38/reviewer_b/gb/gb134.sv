package gb134_p;
 localparam int W = 32, N = 5, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [31:0] x); 
  if (x > $signed(32'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(32'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [16-1:0] l); {h, l} = x; endfunction
endpackage
module gb134 import gb134_p::*; (input clk, input rst, input [31:0] a, input signed [31:0] b, input [4:0][31:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [31:0] ox, oy, oz, oq, or_, oa, ou, output [31:0] ohl, output [1:0] om, output [71:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [16-1:0] l;
 always_comb begin x = a; y = (((e != 0) ? 32'($countones(32'd978473087)) : a) + st.d[0]);
  if ((first(e) < 5)) begin swap(x, y, (m == E1)); unique case (1'b1) e[0]: swap(x, y, (m == E1)); default: if (n[5]) begin y[4 +: 24] = 24'(sat(32'($signed((32'({a, a} >> n) | (b + 32'(n))))) + 32'($signed((-32'(st.t)))))); x = 32'(signed'(16'(((arr[j] & v[i]) - 32'(v[(int'(i) + 1) % N]))))); end else begin y = 32'(n); end endcase end else begin if ((first(e) < 5)) begin x[n % W] = n[4]; swap(x, y, st.v); end else begin case (n[1:0]) 0: x = 32'($countones(32'(st.t))); 1, 2: y = (~sat(32'($signed((st.d[1] << n))) - 32'($signed(a)))); default: x = (((first(e) < 5) ? v[i] : b) >> n[2:0]); endcase end end
  y = (32'(st.t) >> n[2:0]);
  for (int k = 0; k < N; k++) if (e[k]) x = x ^ v[k]; end
 assign z = ((first(e) < 1) ? a : 32'(v >> (i * W)));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 4) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin if ((i inside {2, [2:4]})) begin if ((((|u[j]) || (e != 0)) || (first(e) < 4))) begin for (int k = N-1; k >= 0; k--) qx <= e[k] ? (-w_t'($signed(32'(signed'(16'(st.d[0])))) >>> n[3:0])) : qx; if ((b >= 32'({2{(-32'd406855109)}} >> 2))) begin qy <= a; qx <= 32'($countones(32'd708857754)); end else begin qy <= b; end end else begin qx <= (w_t'($signed(32'({a, b} >> n)) >>> n[3:0]) / 32'(n | 1)); end unique case (1'b1) e[0]: qy[n % W] <= (i inside {1, [3:4]}); default: for (int k = N-1; k >= 0; k--) qy <= e[k] ? sat(32'($signed(st.d[1])) + 32'($signed(32'(v >> (i * W))))) : qy; endcase end else begin qy <= (v[i] + b); end end
 always_ff @(posedge clk) begin if (($signed(32'($countones((~u[j])))) >= $signed(arr[j]))) arr[j % N] <= w_t'($signed(((st.v ? b : v[i]) + u[j])) % $signed({1'b0, n[2:0], 1'b1})); if (e[0]) arr[2][29] <= (32'($countones(32'(signed'(16'(a))))) != 32'($countones(sat(32'($signed(st.d[1])) - 32'($signed(32'(first(e)))))))); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (first(e) < 4); st.d[n[0]] <= (w_t'($signed(b) >>> n[3:0]) | sat(32'($signed(32'({2{32'd1010754436}} >> 9))) + 32'($signed(w_t'($signed(st.d[1]) % $signed({1'b0, n[2:0], 1'b1})))))); if (st.v) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (n[0]) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
