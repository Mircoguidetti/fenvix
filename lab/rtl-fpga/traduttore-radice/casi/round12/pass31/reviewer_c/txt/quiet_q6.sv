//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire [3:0] w = a ? 4'd3 : 4'd3; always @(w) y = 5; endmodule
