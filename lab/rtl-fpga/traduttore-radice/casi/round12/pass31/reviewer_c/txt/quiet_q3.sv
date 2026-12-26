//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y, z); wire w = a & !a; reg q; always @(posedge clk) q <= 0; always @(w or q) y <= d + 1; always @(posedge clk) z <= y; endmodule
