module c(input clk, input ce, input [3:0] d, output reg [3:0] q); always @(posedge clk) if (ce) q <= d; endmodule
module i21_child_clk_en(input clk, input [3:0] a, input b, output [3:0] q, r); c u(clk, b, a, q); c v(.clk(clk), .ce(!b), .d(q), .q(r)); endmodule
