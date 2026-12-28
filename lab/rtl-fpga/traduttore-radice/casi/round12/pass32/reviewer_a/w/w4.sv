// w4 sum
module t(input clk, input [2:0] a, b, output reg [7:0] y); wire [2:0] w = (a + b) - a - b; reg [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c; endmodule
