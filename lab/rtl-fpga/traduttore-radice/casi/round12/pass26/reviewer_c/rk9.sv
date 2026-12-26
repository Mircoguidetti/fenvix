module rk9(input clk, input [3:0] v, u, input s, output logic o1); wire z = 0; localparam [7:0] D = 0; assign o1 = (8'd3 / D) == (v ^ u); endmodule
