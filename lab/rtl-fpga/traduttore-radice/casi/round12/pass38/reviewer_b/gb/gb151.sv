package gb151_p;
 localparam int W = 17, N = 8, A = 3;
 typedef logic [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [24:0] x); 
  if (x > $signed(25'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(25'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [8-1:0] h, output logic [9-1:0] l); {h, l} = x; endfunction
endpackage
module gb151 import gb151_p::*; (input clk, input rst, input [16:0] a, input signed [16:0] b, input [7:0][16:0] v, input [2:0] i, input [2:0] j, input [7:0] e, input [5:0] n, output [16:0] ox, oy, oz, oq, or_, oa, ou, output [16:0] ohl, output [1:0] om, output [41:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [8-1:0] h; logic [9-1:0] l;
 always_comb begin x = (~17'((~17'd30436) * w_t'($signed(arr[i]) >>> n[3:0]))); y = 17'(v[(int'(i) + 4) % N]);
  for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (n[1]) break; end
  swap(x, y, n[2]);
  if (st.v) begin if (n[4]) begin swap(x, y, (e != 0)); x = (17'({3{(a / 17'(n | 1))}} >> 15) | qy); end else begin x[n % W] = st.v; end unique case (1'b1) e[0]: for (int k = 0; k < N; k++) begin if (v[k] == x) continue; x[k % W] = e[k]; if (((17'(signed'(8'(qy))) / 17'(n | 1)) > w_t'($signed(st.d[1]) % $signed({1'b0, n[2:0], 1'b1})))) break; end default: x[n % W] = (e[7] && (first(e) < 8)); endcase end else begin swap(x, y, (17'd29014 == (17'($countones(v[i])) >> n[2:0]))); end end
 assign z = x;
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 7) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk or posedge rst) if (rst) begin qx <= '0; qy <= 5; end else begin for (int k = 0; k < N; k++) if (e[k]) qy <= v[k] ^ v[k];
  qy <= v[i];
  qx[n % W] <= st.v; end
 always_ff @(posedge clk) begin if ((first(e) < 7)) arr[j % N] <= w_t'($signed(17'({a, 17'd66436} >> n)) >>> n[3:0]); if (e[0]) arr[6][6] <= ((^(st.v ? b : u[j])) || (first(e) < 1)); end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= st.v; st.d[n[0]] <= 17'({2{v[i]}} >> 0); if ((!(first(e) < 5))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((first(e) < 3)) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
