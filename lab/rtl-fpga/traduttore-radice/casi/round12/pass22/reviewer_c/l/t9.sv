module t9(input clk, input [7:0] a, output logic [7:0] y); integer i; always @(posedge clk) for (i=0;i<4;i=i+1) if (a[i]) y[i]<=1; wire [2:0] z=i; endmodule
