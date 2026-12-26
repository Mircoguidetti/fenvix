module c(input [3:0] x[2], output [3:0] o[2]); assign o[0]=x[1]+1; assign o[1]=x[0]; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[4], z[4]; assign z='{a[3:0],a[7:4],b[3:0],b[7:4]}; c u(.x(z[1:2]),.o(m[1:2])); c v(.x(z[2:3]),.o(m[3:4-1+0])); assign m[0]=0; assign y={m[0],m[1],m[2]}; assign r=0;

endmodule
