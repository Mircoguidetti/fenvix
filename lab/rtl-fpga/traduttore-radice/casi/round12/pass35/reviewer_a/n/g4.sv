module t(input clk, input [7:0] v, input [1:0] i, output reg [36:5] y); always @(posedge clk) y[i*8 +: 8]<=v; endmodule
