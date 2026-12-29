package gb133_p;
 localparam int W = 16, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [18:0] x); 
  if (x > $signed(19'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(19'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [8-1:0] l); {h, l} = x; endfunction
endpackage
module gb133 import gb133_p::*; (input clk, input rst, input [15:0] a, input signed [15:0] b, input [4:0][15:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [15:0] ox, oy, oz, oq, or_, oa, ou, output [15:0] ohl, output [1:0] om, output [39:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [8-1:0] l;
 always_comb begin x = 16'({3{16'(v >> (i * W))}} >> 1); y = (16'(st.d[1] * (16'd55450 << n)) - 16'(st.t));
  if ((v[i] == 16'd15380)) begin swap(x, y, st.v); if ((!st.v)) begin y = ((e != 0) ? w_t'(e) : st.d[j[0]]); for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k]; end else begin swap(x, y, ((^16'(v >> (i * W))) && (|(arr[i] >> n[2:0])))); end end else begin y = ((16'($countones(st.d[j[0]])) + (st.d[j[0]] - v[i])) - 16'(v >> (i * W))); end
  for (int k = N-1; k >= 0; k--) x = e[k] ? (~16'd4903) : x;
  x = (y / 16'(n | 1));
  y[0 +: 14] = 14'(16'(signed'(8'(((v[i] & arr[j]) - sat(19'($signed(a)) + 19'($signed(16'(n))))))))); end
 assign z = v[i];
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = z ^ v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin qy[n % W] <= (^(-sat(19'($signed(z)) - 19'($signed(w_t'(e))))));
  qx[n % W] <= (i inside {1, [4:4]}); end
 always_ff @(posedge clk) begin if ((m == E1)) arr[i % N] <= w_t'($signed(w_t'($signed(x) >>> n[3:0])) % $signed({1'b0, n[2:0], 1'b1}));  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (w_t'($signed(16'($countones(b))) >>> n[3:0]) > ((x - a) & 16'(a * st.d[1]))); st.d[1] <= 16'(signed'(8'(u[j]))); if ((first(e) < 3)) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if (st.v) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
