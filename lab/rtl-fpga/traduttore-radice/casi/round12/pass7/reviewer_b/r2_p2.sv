//C clk=2
module p2(input clk, input [7:0] a, b, input [4:0] n, input [39:0] d, output logic [39:0] y0, output logic [39:0] y1, output logic [31:0] y2, output logic [32:0] y3); 
 logic [31:0] t0, t1; assign t0 = {32{a == b}}; assign t1 = {32{a < b}};  assign y0 = t0; assign y1 = d + t1; assign y2 = t0 / 3; assign y3 = t0 & t1; endmodule
