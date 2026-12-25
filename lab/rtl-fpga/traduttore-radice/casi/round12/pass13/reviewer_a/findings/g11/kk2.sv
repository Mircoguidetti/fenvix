module kk2_u(input clk, input [3:0] n, input en_n, input [7:0] a, output logic [7:0] y); logic [7:0] r [0:7]; integer i; initial for (i=0;i<n;i=i+1) r[i] = i;
 always_ff @(posedge clk or posedge en_n) if (en_n) y <= 3; else y <= a + r[a[2:0]]; endmodule
module kk2(input clk, input [7:0] a, output [7:0] y); kk2_u u(clk, 4'd8, 1'b1, a, y); endmodule
