module n1(input clk, input [7:0] a, b, output logic [7:0] y, z, output logic [7:0] w);
 wire [7:0] k = 8'd4; wire [7:0] one = 8'd1; localparam [7:0] LP = 8'd3; logic [7:0] zero; assign zero = 8'd0;
 assign y = a / k; assign z = b / one; always_ff @(posedge clk) w <= (a & zero) / b;
endmodule
