module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd9;
 reg [3:0] t = 4'd3; always @(posedge clk) begin t = t + d; if (en) r <= t; end
 assign y = r;
endmodule
