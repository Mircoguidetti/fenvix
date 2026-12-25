module ga6(input clk, input [3:0] a, input signed [3:0] b, output signed [7:0] y, output [7:0] z, output signed [15:0] w, output [9:0] u, output logic signed [4:0] t);
 localparam signed [3:0] K = -3; localparam L = 4'sd5; parameter [1:0] M = 6; assign y = a * b; assign z = b * K; assign w = (a > b) ? b : K; assign u = {b >>> 1, a} + M - L; always_comb begin t = b; t += K; t <<<= 1; t -= a; t %= 7; end
endmodule
