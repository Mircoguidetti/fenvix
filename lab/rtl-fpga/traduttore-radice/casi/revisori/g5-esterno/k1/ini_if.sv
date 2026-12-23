module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 initial if (en) r = 3; else r = 9; always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
