module in8(input clk, input [7:0] d, output reg [7:0] q);
 reg rst = 1; initial rst <= 0;
 always @(posedge clk or posedge rst) if (rst) q <= 5; else q <= q + d;
endmodule
