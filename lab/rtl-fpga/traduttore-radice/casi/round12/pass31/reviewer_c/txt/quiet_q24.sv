//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; always @(w or posedge clk) y <= y + 1; endmodule
