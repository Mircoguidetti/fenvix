module aa1(input clk, input [2:0] a, output logic [3:0] y, output [3:0] z);
 wire [3:0] w; assign w[0] = 0; assign w[3:1] = a; assign z = w;
 always_ff @(posedge clk) y <= y + w;
endmodule
