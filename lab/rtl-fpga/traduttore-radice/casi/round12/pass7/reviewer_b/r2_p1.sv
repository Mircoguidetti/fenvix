//C clk=2
module p1(input clk, input [7:0] a, b, input [4:0] n, input [39:0] d, output logic [39:0] y0, output logic [39:0] y1, output logic [31:0] y2, output logic [32:0] y3); 
 assign y0 = 32'(-(a == b)); assign y1 = d + 32'(~(a < b)); assign y2 = (32'(-(a != b))) / 3; assign y3 = 33'({32{a == b}} << n); endmodule
