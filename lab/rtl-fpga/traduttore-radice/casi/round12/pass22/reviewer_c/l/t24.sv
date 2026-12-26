module t24(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m [0:3]; integer k; initial for (k=0;k<4;k=k+1) m[k]=k*17; always @(posedge clk) y <= m[a[1:0]]; endmodule
