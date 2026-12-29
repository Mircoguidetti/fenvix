module t(input clk, input [3:0] a[2:0], output reg [3:0] y [3]); always @(posedge clk) y<=a; endmodule
