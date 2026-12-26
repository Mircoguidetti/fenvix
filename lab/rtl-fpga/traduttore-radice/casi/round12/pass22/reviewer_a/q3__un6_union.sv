// un6 union
module t(input [15:0] a, output [15:0] g, h); typedef union packed {logic [15:0] w; logic [1:0][7:0] b; struct packed {logic [3:0] x; logic [11:0] y;} s;} u_t; u_t u; always_comb begin u.w = a; u.b[0] = ~a[7:0]; u.s.x = 3; end assign g = u; assign h = {4'd3, a[11:8], ~a[7:0]}; endmodule
