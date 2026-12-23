module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 initial begin r = 4'd9; #1 r = 4'd3; end always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
