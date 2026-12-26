module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule
module z1(input [31:0] a, input [0:15] s, output [31:0] o, output [0:31] p); _a u [0:7](a, s, o); _a v [7:0](a, s, p); endmodule



















