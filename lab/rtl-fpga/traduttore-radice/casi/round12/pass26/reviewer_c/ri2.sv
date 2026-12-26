module ri2(input clk, input [3:0] v, output logic o1); wire z = 0; localparam [7:0] K = 3, D = 0; assign o1 = (K / D) > (z ? 4'd5 : v); endmodule
