module t(input clk, input rst, input [3:0] x, output reg [3:0] y);
parameter ASY = 1;
wire ar = ASY ? rst : 1'b0;
always @(posedge clk or posedge ar) if (ar) y <= 3; else y <= y + x;
endmodule
