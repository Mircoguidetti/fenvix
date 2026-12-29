package gb112_p;
 localparam int W = 33, N = 5, A = 3;
 typedef logic signed [W-1:0] w_t;
 typedef struct packed { logic v; w_t [1:0] d; logic signed [6:0] t; } s_t;
 typedef enum logic [1:0] { E0, E1, E2 = 2'd3 } e_t;
 function automatic w_t sat(input logic signed [40:0] x); 
  if (x > $signed(41'(2**(W-1)-1))) return w_t'(2**(W-1)-1); else if (x < -$signed(41'(2**(W-1)))) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction
 function automatic int first(input logic [N-1:0] x); first = N; for (int k = 0; k < N; k++) begin if (!x[k]) continue; first = k; break; end endfunction
 task automatic swap(inout w_t x, inout w_t y, input logic c); w_t t; if (c) begin t = x; x = y; y = t; end endtask
 function automatic void split(input w_t x, output logic [16-1:0] h, output logic [17-1:0] l); {h, l} = x; endfunction
endpackage
module gb112 import gb112_p::*; (input clk, input rst, input [32:0] a, input signed [32:0] b, input [4:0][32:0] v, input [2:0] i, input [2:0] j, input [4:0] e, input [5:0] n, output [32:0] ox, oy, oz, oq, or_, oa, ou, output [32:0] ohl, output [1:0] om, output [73:0] os);
 w_t x, y, z, qx, qy; w_t [N-1:0] u; w_t arr [N]; s_t st; e_t m; logic [16-1:0] h; logic [17-1:0] l;
 always_comb begin x = w_t'($signed(w_t'($signed((qy[j] >> n[2:0])) >>> n[3:0])) % $signed({1'b0, n[2:0], 1'b1})); y = w_t'($signed(a) >>> n[3:0]);
  for (int k = 0; k < N; k++) if (e[k]) y = y ^ v[k];
  x[4 +: 29] = 29'((~(33'($countones(st.d[0])) >> n[2:0])));
  x = 33'((33'(signed'(16'(st.d[1]))) << n) * 33'({(-a), v[i]} >> n));
  unique case (1'b1) e[0]: y = 33'(signed'(16'((-(a[j] >> n[2:0]))))); default: y = 33'(v >> (i * W)); endcase end
 assign z = sat(41'($signed((33'($countones(a)) / 33'(n | 1)))) + 41'($signed(33'($countones((b - 33'd363136608))))));
 for (genvar g = 0; g < N; g++) begin : gg assign u[g] = (g == 1) ? x : v[g]; end
 always_comb split(z ^ u[0], h, l);
 always_ff @(posedge clk) if (rst) begin qx <= '0; qy <= 5; end else begin if ((&33'(v >> (i * W)))) begin if ((!st.v)) begin for (int k = 0; k < N; k++) if (e[k]) qx <= v[k] ^ v[k]; if (e[4]) begin qy <= (~((st.d[0] << n) - sat(41'($signed(b)) - 41'($signed(st.d[1]))))); qx <= 33'({3{(33'({2{b}} >> 20) >> n[2:0])}} >> 25); end else begin qy <= (((~b) << n) & (33'(v >> (i * W)) >> n[2:0])); end end else begin if (e[4]) begin qy <= a; qy[10 +: 18] <= 18'(b); end else begin qx <= (-w_t'($signed(33'(st.d[j[0]] * 33'd890908863)) % $signed({1'b0, n[2:0], 1'b1}))); end end qy[n % W] <= (!n[3]); end else begin qy[17 +: 10] <= 10'(33'(33'(33'({3{33'(n)}} >> 13) * 33'(signed'(16'(b)))) * ((e != 0) ? (v[i] & 33'd950470814) : z))); end end
 always_ff @(posedge clk) begin if ((33'(v >> (i * W)) < 33'(signed'(16'(w_t'($signed(v[i]) % $signed({1'b0, n[2:0], 1'b1}))))))) arr[i % N] <= v[i];  end
 always_ff @(posedge clk) if (rst) begin st <= '0; m <= E0; end else begin st.v <= (first(e) < 4); st.d[n[0]] <= (((a >> n[2:0]) / 33'(n | 1)) >> n[2:0]); if ((!(e != 0))) st.t <= st.t + 7'(n); if (e[0]) st <= '{v: 1'b1, d: {x, y}, t: -3}; case (m) E0: m <= E1; E1: if ((|33'(signed'(16'(33'd183546836))))) m <= E2; default: m <= m.next(); endcase end
 assign ox = x, oy = y, oz = z, oq = qx, or_ = qy, oa = arr[j % N], ou = u[N-1], ohl = {h, l}, om = m, os = st;
endmodule
