module c(input [3:0] x, output [3:0] o); assign o=x+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[3:0]; wire [3:0] z[2]; assign z='{a[3:0],b[3:0]}; c u[1:0](.x(z),.o(m[3:2])); assign m[0]=0; assign m[1]=0; assign y={m[3],m[2]}; assign r={4'(a[3:0]+1),4'(b[3:0]+1)};

endmodule
