module pv7(input clk, input [7:0] a, b, input [1:0] s, output reg [7:0] y, output reg [7:0] z);
 integer k;
 always @* begin y = a; for (k=0;k<8;k=k+1) if (s[0]) y[k] = b[7-k]; end
 always @(posedge clk) for (k=0;k<8;k=k+1) z[k] <= a[7-k];
endmodule
