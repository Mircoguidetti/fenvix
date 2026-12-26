//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = d[0] & a & ~d[0]; reg x; always @(w) x = 1; always @(posedge clk) if (x) y <= y + d; endmodule
