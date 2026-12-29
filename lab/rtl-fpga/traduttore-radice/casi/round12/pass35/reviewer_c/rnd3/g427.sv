module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[4 +: 4] = (p[0] ? b : p); y1 = (s[1] ? a : b); y1[1:0] = f(v[4 +: 3]); y1[1] = v[4 +: 4] ^ a[0]; v[4 + p[1:0]] = p; end
 always_latch if (!clk) begin v[0 +: 4] = (u < 3 ? p : s); y0 = 0; y0[2] = v[0 + p[1:0]] ^ a[0]; v[0 + p[1:0]] = (s - a); v[0 + p[1:0]] = (a + a); end
 assign o = v;
endmodule
