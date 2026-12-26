module pa9(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [9:0] x = {a, b[1:0]}; wire [9:0] y = {<<4{x}}; assign e1 = y != {x[3:0], x[7:4], x[9:8]}; logic [3:0] p; logic [7:0] q; logic [3:0] r; always_comb {>>{p, q, r}} = {a, b}; assign e2 = {p, q, r} != {a, b}; logic [7:0] u, v; always_comb {<<8{u, v}} = {a, b}; assign e3 = {v, u} != {a, b}; wire [15:0] g = {>>{a}}; assign e4 = g != {a, 8'd0}; wire [7:0] l = {<<2{a}}; assign e5 = l != {a[1:0], a[3:2], a[5:4], a[7:6]}; assign o = 0;
endmodule
