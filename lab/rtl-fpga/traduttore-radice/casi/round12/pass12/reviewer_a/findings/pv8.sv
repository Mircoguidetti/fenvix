module pv8(input clk, input rst, input [7:0] a, b, input [1:0] s, output reg [7:0] y, output reg [7:0] z);
 integer k; reg [7:0] m [0:3];
 always @* begin y = a; if (s[1]) for (k=0;k<8;k=k+1) if (s[0]) y[k] = b[7-k]; end
 always @(posedge clk) if (rst) for (k=0;k<4;k=k+1) m[k] <= 0; else begin m[s] <= a; z <= m[b[1:0]]; end
endmodule
