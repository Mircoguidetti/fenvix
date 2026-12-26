`unconnected_drive pull1
module c(input [3:0] x, input z, output [4:0] o); assign o={x,z}; endmodule
`nounconnected_drive
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [4:0] o; c u(.x(),.z(),.o(o)); assign y=o; assign r=5'h1f;

endmodule
