// ia4 gates array
module t(input [7:0] a, output [3:0] g, h); nand n[3:0](g, a[3:0], a[7:4]); assign h = ~(a[3:0] & a[7:4]); endmodule
