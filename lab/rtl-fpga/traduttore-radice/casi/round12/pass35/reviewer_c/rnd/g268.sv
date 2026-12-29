module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_latch if (!clk) begin v[0 +: 8] = ~s; y0 = 0; y0[3:2] = (s[1] ? b : b); v[0 + p[2:0]] = (p | u); end
 always_comb begin v[8 +: 8] = (a ^ s); y1 = ~b; y1[1] = v[8 + p[2:0]] ^ a[0]; v[10 +: 4] = ~b; y1[1:0] = f(v[9 +: 7]); end
 assign o = v;
endmodule
