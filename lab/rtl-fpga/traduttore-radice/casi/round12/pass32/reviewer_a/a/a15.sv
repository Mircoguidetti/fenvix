// a15 quiet with if and register
module t(input clk, input a, input [15:0] c, output reg [15:0] y); wire w = a & !a; reg [15:0] r; always @(posedge clk) r <= c; always @(w) if (c[0]) y = r; else y = c; endmodule
