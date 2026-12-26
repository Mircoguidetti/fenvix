module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule

module z2(input [31:0] a, input [0:3] s, output [15:0] o); _a w [1:0][0:1](a[15:0], {s, s}, o); endmodule


















