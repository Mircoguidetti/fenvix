
module tz5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire w; pullup(w); assign w=en?a[0]:1'bz; assign y=w; assign e=en?a[0]:1; endmodule 
