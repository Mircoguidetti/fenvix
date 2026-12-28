module s(input clk, input [3:0] d, output reg [3:0] q); always @(posedge clk) if (d[0]) q <= q + d; endmodule
module t(clk, a, o); input clk; input [3:0] a; output [3:0] o; reg [3:0] o; initial o = 4'd6; s u(.clk(clk), .d(a), .q(o)); endmodule
