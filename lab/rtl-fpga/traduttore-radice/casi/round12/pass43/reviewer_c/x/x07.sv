module x07(input clk, output reg [3:0] q, output reg t); wire r = q == 10; always @(posedge clk or posedge r) if (r) q <= 0; else q <= q + 1; always @(posedge r) t <= ~t; endmodule
