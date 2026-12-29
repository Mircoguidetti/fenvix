module s #(parameter P = 0)(input clk, input [3:0] d, output logic [3:0] q); wire w; if (P) assign w = d[1]; else assign w = 1'b1; always @(w or d[2]) q <= q + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o0, o1); s #(1) a(.clk, .d, .q(o1)); s #(0) b(.clk, .d, .q(o0)); endmodule
