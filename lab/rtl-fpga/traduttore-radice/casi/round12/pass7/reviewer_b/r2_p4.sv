//C clk=2
module p4(input clk, input [7:0] a, b, input [4:0] n, input [39:0] d, output logic [39:0] y0, output logic [39:0] y1, output logic [31:0] y2, output logic y3); 
 assign y0 = {24{a == b}} + d; assign y1 = {16{a > b}} ^ d; assign y2 = {31{a == b}} >> 2; assign y3 = {16{a == b}} < {16{a[0] == b[0]}}; endmodule
