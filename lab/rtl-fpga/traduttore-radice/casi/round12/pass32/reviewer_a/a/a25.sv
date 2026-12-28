// a25 quiet writes struct
module t(input clk, input a, input [3:0] i, input [15:0] c, output reg [15:0] y); typedef struct packed {logic [7:0] h, l;} s; s v; wire w = a & !a; always @(w) begin v.h = c[7:0]; v.l = c[15:8]; end assign y = v; endmodule
