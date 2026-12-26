// n3 member same name as block
module t(input [7:0] a, output [15:0] g, h); typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; s_t s; assign s = a; if (1) begin : x wire [7:0] y = 3; end assign g = s.x + x.y; assign h = a[7:4] + 3; endmodule
