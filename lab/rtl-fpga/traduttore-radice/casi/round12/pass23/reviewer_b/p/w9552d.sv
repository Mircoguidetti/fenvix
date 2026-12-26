module c(input [3:0] x, output [3:0] o); assign o=x+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[0:1]; wire [3:0] z[1:0]; assign z[0]=a; assign z[1]=b; c u[1:0](.x(z),.o(m)); assign y={m[0],m[1]}; assign r={4'(b[3:0]+1),4'(a[3:0]+1)};

endmodule
