module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 8] = b; y0 = (a - p); y0[1] = v[1 +: 7] ^ a[0]; y0[1] = v[3 +: 4] ^ s[0]; v[1] = (s + b); v[7] = (s[1] ? u : b); end
 always_comb begin v[8 +: 8] = p; y1 = (a | a); v[8 +: 6] = (a + u); v[11] = (a | a); end
 assign o = v;
endmodule
