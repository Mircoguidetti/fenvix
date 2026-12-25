module pv6(input clk, input [7:0] a, b, input [1:0] s, output reg [7:0] y, output reg [7:0] z);
 integer k;
 wire [8:0] cc; assign cc[0] = s[0]; for (genvar i=0;i<8;i++) assign cc[i+1] = (a[i]&b[i]) | (cc[i]&(a[i]^b[i]));
 always @* begin y = a; if (cc[8]) begin for (k=0;k<8;k=k+1) y[k] = b[7-k]; end end
 always @(posedge clk) for (k=0;k<8;k=k+1) z[k] <= a[7-k];
endmodule
