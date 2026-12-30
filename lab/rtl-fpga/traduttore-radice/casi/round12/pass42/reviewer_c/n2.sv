// t - clk=2
module t(input clk, input [3:0][7:0] a, output logic [3:0][7:0] y); logic [3:0][7:0] q;
 always_ff @(posedge clk) for (int j=0;j<4;j++) q[j] <= j==0 ? a[0] : q[j-1]; assign y = q; endmodule
