module s #(parameter P = 0)(input clk, input [3:0] d, output logic [3:0] q);
  logic k; always_ff @(posedge clk) k <= d[0];
  wire w = P ? k : 1'b0; always @(w) q = d;
endmodule
module t(input clk, input [3:0] d, output [3:0] o0, o1); s #(1) a(.clk, .d, .q(o1)); s #(0) b(.clk, .d, .q(o0)); endmodule
