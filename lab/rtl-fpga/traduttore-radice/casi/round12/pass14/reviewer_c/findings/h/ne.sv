module ne(input clk, c, input [7:0] a, b, output [7:0] o); typedef struct packed {logic [3:0] x, y;} s; s w; assign w.x = a[3:0]; assign o = w; endmodule
