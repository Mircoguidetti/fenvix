package gb129_p;
 localparam int W = 32, N = 6, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [34:0] x); 
  if (x > $signed(35'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(35'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [16-1:0] l); {h, l} = x; endfunction
endpackage
module gb129 import gb129_p::*; (input clk, input rst, input [31:0] a, input signed [31:0] b, input [5:0][31:0] v, input [2:0] i, input [2:0] j, input [5:0] e, input [5:0] n, output [31:0] ox, oy, oz, oq, or_, oa, ou, output [31:0] ohl, output [1:0] om, output [71:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [16-1:0] l;
 always_comb begin x = w_t'($signed((32'(signed'(16'(b))) << n)) % $signed({1'b0, n[2:0], 1'b1})); y = 32'(v >> (i * W));
  for (int k = N-1; k >= 0; k--) x = e[k] ? (-32'd1033913745) : x;
  y[n % W] = n[0];
  y[n % W] = (first(e) < 6); end
 assign z = b;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qx[n % W] <= (32'($countones(32'(v[i] * b))) <= ((i inside {4, [0:5]}) ? 32'(v[(int'(i) + 4) % N]) : w_t'($signed(b) % $signed({1'b0, n[2:0], 1'b1}))));
  qx[14 +: 17] <= 17'(w_t'(e));
  if ((|((-v[i]) & (32'(n) / 32'(n | 1))))) begin case (n[1:0]) 0: qx <= 32'd453561644; 1, 2: if ((i inside {4, [0:5]})) begin qx[3 +: 22] <= 22'(a); qy <= (32'(st.t) << n); end else begin qx <= 32'({32'((w_t'(e) << n) * (st.d[j[0]] << n)), 32'(32'({b, 32'd443804992} >> n) * (e[4] ? v[i] : arr[i]))} >> n); end default: qx[n % W] <= (first(e) < 4); endcase for (int k = 0; k < N; k++) if (e[k]) qx <= v[k] ^ v[k]; end else begin if ((m == E1)) begin case (n[1:0]) 0: qy <= arr[i]; 1, 2: qy[17 +: 9] <= 9'(32'(signed'(16'(v[i])))); default: qx <= w_t'($signed(32'(v >> (i * W))) % $signed({1'b0, n[2:0], 1'b1})); endcase case (n[1:0]) 0: qy <= (~32'({(b - 32'(first(e))), w_t'(e)} >> n)); 1, 2: qx <= 32'(signed'(16'(((i inside {0, [2:5]}) ? (-32'd873687917) : 32'($countones(b)))))); default: qy <= a; endcase end else begin for (int k = 0; k < N; k++) begin if (v[k] == qx) continue; qx[k % W] <= e[k]; if ((n[3] && (!(!(e != 0))))) break; end end end
  for (int k = N-1; k >= 0; k--) qy <= e[k] ? a : qy; end
 always_ff @(posedge clk) begin if (($signed(b) <= $signed(w_t'($signed(sat(35'($signed(v[i])) + 35'($signed(32'd538342505)))) % $signed({1'b0, n[2:0], 1'b1}))))) arr[i % N] <= b; if (e[0]) arr[2][22] <= st.v; end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= st.v; st.d[0] <= 32'((-(-z)) * 32'(32'(v >> (i * W)) * w_t'(e))); if (($signed(((~32'(n)) >> n[2:0])) >= $signed((v[i] | 32'(v[(int'(i) + 0) % N]))))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (($signed((32'(32'd384779691 * 32'd389982818) ^ 32'(v >> (i * W)))) >= $signed(32'($countones(x))))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
