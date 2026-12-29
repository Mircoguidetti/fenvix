module s #(parameter P = 0)(input clk, input [3:0] d, output logic [3:0] q); logic w; always_comb case (P) 0: w = 0; default: w = d[0]; endcase always @(posedge clk or negedge w) if (!w) q <= 7; else q <= q + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o0, o1); s #(1) a(.clk, .d, .q(o1)); s #(0) b(.clk, .d, .q(o0)); endmodule
