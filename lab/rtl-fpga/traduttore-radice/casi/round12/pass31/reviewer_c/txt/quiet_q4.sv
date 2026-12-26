//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; always @(w iff d[0]) y = 5; endmodule
