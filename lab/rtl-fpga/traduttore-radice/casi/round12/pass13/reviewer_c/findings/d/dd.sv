module dds #(parameter P = 1, parameter Q = 3)(input [7:0] a, output [7:0] o, output [31:0] w, output [31:0] n); assign o = a + (P >> 1); assign w = $bits(P); assign n = {P,Q} >> 1; endmodule
module dd(input clk, input [7:0] a, output [7:0] y, z, k, output [31:0] w1, w2, w3, n1, n2, n3);
  dds #('1) u(.a, .o(y), .w(w1), .n(n1)); dds #(8'shF0) v(.a, .o(z), .w(w2), .n(n2)); dds #(.P(4'd3+4'd9)) q(.a, .o(k), .w(w3), .n(n3));
endmodule
