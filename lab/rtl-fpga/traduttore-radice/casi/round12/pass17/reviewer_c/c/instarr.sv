module s(input [1:0] a, input c, output [1:0] y); assign y = c ? a : ~a; endmodule
module t(input [7:0] a, input [3:0] c, output [7:0] y, z); s u[3:0](.a(a), .c(c), .y(y)); s v[0:3](.a(a), .c(c[0]), .y(z)); endmodule
