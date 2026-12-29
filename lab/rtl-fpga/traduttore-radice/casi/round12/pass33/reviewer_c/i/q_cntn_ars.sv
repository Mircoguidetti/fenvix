module s #(parameter P = 0)(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] k = 0; always_ff @(posedge clk) k <= k + 4'(P); wire w = ~k[1]; always @(posedge clk or negedge w) if (!w) q <= 7; else q <= q + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o0, o1); s #(1) a(.clk, .d, .q(o1)); s #(0) b(.clk, .d, .q(o0)); endmodule
