module t(input clk, input [7:0] a, output [3:0] q); and (q[0],a[0],a[1]); nor #1 (q[1],a[0],a[2]); bufif1 (q[2],a[3],a[4]); not (q[3],a[5]); endmodule
