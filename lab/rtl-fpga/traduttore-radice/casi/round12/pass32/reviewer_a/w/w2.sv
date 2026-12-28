// w2 a & b & !a
module t(input clk, input a, b, output reg [7:0] y); wire w = a & b & !a; reg [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c; endmodule
