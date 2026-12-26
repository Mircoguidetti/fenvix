module c(input [1:0] x, input z, output [2:0] o); assign o=x+z; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [11:0] o; c u[3:0](.x(a),.z(b[0]),.o(o)); assign y=o; assign r={3'(a[7:6]+b[0]),3'(a[5:4]+b[0]),3'(a[3:2]+b[0]),3'(a[1:0]+b[0])};

endmodule
