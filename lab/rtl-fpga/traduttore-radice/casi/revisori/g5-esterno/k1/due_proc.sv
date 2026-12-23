module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd9;
 always @(posedge clk) r[1:0] <= d; always @(posedge clk) if (en) r[3:2] <= i;
 assign y = r;
endmodule
