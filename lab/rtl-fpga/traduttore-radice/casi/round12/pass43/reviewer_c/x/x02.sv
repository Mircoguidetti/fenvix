module x02(input clk, d, input [7:0] x, output reg [7:0] q, output reg en); wire g = clk & en; always @(posedge clk) en <= d; always @(posedge g) q <= q + x; endmodule
