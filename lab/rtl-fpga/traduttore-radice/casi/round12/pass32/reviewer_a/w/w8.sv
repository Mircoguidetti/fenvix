// w8 mult
module t(input clk, input [1:0] a, b, output reg [7:0] y); wire w = (a * b) == 4'd7; reg [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c; endmodule
