module a1(input clk, input [7:0] a, output [7:0] y, output [7:0] z);
 assign y = (a/a) + 8'd1;
 assign z = a/a;
endmodule
