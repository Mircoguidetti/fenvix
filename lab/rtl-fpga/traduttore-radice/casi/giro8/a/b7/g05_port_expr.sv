module c(.x(a), .y({b, d}), z); input [3:0] a; input [1:0] b, d; output [3:0] z; assign z = a + {d, b}; endmodule
module g05_port_expr(input clk, input [7:0] a, output reg [3:0] q); wire [3:0] z; c u(.x(a[3:0]), .y(a[7:4]), .z(z)); always @(posedge clk) q <= z; endmodule
