module rr9(input clk, input [7:0] a, output logic [7:0] y, n); logic [7:0] c; initial begin c = 3; c <= c + 1; end always @(posedge clk) c <= c + a; assign y = c; assign n = c; endmodule
