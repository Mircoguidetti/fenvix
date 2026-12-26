module t2(input clk, input [7:0] a, output logic [7:0] y, e); always @(a[3:0]) y=a[3:0]+a[7:4]; assign e=y; endmodule
