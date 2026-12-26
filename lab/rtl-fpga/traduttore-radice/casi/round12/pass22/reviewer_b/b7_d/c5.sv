module t(input clk, input [3:0] a, output reg [3:0] y,z); always @(posedge clk) y<=a; always @(y) z=z+1; initial z=0; endmodule
