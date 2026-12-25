module md10(input clk, input [7:0] a, b, output logic [7:0] y);
 wire [7:0] w; assign w = a & b; assign w = 8'd3;
 always_ff @(posedge clk) y <= y + w;
endmodule
