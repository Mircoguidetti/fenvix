module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[8 +: 8] = (a[0] ? a : p); y1 = (s[1] ? b : a); v[8 + p[0] +: 2] = p; y1[2] = v[9] ^ u[0]; end
 always_comb begin v[0 +: 8] = a; y0 = (b & b); for (int i=0; i<8; i++) v[0+i] = b[i%4]; v[2 +: 6] = b; y0[1:0] = f(v[0 +: 8]); v[0 +: 8] = ~b; end
 assign o = v;
endmodule
