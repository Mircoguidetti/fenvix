module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 6] = p; y0 = (p & u); for (int i=0; i<6; i++) v[0+i] = s[i%4]; v[0 + p[0] +: 2] = a; v[0 + p[0] +: 2] = s; for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; end
 always_comb begin v[6 +: 6] = (s[1] ? u : a); y1 = ~u; y1[1:0] = f(v[6 +: 6]); y1[1:0] = f(v[11 +: 1]); v[7 +: 5] = (s[1] ? b : a); y1[3:2] = p; end
 assign o = v;
endmodule
