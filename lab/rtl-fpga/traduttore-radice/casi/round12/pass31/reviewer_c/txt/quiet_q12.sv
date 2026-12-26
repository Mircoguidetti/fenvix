//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); reg r = 1; always @(posedge clk) r <= r | a; always @(r) y = 7; endmodule
