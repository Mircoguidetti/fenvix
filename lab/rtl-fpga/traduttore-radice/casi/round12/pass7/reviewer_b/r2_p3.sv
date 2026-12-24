//C clk=2
module p3(input clk, input [7:0] a, b, input [4:0] n, input [39:0] d, output logic [39:0] y0, output logic [39:0] y1, output logic [31:0] y2, output logic y3); 
 assign y0 = (a == b) ? {32{a[0] == b[1]}} : 32'd5; assign y1 = {8'd0, {32{a == b}}} | d; assign y2 = {32{a == b}} / 7; assign y3 = ({32{a == b}} / 2) > 5; endmodule
