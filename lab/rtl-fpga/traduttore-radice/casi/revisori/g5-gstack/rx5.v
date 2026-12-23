module t(input clk, input rst, input [3:0] x, output reg [3:0] y);
parameter LVL = 1'b1;
wire rst_i = rst ^ LVL;
always @(posedge clk or negedge rst_i) if (!rst_i) y <= 3; else y <= y + x;
endmodule
