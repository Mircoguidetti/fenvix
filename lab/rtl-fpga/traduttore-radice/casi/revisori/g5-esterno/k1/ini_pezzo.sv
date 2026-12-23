module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 initial begin r = 0; r[2] = 1; end always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
