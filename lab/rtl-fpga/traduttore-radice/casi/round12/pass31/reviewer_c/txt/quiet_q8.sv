//C clk=2
module t(input clk, a, input [3:0] d, output reg [3:0] y); localparam P = 3; wire w = d < 16; always @(w) y = 5; endmodule
