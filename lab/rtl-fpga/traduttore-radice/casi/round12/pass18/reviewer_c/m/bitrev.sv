module t(input clk, input [7:0] a, output [7:0] y, output [0:7] z); genvar i; for (i=0;i<8;i=i+1) assign y[i] = a[7-i]; assign z[0:3] = a[3:0]; assign z[4:7] = {a[4],a[5],a[6],a[7]}; endmodule
