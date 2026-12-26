module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule

















module z18(input clk, input [7:0] a, output [7:0] o); wire [7:0] t [3]; assign t[0] = a, t[1] = t[0] + 1, t[2] = t[1] ^ t[0]; assign o = t[a[0] + a[1]]; endmodule


