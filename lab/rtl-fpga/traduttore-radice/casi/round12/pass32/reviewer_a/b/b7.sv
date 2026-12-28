// b7 same, struct
module s4(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [3:0] r); typedef struct packed {logic [3:0] h, l;} st; st w = 8'h39; s4 v(a[7:4], w.h); initial r = w.l; assign y = w; endmodule
