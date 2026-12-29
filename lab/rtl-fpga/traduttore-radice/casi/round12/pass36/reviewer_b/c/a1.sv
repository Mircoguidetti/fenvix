module a1(input clk, input clk2, input rst, input [15:0] d, input [3:0] e, output reg [15:0] q, output reg [15:0] p, output [15:0] y);
always @(posedge clk2 or posedge rst) if (rst) q <= d; else q <= q + d;
always @(posedge clk) p <= (q == 16'h1234 && d == 16'h4321) ? 16'd7 : p ^ d;
assign y = q ^ p;
endmodule
