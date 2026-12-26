module c(input [3:0] x, output [3:0] o); assign o=x+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] m[4]; c u[1:0](.x(a),.o(m[1:2])); assign m[0]=0; assign m[3]=0; assign y={m[0],m[1],m[2],m[3]}; assign r={4'd0,4'(a[7:4]+1),4'(a[3:0]+1),4'd0};

endmodule
