module a2(input clk, input [7:0] a, input [15:0] n, output [15:0] y);
 assign y = n / $bits(a);
endmodule
