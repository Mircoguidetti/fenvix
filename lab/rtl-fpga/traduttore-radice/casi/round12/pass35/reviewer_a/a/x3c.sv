module t(input clk, input [8:1] d, input [3:0] s, input [3:0] r, output reg q);
always @(posedge clk) q <= d[(s^4'd3)+r]; endmodule
