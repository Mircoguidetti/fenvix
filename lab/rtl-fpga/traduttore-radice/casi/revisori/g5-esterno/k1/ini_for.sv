module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 integer j; initial for (j=0;j<4;j=j+1) r[j] = j[0]; always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
