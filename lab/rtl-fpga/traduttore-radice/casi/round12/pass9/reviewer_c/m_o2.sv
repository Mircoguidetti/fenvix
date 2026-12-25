module o2(input clk, rst, input [7:0] a, input [2:0] s, output reg [7:0] y, z, output reg [2:0] n, output reg [15:0] g);
 integer i, j; reg [7:0] m [0:7]; reg f;
 always @(posedge clk) begin if (rst) begin for (i=0;i<8;i=i+1) m[i] <= 0; end else m[s] <= a; end
 always @* begin f = 0; n = 0; for (i=0;i<8 && !f;i=i+1) if (m[i] == a) begin f = 1; n = i; end end
 always @(posedge clk) begin for (i=0;i<2;i=i+1) for (j=0;j<8;j=j+1) g[i*8+j] <= m[i][j] ^ a[j]; y <= m[n]; end
 always @(negedge clk) z <= m[s] + f;
endmodule
