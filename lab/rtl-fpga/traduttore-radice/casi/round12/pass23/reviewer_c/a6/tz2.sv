
module tz2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); tri0 [3:0] w; assign w=en?a[3:0]:4'bz; assign y=w; assign e=en?a[3:0]:0; endmodule 
