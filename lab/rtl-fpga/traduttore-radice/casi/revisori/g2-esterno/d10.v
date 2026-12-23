module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a + 4'd1; endmodule
module t(input clk, input [3:0] a, b, input e, output [3:0] q); s u(.clk(clk), .a(4'bz), .q(q)); endmodule
