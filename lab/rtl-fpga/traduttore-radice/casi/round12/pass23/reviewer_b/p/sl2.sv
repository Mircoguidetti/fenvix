module c(input [3:0] x[2], output [3:0] o[2]); assign o[0]=x[1]+1; assign o[1]=x[0]; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[4], z[4]; assign z='{a[3:0],a[7:4],b[3:0],b[7:4]}; c u(.x(z[0:1]),.o(m[0:1])); c v(.x(z[2:3]),.o(m[2:3])); assign y={m[0],m[1],m[2],m[3]}; assign r={4'(a[7:4]+1),a[3:0],4'(b[7:4]+1),b[3:0]};

endmodule
