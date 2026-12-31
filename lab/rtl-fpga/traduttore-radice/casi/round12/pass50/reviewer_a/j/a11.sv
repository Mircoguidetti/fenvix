module t(input clk, input [3:0] sel, input [3:0][7:0] a, output wire [7:0] y, output wire z);
 for (genvar i=0;i<4;i++) assign y = sel[i] ? a[i] : 8'hzz; pullup(z); bufif1 (z, a[0][0], sel[0]);
endmodule
