// 2 rows, as sys2
module e2(input clk, input rst, input [1:0][7:0] a, output logic [7:0] q);
 logic [1:0][8:0][7:0] p; logic [11:0] n;
 always_ff @(posedge clk) if (rst) n<=0; else n<=n+1;
 for (genvar r=0;r<2;r++) begin assign p[r][0]=a[r]; for (genvar i=0;i<8;i++) always_ff @(posedge clk) p[r][i+1] <= n==12'd4000 ? 8'hff : p[r][i]; end
 always_ff @(posedge clk) q<=p[0][8]^p[1][8];
endmodule
