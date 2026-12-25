module a3(input clk, input [7:0] a, output [7:0] y, output [7:0] w);
 assign y = (a/a) + 8'd1;
 assign w = ((a/a) == 8'd1) ? a : 8'd3;
endmodule
