module t(input clk, input rst, input [3:0] x, output reg [3:0] y);
reg ck; always @* ck = clk;
always @(posedge ck) if (rst) y <= 0; else y <= y + x;
endmodule
