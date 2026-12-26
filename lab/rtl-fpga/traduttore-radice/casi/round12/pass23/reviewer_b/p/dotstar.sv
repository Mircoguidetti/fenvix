module c(input [7:0] a,b, output [7:0] z); assign z=a-b; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] z; c u(.*); assign y=z; assign r=8'(a-b);

endmodule
