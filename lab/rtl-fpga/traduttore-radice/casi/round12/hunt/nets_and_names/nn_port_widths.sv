module pw(input signed [3:0] a, input [3:0] b, output signed [3:0] y, output [3:0] z); assign y = a; assign z = b; endmodule
module nn_port_widths(input clk, input signed [2:0] a, input [6:0] b, output signed [7:0] q, output [7:0] r, output [2:0] s); pw u(a, b, q, r); wire [3:0] n; pw v(.a(b[6:3]), .b(a), .y(s), .z(n)); endmodule
