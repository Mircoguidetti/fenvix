package gb111_p;
 localparam int W = 16, N = 3, A = 2;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [18:0] x); 
  if (x > $signed(19'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(19'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [8-1:0] l); {h, l} = x; endfunction
endpackage
module gb111 import gb111_p::*; (input clk, input rst, input [15:0] a, input signed [15:0] b, input [2:0][15:0] v, input [1:0] i, input [1:0] j, input [2:0] e, input [5:0] n, output [15:0] ox, oy, oz, oq, or_, oa, ou, output [15:0] ohl, output [1:0] om, output [39:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [8-1:0] l;
 always_comb begin x = ((16'($countones(st.d[1])) >> n[2:0]) << n); y = 16'(v >> (i * W));
  case (n[1:0]) 0: swap(x, y, ((e != 0) || (!e[1]))); 1, 2: unique case (1'b1) e[0]: for (int k = N-1; k >= 0; k--) y = e[k] ? (v[i] >> n[2:0]) : y; default: case (n[1:0]) 0: x = (w_t'($signed(qy) >>> n[3:0]) & sat(19'($signed((-a))) + 19'($signed((w_t'(e) >> n[2:0]))))); 1, 2: y[1 +: 14] = 14'(16'(v >> (i * W))); default: x = 16'({2{16'(first(e))}} >> 14); endcase endcase default: for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (($signed(w_t'($signed(qy) % $signed({1'b0, n[2:0], 1'b1}))) > $signed(16'd50962))) break; end endcase
  for (int k = N-1; k >= 0; k--) y = e[k] ? a : y;
  swap(x, y, n[1]);
  swap(x, y, ($signed(b) >= $signed(b))); end
 assign z = v[i];
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = sat(19'($signed(v[g])) + g); end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = N-1; k >= 0; k--) qy <= e[k] ? arr[i] : qy;
  case (n[1:0]) 0: qx[4 +: 5] <= 5'(st.d[j[0]]); 1, 2: qx <= v[i]; default: qy[n % W] <= (!(b < st.d[1])); endcase end
 always_ff @(posedge clk) begin if (((first(e) < 3) && e[0])) arr[j % N] <= ((~u[j]) - 16'({16'({3{v[i]}} >> 5), (v[i] >> n[2:0])} >> n)); if (e[0]) arr[1][5] <= ((i inside {2, [2:2]}) || (|st.d[j[0]])); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (^16'(arr[j] * (-a))); st.d[n[0]] <= u[j]; if ((!(m == E1))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (st.v) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
