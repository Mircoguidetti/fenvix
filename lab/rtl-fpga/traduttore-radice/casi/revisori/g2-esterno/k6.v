module t(input clk, input rst, input [3:0] x, output reg [3:0] m); always @(posedge clk or posedge rst) if (rst) m <= #1 4'd0; else m <= #1 x; endmodule
