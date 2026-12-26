//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; always @(posedge w or negedge w) y = 7; endmodule
