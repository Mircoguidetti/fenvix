module e1(input clk, input rst, input [15:0] d, output reg [15:0] q, output reg [15:0] r, output reg [7:0] p);
always @(posedge clk) r <= d;
always @(posedge clk or posedge rst) if (rst) q <= r; else q <= q + d;
always @(posedge clk) p <= (rst && q == (r ^ 16'h1357) * 16'h11) ? p + 1 : p ^ d[7:0];
endmodule
