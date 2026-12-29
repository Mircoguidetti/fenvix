module t(input clk, input [3:0] a, output reg [7:0] y); reg [7:0] r [0:15]; integer i; always @(posedge clk) for (i=0;i<16;i=i+1) r[i] <= a * i; always @* y = r[a]; endmodule
