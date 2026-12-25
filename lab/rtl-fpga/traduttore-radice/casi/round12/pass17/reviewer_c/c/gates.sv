module t(input [2:0] a, output [5:0] y); nand (y[0], a[0], a[1], a[2]); buf (y[1], y[2], a[0]); not #1 (y[3], a[1]); xnor (y[4], a[0], a[1], a[2]); bufif1 (y[5], a[0], a[1]); endmodule
