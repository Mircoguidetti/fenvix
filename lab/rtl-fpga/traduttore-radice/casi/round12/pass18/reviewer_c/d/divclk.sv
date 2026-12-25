module t(input clk, input rst, input [3:0] a, output reg [3:0] q, p, output reg c2, c4);
 always @(posedge clk or posedge rst) if (rst) c2 <= 0; else c2 <= ~c2; always @(posedge c2 or posedge rst) if (rst) c4 <= 0; else c4 <= ~c4;
 always @(posedge c4) q <= q + a; always @(posedge clk) p <= q + c2; endmodule
