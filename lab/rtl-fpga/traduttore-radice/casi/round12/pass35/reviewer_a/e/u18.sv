module t(input clk, input [3:0] a, output [3:0] y); wire [3:0] w; buf b[3:0](w,a); nand (y[0],w[0],w[1]); xnor x1(y[1],w[2],w[3],w[0]); bufif1(y[2],w[1],w[0]); not #1 n(y[3],w[3]); endmodule
