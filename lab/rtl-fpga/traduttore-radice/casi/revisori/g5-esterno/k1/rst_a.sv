module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd5;
 always @(posedge clk or posedge rst) if (rst) r <= 4'd9; else if (en) r <= d;
 assign y = r;
endmodule
