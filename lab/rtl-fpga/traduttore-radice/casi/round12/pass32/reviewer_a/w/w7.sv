// w7 compare
module t(input clk, input [2:0] a, b, output reg [7:0] y); wire w = a > 3'd7; reg [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c; endmodule
