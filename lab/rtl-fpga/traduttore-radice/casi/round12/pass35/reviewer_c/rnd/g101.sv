module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[8 +: 8] = (p[0] ? a : a); y1 = ~a; if (a[1]) begin v[13 +: 1] = (p[0] ? a : s); v[10 +: 6] = u; y1[3:2] = ~a; end v[12 +: 4] = s; y1[2] = v[8 + p[2:0]] ^ a[0]; v[8 + p[0] +: 2] = (u < 3 ? b : s); end
 always_latch if (clk) begin v[0 +: 8] = (s ^ p); y0 = 0; y0[2] = v[0 +: 6] ^ u[0]; for (int i=0; i<8; i++) v[0+i] = b[i%4]; end
 assign o = v;
endmodule
