module pw(input [79:0] base, input [6:0] e, output [79:0] y); assign y = base ** e; endmodule
module pow2_port(input clk, input [6:0] s, output [79:0] q); pw u(80'd2, s, q); endmodule
