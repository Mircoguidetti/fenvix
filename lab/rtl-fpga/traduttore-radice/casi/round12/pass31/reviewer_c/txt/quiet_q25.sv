//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); wire w = a & !a; reg x; always @(w) x <= 1; always @(posedge x) y <= d + 1; endmodule
