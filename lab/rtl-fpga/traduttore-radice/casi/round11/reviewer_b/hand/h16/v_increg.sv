//C clk=2
module v_increg(input clk, input [3:0] a, input [3:0] b, output reg [3:0] y, output reg [3:0] q); reg [3:0] r; always @(posedge clk) r <= a; always @(r or b[0]) y = r + b; always @(posedge clk) q <= y; endmodule
